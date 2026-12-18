#!/bin/sh
# Brazo EXPERIMENTAL de medición pasiva del journal KV (ADR-U11, F5) — 18-12.
# Engine: binario del árbol de gate build-rocm103d-0233-journal (rama local/journal-kv-0233,
# tip 912621910; NO es un componente instalado). Config strata-iq3_s-journal-test.json:
# copia del -up de la era .33 + env STRATA_JOURNAL_KV=1 + kv-disk propio iq3_s-journal-test-233
# (no toca las cachés validadas de los brazos normales) + perfil learned propio.
# Mismo puerto 8081: un brazo a la vez. Primer arranque = prefill en frío (kv-disk nuevo).
# Qué auditar en el log (strata-iq3_s-journal-test.log, en la raíz del repo):
#   "async disk cache: queued delta of N tokens past M in X ms"  -> deltas del journal
#   "journal base entry cannot be extended"                      -> rechazos (caen a write completo)
#   "waited N ms for the writer"                                 -> válvula ADR-U10 (normal)
# Rollback: parar este brazo y lanzar terminal/run-strata-iq3_s-up.sh (componente 0.1.83.1).
#
# Antes de lanzar: ss -ltn | grep 8081 debe estar vacio y free -g debe dar >45 GiB libres.
# ADR-044 (verificar SIEMPRE al arrancar serve+engine):
#   1) cmdline del engine:  tr '\0' ' ' < /proc/$(pgrep -f 'build-rocm103d-0233-journal/strata' | head -1)/cmdline | grep -- '--draft dflash2'
#   2) linea de log:        strata dflash2: N-token draft head
cd "/home/estravagancia/Strata-upstream" || exit 1

intento=1
while :; do
  "/home/estravagancia/Strata/.venv/bin/python" "terminal/serve/server.py" \
    --engine strata --config "/home/estravagancia/Strata-upstream/terminal/strata-iq3_s-journal-test.json" \
    --port 8081
  rc=$?

  [ "$rc" -eq 0 ] && exit 0
  [ "$rc" -eq 130 ] && exit 130
  [ "$rc" -eq 143 ] && exit 143
  [ "$rc" -eq 1 ] || exit "$rc"

  if [ "$intento" -ge 3 ]; then
    echo "arranque fallido 3 veces (ultimo codigo $rc); no se reintenta mas" >&2
    exit "$rc"
  fi
  intento=$((intento + 1))
  echo "arranque fallido (codigo $rc); reintento $intento de 3 en 20 s..." >&2
  sleep 20
done
