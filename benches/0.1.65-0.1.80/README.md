# Benches de la era actual, tramo 0.1.65 → 0.1.80 (22-11 → 14-12)

Crudos y resúmenes de las ejecuciones que sostienen las tablas de
[RESULTADOS.md](../../RESULTADOS.md) en el bloque «22 de noviembre – 14 de diciembre».
Son **copias** de `~/Strata-upstream/bench/results/` (allí siguen las originales con los
`runs/` completos); aquí no se re-mide nada.

Pertenecen a la **era actual** (clon anclado a tags oficiales, v0.2.16 → v0.2.31), el
tramo de motores propios `0.1.65` … `0.1.80.1`. No comparar estas cifras con las de
[`../0.1.57.x/`](../0.1.57.x/) (era anterior) — cambia la base del motor.

Regla de comparabilidad dentro de este tramo: solo se comparan series con el mismo chunk
(16.384), la misma suite (`tools/strata_bench.py --long`) y el mismo modelo. Cada carpeta
lleva su `README.md` con los brazos, el protocolo y el veredicto tal como se escribió el día
de la ejecución.

| carpeta | qué compara | veredicto de aquella serie |
|---|---|---|
| `2026-11-22-ctrl90-chunk16384-iq3-s` | control motor `0.1.62.90` (era .62.9x) | base de control |
| `2026-11-22-ech65-chunk16384-iq3-s` | motor `0.1.65` (base v0.2.19) vs control | `.65` algo mejor en prefill; adoptado |
| `2026-11-22-ctrl91-chunk16384-iq3-xxs` | control IQ3_XXS | base de control |
| `2026-11-22-ech65-chunk16384-iq3-xxs` | `.65` vs control en IQ3_XXS | misma señal, adoptado también |
| `2026-11-23-ech66-chunk16384-iq3-s` | motor `0.1.66` (v0.2.20) vs `.65` | plano; `.66` rechazado como mejora |
| `2026-11-24-ech67-vs-ech66-iq3-s` | motor `0.1.67` (v0.2.21) vs `.66` | prefill 4K +7,3 %; adoptado |
| `2026-11-26-ech69-vs-ech67-iq3-s` | motor `0.1.69` (v0.2.22) vs `.67` | plano; sin regresión (gate de mantenimiento) |
| `2026-12-08-ech77-vs-74c-iq3-s` | motor `0.1.77` (v0.2.29) vs `0.1.74.2` | plano; sin regresión (gate P10.5) |
| `2026-12-14-ech80-vs-77c-iq3-s` | motor `0.1.80` (v0.2.31) vs `0.1.77` | plano; sin regresión (gate P10.4) |
| `2026-12-14-diskcache-async-iq3-s` | `STRATA_DISK_CACHE_ASYNC` off/on sobre `0.1.80` | sin beneficio medible, cero regresión |

No están copiadas aquí las series del tramo `.69 → .74.2` (P9) y otras ejecuciones de
sondeo del mismo periodo: en `~/Strata-upstream/bench/results/` están completas, y en este
repo solo publicamos las que sostienen una tabla.

**Saneado (ampliado el 18-12):** en las copias publicadas de estos artefactos la IP LAN de
la caja está sustituida por `127.0.0.1`; todo lo demás queda crudo para que se pueda auditar.
