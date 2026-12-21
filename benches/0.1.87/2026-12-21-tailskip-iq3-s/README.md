# A/B `STRATA_ROUTE_TAIL_SKIP` — motor `0.1.87.1` (21-12)

**Qué se probó.** Un knob del propio motor, `STRATA_ROUTE_TAIL_SKIP`, que un fork externo
([pemwong/2080ti-strata-swift](https://github.com/pemwong/2080ti-strata-swift), el mismo modelo en una
RTX 2080 Ti 22 GB) pone en 7 y atribuye
+18-24 % de decode. Upstream lo dejó **OFF por defecto** sin nota de motivo. En esta caja no lo
llevaba ningún brazo (grep del registro y de los configs: vacío).

**Semántica, leída del fuente** (`engine/src/program/generate.cpp`, rama de la era): con `=7` el
motor omite el expert que no acierta y que **todos** los tokens de la ventana de verificación
enrutarían en puesto ≤ 7. El propio fuente documenta que «answers differ slightly» y cita KL
0,0126 contra el enrutado exacto con decode ×1,24-1,29 — en otra base (UD-Q4_K_XL/RTX), **no
comparable con nuestros números**. Trampa que registramos: la nota del registro de knobs decía
«on unless set to 0»; está obsoleta, manda la fuente.

**Método.** Dos brazos de bench derivados de la receta de producción de ese día (exe del
componente `0.1.87.1`, `--max-context 200.000`, `--conversation-cache-min-free-mib 128`, mismo
perfil de expertos sembrado `profiles/bench-tailskip.bin`), con kv-disk, log y puerto propios
(**las dos caras en 8094, una después de la otra**; el `meta.txt` de cada ejecución queda
registrado como `cold bench`). La **única** diferencia entre las dos caras es el env auditado.

**Identidad verificada por el auditor** (`audit-tailskip.txt`, salida de `bench/audit-bench.py`
de la caja de trabajo): mismo chunk 19456, mismo ring 96, misma tabla hipBLASLt (100500), mismos
4127 slots, cero FATAL y cero dlopen, kv-disk presente en ambos. Sin esa identidad el Δ no se
afirma.

**Activación** (existe solo en la cara ON, grepeable en `2026-12-21-1258-tailskip-on/server.log`):

```
strata serve: route tail skip: 3471 missed experts skipped (3956 entries) since the start
```

## Resultados (run2 = válida; run1 = warm-up, coincide en dirección)

| métrica | OFF | ON | Δ run2 | Δ run1 |
|---|---|---|---|---|
| chat media-9 (tok/s) | 75,41 | 90,08 | **+19,45 %** | +21,01 % |
| agente media (tok/s) | 72,62 | 83,33 | **+14,75 %** | +13,67 % |
| agente mediana de turnos | 75,90 | 86,55 | **+14,03 %** | +17,92 % |
| decode 4K | 62,5 | 67,3 | +7,68 % | +12,24 % |
| decode 16K | 66,8 | 70,8 | +6,04 % | +1,77 % |
| prefill 4K / 16K | — | — | +1,48 % / +1,49 % (ruido) | +0,98 % / −0,01 % |
| TTFT máx 4K / 16K (s) | 1,837 / 5,136 | 1,788 / 5,126 | sin empeoramiento | — |
| drafts aceptados | 53,8 % | 59,1 % | +5,3 pt | +5,6 pt |
| acierto del expert-cache | 71,47 % | 71,49 % | sin cambio | sin cambio |

## Gate de calidad (antes de adoptarlo)

Corpus fijo `terminal/data/quant_quality/v1` (4995 posiciones en 5 segmentos: code, docs,
english, multilingual, agent), mismo exe, referencia sin knob vs ON con `--env
STRATA_ROUTE_TAIL_SKIP=7` (el override se aplica después del entorno fijo de la herramienta;
activación verificada en la ejecución: `90846 missed experts skipped`). Resumen en
[`calidad/compare.txt`](calidad/compare.txt), argumentos y env de ambas ejecuciones en los
`*.seg.json`:

| | top-1 | KL medio | KL p99 | PPL |
|---|---|---|---|---|
| ON vs referencia OFF (4995 pos) | 90,05 % | 0,081 | 1,055 | 4,086 (ON) vs 4,135 (REF) |

En la escala que usamos en estas notas (sin umbral propio; ver `LO-QUE-NO-FUNCIONO.md` sobre el
recuantado) un KL de 0,08 es del orden del paso de una recuantificación. El PPL salió
**levemente mejor** con el knob puesto.

## Decisión y rollback

El usuario eligió probarlo «unos días» en uso real: se aplicó a los **5 configs IQ3_S** (`-up`,
`-up-cvec-on`, `-up-spec5kv16`, `-vision-up`, `-vision-up-spec5kv16`) con backups
`terminal/_old/*.pre-tailskip`. NO se aplicó al brazo experimental del journal (no mezclar
variables) ni a los Qwen4 (el knob es de la vía de ruteo; los Qwen4 van por geometría q4_lite,
sin evidencia ahí). Cada arranque con env nuevo descarta el kv-disk del brazo una vez.

Después, el mismo par de brazos sirvió de control negativo para un fenómeno aparte (copias
literales largas): ver [`../2026-12-21-longcopy-ab/`](../2026-12-21-longcopy-ab/). Con la
receta actual y payloads fijos, 16/16 copias exactas con el knob y sin él: el tail-skip quedó
**exonerado** de ese fenómeno.

## Saneado y cómo auditar

En las copias publicadas se sustituyó la IP LAN por `127.0.0.1`; lo demás queda crudo.
Re-auditar estas cifras, en la caja de trabajo:

```
~/Strata/.venv/bin/python ~/Strata-upstream/bench/audit-bench.py \
  ~/Strata-upstream/bench/runs/2026-12-21-1254-tailskip-off \
  ~/Strata-upstream/bench/runs/2026-12-21-1258-tailskip-on
```
