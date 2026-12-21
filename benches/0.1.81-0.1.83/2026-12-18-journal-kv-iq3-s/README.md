# A/B journal KV propio off/on — IQ3_S (18-12) + evidencia en producción

El **journal KV incremental** es un subsistema nuestro (no existe en upstream): la caché de
conversación en disco deja de reescribir el snapshot completo (~1,9 GB por turno en sesiones
de 100k+ tokens) y añade solo el trozo nuevo como segmento append. Diseño y gates: commits
publicados en [patches/era-actual/journal-kv/](../../../patches/era-actual/journal-kv/) (los
dos primeros llevan el diseño y el plan de 5 fases en markdown). Activación opt-in por env
`STRATA_JOURNAL_KV=1`.

## Brazos (comparables por construcción)
- `bench/bench-iq3_s-journal-off.json` / `-on.json`: **exe idéntico** (binario del árbol de
  gate `build-rocm103d-0233-journal`, rama `local/journal-kv-0233`, tip `912621910`), env
  idéntico salvo `STRATA_JOURNAL_KV=1`; kv-disk propio por brazo; suite corta, chunk 16.384
  forzado; puertos 8095/8096 con la producción intacta en 8081 (`meta.txt`). 2 ejecuciones
  por brazo.
- El exe del brazo off lleva el código journal compilado pero desactivado: el A/B mide el
  **efecto del flag**, no del binario.

## Resultado suite corta: cero regresión (y aquí no puede ganarse nada)
| métrica (run2 = válida) | off | on | Δ |
|---|---|---|---|
| chat media-9 tok/s | 77,23 | 78,21 | +1,3 % |
| agente media tok/s (n=18) | 74,58 | 73,79 | −1,1 % |
| acierto de caché del agente | 71,51 % | 71,48 % | igual |
| decodificación 4K / 16K tok/s | 58,9 / 65,5 | 61,7 / 70,2 | +4,8 % / +7,2 % (ruido entre runs: run1 dio −2,8 % / −0,9 %) |

La suite corta no dispara el caso objetivo (instantáneas de ≥1024 tokens y escrituras
baratas en cualquier modo): su función es demostrar **no-regresión**, como en el A/B del
escritor asíncrono del 14-12. Las Δ de prompt entre runs están dentro del ruido de la serie.

## Evidencia pasiva en producción (la ganancia real) — `evidencia-produccion.txt`
Brazo experimental `strata-iq3_s-journal-test` en el puerto de producción durante el uso
real con esta misma caja como sujeto (sesión OpenCode viva):
- **Restauración tras reinicio: 114.693 tokens en 775,5 ms** releyendo segmentos, sin
  re-prefill (el camino anterior releía la conversación entera desde un fichero único).
- **Deltas de append de ~10–35 ms** sobre una base de ~2 GB (jornada: 167 deltas), frente a
  los ~217–295 ms que costaba capturar el snapshot síncrono y los ~1,9 GB reescritos por
  turno del modo normal.
- **Fail-closed funcionando**: dos intentos de delta con salto grande de un turno superaron
  el tope de diseño (`delta+incoming > base/2`) → `journal base entry cannot be extended` →
  write completo que compacta la cadena a una entrada única de 2,1 GB. Los rechazos son el
  diseño, no fallos: nunca se guarda nada incompatible.
- Turnos con sesión viva **>105k tokens** a velocidad normal (62,9–79,4 tok/s de decodificación;
  relectura por turno de solo 13–56 tokens).

## Controles
- `audit-journal-off-on.txt` = salida íntegra de `bench/audit-bench.py`: chunk/ring/tabla/slots
  idénticos, dlopen=0 FATAL=0 en ambos.
- Veredicto del usuario tras el día de uso: «ha superado la prueba».
