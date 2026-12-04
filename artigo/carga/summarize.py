#!/usr/bin/env python3
"""Agrega as repetições de cada cenário e gera resumo.csv + tabela_carga.tex.

Para cada número de dispositivos: média (± desvio padrão entre repetições) da vazão
persistida, da latência fim a fim p95 e do tempo de resposta p95 da API.
Uso: python summarize.py artigo/resultados/carga/<run_id>
"""
import csv
import glob
import json
import os
import statistics
import sys
from collections import defaultdict


def ms(m, s):
    return f"{m:.0f}" if s is None else f"{m:.0f} $\\pm$ {s:.0f}"


def agg(vals):
    vals = [v for v in vals if v is not None]
    if not vals:
        return None, None
    return statistics.fmean(vals), (statistics.stdev(vals) if len(vals) > 1 else None)


def main(run_dir):
    groups = defaultdict(list)
    for f in sorted(glob.glob(os.path.join(run_dir, "d*_r*", "summary.json"))):
        s = json.load(open(f))
        groups[s["devices"]].append(s)

    rows = []
    for d in sorted(groups):
        runs = groups[d]
        thr = agg([r["throughput_persisted_msg_s"] for r in runs])
        e2e = agg([r["e2e_latency_ms"]["p95"] for r in runs])
        api = agg([r["api"]["p95_ms"] for r in runs])
        rows.append({
            "devices": d, "reps": len(runs),
            "offered_msg_s": runs[0]["offered_rate_msg_s"],
            "publish_rate_msg_s": statistics.fmean(r["publish_rate_msg_s"] for r in runs),
            "throughput_mean": thr[0], "throughput_sd": thr[1],
            "e2e_p95_mean_ms": e2e[0], "e2e_p95_sd_ms": e2e[1],
            "e2e_p50_mean_ms": statistics.fmean(r["e2e_latency_ms"]["p50"] for r in runs),
            "e2e_max_ms": max(r["e2e_latency_ms"]["max"] for r in runs),
            "api_p95_mean_ms": api[0], "api_p95_sd_ms": api[1],
            "api_error_pct_mean": statistics.fmean(r["api"]["error_pct"] or 0 for r in runs),
            "loss_pct_mean": statistics.fmean(r["loss_pct"] for r in runs),
            "drain_s_mean": statistics.fmean(r["drain_after_publish_s"] or 0 for r in runs),
            "queue_depth_max": max(r["queue_depth_max"] or 0 for r in runs),
            "worker_replicas_max": max(r["worker_replicas_max"] or 0 for r in runs),
            "backend_replicas_max": max(r.get("backend_replicas_max") or 0 for r in runs),
        })

    with open(os.path.join(run_dir, "resumo.csv"), "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader(); w.writerows(rows)

    lines = [
        r"\begin{tabular}{cccc}", r"\hline",
        r"\textbf{Simulated devices} & \textbf{Throughput (msg/s)} & "
        r"\textbf{End-to-end latency p95 (ms)} & \textbf{API response p95 (ms)} \\ \hline",
    ]
    for r in rows:
        thr = f"{r['throughput_mean']:.1f}" + ("" if r["throughput_sd"] is None else f" $\\pm$ {r['throughput_sd']:.1f}")
        lines.append(f"{r['devices']} & {thr} & {ms(r['e2e_p95_mean_ms'], r['e2e_p95_sd_ms'])} & "
                     f"{ms(r['api_p95_mean_ms'], r['api_p95_sd_ms'])} \\\\")
    lines += [r"\hline", r"\end{tabular}"]
    with open(os.path.join(run_dir, "tabela_carga.tex"), "w") as f:
        f.write("\n".join(lines) + "\n")

    for r in rows:
        print({k: (round(v, 2) if isinstance(v, float) else v) for k, v in r.items()})


if __name__ == "__main__":
    main(sys.argv[1])
