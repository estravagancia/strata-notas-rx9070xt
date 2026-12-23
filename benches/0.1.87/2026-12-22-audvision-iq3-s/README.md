# IQ3_S: auditoría con la configuración COMPLETA de producción — motor `0.1.87.2`, visión + lector de imágenes + vector de control

Fecha: 2026-12-22. Máquina: AMD Radeon (gfx1201, 16 GB), Ryzen 7 9800X3D, 64 GB RAM
(≈58 GiB libres al arrancar), Linux. Suite corta `tools/strata_bench.py`, chunk fijado a
16.384 (`STRATA_GFX12_CHUNK=16`), temperatura 0 (la fija el propio tool en cada request, como
en todas las muestras de esta serie).

**Qué es esto:** cierra la laguna que las notas declaraban desde el tramo 22-11→14-12 y que la
pasada de referencia del 22-12 dejaba abierta a propósito: «sigue sin haber una ejecución
auditada con la configuración completa de producción actual» (visión + lector de imágenes). Es
un A/B de una sola variable con protocolo `ventana-limpia` (hoy; entonces se llamaba `bench-limpio`) (OpenCode y producción parados, un
solo engine residente, orden alternado AB/BA):

- **Brazo `with`** (`bench/bench-iq3_s-audvision-with.json`): copia exacta del config de
  producción en uso (`terminal/strata-iq3_s-vision-up-spec5kv16.json`) **con** `--vision`, el
  bloque `--control-vector-*`/`--cvec-*` y la sección `vision` del servidor (lector
  `strata-vision` en CPU, mmproj Q8_0). Difieren del config real solo la infraestructura de
  bench: puerto 8094, log en el rundir, `kv-disk/bench-audvision-2212`, `slot_save_path` y
  perfil learned propios, y el chunk fijado a 16.384 (la producción no lo fija).
- **Brazo `no`** (`bench/bench-iq3_s-audvision-no.json`): idéntico, fuera `--vision` y todo el
  cvec — es decir, la configuración de la pasada de referencia del 22-12 pero CON el lector de
  imágenes presente. La única diferencia entre brazos son esos flags (verificada por diff
  programático de args: `solo WITH = --control-vector-*`, `--cvec-*`, `--vision`; nada más
  difiere, env idéntico).

**El lector de imágenes está en los dos brazos** (es un proceso aparte del serve), así que el
par mide el coste/beneficio de la vía de visión dentro del engine y del vector de control; lo
que no separa es cuál de los dos produce cada efecto — eso queda **no dirimido** y requeriría
un tercer brazo (`--vision` sin cvec).

Verificación de la variable desde `/proc/<pid>/cmdline` y el log de cada brazo: el `with` lleva
`--vision` + `control vector mode = project, dir = per-layer, layers 4..44 (41 steered)` en su
log; el `no`, cero rastro de cvec. El lector arrancó en ambos (`strata-vision: own tower
(qwen3vl_merger, 27 layers, width 1152) loaded in 0.3 s, on the CPU, 8 threads`). MTP vigente
en los dos (`strata mtp: draft layer loaded (Q2_0 S2)`). Perfil de expertos: semilla idéntica
copia del perfil aprendido del brazo real antes de CADA ejecución, con el learned del propio
borrado antes de cada arranque (el serve sustituye `--expert-profile` por el learned si
existe); los cuatro brazos cargaron la misma semilla.

Ejecución: `bench/ab-audvision-20261222.sh` (guías y flags auditados en su log), orden
ciclo 1 = with→no, ciclo 2 = no→with. Cuatro carpetas de ejecución completas (`run1` warm-up,
`run2` válida). Saneamiento común a las cuatro (`audit-audvision.txt`, salida de
`bench/audit-bench.py`): motor `0.1.87.2-…`, chunk 16384, ring 96, tabla 100500, **slots de
expertos idénticos 4072 en los cuatro brazos** (el lector en CPU no resta VRAM), `dlopen=0`,
`FATAL=0`, cero requests ajenos.

## Resultados (run2 = válida; medias tal como las publica `bench/audit-bench.py`)

| métrica | `with` 14:00 | `no` 14:04 | Δ pareja 1 | `no` 14:08 | `with` 14:11 | Δ pareja 2 |
|---|---|---|---|---|---|---|
| chat decode tok/s (media n=9) | **93.03** | 90.69 | **+2,6 %** | 90.41 | **92.89** | **+2,7 %** |
| chat drafts aceptados % | 59.9 | 56.3 | +3,6 pp | 56.5 | 59.7 | +3,2 pp |
| agente media tok/s (n=18) | 83.81 | **87.86** | **−4,6 %** | **89.01** | 85.02 | **−4,5 %** |
| agente mediana-turnos | 86.50 | 87.30 | −0,9 % | 89.20 | 86.45 | −3,1 % |
| dec 4K tok/s | 67.6 | **72.6** | **−6,9 %** | **69.4** | 64.5 | **−7,1 %** |
| dec 16K tok/s | 71.4 | 66.7 | +7,0 % | 77.6 | 72.5 | −6,6 % |
| relectura 4K prompt tok/s (mediana) | 2270 | 2297 | −1,2 % | 2296 | 2266 | −1,3 % |
| relectura 16K prompt tok/s (mediana) | 3398 | 3410 | −0,3 % | 3413 | 3418 | −0,1 % |
| primer token máx 4K / 16K (s) | 1,81 / 5,15 | 1,78 / 4,74 | — | 1,82 / 4,83 | 1,84 / 4,73 | — |

Las cuatro ejecuciones con `run1` (warm-up) quedan en las carpetas para re-auditar.

## Lecturas

- **El coste de VRAM que se temía no existe**: la caché de expertos queda idéntica (4072 slots)
  porque el lector corre en CPU. La nota «Visión (imágenes) en GPU → 1 GiB de VRAM» sigue
  vigente solo para el lector en GPU (`strata-vision-hip`), que no es esta configuración.
- **Señal consistente a favor de la configuración completa**: chat +2,6/+2,7 % en las dos
  parejas y +3,2/+3,6 pp de borradores aceptados. [I] El vector de control es el candidato
  (es la única diferencia con la referencia del 22-12 además del lector); sin tercer brazo,
  atribución **no dirimida**. Consecuencia práctica: la referencia del 22-12 (88,6 chat) queda
  como cota **por debajo** de lo que rinde la producción real en chat (~93).
- **Señal consistente en contra**: agente −4,5/−4,6 % y dec sobre 4K −6,9/−7,1 % en ambas
  parejas. Dirección clara con n=2, causa no dirimida (cvec vs vía de visión sin separar). El
  dec 16K es contradictorio (+7,0 / −6,6) y el prefill y el primer token, planos.
- **Comparabilidad**: dentro de esta pareja, mismo exe, misma semilla de perfil, mismo chunk,
  mismos slots; comparable con la referencia del 22-12 en infraestructura (suite corta vs larga:
  las cifras de chat no son directamente comparables entre suites — el `no` de aquí es suite
  corta). No comparar con eras anteriores.
- **Conclusión transferida a las notas**: la etiqueta «configuración completa auditada» queda
  CUBIERTA para el par visión+lector+cvec sobre IQ3_S; sigue sin auditar la variante `--vision`
  sin cvec, y no hay decisión de cambio de configuración (la producción sigue como estaba).
