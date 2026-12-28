# Muestras de bench, separadas por era

Cada subcarpeta contiene ejecuciones completas del mismo formato (`results.json` "schema 1"
de `tools/strata_bench.py`, con su `README.md` resumen) y su propia tabla de qué es cada
ejecución:

| carpeta | contenido |
|---|---|
| [`0.1.57.x/muestras/`](0.1.57.x/muestras/) | 19 ejecuciones de la era anterior (motores 0.1.49 → 0.1.57.90), del 24-10 al 16-11 |
| [`0.1.62.9x/muestras/`](0.1.62.9x/muestras/) | 5 ejecuciones de la era actual, primer tramo (motores 0.1.62.90 y 0.1.62.91), del 19-11 |
| [`0.1.65-0.1.80/`](0.1.65-0.1.80/) | 10 ejecuciones de la era actual, tramo 22-11 → 14-12 (la cadena de rebases v0.2.19 → v0.2.31 y el A/B del escritor asíncrono) |
| [`0.1.81-0.1.83/`](0.1.81-0.1.83/) | 9 ejecuciones de la era actual, tramo 15-12 → 18-12 (bases v0.2.32/v0.2.33: A/B largo del escritor asíncrono, perfil aprendido en Qwen4, drafter DFlash2 en Qwen4 y el A/B + evidencia en vivo del journal KV propio) |
| [`0.1.84/`](0.1.84/) | 2 ejecuciones de la era actual, cierre de la era v0.2.34 (18-12: pareja `.841` vs `.832`, por primera vez con la configuración de producción) |
| [`0.1.87/`](0.1.87/) | 8 ejecuciones en la era actual v0.2.36 (21-12 a 23-12): la pareja del A/B del knob externo `STRATA_ROUTE_TAIL_SKIP` (con su gate de calidad), una serie de sondas de copia larga con payloads versionados (no suma en el contador), la pasada de referencia sin visión ni vector de control (tampoco suma), la **pareja de auditoría con la configuración completa de producción** (visión + lector + cvec), y la **pareja Qwen4 al día con la receta completa** (23-12, con su control de calidad del solo knob). En esta era **no se corrió A/B de cierre** — la regla del espacio de trabajo es hacerlo solo si el usuario lo pide |

**No comparar entre eras.** Son motores construidos sobre bases distintas, con otro servidor
y controles propios. Dentro de cada carpeta vale la regla de siempre: solo son comparables
las ejecuciones de la misma suite y el mismo chunk de prompt. El porqué del corte está en
[CAMBIO-DE-ERA.md](../CAMBIO-DE-ERA.md).
