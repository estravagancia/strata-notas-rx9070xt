# Muestras publicadas — era v0.2.36 (motores `0.1.87.1` y `0.1.87.2`, 21-12 a 23-12)

Ejecuciones completas del mismo formato (`results.json` «schema 1» de `tools/strata_bench.py`)
con su auditoría. Todas las parejas se corrieron con el protocolo de la skill `ventana-limpia`
(renombrada el 23-12 desde `bench-limpio` por petición del usuario: «la palabra bench despista»;
el protocolo no cambió): **un solo engine residente, brazo de bench con puerto propio, y la
medición lejos de cualquier
consumo del motor**. En el control de copias largas el relanzamiento de la producción queda
además registrado en los artefactos (`production.argv`, `production.cwd`, `serve-restart.log`).

| carpeta | contenido |
|---|---|
| [`2026-12-21-tailskip-iq3-s/`](2026-12-21-tailskip-iq3-s/) | A/B del knob `STRATA_ROUTE_TAIL_SKIP` (idea de un fork externo) sobre el motor `0.1.87.1`: **chat +19,5 %, agente +14,8 %** sin regresión en prefill ni TTFT. Incluye su gate de calidad (top-1, KL, PPL) en `calidad/` |
| [`2026-12-21-longcopy-ab/`](2026-12-21-longcopy-ab/) | El mismo par de brazos usado como control negativo: **copias literales largas (13k y 20k tokens)** — 16/16 exactas con el knob y sin él. Exonera al tail-skip del fenómeno que se le atribuía |
| [`2026-12-22-ref872-iq3-s/`](2026-12-22-ref872-iq3-s/) | **Pasada de referencia** (no A/B): motor `0.1.87.2` con la configuración del brazo de producción menos visión y vector de control, chunk 16.384 — chat 88,6 tok/s, agente 86,6, relecturas 2.372/3.322/3.302. Es la muestra que quita a la tabla del README la etiqueta «configuración de validación» |
| [`2026-12-22-audvision-iq3-s/`](2026-12-22-audvision-iq3-s/) | **A/B de auditoría con la configuración COMPLETA de producción** (el config real tal cual: visión + lector de imágenes en CPU + vector de control) frente al mismo config sin visión ni cvec y con el lector presente: 4 ejecuciones válidas, orden alternado, semilla de perfil idéntica. Chat **+2,6/+2,7 % consistente** con la configuración completa (≈93 tok/s reales), agente −4,5/−4,6 % y dec 4K −6,9/−7,1 % también consistentes; atribución cvec-vs-visión **no dirimida**. Cierra la laguna declarada de «ejecución auditada con la configuración completa» |
| [`2026-12-23-q4-tailskip-qq/`](2026-12-23-q4-tailskip-qq/) | **La familia alternativa (Qwen4) puesta al día**: par de receta vieja vs receta nueva (árbol `0236b` con el arreglo del índice, 262.144, tail-skip; **no es de una sola variable**, Δ chat +6,46 % run2 con 16K declarado inconsistente), control de calidad del solo knob (91,43 % top-1 / KL 0,0817, mismo perfil que el precedente IQ3_S) y validación del arreglo del índice en la geometría `q4_lite` (replay 153.243 → `indexed 8 entries`) |

Reglas de siempre: dentro de cada pareja solo son comparables las ejecuciones de la **misma
suite y el mismo chunk**; `run1` es warm-up y `run2` la válida. Los `audit-*.txt` son la salida
de `bench/audit-bench.py` de la caja de trabajo.

**Comparabilidad con otras épocas**: nada de lo de aquí es comparable con las muestras de
[`0.1.84/`](../0.1.84/) ni anteriores (otra base de motor y otros brazos). Dentro de esta
carpeta, el par del tail-skip sí es comparable por construcción: mismo exe, mismo perfil de
expertos, mismo chunk y mismos slots; la única diferencia es el env auditado.

**Saneado:** en las copias publicadas se sustituyó la IP LAN de la caja por `127.0.0.1`; todo
lo demás queda crudo para que se pueda auditar.

**Ejecuciones de esta era NO publicadas**: el A/B del vocabulario de borradores re-rankeado del
22-12 (8 ejecutaciones válidas y auditadas conforme, en `~/Strata-upstream/bench/runs/2026-12-22-*
-dvocab-{cur,new}`) quedó **sin cambio**, así que sus muestras no entran en este índice. Su medida
completa está escrita en A16 de [../../LO-QUE-FUNCIONO.md](../../LO-QUE-FUNCIONO.md) y su descarte,
en [../../LO-QUE-NO-FUNCIONO.md](../../LO-QUE-NO-FUNCIONO.md); los artefactos del candidato (el
fichero de 55.789 ids y su corpus) viven fuera de este repo, en `~/Strata-data/mtp/dv-candidates/`
y `~/Strata-data/es-corpus/agent-202611-12/`. Las ocho carpetas están en
`~/Strata-upstream/bench/runs/` con el prefijo `2026-12-22-` y sufijo `-dvocab-cur` o
`-dvocab-new`; sus rutas exactas, en [../../RESULTADOS-2212-referencia.md](../../RESULTADOS-2212-referencia.md). El contador
publicado de la era es **34 brazos-run** (32 hasta la auditoría con configuración completa del
22-12 + 2 de la pareja Qwen4 del 23-12). La carpeta `2026-12-23-0012-q4-diskidx` **no** suma: su
unidad de recuento son las carpetas con `run1`, y esa es una validación del replayer, no un
banco.
