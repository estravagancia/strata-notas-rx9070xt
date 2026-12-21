# Configs de la era v0.2.35 (motor `0.1.85.1`, desde el 20-12 00:11)

Selección representativa de los brazos alineados a la era `.35` tras cerrarse P15 (ver
[benches/](../../benches/): A/B de la era sin regresión). Los configs reales conservan sus
backups `*.json.pre-851` en `terminal/_old/` (desde esta era los backups de configs
sustituidas van allí con sufijo de era, no junto al config); aquí van las copias ya
alineadas, con sus launchers. El motor de la era es el componente instalado `0.1.85.1`
(tag `v0.2.35` + nuestra serie re-plantada); los Qwen4 usan el árbol
`build-rocm103d-0235-mmb-q4lite`.

| Fichero | Qué es |
|---|---|
| `strata-iq3_s-vision-up-spec5kv16.json` + `run-strata-iq3_s-vision-up-spec5kv16.sh` | brazo NUEVO en esta era, IQ3_S con visión: `--spec 5` y 16.384 celdas KV residentes (`--kv-resident 16384`, que los brazos base ya no llevan); receta surgida de comparar con el proyecto [PolyStrata](https://github.com/simplexai-labs/PolyStrata), en producción (8081) al documentarse esta era. Su `--max-context` lo subió el usuario a 236.000 el 20-12 y tiene kv-disk propio (`kv-disk/iq3_s-vision-up-spec5kv16`) para no purgarse con sus hermanos |
| `strata-iq3_s-vision-up.json` + `run-strata-iq3_s-vision-up.sh` | brazo IQ3_S con visión clásico (contexto 131.072, `--spec 6`), hermano del anterior por el mismo puerto: la diferencia práctica es `--spec 5/6` y los 16.384 KV residentes del spec5kv16. Ambos sobre el componente instalado `0.1.85.1` |
| `strata-qwen4-xlq8-vision.json` + `run-strata-qwen4-xlq8-vision.sh` | brazo Qwen4-35B-A3B UD-Q8_K_XL con visión: exe del árbol `build-rocm103d-0235-mmb-q4lite` (geometría q4_lite), drafter DFlash2 w4. Su único cambio frente a la copia `.34` es la ruta del árbol |

## Saneado (regla del repo)

En estas copias se ha sustituido la IP LAN de la caja por `"127.0.0.1"`. Rutas y puertos
quedan intactos: el puerto de producción es 8081 y los de bench 8094–8103.

## Notas de contenido
- **Difusiones reales contra la copia `0.1.84.1/`** (comparadas campo a campo, no de
  memoria): en ambos exe cambia `0.1.84.1` → `0.1.85.1` (también el lector de visión
  `strata-vision`), y en los Qwen4 el árbol pasa de `-0234-mmb-q4lite` a
  `-0235-mmb-q4lite`. Además, en los dos brazos IQ3_S del env desaparecen
  `STRATA_HIP_VMM: "0"` y del argv `--kv-resident 16384`, y aparecen
  `STRATA_ADAPT_MID: "1"` y `STRATA_DECODE_TIMING: "1"` (el segundo no estaba en ninguna
  copia `.34`).
- **Ventana K/V elástica en los brazos base**: perdieron `--kv-resident` y el env
  `STRATA_HIP_VMM` el 19-12. Con `--kv-grow` (que ya estaba) la ventana K/V crece a
  demanda: se paga por uso, no por techo. El brazo spec5kv16 en cambio SÍ mantiene
  `--kv-resident 16384` junto a `--kv-grow`.
- **Calentamiento del expert-cache**: `STRATA_ADAPT_MID=1` está en el env de los dos
  brazos IQ3_S; los Qwen4 NO lo llevan. Se comprueba en el log del arranque con la línea
  `#4870 mid-coverage`.
- **Journal y escritor asíncrono siguen en todos**: `STRATA_JOURNAL_KV=1` +
  `STRATA_DISK_CACHE_ASYNC=1` en los tres configs, como en la era anterior.
- Cada arranque con exe/env nuevo descarta el kv-disk del brazo (prefill en frío una
  sola vez por brazo); por eso el spec5kv16 lleva directorio propio: sus hermanos no le
  purgan las entradas ni él a ellas.
