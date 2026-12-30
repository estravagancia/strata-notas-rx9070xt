# Configs reales, separadas por era y tramo

> [!IMPORTANT]
> Estos configs están calibrados para **esta caja**: rutas, puertos y tamaños son los suyos, y el
> techo lo pone su RAM, no su VRAM. Antes de copiar ninguno, lee
> [GUIA-RAPIDA.md](../GUIA-RAPIDA.md) y haz la cuenta de RAM de tu máquina en
> [HARDWARE.md](../HARDWARE.md).

| carpeta | contenido |
|---|---|
| [`0.1.57.90/`](0.1.57.90/) | las dos configs de la era anterior (motor propio `0.1.57.90` = etiqueta v0.2.11 + parche CacheKV): IQ3_S en producción e IQ3_XXS como alternativa |
| [`0.1.62.91/`](0.1.62.91/) | las dos configs de la era actual, primer tramo (motor propio `0.1.62.91` = base v0.2.16 + CacheKV + IL-mmvq, compilado con el SDK ROCm 10.3), tal como estaban montadas el 19-11 |
| [`0.1.80.1/`](0.1.80.1/) | las configs de producción de la era actual, tramo final (motor propio `0.1.80.1` = base v0.2.31 + nuestros 4 parches), con visión, desde el 14-12; su README detalla el diff con `0.1.62.91` |
| [`0.1.83.1/`](0.1.83.1/) | configs de la era v0.2.33 (motor `0.1.83`/`0.1.83.1` = v0.2.33 + serie con journal KV propio), desde el 16-12; introduce la convención de brazos sin sufijo y el brazo experimental journal-test |
| [`0.1.84.1/`](0.1.84.1/) | configs de la era v0.2.34 (motor `0.1.84.1` = v0.2.34 + serie re-plantada con journal F1–F6 + escritor asíncrono + mmB), alineadas el 18-12; journal KV activado en todos los brazos |
| [`0.1.85.1/`](0.1.85.1/) | configs de la era v0.2.35 (motor `0.1.85.1` = v0.2.35 + la misma serie re-plantada), desde el 20-12; añade el brazo nuevo spec5kv16 y documenta la ventana K/V elástica y ADAPT_MID en los brazos IQ3_S |
| [`0.1.87.2/`](0.1.87.2/) | configs de la era v0.2.36 (motor `0.1.87.2` = v0.2.36 + la serie re-plantada, más nuestro arreglo del índice del espejo en disco; `0.1.87.1` queda como vuelta atrás), alineadas el 21-12; el brazo spec5kv16 sube a contexto 262.144 y activa `STRATA_ROUTE_TAIL_SKIP=7` en los dos brazos IQ3_S |
| [`0.1.93.2/`](0.1.93.2/) | configs de la era v0.2.41 (motor `0.1.93.2` = v0.2.41 + la serie re-plantada el 24-12, P17), alineadas el 26-12; **en producción del 24-12 al 30-12**, ahora quedan como vuelta atrás con el salto a `0.1.93.3`; el brazo spec5kv16 es el mismo de `0.1.87.2/` con los dos `exe` al componente `0.1.93.2` y `STRATA_Q6_PACKED=0` en el `env` |
| [`0.1.93.3/`](0.1.93.3/) | **configs en producción desde el 30-12** de la era v0.2.41 + tres portes sueltos (motor `0.1.93.3` = v0.2.41 + la serie P17 + `ea1392578`/`50bf2d73f`/`4b43152b0`); el diff con `0.1.93.2/` es solo los dos `exe` al componente nuevo (verificado contra la config viva el 30-12); la base congelada y su receta, en el octavo addendum |

Las carpetas antiguas están saneadas con rutas anónimas (`/home/TU-USUARIO/`); desde
`0.1.83.1/` la regla es distinta: se sustituye solo la `"host"` de la red local por
`127.0.0.1` y las rutas quedan intactas (cada README interno lo indica). Comparar una
config con otra tiene sentido solo en parte: los
motores son distintos, así que las diferencias de rendimiento no son atribuibles a la config.

Qué cambió entre la config del 19-11 y la del corte (primer tramo de la era actual; detalle en
[CAMBIO-DE-ERA.md](../CAMBIO-DE-ERA.md)):

- **Igual en ese corte**: pack del modelo, contexto (94.000 en IQ3_S), KV en int8 con 16.384
  residentes, anillo de preparación de prompt, drafter DFlash2, CacheKV en disco y las banderas de
  entorno de siempre.
- **Cambiado por decisión de uso** (no es cosa del motor): el servidor escucha en la
  dirección de la red local en lugar de solo `127.0.0.1`, y el muestreo declara más
  parámetros (temperatura 0,7 frente a 0,6).
- **Cambiado por el corte**: las rutas del motor, del registro de sesiones y del log apuntan
  al espacio nuevo, y el pack del borrador pasó de `dflash2.q4_0.pack` a
  `dflash2.strata1.q4_0-selq4.pack`. Ten en cuenta que **las medidas publicadas del tramo
  22-11 → 14-12 se hicieron con el pack antiguo** (los brazos de
  [`../scripts/0.1.62.9x/`](../scripts/0.1.62.9x/)); desde la serie del 15-12 los brazos de
  bench ya usan el pack de producción, y la pareja del 21-12 llevaba los mismos argumentos y
  entorno que el brazo en producción (ver [../benches/0.1.87/](../benches/0.1.87/)).
- **Cambiado después del corte** (de `0.1.83.1/` en adelante, y en particular en la config en
  producción `0.1.87.2/`): el techo de contexto de los brazos IQ3_S subió por escalones
  (94.000 → 131.072 → … → **262.144**; la escalera con marca de tiempo está en el README de
  `0.1.87.2/`), la reserva fija de K/V dio paso a la **ventana elástica** (`--kv-grow`, con
  16.384 residentes solo en el brazo spec5kv16), se activaron por env el journal KV propio y
  el escritor asíncrono, y entraron `STRATA_ADAPT_MID=1`, el suelo de RAM libre del espejo
  (`--conversation-cache-min-free-mib`, **128 desde el 21-12 y 256 desde el 22-12 23:27**) y
  `STRATA_ROUTE_TAIL_SKIP=7`. Cada README interno
  documenta el diff campo a campo con la carpeta anterior.

El diff del tramo final (config `0.1.62.91` → `0.1.80.1`, 20-11 → 14-12) está detallado en
[0.1.80.1/README.md](0.1.80.1/README.md): visión, caché de conversación nativa de upstream
más el escritor asíncrono propio, y dos ajustes de reserva de VRAM y de entorno.
