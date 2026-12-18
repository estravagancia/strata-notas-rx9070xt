#!/usr/bin/env bash
# A/B del drafter en el brazo Qwen4 XLQ8 (17-12: MTP de siempre vs DFlash2).
#
# Origen: barrido de forks 17-12 — dardeaw/strata-mxfp4-rdna demuestra DFlash2 sobre
# Qwen4 en gfx1201, y RadixArk publica el drafter oficial (HF Qwen4-35B-A3B-DFlash2,
# actualizado 07-12). Nuestro tools/dflash2_pack.py ya lo soporta (línea 156); pack
# construido aquí: ~/Strata-data/dflash2/qwen4-35b-a3b-dflash2.q4_0-selq4.pack (222,7 MB).
#
# Caras (creadas a partir de bench-qwen4-xl-profile-uniform.json; SOLO difieren en el
# drafter y el kv-disk):
#   mtp  --mtp models/.../mtp-rt --spec 3 --spec-min-p 0.5   (producción actual)
#   df2  --draft dflash2 --draft-model <pack> --draft-fallback none --draft-conf 0.7
#        (la misma combinación probada en el brazo IQ3_S de producción; sin
#         --mtp-draft-vocab porque Qwen4 no remapea vocabulario draft)
# Cada cara con kv-disk propio (kv-disk/bench-qwen4-draft233-{mtp,df2}): los argv
# distintos se descartarían entre caras (patrón 15-12). El primer arranque de cada
# cara es en frío por definición.
#
# Sonda de compatibilidad: con --draft-fallback none, un DFlash2 que no arranca es
# error visible en el log — si el runtime rechazara Qwen4 como objetivo (el --help
# dice «Flash-Next»), la cara df2 falla claro y paramos.
#
# Protocolo: run-bench.sh estándar (run1 = warm-up descartable, run2 = válida),
# las dos caras seguidas. Lo lanza EL USUARIO con la PRODUCCIÓN PARADA y OpenCode
# cerrado durante cada tanda (regla de comparabilidad: ningún otro engine residente).
#
# Uso:   bench/ab-draft-qwen4.sh [--long]
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$(pwd)
BENCH_EXTRA=""
if [ "${1:-}" = "--long" ]; then BENCH_EXTRA="--long"; fi

for face in mtp df2; do
  port=8098
  [ "$face" = df2 ] && port=8099
  echo "===== cara $face (port $port, suite ${BENCH_EXTRA:-corta}) ====="
  env PORT="$port" BENCH_EXTRA="$BENCH_EXTRA" \
    bench/run-bench.sh "draft-$face" --config "$ROOT/bench/bench-qwen4-xl-draft-$face.json"
done

echo "===== resumen (run2 por cara + líneas del drafter en cada server.log) ====="
python3 - <<'PY'
import glob, json, os, re, statistics

def last_run(face):
    dirs = [d for d in glob.glob("bench/runs/*-draft-%s" % face) if os.path.isdir(d)]
    return max(dirs, key=os.path.getmtime) if dirs else None

for face in ("mtp", "df2"):
    d = last_run(face)
    print("--- %s: %s" % (face, d))
    if not d:
        continue
    log = os.path.join(d, "server.log")
    if os.path.exists(log):
        pat = re.compile(r"dflash2|draft head|accept", re.I)
        keep = [l.strip() for l in open(log, errors="replace") if pat.search(l)]
        for l in keep[:6]:
            print("    log:", l[:140])
        if len(keep) > 6:
            print("    … (%d líneas más de drafter)" % (len(keep) - 6))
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
