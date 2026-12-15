# A/B `STRATA_DISK_CACHE_ASYNC` off/on — IQ3_S (14-12)

Puerto del fork `kinoyu-ai/Strata-CacheKV-kinoyu` (snapshot `c049694`, worktree
`/tmp/opencode/kinoyu-cachekv-0231`). Objetivo del flag: mover la ESCRITURA DE FICHEROS del
snapshot de disco de conversación a un hilo de fondo (la captura GPU→host y la publicación
renaming+índice siguen en el hilo del motor). Aquí se mide si aporta en nuestra carga.

## Brazos (comparables por construcción)
- `bench/bench-iq3_s-80async-off.json` / `...-on.json`: exe idéntico
  (`build-rocm103d-0231/strata`, `strata 0.1.80` con el porte), env idéntico salvo el flag
  `STRATA_DISK_CACHE_ASYNC=1` (añadido también al on en `STRATA_GFX12_CHUNK=16` etc. idénticos),
  misma suite corta, mismo perfil base. Puertos 8095/8096; los `meta.txt` registran
  «produccion 8081 intacto» → la producción siguió en marcha en ambas ejecuciones: condiciones
  simétricas entre brazos (comparables entre sí), sensibilidad reducida frente a la serie con
  producción parada.
- 2 ejecuciones por brazo (run1/run2).

## Resultado: SIN beneficio medible (cero regresión también)
| métrica (mediana) | off | on | Δ |
|---|---|---|---|
| chat first token (run2 / run1) | 0,47 / 0,46 s | 0,48 / 0,46 s | igual |
| agent turn first token (run2) | 1,49 s | 1,50 s | igual |
| 4K prompt tok/s (run2 / run1) | 2510,5 / 2548,5 | 2470,9 / 2516,3 | −1,6 % / −1,3 % |
| 16K prompt tok/s (run2) | 3544,8 | 3523,7 | −0,6 % (bajo el CV 0,56 % de la serie larga del mismo día: no discriminatorio) |
| agent cache hit (run2) | 71,52 % | 71,48 % | igual |

- En el log del brazo on: **44 `async disk cache: queued/committed` y 19 × `busy; skip snapshot`**
  (`server.log`; build con la semántica ORIGINAL del fork, anterior a nuestro ajuste) — el brazo off
  hizo sus 44 `disk cache: parked` síncronos. La diferencia de cobertura (19 instantáneas perdidas)
  motivó nuestro ajuste «igual, o mejor» (esperar al escritor en vez de saltar: ver changelog 14-12
  noche-4 y ADR-U10), aplicado tras este A/B.
- Por qué no se nota aquí: los snapshots de la suite corta son pequeños (≥1024 tokens, no los >60k de
  producción); su escritura síncrona ya era barata. El caso objetivo es la sesión viva >60k, donde el
  coste SÍNCRONO medido en producción hoy es de 217–295 ms por request (pico observado: 1043 ms a 74k)
  → prueba pasiva pendiente con un binario que lleve el porte (ver changelog y SESSION 14-12).

## Controles
- `meta.txt` de cada brazo; auditoría `bench/audit-bench.py` sin señales de contaminación;
  cero FATAL/non-finite en ambos `server.log`.
- Decisión: NO activar el flag con la semántica del fork tal cual; con el ajuste «igual, o
  mejor» la vía de evaluación es la prueba pasiva en sesión real.
