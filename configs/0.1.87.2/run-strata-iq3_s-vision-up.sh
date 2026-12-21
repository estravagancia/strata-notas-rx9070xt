#!/bin/sh
# Brazo IQ3_S con vision de este espacio (19-11): espejo del antiguo ~/Strata/run-iq3_s-vision.sh adaptado aqui.
# Vision habilitada el 19-11: lector CPU strata-vision construido de terminal/tools/vision e instalado en el
# componente .90 (regla upstream: CPU por debajo de 23,5 GiB de VRAM; esta caja tiene 16). El mmproj ~1.1 GB va
# a RAM: con la produccion en marcha no cabe nada mas. Mismo puerto 8081: un brazo a la vez.
#
# KV elastico (19-12, extension del experimento de journal-test): quitados --kv-resident 16384 y
# STRATA_HIP_VMM=0 del config (backup .json.pre-kvgrow); con --kv-grow la ventana KV crece a demanda
# hasta 1,55 GiB comiendo slots del expert-cache. Medido en journal-test: swaps/ventana a la mitad
# (~24 vs ~53), cero fallos hasta el techo de 131k. Auditar en el log: "elastic K/V:" al arrancar y
# "K/V grown to N cells"; "could not grow" = fallo. El 1er arranque con este argv descarta el kv-disk
# del brazo (prefill en frio una sola vez).
# Antes de lanzar: ss -ltn | grep 8081 debe estar vacio y free -g debe dar >45 GiB libres.
# ADR-044 (verificar SIEMPRE al arrancar serve+engine):
#   1) cmdline del engine:  tr '\0' ' ' < /proc/$(pgrep -f 'components/engine/' | head -1)/cmdline | grep -- '--draft dflash2'
#   2) linea de log:        strata dflash2: N-token draft head
#
# Era .34 (16-12, P13; alineado 18-12): engine 0.1.87.1 (v0.2.36 + serie P11 + porte STRATA_DISK_CACHE_ASYNC
# con ajuste ADR-U10 + mmvq-il variante mmB + journal-kv F1-F6, componente 0.1.87.1-local; rollback 0.1.85.1),
# config strata-iq3_s-vision-up.json; serve
# desde la rama local/up12-rebase-0234 (incluye tool_loop_guards opt-in). El config lleva
# STRATA_DISK_CACHE_ASYNC=1: auditar "async disk cache: queued/committed" y "waited N ms" en el log del brazo.
# STRATA_JOURNAL_KV=1 (18-12): auditar "journal delta of ... exceeds the compaction budget; whole write
# instead" (normal) y cero "journal base entry cannot be extended".
# OJO: el cambio de exe y del env STRATA_* cambia la clave del disk cache persistente: el primer arranque
# reconstruye la conversacion en frio (una sola vez; despues ya se restaura desde disco).
# Rollback era .80 sin porte: lanzar terminal/_old/run-strata-iq3_s-vision-up-231.sh (componente 0.1.80 retenido).
# Rollback a la era .77: lanzar terminal/_old/run-strata-iq3_s-vision-up-229.sh (componente 0.1.77 retenido).
# Rollback a la era .74: lanzar terminal/_old/run-strata-iq3_s-vision-up-227.sh (componente 0.1.74.2 retenido).
cd "/home/estravagancia/Strata-upstream" || exit 1

intento=1
while :; do
  "/home/estravagancia/Strata/.venv/bin/python" "terminal/serve/server.py" \
    --engine strata --config "/home/estravagancia/Strata-upstream/terminal/strata-iq3_s-vision-up.json" \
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
