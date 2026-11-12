import asyncio
import time
import json
import statistics
import aiohttp

# ==============================================================================
# Configurações do Teste (Equivalente aos stages do k6)
# ==============================================================================
API_BASE_URL = "http://api.localhost"          # Rota externa via Traefik (04-ingress-local.yaml)
PREDICTOR_URL = "http://localhost:8000"        # Use kubectl port-forward svc/predictor 8000:8000 -n pulse

# Caso as rotas do dashboard exijam autenticação Sanctum/Bearer Token, cole o token abaixo:
AUTH_TOKEN = ""  # Ex: "1|seuTokenSanctumAqui..."

# Rotas do Dashboard para estressar (ajuste os caminhos conforme seu routes/api.php)
DASHBOARD_ENDPOINTS = [
    "/up",
    # "/api/dashboard/resumo",
    # "/api/leituras",
    # "/api/terminais",
    # "/api/aparelhos",
]

# Estágios de carga: (duração_em_segundos, usuários_simultâneos)
STAGES = [
    (30, 20),   # Rampa de aquecimento: 30s com 20 usuários virtuais
    (90, 80),   # Pico de estresse: 1m30s com 80 usuários simultâneos
    (30, 10),   # Desaceleração (cooldown): 30s reduzindo carga
]

# Métricas globais
latencies_ms = []
total_requests = 0
failed_requests = 0
active_vus = 0
stop_flag = False


async def virtual_user(vu_id: int, session: aiohttp.ClientSession):
    global total_requests, failed_requests
    headers = {"Accept": "application/json"}
    if AUTH_TOKEN:
        headers["Authorization"] = f"Bearer {AUTH_TOKEN}"

    ml_payload = {
        "consumo_historico": [120.5, 135.2, 128.0, 142.1, 150.0],
        "horizonte": 24,
    }

    while not stop_flag:
        if vu_id > active_vus:
            await asyncio.sleep(0.5)
            continue

        # 1. Testa as rotas do Dashboard na API Laravel
        for path in DASHBOARD_ENDPOINTS:
            start = time.perf_counter()
            try:
                async with session.get(f"{API_BASE_URL}{path}", headers=headers) as resp:
                    await resp.read()
                    elapsed = (time.perf_counter() - start) * 1000
                    latencies_ms.append(elapsed)
                    total_requests += 1
                    if resp.status >= 400:
                        failed_requests += 1
            except Exception:
                failed_requests += 1
                total_requests += 1

        # 2. Testa o Predictor FastAPI (/docs ou /predict)
        """ start_ml = time.perf_counter()
        try:
            async with session.get(f"{PREDICTOR_URL}/docs") as resp:
                # Para testar a rota POST de inferência real, troque a linha acima por:
                # async with session.post(f"{PREDICTOR_URL}/predict", json=ml_payload) as resp:
                await resp.read()
                elapsed_ml = (time.perf_counter() - start_ml) * 1000
                latencies_ms.append(elapsed_ml)
                total_requests += 1
                if resp.status >= 400:
                    failed_requests += 1
        except Exception:
            failed_requests += 1
            total_requests += 1 """

        await asyncio.sleep(0.2)


async def stage_controller():
    global active_vus, stop_flag
    for idx, (duration, target_vus) in enumerate(STAGES, 1):
        print(f"\n[Estágio {idx}/{len(STAGES)}] Subindo para {target_vus} usuários simultâneos por {duration}s...")
        active_vus = target_vus
        for _ in range(duration):
            await asyncio.sleep(1)
            fail_rate = (failed_requests / total_requests * 100) if total_requests else 0
            p95 = statistics.quantiles(latencies_ms, n=20)[18] if len(latencies_ms) >= 20 else 0
            print(
                f"  VUs: {active_vus:2d} | Reqs: {total_requests:5d} | "
                f"Falhas: {fail_rate:4.2f}% | P95 atual: {p95:6.1f} ms",
                end="\r",
            )
    stop_flag = True


async def main():
    max_vus = max(target for _, target in STAGES)
    timeout = aiohttp.ClientTimeout(total=10)
    connector = aiohttp.TCPConnector(limit=max_vus * 2)

    async with aiohttp.ClientSession(timeout=timeout, connector=connector) as session:
        tasks = [asyncio.create_task(virtual_user(i, session)) for i in range(1, max_vus + 1)]
        await stage_controller()
        await asyncio.gather(*tasks)

    # Relatório Final (estilo k6)
    print("\n\n" + "=" * 55)
    print("RELATÓRIO FINAL DO TESTE DE CARGA (DASHBOARD & ML)")
    print("=" * 55)
    if latencies_ms:
        latencies_sorted = sorted(latencies_ms)
        p50 = statistics.median(latencies_sorted)
        p95 = latencies_sorted[int(len(latencies_sorted) * 0.95)]
        p99 = latencies_sorted[int(len(latencies_sorted) * 0.99)]
        fail_rate = (failed_requests / total_requests) * 100

        print(f"Total de Requisições : {total_requests}")
        print(f"Taxa de Falhas       : {fail_rate:.2f}% ({failed_requests} falhas) [Meta: < 1.00%]")
        print(f"Latência Média       : {statistics.mean(latencies_sorted):.2f} ms")
        print(f"Latência Mediana P50 : {p50:.2f} ms")
        print(f"Latência P95         : {p95:.2f} ms [Meta: < 500.00 ms]")
        print(f"Latência P99         : {p99:.2f} ms")
    else:
        print("Nenhuma requisição completada. Verifique se api.localhost e port-forward estão ativos.")


if __name__ == "__main__":
    asyncio.run(main())