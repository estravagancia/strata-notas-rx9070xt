#!/usr/bin/env bash
# A/B del perfil de expertos en el brazo Qwen4 XLQ8 (17-12, a partir del repo
# kaze985/qwen4-35b-strata-tuning: perfil entrenado con tráfico real).
#
# Caras:
#   uniform  --expert-profile expert-profile-40x256.bin (producción actual)
#   learned  --expert-profile benchmark/data/expert-profile-learned-xlq8-20261216.bin
#            (snapshot congelado del learned guardado por el brazo el 16-12 23:51;
#             sha256 774f73b45a5437357dcf1e67c8081b23bf26a64c993bb3677e902fe510d5463c)
# Solo difieren en --expert-profile (los puertos 8098/8099 y el log son del bench).
# En AMBAS caras se quita --expert-profile-save para no sobrescribir el perfil de
# producción y aislar la variable, y se usa un kv-disk propio de bench
# (kv-disk/bench-qwen4-profile-233) para no invalidar la caché del brazo real.
#
# Protocolo: run-bench.sh estándar (run1 = warm-up descartable, run2 = válida),
# las dos caras seguidas. Lo lanza EL USUARIO con la PRODUCCIÓN PARADA y OpenCode
# cerrado durante cada tanda (regla de comparabilidad: ningún otro engine residente).
#
# Uso:   bench/ab-expert-profile-qwen4.sh [--long]
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$(pwd)
BENCH_EXTRA=""
if [ "${1:-}" = "--long" ]; then BENCH_EXTRA="--long"; fi

for face in uniform learned; do
  port=8098
  [ "$face" = learned ] && port=8099
  echo "===== cara $face (port $port, perfil $face${BENCH_EXTRA:+, suite $BENCH_EXTRA}) ====="
  env PORT="$port" BENCH_EXTRA="$BENCH_EXTRA" \
    bench/run-bench.sh "profile-$face" --config "$ROOT/bench/bench-qwen4-xl-profile-$face.json"
done

echo "===== resumen (run2 por cara; hit rate de expertos del server.log completo) ====="
python3 - <<'PY'
import glob, json, os, re, statistics

def last_run(face):
    dirs = glob.glob("bench/runs/*-profile-%s" % face)
    dirs = [d for d in dirs if os.path.isdir(d)]
    return max(dirs, key=os.path.getmtime) if dirs else None

def rows(obj):
    if isinstance(obj, dict):
        if isinstance(obj.get("requests"), list):
            yield from obj["requests"]
        for v in obj.values():
            yield from rows(v)
    elif isinstance(obj, list):
        for v in obj:
            yield from rows(v)

for face in ("uniform", "learned"):
    d = last_run(face)
    print("--- %s: %s" % (face, d))
    if not d:
        continue
    log = open(os.path.join(d, "server.log"), errors="replace").read()
    hits = [float(x) for x in re.findall(r"decode expert cache hit rate: ([0-9.]+)%", log)]
    pcie = [float(x) for x in re.findall(r"([0-9.]+)% of all \d+ routed", log)]
    if hits:
        print("    expert hit rate: n=%d  mediana=%.1f%%  min=%.1f  max=%.1f  | misses PCIe mediana=%.1f%%"
              % (len(hits), statistics.median(hits), min(hits), max(hits),
                 statistics.median(pcie) if pcie else -1))
    else:
        print("    sin lineas 'decode expert cache hit rate'")
    res = sorted(glob.glob(os.path.join(d, "run2", "*", "results.json")))
    if not res:
        print("    sin run2/results.json (run fallido o incompleto)")
        continue
    data = json.load(open(res[-1]))["results"]
    all_dec = []
    for sec in sorted(data):
        if not isinstance(data[sec], dict):
            continue
        vals = [r["decode_tps"] for r in data[sec].get("requests", [])
                if isinstance(r, dict) and r.get("ok") and r.get("decode_tps")]
        if not vals:
            continue
        all_dec += vals
        print("    %-12s decode mediana=%6.1f  (n=%d)" % (sec, statistics.median(vals), len(vals)))
    if all_dec:
        print("    GLOBAL       decode mediana=%6.1f  (n=%d)" % (statistics.median(all_dec), len(all_dec)))
PY
echo "después: auditar cada run2 con bench/audit-bench.py antes de comparar/copiar a bench/results"
