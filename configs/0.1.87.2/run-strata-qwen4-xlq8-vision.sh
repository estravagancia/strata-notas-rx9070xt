#!/bin/sh
# Qwen4-35B-A3B UD-Q8_K_XL + visión (CPU, lector del componente 0.1.77) en 8081.
#
# Igual que run-strata-qwen4-xlq8.sh + sección "vision" del config
# (strata-qwen4-xlq8-vision.json): mmproj-BF16.gguf (qwen3vl_merger, docs/QWEN4_35B.md §10,
# enlace duro al del directorio Q4) leído por strata-vision del componente 0.1.77 en CPU
# (sin VRAM, residente en RAM).
#
# Era .34 (16-12; alineado 18-12 con journal-kv F1-F6): host = engine `strata` q4_lite sobre la rama local/up12-rebase-0234
# (v0.2.36 + serie P11 + porte STRATA_DISK_CACHE_ASYNC + journal KV F1-F6, árbol build-rocm103d-0236-mmb-q4lite;
# rollback de brazo: backup .json.pre-832 = árbol build-rocm103d-0233-mmb-q4lite).
# El config lleva STRATA_DISK_CACHE_ASYNC=1: auditar "async disk cache: queued/committed" y
# "waited N ms" en el log del brazo. STRATA_JOURNAL_KV=1 (18-12): auditar "journal delta of ... exceeds
# the compaction budget; whole write instead" (normal) y cero "journal base entry cannot be extended".
# Rollback a la era .77: lanzar _old/run-strata-qwen4-xlq8-vision-229.sh.
#
# Requisitos antes de lanzar:
#   1) El brazo sin visión parado (Qwen4 es residente en GPU; dos copias no caben):
#        kill -TERM $(pgrep -f 'serve/server[.]py')
#   2) ss -ltn | grep 8081 vacío.
#
# Comprobación de arranque:
#   tr '\0' ' ' < /proc/$(pgrep -f '0231-q4lite/strata')/cmdline | grep -o -- '--pack [^ ]* --native [^ ]*'
#   grep -m1 'vision:' terminal/strata-qwen4-xlq8-vision.log
#   curl -s localhost:8081/health   # debe traer "images": true
cd "/home/estravagancia/Strata-upstream" || exit 1

intento=1
while :; do
  "/home/estravagancia/Strata/.venv/bin/python" "terminal/serve/server.py" \
    --engine strata --config "/home/estravagancia/Strata-upstream/terminal/strata-qwen4-xlq8-vision.json" \
    --port 8081
  rc=$?

  [ "$rc" -eq 0 ] && exit 0
  [ "$rc" -eq 130 ] && exit 130
  [ "$rc" -eq 143 ] && exit 143
  [ "$rc" -eq 1 ] && exit 1        # error de arranque (no reintentar en bucle)
  intento=$((intento + 1))
  [ "$intento" -gt 3 ] && exit $rc
  sleep 5
done
