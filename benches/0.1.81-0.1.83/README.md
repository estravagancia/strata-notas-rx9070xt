# Ejecuciones publicadas — tramo 15-12 → 18-12 (bases v0.2.32/v0.2.33, motores `0.1.81.1` y `0.1.83.1`)

| carpeta | contenido |
|---|---|
| [`2026-12-16-diskasync-long-vision-iq3-s/`](2026-12-16-diskasync-long-vision-iq3-s/) | A/B `STRATA_DISK_CACHE_ASYNC` off/on con la suite larga y brazo de visión (motor `0.1.81.1`) — sin poder discriminatorio; 0 generaciones lentas en ambas caras |
| [`2026-12-17-profile-learned-qwen4/`](2026-12-17-profile-learned-qwen4/) | A/B perfil de expertos uniforme vs aprendido en Qwen4 XLQ8 — sin ganancia consistente |
| [`2026-12-17-draft-dflash2-qwen4/`](2026-12-17-draft-dflash2-qwen4/) | A/B de drafter en Qwen4 XLQ8: MTP vs DFlash2 w6 vs DFlash2 w4 — adoptado w4 |
| [`2026-12-18-journal-kv-iq3-s/`](2026-12-18-journal-kv-iq3-s/) | A/B del journal KV propio off/on (suite corta, sin regresión) + evidencia pasiva en producción con sesión viva de 105k+ tokens |

Reglas de siempre: solo son comparables ejecuciones de la misma suite y chunk dentro de
cada pareja; `run1` es warm-up y `run2` la válida. Los `audit-*.txt` son la salida de
`bench/audit-bench.py` (también publicada en [scripts/0.1.83.x/](../../scripts/0.1.83.x/)).

**Saneado:** en las copias publicadas de estos artefactos se sustituyó la IP LAN de la caja
por `127.0.0.1`; todo lo demás queda crudo para que se pueda auditar.
