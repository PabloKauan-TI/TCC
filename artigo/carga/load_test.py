#!/usr/bin/env python3
"""Teste de carga fim a fim do Pulse Energy no cluster K3s (Seção 5.4 / Tabela tab:carga).

Um cenário = N dispositivos simulados publicando via MQTT (mesmo tópico e payload do
firmware ESP32) + U usuários virtuais consultando a API REST ao mesmo tempo.

Métricas:
  * Vazão de medições persistidas (msg/s) = medições gravadas / (última gravação - primeira publicação)
  * Latência fim a fim = instante em que a linha aparece no MySQL - instante da publicação MQTT.
    Cada mensagem leva um marcador único (terminal_id, consumo=seq). Um "poller" consulta a
    tabela `dados` a cada --poll-ms ms; a latência medida tem portanto resolução de ~poll-ms.
  * Tempo de resposta da API (p95) dos endpoints usados pelo dashboard.
  * Amostras de profundidade da fila, réplicas do worker (KEDA) e CPU/memória dos pods.

Saída (em --out): summary.json, messages.csv, api.csv, queue.csv, pods.csv
"""
import argparse
import asyncio
import csv
import heapq
import multiprocessing as mp
import json
import os
import random
import statistics
import subprocess
import threading
import time
from datetime import datetime

import aiohttp
import paho.mqtt.client as mqtt
import pymysql
import requests


def pct(values, p):
    if not values:
        return None
    if len(values) == 1:
        return values[0]
    return statistics.quantiles(values, n=100, method="inclusive")[p - 1]


# ---------------------------------------------------------------------------
# Poller: detecta o instante em que cada medição é persistida no MySQL
# ---------------------------------------------------------------------------
class Poller(threading.Thread):
    def __init__(self, args, min_tid, start_id):
        super().__init__(daemon=True)
        self.args, self.min_tid, self.last_id = args, min_tid, start_id
        self.seen = {}  # (terminal_id, seq) -> t_detect
        self.stop = threading.Event()
        self.errors = 0

    def _connect(self):
        return pymysql.connect(host=self.args.db_host, port=self.args.db_port,
                               user=self.args.db_user, password=self.args.db_password,
                               database="app", autocommit=True)  # autocommit: sem snapshot

    def run(self):
        conn = self._connect()
        period = self.args.poll_ms / 1000
        while not self.stop.is_set():
            t0 = time.time()
            try:
                with conn.cursor() as cur:
                    cur.execute(
                        "SELECT id, terminal_id, energy FROM dados WHERE id > %s AND terminal_id >= %s"
                        " ORDER BY id LIMIT 50000", (self.last_id, self.min_tid))
                    rows = cur.fetchall()
                t_detect = time.time()
                for rid, tid, energy in rows:
                    self.seen.setdefault((tid, int(round(float(energy)))), t_detect)
                    self.last_id = max(self.last_id, rid)
            except Exception:
                self.errors += 1
                time.sleep(0.5)
                try:
                    conn = self._connect()
                except Exception:
                    pass
            time.sleep(max(0.0, period - (time.time() - t0)))


# ---------------------------------------------------------------------------
# Sampler: fila RabbitMQ, réplicas do worker (KEDA) e consumo dos pods
# ---------------------------------------------------------------------------
class Sampler(threading.Thread):
    def __init__(self, args):
        super().__init__(daemon=True)
        self.args = args
        self.queue_rows, self.pod_rows = [], []
        self.stop = threading.Event()

    def _kubectl(self, *a):
        r = subprocess.run(["kubectl", "-n", "pulse", *a], capture_output=True, text=True, timeout=20)
        return r.stdout.strip()

    def run(self):
        last_top = 0.0
        while not self.stop.is_set():
            t = time.time()
            try:
                q = requests.get(f"{self.args.rabbit_api}/api/queues/%2F/dados",
                                 auth=(self.args.mqtt_user, self.args.mqtt_password), timeout=5).json()
                depth, consumers = q.get("messages", 0), q.get("consumers", 0)
            except Exception:
                depth, consumers = None, None
            replicas = self._kubectl("get", "deploy", "laravel-worker", "-o",
                                     "jsonpath={.status.readyReplicas}") or "0"
            backend = self._kubectl("get", "deploy", "backend", "-o",
                                    "jsonpath={.status.readyReplicas}") or "0"
            self.queue_rows.append([round(t, 3), depth, consumers, int(replicas), int(backend)])
            if t - last_top >= 15:
                last_top = t
                for line in self._kubectl("top", "pods", "--no-headers").splitlines():
                    parts = line.split()
                    if len(parts) >= 3:
                        self.pod_rows.append([round(t, 3), parts[0], parts[1], parts[2]])
            self.stop.wait(5)


