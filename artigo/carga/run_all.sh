#!/usr/bin/env bash
# Orquestra a campanha completa de testes de carga (Tabela tab:carga do artigo).
#  1. pausa containers Docker alheios ao experimento (qimed*) e os religa ao final
#  2. abre port-forwards (MySQL 13306, RabbitMQ management 15673)
#  3. cria os terminais simulados (fixtures)
#  4. para cada cenário (10/100/1000 dispositivos) x REPS repetições:
#       espera o sistema voltar ao repouso (fila vazia, 1 worker) e roda load_test.py
#  5. remove os dados de teste e gera a tabela LaTeX
#
# Uso: bash artigo/carga/run_all.sh            (variáveis: DEVICES, REPS, DURATION, INTERVAL, API_USERS)
set -euo pipefail
cd "$(dirname "$0")"
PY=../.venv/bin/python
DEVICES=${DEVICES:-"10 100 1000"}
REPS=${REPS:-3}
DURATION=${DURATION:-120}
INTERVAL=${INTERVAL:-1}
API_USERS=${API_USERS:-20}
RUN_ID=$(date +%Y%m%d-%H%M%S)
OUT=../resultados/carga/$RUN_ID
mkdir -p "$OUT"
PIDS=()

PAUSED=$(docker ps --filter name=qimed -q || true)
cleanup() {
  echo ">> limpeza"
  $PY fixtures.py cleanup || true
  for p in "${PIDS[@]}"; do kill "$p" 2>/dev/null || true; done
  if [ -n "$PAUSED" ]; then echo ">> religando containers pausados"; docker start $PAUSED >/dev/null; fi
}
trap cleanup EXIT

if [ -n "$PAUSED" ]; then
  echo ">> pausando $(echo $PAUSED | wc -w) containers qimed durante o experimento"
  echo "$PAUSED" > "$OUT/containers_pausados.txt"
  docker stop $PAUSED >/dev/null
fi

kubectl -n pulse port-forward svc/mysql 13306:3306 >/dev/null 2>&1 & PIDS+=($!)
kubectl -n pulse port-forward svc/rabbitmq 15673:15672 >/dev/null 2>&1 & PIDS+=($!)
sleep 4

bash ../ambiente/coletar_ambiente.sh > "$OUT/ambiente.txt" 2>&1
$PY fixtures.py cleanup >/dev/null || true
MAXDEV=$(echo $DEVICES | tr ' ' '\n' | sort -n | tail -1)
$PY fixtures.py setup --devices "$MAXDEV" --out fixtures.json

wait_idle() {  # fila vazia, worker e backend de volta a 1 réplica (KEDA cooldown + estabilização do HPA)
  for _ in $(seq 1 120); do
    depth=$(curl -s -u admin:P4bl01234 http://127.0.0.1:15673/api/queues/%2F/dados | $PY -c 'import sys,json;print(json.load(sys.stdin).get("messages",0))' 2>/dev/null || echo 1)
    reps=$(kubectl -n pulse get deploy laravel-worker -o jsonpath='{.status.replicas}')
    back=$(kubectl -n pulse get deploy backend -o jsonpath='{.status.replicas}')
    [ "$depth" = "0" ] && [ "$reps" = "1" ] && [ "$back" = "1" ] && return 0
    sleep 10
  done
  echo "!! sistema não voltou ao repouso em 20 min (fila=$depth, worker=$reps, backend=$back)"
}

for d in $DEVICES; do
  for r in $(seq 1 "$REPS"); do
    echo ">> cenário ${d} dispositivos, repetição ${r}/${REPS}"
    wait_idle
    $PY load_test.py --devices "$d" --interval "$INTERVAL" --duration "$DURATION" \
        --api-users "$API_USERS" --out "$OUT/d${d}_r${r}" > "$OUT/d${d}_r${r}.log" 2>&1 \
      || echo "!! falha no cenário d=$d r=$r (ver log)"
    tail -3 "$OUT/d${d}_r${r}.log" | head -1
  done
done

$PY summarize.py "$OUT"
ln -sfn "$RUN_ID" ../resultados/carga/ultimo
echo ">> resultados em artigo/resultados/carga/$RUN_ID"
