# Scripts de medida de la era v0.2.32/v0.2.33 (15-12 → 18-12)

Herramientas del banco utilizadas en las ejecuciones publicadas en
[benches/0.1.81-0.1.83/](../../benches/0.1.81-0.1.83/). Mismo protocolo que la era anterior
(bench en frío, run1 warm-up + run2 válida, auditor con `audit-bench.py`).

| Fichero | Para qué |
|---|---|
| `run-bench.sh` | lanza un brazo de bench desde su `bench-*.json` (arranca el fork, corre la suite, para y guarda logs); el chunk queda fijado por env en los configs |
| `audit-bench.py` | auditor de ejecuciones: valida chunk/ring/tabla/slots, busca dlopen/FATAL/non-finite en el `server.log`, extrae métricas de run1/run2 y calcula las Δ entre dos brazos (avisa si no son comparables) |
| `bench-iq3_s-journal-off.json` / `-on.json` | pareja del A/B del journal KV (exe idéntico, único cambio `STRATA_JOURNAL_KV=1`) |
| `bench-iq3_s-vision-ab232-off.json` / `-on.json` | pareja del A/B `STRATA_DISK_CACHE_ASYNC` con suite larga y visión |
| `bench-qwen4-xl-draft-{mtp,df2,df2s4}.json` | tres caras del A/B de drafter en Qwen4 XLQ8 (MTP `--spec 3`, DFlash2 w6, DFlash2 w4) |
| `bench-qwen4-xl-profile-{uniform,learned}.json` | pareja del A/B de perfil de expertos en Qwen4 XLQ8 |
| `ab-diskasync-vision.sh`, `ab-draft-qwen4.sh`, `ab-expert-profile-qwen4.sh` | orquestadores de cada A/B (lanza las caras en puertos consecutivos con la producción intacta) |

**Saneado:** IP LAN sustituida por `127.0.0.1` en los scripts y configs publicados; los
puertos de bench (8094–8103) quedan tal cual.
