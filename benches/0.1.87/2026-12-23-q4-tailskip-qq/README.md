# Qwen4 con la receta completa: pareja de configuración, control de calidad y validación del arreglo del índice (23-12)

Tres conjuntos de artefactos de la pasada del 23-12 sobre la familia alternativa
**Qwen4-35B-A3B UD-Q8_K_XL** (árbol `build-rocm103d-0236b-mmb-q4lite`, base v0.2.36 con el
arreglo propio del índice del espejo y geometría `q4_lite`). Protocolo de ventana limpia: la
producción se capturó y quedó todo detenido durante las ejecuciones; al terminar, la producción
volvió arriba (registro en `../` y en la memoria de la caja de trabajo).

| carpeta / fichero | contenido |
|---|---|
| `2026-12-23-0006-q4-al-off/` | brazo con la **receta anterior** de Qwen4: árbol `-0236-mmb-q4lite` (sin el arreglo del índice), techo 131.072, sin knobs |
| `2026-12-23-0009-q4-al-on/` | brazo con la **receta nueva**: árbol `-0236b-` (con el arreglo), `--max-context 262144`, `--conversation-cache-min-free-mib 256`, `STRATA_ROUTE_TAIL_SKIP=7` y `STRATA_ADAPT_MID=1` |
| `audit-q4-tailskip.txt` | salida de `bench/audit-bench.py` sobre la pareja (identity de tabla 100500; slots 2.213 vs 2.152 — cambian con el techo) |
| `calidad/compare.txt` + `*.seg.json` | control de calidad del **solo knob** en Qwen4 (mismo exe, REF `TAIL_SKIP=0` / RUN `=7`, set fijo `v1` de 4.995 posiciones) |
| `2026-12-23-0012-q4-diskidx/` | validación del arreglo del índice en el árbol q4_lite: replayer extendido hasta `último prompt=153243` (frontera ~131k donde el árbol viejo fallaba), cero `exceeded reservation`. La línea del índice tras reinicio (`indexed 8 entries, 12818817320 bytes`) y el parking de 148.575 tokens están en `excerpt-indexed.txt`, citadas de su fuente real con el mando de re-auditoría |

**Advertencia de comparabilidad (importante):** la pareja de velocidad **no es de una sola
variable**. El `diff` de los `strata-bench.json` muestra cuatro diferencias reales: el binario
(`-0236-` frente a `-0236b-`), el techo (131.072 frente a 262.144), el suelo de RAM libre
(ausente frente a 256 MiB) y el env (`STRATA_ROUTE_TAIL_SKIP=7` + `STRATA_ADAPT_MID=1`). Los
brazos comparten modelo, pack, drafter DFlash2, chunk y perfil; el kv-disk y el puerto son
propios de cada brazo (sin duplicados). Por eso sus Δ se leen como «la receta vieja frente a la
nueva en esta familia», y la atribución de la ganancia al tail-skip es **inferencia** apoyada en
el A/B de una sola variable del 21-12 en IQ3_S (+19,5 % chat) y en que ADAPT_MID «no mueve
tok/s» según su propio gate; aquí no está separada. El control `calidad/` sí es de una sola
variable (mismo exe, solo `--env` distinto) y su activación está probada: una línea
`STRATA_ROUTE_TAIL_SKIP=7 is ON` en `server.log` de la cara RUN y cero en la REF.

**Trampa de herramienta publicada aquí como método:** el primer intento del control de calidad fue
**inválido** porque la herramienta fija `STRATA_ROUTE_TAIL_SKIP=0` en su entorno interno después
de aplicar el env del config: lo único que activa el knob es su flag `--env`. Los dos `tsv` del
intento 1 eran byte-idénticos (compare: top-1 100 %, KL 0). Los artefactos del intento inválido
quedan en la caja de trabajo (`~/Strata-upstream/bench/qq-20261223/*.intento1-*`), no aquí.

Suite **corta** (misma que la auditoría de configuración completa del 22-12): lo comparable son
solo los Δ pareados run2 entre estos dos brazos; las cifras absolutas no son comparables con
las de otras suites ni con IQ3_S. `run1` es warm-up, `run2` la válida; el signo de `16K_dec`
cambia entre pasadas (+2,74 % / −8,05 %) → se declara no consistente.

**Saneado:** IP LAN sustituida por `127.0.0.1` en las copias. Re-auditar la pareja:
`python3 ~/Strata-upstream/bench/audit-bench.py ~/Strata-upstream/bench/runs/2026-12-23-0006-q4-al-off ~/Strata-upstream/bench/runs/2026-12-23-0009-q4-al-on`
y el control: `python3 ~/Strata-upstream/terminal/tools/quant_quality.py compare ~/Strata-upstream/bench/qq-20261223/ref.tsv ~/Strata-upstream/bench/qq-20261223/run.tsv --segments`.