# ---------------------------------------------------------------------------
# Usuários virtuais da API (dashboard)
# ---------------------------------------------------------------------------
async def api_users(args, fixtures, stop_evt, out_rows):
    async with aiohttp.ClientSession(timeout=aiohttp.ClientTimeout(total=30)) as s:
        async with s.post(f"{args.api_url}/api/login", headers={"Accept": "application/json"},
                          data={"email": args.api_email, "password": args.api_password}) as r:
            token = (await r.json())["token"]
        headers = {"Accept": "application/json", "Authorization": f"Bearer {token}"}
        tids, sids = fixtures["api_terminal_ids"], fixtures["api_setor_ids"]

        async def vu(i):
            rnd = random.Random(i)
            await asyncio.sleep(rnd.uniform(0, args.api_think))
            while not stop_evt.is_set():
                if rnd.random() < 0.5:
                    name, path = "terminal_dados", f"/api/terminals/{rnd.choice(tids)}/dados?limit=100"
                else:
                    name, path = "consumo_setor", f"/api/dado/consumo-setor?setor_id={rnd.choice(sids)}"
                t0 = time.time()
                try:
                    async with s.get(args.api_url + path, headers=headers) as r:
                        await r.read()
                        status = r.status
                except Exception:
                    status = 0
                out_rows.append([round(t0, 3), name, status, round((time.time() - t0) * 1000, 2)])
                await asyncio.sleep(args.api_think)

        await asyncio.gather(*(vu(i) for i in range(args.api_users)))


def run_api_thread(args, fixtures, stop_evt, out_rows):
    asyncio.run(api_users(args, fixtures, stop_evt, out_rows))


# ---------------------------------------------------------------------------
# Processo publicador: um subconjunto de dispositivos simulados
# ---------------------------------------------------------------------------
def publisher_proc(n, terms, aparelho_id, args, ready_q, result_q, go):
    rnd = random.Random(args.seed + n)
    clients, connected = [], threading.Semaphore(0)
    try:
        for t in terms:
            cl = mqtt.Client(client_id=f"loadtest-{t['id']}", clean_session=True)
            cl.username_pw_set(args.mqtt_user, args.mqtt_password)
            cl.on_connect = lambda c_, u, f_, rc: connected.release() if rc == 0 else None
            cl.connect(args.mqtt_host, args.mqtt_port, keepalive=120)
            cl.loop_start()
            clients.append(cl)
        for _ in clients:
            if not connected.acquire(timeout=60):
                raise RuntimeError("timeout aguardando CONNACK")
    except Exception as e:
        ready_q.put(f"proc {n}: {e!r}")
        return
    ready_q.put("ok")
    while go.value == 0.0:
        time.sleep(0.01)
    t_start = go.value
    t_end = t_start + args.duration
    # cada dispositivo começa num deslocamento aleatório (não sincronizados)
    heap = [(t_start + rnd.uniform(0, args.interval), i, 1) for i in range(len(terms))]
    heapq.heapify(heap)
    pubs = {}
    while heap:
        t_next, i, k = heapq.heappop(heap)
        if t_next >= t_end:
            continue
        delay = t_next - time.time()
        if delay > 0:
            time.sleep(delay)
        t = terms[i]
        payload = {  # mesmo formato do firmware (IoT-Energy-Monitoring-Device/src/main.cpp)
            "mac": t["mac"], "terminal_id": t["id"], "aparelho_id": aparelho_id,
            "data": datetime.now().strftime("%d/%m/%Y %H:%M:%S"),
            "tensao": round(rnd.uniform(214, 220), 2), "corrente": round(rnd.uniform(0.93, 0.95), 3),
            "potencia": round(rnd.uniform(125, 135), 2), "consumo": k,  # consumo = marcador de sequência
            "frequencia": 60.0, "fator_potencia": round(rnd.uniform(0.60, 0.65), 2),
        }
        pubs[(t["id"], k)] = time.time()
        clients[i].publish(f"energy.{t['mac']}", json.dumps(payload), qos=args.qos)
        heapq.heappush(heap, (t_next + args.interval, i, k + 1))
    time.sleep(1)  # deixa o loop de rede esvaziar o buffer de saída
    for cl in clients:
        cl.loop_stop(); cl.disconnect()
    result_q.put(pubs)


