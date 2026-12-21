# A/B `STRATA_DISK_CACHE_ASYNC` con suite larga y visión — IQ3_S (16-12)

Segunda vuelta del A/B del escritor asíncrono de la caché de conversación en disco (porte
propio del fork kinoyu-ai con nuestro ajuste «igual, o mejor», ADR-U10). El primero (14-12,
suite corta) quedó en [benches/0.1.65-0.1.80/](../../0.1.65-0.1.80/2026-12-14-diskcache-async-iq3-s/).
Este usa la suite larga `--long` con el brazo de visión y el motor `0.1.81.1`, para dar más
superficie al caso objetivo (instantáneas grandes).

## Brazos
- `bench/bench-iq3_s-vision-ab232-off.json` / `-on.json`: exe idéntico (`0.1.81.1`), env
  idéntico salvo `STRATA_DISK_CACHE_ASYNC=1`; chunk 16.384 forzado en ambos; producción
  intacta en 8081 (`meta.txt`).

## Resultado: sin poder discriminatorio
| métrica (run2) | off | on | Δ |
|---|---|---|---|
| chat media-9 tok/s | 82,37 | 81,32 | −1,3 % |
| decodificación 4K / 16K / 32K tok/s | 55,2 / 65,6 / 57,5 | 58,0 / 60,8 / 61,0 | +5,0 % / −7,3 % / +6,1 % (Δ de run1 van en sentido contrario: no discriminatorio) |
| agente media tok/s | 76,93 | 77,84 | +1,2 % |
| acierto de caché | 71,48 % | 71,49 % | igual |

Y la métrica que importaba — **generaciones lentas** (decodificación ≥50 tokens y <55 tok/s,
el patrón del «escalón a» que se investigaba): **0 en ambas caras** (on: 41 generaciones
válidas, mínimo 61,7 tok/s; off: 38, mínimo 62,7). El cierre del watch llegó después con uso
real: 1244 generaciones en el brazo sin async y 0 lentas bajo presión de RAM → la hipótesis
«el flag async es el factor» quedó descartada (inferencia registrada en nuestro cuaderno).

## Controles
- `audit-diskasync-long-off-on.txt` (`bench/audit-bench.py`): chunk/ring/tabla/slots idénticos,
  dlopen=0 FATAL=0. El brazo off muestra `park_disk=50 discards_init=26` y el on `0/0`: cada
  cara estrenó o reutilizó su kv-disk — no afecta a la comparabilidad de las métricas de
  velocidad (prefijo en RAM durante toda la suite).
