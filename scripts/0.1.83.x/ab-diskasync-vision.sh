#!/usr/bin/env bash
# A/B de STRATA_DISK_CACHE_ASYNC en el brazo visión con .81.1 (16-12).
# Hipótesis: las escrituras asíncronas del disk cache (capturas a SSD) son el
# amplificador de las caídas intermitentes de decode. La cara OFF imita al brazo
# de producción tras el escalón a) (sin la variable); la cara ON imita al brazo
# tal como venía desde el swap del 15-12.
#
# Protocolo: el bench estándar en frío de run-bench.sh (run1 = warm-up, run2 =
# válida) con la suite LARGA (BENCH_EXTRA=--long, prompt ~32K) sobre los dos
# brazos bench-iq3_s-vision-ab232-{on,off}, que solo difieren en la knob.
#
# LO Lanza EL USUARIO, con la producción PARADA y OpenCode cerrado durante cada
# tanda (regla de comparabilidad: ningún otro engine residente). Cada cara usa
# su propio puerto (8096 on / 8097 off) y apaga su serve al terminar.
#
# Uso:   bench/ab-diskasync-vision.sh
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$(pwd)

for face in on off; do
  port=$([ "$face" = on ] && echo 8096 || echo 8097)
  echo "===== cara $face (port $port, suite --long) ====="
  env PORT=$port BENCH_EXTRA="--long" \
    bench/run-bench.sh "diskasync-long-$face" --config "$ROOT/bench/bench-iq3_s-vision-ab232-$face.json"
done

echo "===== resumen (len = gen>=50 y <55 tok/s) ====="
python3 - <<'PY'
import glob, re
pat = re.compile(r'prompt (\d+) tokens.*?(\d+) generated in \d+ ms \((\d+(?:\.\d+)?) tok/s', re.S)
for face in ('on', 'off'):
    logs = sorted(glob.glob('bench/runs/*-diskasync-long-%s/server.log' % face))
    if not logs:
        print('%-4s sin server.log' % face); continue
    log = logs[-1]
    rows = [(int(p), int(g), float(t))
            for p, g, t in pat.findall(open(log, errors='replace').read())]
    meas = [r for r in rows if r[1] >= 50]
    slow = [r for r in meas if r[2] < 55]
    dec = [r[2] for r in meas]
    caps = len(re.findall(r'committed \d+ tokens|skip parking|moved \d+ tokens', open(log, errors='replace').read()))
    print('%-4s %s' % (face, log))
    print('     gen>=50=%d  lentas(<55)=%d  decode min/mediana=%.1f/%.1f  act.de diskcache=%d'
          % (len(meas), len(slow), min(dec) if dec else -1,
             sorted(dec)[len(dec)//2] if dec else -1, caps))
    for p, g, t in slow:
        print('       LENTA prompt=%d gen=%d %.1f tok/s' % (p, g, t))
PY
echo "después de esto: auditar cada run con bench/audit-bench.py y comparar solo si ambos auditan verde"
