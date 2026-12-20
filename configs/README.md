# Configs reales, separadas por era y tramo

| carpeta | contenido |
|---|---|
| [`0.1.57.90/`](0.1.57.90/) | las dos configs de la era anterior (motor propio `0.1.57.90` = etiqueta v0.2.11 + parche CacheKV): IQ3_S en producción e IQ3_XXS como alternativa |
| [`0.1.62.91/`](0.1.62.91/) | las dos configs de la era actual, primer tramo (motor propio `0.1.62.91` = base v0.2.16 + CacheKV + IL-mmvq, compilado con el SDK ROCm 10.3), tal como estaban montadas el 19-11 |
| [`0.1.80.1/`](0.1.80.1/) | las configs de producción de la era actual, tramo final (motor propio `0.1.80.1` = base v0.2.31 + nuestros 4 parches), con visión, desde el 14-12; su README detalla el diff con `0.1.62.91` |
| [`0.1.83.1/`](0.1.83.1/) | configs de la era v0.2.33 (motor `0.1.83`/`0.1.83.1` = v0.2.33 + serie con journal KV propio), desde el 16-12; introduce la convención de brazos sin sufijo y el brazo experimental journal-test |
| [`0.1.84.1/`](0.1.84.1/) | configs de la era v0.2.34 (motor `0.1.84.1` = v0.2.34 + serie re-plantada con journal F1–F6 + escritor asíncrono + mmB), alineadas el 18-12; journal KV activado en todos los brazos |
| [`0.1.85.1/`](0.1.85.1/) | configs de la era v0.2.35 (motor `0.1.85.1` = v0.2.35 + la misma serie re-plantada), desde el 20-12; añade el brazo nuevo spec5kv16 y documenta la ventana K/V elástica y ADAPT_MID en los brazos IQ3_S |

Las carpetas antiguas están saneadas con rutas anónimas (`/home/TU-USUARIO/`); desde
`0.1.83.1/` la regla es distinta: se sustituye solo la `"host"` de la red local por
`127.0.0.1` y las rutas quedan intactas (cada README interno lo indica). Comparar una
config con otra tiene sentido solo en parte: los
motores son distintos, así que las diferencias de rendimiento no son atribuibles a la config.

Qué cambió entre la config del 19-11 y la actual (detalle en [CAMBIO-DE-ERA.md](../CAMBIO-DE-ERA.md)):

- **Igual**: pack del modelo, contexto (94.000 en IQ3_S), KV en int8 con 16.384 residentes,
  anillo de preparación de prompt, drafter DFlash2, CacheKV en disco y las banderas de
  entorno de siempre.
- **Cambiado por decisión de uso** (no es cosa del motor): el servidor escucha en la
  dirección de la red local en lugar de solo `127.0.0.1`, y el muestreo declara más
  parámetros (temperatura 0,7 frente a 0,6).
- **Cambiado por el corte**: las rutas del motor, del registro de sesiones y del log apuntan
  al espacio nuevo, y el pack del borrador pasó de `dflash2.q4_0.pack` a
  `dflash2.strata1.q4_0-selq4.pack`. Ten en cuenta que **las medidas publicadas de la era
  actual se hicieron con el pack antiguo**.

El diff del tramo final (config `0.1.62.91` → `0.1.80.1`, 20-11 → 14-12) está detallado en
[0.1.80.1/README.md](0.1.80.1/README.md): visión, caché de conversación nativa de upstream
más el escritor asíncrono propio, y dos ajustes de reserva de VRAM y de entorno.
