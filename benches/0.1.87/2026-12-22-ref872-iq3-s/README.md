# IQ3_S: referencia de la era actual — motor `0.1.87.2` con la configuración de producción SIN visión ni vector de control

Fecha: 2026-12-22. Máquina: AMD Radeon (gfx1201, 16 GB), Ryzen 7 9800X3D, 64 GB RAM
(≈58 GiB libres al arrancar la ejecución), Linux. Suite larga `tools/strata_bench.py --long`,
chunk fijado a 16.384 (`STRATA_GFX12_CHUNK=16`), temperatura 0 (la fija el propio tool en
cada request, como en todas las muestras de esta serie).

**Qué es esto:** NO es un A/B ni un gate. Es una pasada de REFERENCIA para actualizar la
tabla «configuración de validación» de las notas públicas, que hasta hoy solo tenía cifras
del 14-12 (motor `0.1.80`, drafter dflash2 pack antiguo). El brazo es el config de
producción en uso (`terminal/strata-iq3_s-vision-up-spec5kv16.json`) con dos exclusiones y
solo dos: se quitan `--vision` y todo el bloque `--control-vector-*`/`--cvec-*`, para que la
serie sea comparable con la serie histórica IQ3_S (todas sin visión ni cvec). Verificado por
diff programático de args/env contra el config de producción en el mismo turno de creación:
idénticos salvo esas exclusiones, el `--conversation-cache-dir` propio
(`kv-disk/bench-ref872-2212`), perfil aprendido propio y el puerto 8094; lo demás intacto:
`--spec 5` + MTP (`--mtp mtp/rt`, draft_vocab vigente), `--max-context 262144`, `--kv int8`,
`--kv-resident 16384`, y el env actual completo (`STRATA_ROUTE_TAIL_SKIP=7`,
`STRATA_JOURNAL_KV=1`, `STRATA_DISK_CACHE_ASYNC=1`, `STRATA_ADAPT_MID=1`, `STRATA_ROUTE_WIN=1`).

Ejecución: `bench/run-bench.sh ref872-iq3-s --config bench/bench-iq3_s-872-ref.json` con
`BENCH_EXTRA=--long`, OpenCode y producción parados, puerto 8094. run1 = warm-up, run2 =
válida. Fuente: `bench/runs/2026-12-22-1252-ref872-iq3-s`.

Saneamiento del motor desde su propio log (`meta.txt` + `audit-ref872.txt`): componente
instalado `0.1.87.2-linux-x86_64-hip-local` (el ejecutable usado es el de esa carpeta, y la
auditoría lo confirma con `engine=0.1.87.2-…`; serie `local/up14-rebase-0236`, stamp de build
`ff7e150f` — nota del 22-12: ese campo del `meta.txt` es texto de la herramienta, y el árbol
coincide con el del stamp `52ff5940d` salvo el número de versión: hay **0** commits de `engine/` o
`terminal/` entre ambos); línea del log confirmando MTP (`strata mtp: draft layer loaded`, cero dflash2),
chunk 16.384, ring 96, slots 4082, `dlopen=0`, `FATAL=0`, cero requests ajenos.

## Resultados (run2; medias tal como las publica `bench/audit-bench.py`)

| métrica | run2 (válida) | run1 (warm-up) | referencia del 14-12 (`0.1.80`, dflash2 pack antiguo, ctx 94k) |
|---|---|---|---|
| chat decode tok/s (n=9) | **88.56** | 88.38 | 79.21 |
| chat drafts aceptados % | 56.5 | 57.3 | 73.6 |
| 4K prompt tok/s (n=3) | 2411 | 2357 | 2564 |
| 4K primer token máx (s) | 1.753 | 1.747 | 1.597 |
| 4K decode tok/s | 81.0 | 71.9 | 60.33 |
| 16K prompt tok/s (n=3) | 3326 | 3311 | 3575 |
| 16K primer token máx (s) | 4.902 | 5.357 | 4.538 |
| 16K decode tok/s | 69.4 | 71.4 | 66.53 |
| 32K prompt tok/s (n=3) | 3308 | 3311 | 3568 |
| 32K primer token máx (s) | 9.747 | 9.751 | 9.062 |
| 32K decode tok/s | 67.4 | 61.9 | 58.93 |
| agente media tok/s (n=18) | 86.56 | 88.13 | 76.35 |
| agente mediana-turnos tok/s | 86.10 | 87.80 | 77.35 |
| agente hit caché expertos % | 71.52 | 71.50 | 71.51 |

## Lectura (comparabilidad declarada, no dirimida por A/B)

- run1→run2 dentro de ±4 % en chat/agente y con signo cambiante en los decodifies
  (4K +12,7 %, 32K +8,9 % de run1 a run2): consistente con la dispersión histórica ya
  documentada para estos índices (CV chat 8,9 %, dec 4K 14,5 % — ver README de la serie
  `2026-12-14-ech80-vs-77c-iq3-s`). Las cifras de run2 se publican como referencia puntual.
- La columna «vs 14-12» NO es un A/B: cambian a la vez el motor (`.80`→`.87.2`, siete eras),
  el drafter (dflash2 pack antiguo → MTP `mtp/rt` con vocab vigente), flags nuevos
  (tail-skip ON, ADAPT_MID, journal+diskcache async) y el techo de contexto (94k→262k; con
  kv-grow el techo no paga en velocidad). El % de drafts aceptados no es comparable entre
  drafteres distintos. Lo que la tabla responde es: «esto es lo que rinde hoy esta máquina
  con la configuración actual, sin visión ni cvec».
- Prefill (el índice estable): 16K −7,0 % y 32K −7,3 % frente al 14-12; 4K −6,0 %. [I] Van
  en la misma dirección que el cambio de drafter/flags; sin A/B no se atribuye.
- Chat +11,8 % y agente +13,4 % frente al 14-12 (ambos por encima del CV declarado de esos
  índices); [I] atribuible en parte al tail-skip (A/B propio del 21-12: chat +19,5 % /
  agent +14,8 %) pero no dirimido aquí.

Artefactos: `results-ref872.json` (run2 crudo), `meta.txt` (procedencia y args reales),
`audit-ref872.txt` (salida de `bench/audit-bench.py` sobre la ejecución completa). Saneado: la
IP LAN de la caja se sustituye por `127.0.0.1` en las copias publicadas en
`~/strata-notas-rx9070xt`; aquí queda cruda.
