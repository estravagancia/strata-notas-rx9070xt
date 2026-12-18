# Configs de la era actual, motor `0.1.80.1` (desde el 14-12-2026)

Copias de las configs reales de `~/Strata-upstream/terminal/` al cierre del 14-12. Son la
configuración de producción de esta caja con el motor `0.1.80.1-linux-x86_64-hip-local`
(base v0.2.31 + nuestros parches, ver [../../patches/era-actual/](../../patches/era-actual/)).

| fichero | qué es |
|---|---|
| `strata-iq3_s-vision-up-232.json` | **producción**: IQ3_S con visión, contexto 94.000, servido en la red local |
| `strata-iq3_s-up-231.control.json` | brazo de control sin visión (el que se usa en los A/B como control `-231`; aquí renombrado con sufijo `.control`) |

## Qué cambió respecto a `0.1.62.91` ([../0.1.62.91/](../0.1.62.91/))

Diff real entre las configs del 20-11 y la del 14-12 (lo demás son rutas):

- **Añadido `--vision`** (mmproj Q8_0 + lector de imágenes): producción con visión desde el 05-12.
- **Añadido `STRATA_DISK_CACHE_ASYNC=1`** en env: caché de disco asíncrona (desde el 14-12;
  su A/B no mostró beneficio, se ve a cambio de cero regresión).
- **Añadido `STRATA_ROUTE_WIN=1`** en env: ventana de router; efecto en este modelo sin
  verificar (posible no-op según el código), salida bit-idéntica según upstream.
- `--vram-reserve-mib` 1536 → **1280**.
- El modelo sigue siendo **Qwen3.8-Flash-Next-GSQ-RCO-IQ3_S** (mismo pack) y el drafter
  **DFlash2**; contexto 94.000, KV int8 con 16.384 residentes, como antes.

Los valores de rutas (`/home/estravagancia/...`) son los de esta caja; sustitúyelos si
repite la receta.

**Saneado (ampliado el 18-12):** en estas copias publicadas la IP LAN de la caja está
sustituida por `127.0.0.1`; lo demás queda crudo para que se pueda auditar.
