#!/usr/bin/env bash
# Mede a potência média do nó K3s (domínio RAPL "psys" = plataforma inteira do SoC;
# não inclui tela nem perdas da fonte) com a pilha Pulse Energy em operação normal.
# Requer root:  sudo bash artigo/tco/medir_potencia.sh [segundos]
# Saída: artigo/resultados/tco/potencia_medida.json
set -euo pipefail
DUR=${1:-300}
DIR=$(cd "$(dirname "$0")/.." && pwd)/resultados/tco
mkdir -p "$DIR"
dom=""
for d in /sys/class/powercap/intel-rapl:*; do
  [ "$(cat "$d/name")" = "psys" ] && dom=$d
done
[ -z "$dom" ] && dom=/sys/class/powercap/intel-rapl:0   # fallback: package-0 (só a CPU)
name=$(cat "$dom/name"); max=$(cat "$dom/max_energy_range_uj")
e0=$(cat "$dom/energy_uj"); t0=$(date +%s.%N)
sleep "$DUR"
e1=$(cat "$dom/energy_uj"); t1=$(date +%s.%N)
python3 - "$e0" "$e1" "$t0" "$t1" "$max" "$name" "$DIR/potencia_medida.json" <<'EOF'
import json, sys, datetime
e0, e1, t0, t1, mx = map(float, sys.argv[1:6]); name, out = sys.argv[6], sys.argv[7]
de = e1 - e0 if e1 >= e0 else e1 + mx - e0
w = de / 1e6 / (t1 - t0)
json.dump({"domain": name, "seconds": round(t1 - t0, 1), "avg_power_w": round(w, 2),
           "measured_at": datetime.datetime.now().isoformat(timespec="seconds")}, open(out, "w"), indent=2)
print(f"{name}: {w:.2f} W médios em {t1-t0:.0f} s -> {out}")
EOF
chmod a+r "$DIR/potencia_medida.json"
