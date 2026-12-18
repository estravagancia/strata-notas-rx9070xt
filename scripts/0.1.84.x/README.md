# Scripts de medida de la era v0.2.34 (motor `0.1.84.1`, 18-12)

Herramientas del banco usadas en el A/B de cierre de P14, publicado en
[benches/0.1.84/](../../benches/0.1.84/). Mismo protocolo que la era anterior (bench en
frío, run1 warm-up + run2 válida, auditor con `audit-bench.py`).

| Fichero | Para qué |
|---|---|
| `bench-iq3_s-832.json` / `bench-iq3_s-841.json` | brazos del A/B de era: byte-idénticos salvo `exe`/`log`/`port` (verificado por diff); exe = componente `0.1.83.2` vs `0.1.84.1`, ambos con `STRATA_JOURNAL_KV=1` + `STRATA_DISK_CACHE_ASYNC=1` |
| `run-bench.sh` | lanza un brazo desde su `bench-*.json` (arranca el fork, corre la suite, para y guarda logs); chunk fijado por env (`STRATA_GFX12_CHUNK=16`) |
| `audit-bench.py` | auditor de ejecuciones: valida chunk/ring/tabla/slots, busca dlopen/FATAL/non-finite, resume chat/agent/decode por run |

## Saneado (regla del repo)

En estas copias se ha sustituido la IP LAN de la caja por `127.0.0.1`. Rutas y puertos
quedan intactos.
