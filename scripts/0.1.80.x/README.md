# Scripts y brazos de bench del tramo `0.1.65`–`0.1.80` (era actual)

Copias de `~/Strata-upstream/bench/` del estado del 14-12-2026. El runner y el formato de
brazo son los mismos que en [`../0.1.62.9x/`](../0.1.62.9x/); aquí van los brazos de las
series publicadas en [../../benches/0.1.65-0.1.80/](../../benches/0.1.65-0.1.80/).

| fichero | qué es |
|---|---|
| `run-bench.sh` | runner del protocolo en frío (igual que en la era anterior, actualizado) |
| `bench-iq3_s-80.json` | brazo del A/B `0.1.80` vs `0.1.77` (puerto 8094, suite larga, chunk 16.384) |
| `bench-iq3_s-77c.json` | su pareja de control con el motor `0.1.77` (solo difieren `exe`/`log`/`expert_profile_save`) |
| `bench-iq3_s-80async-on.json` / `-off.json` | par del A/B `STRATA_DISK_CACHE_ASYNC` (mismo exe, solo el env) |

Los brazos de las series `.65`, `.66`, `.67`, `.69` (`bench-iq3_s-65/66/67/69.json`) siguen
en `~/Strata-upstream/bench/` y son estructuralmente idénticos a estos, cambiando `exe`.

**Saneado (ampliado el 18-12):** IP LAN sustituida por `127.0.0.1` en los scripts y brazos
publicados (también en [`../0.1.62.9x/`](../0.1.62.9x/)); el resto queda tal cual.
