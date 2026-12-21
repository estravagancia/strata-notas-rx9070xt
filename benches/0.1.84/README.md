# Ejecuciones publicadas — era v0.2.34 (motor `0.1.84.1`, 18-12)

| carpeta | contenido |
|---|---|
| [`2026-12-18-p14-841-vs-832-iq3-s/`](2026-12-18-p14-841-vs-832-iq3-s/) | A/B de cierre de era: serie propia re-plantada sobre v0.2.34 (motor `0.1.84.1`) vs la componente en uso `0.1.83.2` — **sin regresión**; todas las diferencias quedan dentro de la variación intra-motor run1→run2. Incluye README de la serie y `audit-832-841.txt` |

Reglas de siempre: solo son comparables ejecuciones de la misma suite y chunk dentro de
cada pareja; `run1` es warm-up y `run2` la válida. Los `audit-*.txt` son la salida de
`bench/audit-bench.py` (publicada en [scripts/0.1.84.x/](../../scripts/0.1.84.x/)).

**Configuración de validación vs producción**: a diferencia de las series del tramo anterior
(pack antiguo + temp 0), este A/B se corrió con **la configuración de producción**: mismo
pack `iq3_s` y mismo drafter `strata1.q4_0-selq4` que los brazos vivos, y muestreo
`temperature: 0,7` en la suite (verificado en los `strata-bench.json` de ambos brazos). Los
dos brazos llevaban además `STRATA_JOURNAL_KV=1` + `STRATA_DISK_CACHE_ASYNC=1`, chunk
forzado 16 y misma tabla hipBLASLt (100500): comparables por construcción. Lo único propio
de la validación son la suite corta y los puertos de bench (8096/8097).

**Saneado:** en las copias publicadas de estos artefactos se sustituyó la IP LAN de la caja
por `127.0.0.1`; todo lo demás queda crudo para que se pueda auditar.
