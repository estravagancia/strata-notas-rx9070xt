#!/bin/sh
cd "/home/estravagancia/Strata-upstream" || exit 1

intento=1
while :; do
  "/home/estravagancia/Strata/.venv/bin/python" "terminal/serve/server.py" \
    --engine strata --config "/home/estravagancia/Strata-upstream/terminal/strata-iq3_s-vision-up-spec5kv16.json" \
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