# ---------------------------------------------------------------------------
def main():
    p = argparse.ArgumentParser()
    p.add_argument("--devices", type=int, required=True)
    p.add_argument("--interval", type=float, default=1.0, help="s entre publicações de cada dispositivo")
    p.add_argument("--duration", type=float, default=120)
    p.add_argument("--qos", type=int, default=0, help="0 = igual ao firmware (PubSubClient)")
    p.add_argument("--api-users", type=int, default=20)
    p.add_argument("--api-think", type=float, default=1.0)
    p.add_argument("--poll-ms", type=int, default=25)
    p.add_argument("--drain-timeout", type=float, default=900)
    p.add_argument("--fixtures", default="fixtures.json")
    p.add_argument("--out", required=True)
    p.add_argument("--mqtt-host", default="127.0.0.1")
    p.add_argument("--mqtt-port", type=int, default=1883)
    p.add_argument("--mqtt-user", default="admin")
    p.add_argument("--mqtt-password", default="P4bl01234")
    p.add_argument("--rabbit-api", default="http://127.0.0.1:15673")
    p.add_argument("--api-url", default="http://api.localhost")
    p.add_argument("--api-email", default="admin@example.com")
    p.add_argument("--api-password", default="password")
    p.add_argument("--db-host", default="127.0.0.1")
    p.add_argument("--db-port", type=int, default=13306)
    p.add_argument("--db-user", default="Pablo_K")
    p.add_argument("--db-password", default="P4bl01234.")
    p.add_argument("--seed", type=int, default=42)
    p.add_argument("--clients-per-proc", type=int, default=200)
    args = p.parse_args()
    os.makedirs(args.out, exist_ok=True)
    random.seed(args.seed)

    with open(args.fixtures) as f:
        fixtures = json.load(f)
    terms = fixtures["terminals"][: args.devices]
    assert len(terms) == args.devices, "fixtures com menos terminais que --devices"
    aparelho_id = fixtures["aparelho_id"]

    # id inicial: ignora medições pré-existentes
    c = pymysql.connect(host=args.db_host, port=args.db_port, user=args.db_user,
                        password=args.db_password, database="app")
    with c.cursor() as cur:
        cur.execute("SELECT COALESCE(MAX(id),0) FROM dados")
        start_id = cur.fetchone()[0]
    c.close()

    # 1) Publicadores: processos com até --clients-per-proc clientes MQTT cada.
    #    (paho 1.6 usa select(), limitado a FD_SETSIZE=1024 descritores por processo)
    print(f"[{args.devices} disp.] conectando clientes MQTT...", flush=True)
    ctx = mp.get_context("fork")
    ready_q, result_q, go = ctx.Queue(), ctx.Queue(), ctx.Value("d", 0.0)
    chunks = [list(range(i, min(i + args.clients_per_proc, len(terms))))
              for i in range(0, len(terms), args.clients_per_proc)]
    procs = [ctx.Process(target=publisher_proc, daemon=True,
                         args=(n, [terms[i] for i in ch], aparelho_id, args, ready_q, result_q, go))
             for n, ch in enumerate(chunks)]
    for pr in procs:
        pr.start()
    for _ in procs:
        status = ready_q.get(timeout=180)
        if status != "ok":
            for pr in procs:
                pr.terminate()
            raise SystemExit(f"falha ao conectar clientes MQTT: {status}")

    poller = Poller(args, min(t["id"] for t in terms), start_id)
    sampler = Sampler(args)
    api_rows, api_stop = [], threading.Event()
    poller.start(); sampler.start()
    api_thread = threading.Thread(target=run_api_thread, args=(args, fixtures, api_stop, api_rows), daemon=True)
    api_thread.start()

    # 2) Dispara a publicação em todos os processos no mesmo instante de referência
    print(f"[{args.devices} disp.] publicando por {args.duration:.0f}s "
          f"(taxa ofertada {args.devices / args.interval:.0f} msg/s, {len(procs)} processos)...", flush=True)
    go.value = time.time() + 2
    pubs = {}  # (tid, seq) -> t_pub
    for _ in procs:
        pubs.update(result_q.get(timeout=args.duration + 300))
    for pr in procs:
        pr.join(timeout=30)
    t_pub_end = time.time()
    api_stop.set()
    print(f"[{args.devices} disp.] {len(pubs)} publicadas; aguardando persistência...", flush=True)

    # 3) Aguarda o consumo da fila (dreno)
    last_count, last_change = -1, time.time()
    while time.time() - t_pub_end < args.drain_timeout:
        n = sum(1 for k in pubs if k in poller.seen)
        if n == len(pubs):
            break
        if n != last_count:
            last_count, last_change = n, time.time()
        elif time.time() - last_change > 90:  # 90 s sem progresso: considera perdidas
            break
        time.sleep(1)
    time.sleep(1)
    poller.stop.set(); sampler.stop.set()
    api_thread.join(timeout=60)

    # 4) Métricas
    msg_rows, lat = [], []
    for (tid, k), tp in pubs.items():
        td = poller.seen.get((tid, k))
        ms = None if td is None else (td - tp) * 1000
        if ms is not None:
            lat.append(ms)
        msg_rows.append([tid, k, round(tp, 4), None if td is None else round(td, 4),
                         None if ms is None else round(ms, 2)])
    t_first_pub = min(pubs.values())
    t_last_pub = max(pubs.values())
    persisted_ts = [poller.seen[k] for k in pubs if k in poller.seen]
    t_last_persist = max(persisted_ts) if persisted_ts else None
    api_ok = [r[3] for r in api_rows if r[2] == 200]
    api_err = sum(1 for r in api_rows if r[2] != 200)
    depths = [r[1] for r in sampler.queue_rows if r[1] is not None]
    summary = {
        "timestamp": datetime.now().isoformat(timespec="seconds"),
        "devices": args.devices, "interval_s": args.interval, "duration_s": args.duration,
        "qos": args.qos, "api_users": args.api_users, "api_think_s": args.api_think,
        "poll_resolution_ms": args.poll_ms,
        "offered_rate_msg_s": args.devices / args.interval,
        "published": len(pubs),
        "publish_rate_msg_s": len(pubs) / (t_last_pub - t_first_pub) if len(pubs) > 1 else None,
        "persisted": len(lat),
        "lost": len(pubs) - len(lat),
        "loss_pct": 100 * (len(pubs) - len(lat)) / len(pubs),
        "throughput_persisted_msg_s": (len(lat) / (t_last_persist - t_first_pub)) if lat else None,
        "drain_after_publish_s": (t_last_persist - t_last_pub) if lat else None,
        "e2e_latency_ms": {"mean": statistics.fmean(lat) if lat else None, "p50": pct(lat, 50),
                           "p95": pct(lat, 95), "p99": pct(lat, 99), "max": max(lat) if lat else None},
        "api": {"requests": len(api_rows), "errors": api_err,
                "error_pct": 100 * api_err / len(api_rows) if api_rows else None,
                "p50_ms": pct(api_ok, 50), "p95_ms": pct(api_ok, 95), "p99_ms": pct(api_ok, 99),
                "p95_by_endpoint_ms": {
                    ep: pct([r[3] for r in api_rows if r[1] == ep and r[2] == 200], 95)
                    for ep in ("terminal_dados", "consumo_setor")}},
        "queue_depth_max": max(depths) if depths else None,
        "worker_replicas_max": max((r[3] for r in sampler.queue_rows), default=None),
        "backend_replicas_max": max((r[4] for r in sampler.queue_rows), default=None),
        "poller_errors": poller.errors,
    }

    def wcsv(name, header, rows):
        with open(os.path.join(args.out, name), "w", newline="") as f:
            w = csv.writer(f); w.writerow(header); w.writerows(rows)

    wcsv("messages.csv", ["terminal_id", "seq", "t_pub", "t_persist", "latency_ms"], msg_rows)
    wcsv("api.csv", ["t", "endpoint", "status", "latency_ms"], api_rows)
    wcsv("queue.csv", ["t", "queue_depth", "consumers", "worker_replicas", "backend_replicas"], sampler.queue_rows)
    wcsv("pods.csv", ["t", "pod", "cpu", "memory"], sampler.pod_rows)
    with open(os.path.join(args.out, "summary.json"), "w") as f:
        json.dump(summary, f, indent=2)
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
