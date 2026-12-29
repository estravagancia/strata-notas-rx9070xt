# Series del 22-11 al 14-12: la cadena de rebases y sus A/B

> Índice de la serie (con el método completo): [RESULTADOS.md](RESULTADOS.md).
> Anterior: [Serie del 19-11: control de la era y comparación de compiladores](RESULTADOS-19-11-control-era.md) · Siguiente: [Series del 15-12 al 18-12 (bases v0.2.32, v0.2.33 y v0.2.34)](RESULTADOS-1512-1812-series.md)

## Series 22-11 → 14-12 (IQ3_S, contexto 94.000): la cadena de rebases y sus A/B

Seis parejas de A/B entre el 22-11 y el 14-12 (una por promoción de motor con bench; la de
`0.1.74.2` no lo tuvo, se dice en su apartado) más la pareja del escritor asíncrono. Muestras
completas en [`benches/0.1.65-0.1.80/`](benches/0.1.65-0.1.80/); cada pareja es un A/B con
el mismo día, la misma suite larga y el mismo chunk de 16.384, y **solo es comparable
consigo misma** — no comparar filas de parejas distintas ni con la serie del 19-11 (cambia
la base del motor). Los brazos de todo el tramo siguieron usando el pack de borrador
antiguo (`dflash2.q4_0.pack`) y temperature 0, como en el 19-11: **la auditoría con la
configuración de producción actual quedó pendiente en aquel tramo** (llegó el 22-12 con la
pasada de referencia `0.1.87.2`, más abajo: mismo motor y drafter actuales, sin visión ni vector
de control; y esa exclusión se cerró el mismo 22-12 con la pareja de auditoría con la
configuración completa — visión + lector + vector de control — en
[`benches/0.1.87/2026-12-22-audvision-iq3-s/`](benches/0.1.87/2026-12-22-audvision-iq3-s/),
más abajo). Nota de método añadida al hacer esa pasada: donde algunas notas decían «muestreo
temperature 0,7» del banco, no era exacto — la herramienta `strata_bench.py` fija temperature 0
en cada request (línea 146 de su fuente) y siempre lo ha fijado; el campo `temperature` de los
configs de brazo antiguos es decorativo. Todas las tablas de este repo miden a temperature 0.
Las cifras son las medianas o medias que publica el README de cada serie.

### `0.1.65` vs `0.1.62.90` (22-11) — base v0.2.19: ganancia pequeña, adoptado como mantenimiento

| Motor | chat tok/s | 4K tok/s | 16K tok/s | 32K tok/s |
|---|---|---|---|---|
| `0.1.62.90` (control) | 71,4 | 2.476,4 | 3.482,7 | 3.505,4 |
| **`0.1.65`** (v0.2.19 + nuestros parches) | 72,0 | 2.519,3 | 3.555,9 | 3.560,4 |

Prefill +1,7 %/+2,1 %/+1,6 %; el chat (+0,8 %) está en ruido. En IQ3_XXS la pareja mostró
la misma señal (chat 88,0 → 88,8). La adopción el mismo 22-11 no fue por esta ganancia
pequeña: fue el paso de mantenimiento para volver a la base oficial más reciente con el
toolchain SDK 10.3 ya probado.

### `0.1.66` vs `0.1.65` (23-11) — base v0.2.20: plano

| Motor | chat tok/s | 4K tok/s | 16K tok/s | 32K tok/s |
|---|---|---|---|---|
| `0.1.65` (control) | 72,0 | 2.519,3 | 3.555,9 | 3.560,4 |
| `0.1.66` | 70,9 | 2.535,2 | 3.554,9 | 3.567,9 |

Todo dentro del ruido de repetición. v0.2.20 no aportó nada a nuestra ruta; la promoción a
`.66` (23-11) fue solo para no quedar atrás en la base oficial. [Serie completa](benches/0.1.65-0.1.80/2026-11-23-ech66-chunk16384-iq3-s/).

### `0.1.67` vs `0.1.66` (24-11) — base v0.2.21: **+7,3 % en relectura de 4K**, adoptado

| Métrica | `0.1.66` | **`0.1.67`** |
|---|---|---|
| 4K prompt tok/s | 2.338,5 | **2.508,4** (+7,3 %) |
| 16K prompt tok/s | 3.429,7 | 3.535,7 (+3,1 %) |
| 32K prompt tok/s | 3.492,9 | 3.540,5 (+1,4 %) |
| chat tok/s | 70,3 | 69,5 (ruido) |

La única ganancia de rendimiento clara de toda la cadena, y vino de fuera: el tramo
v0.2.21 mejoró la ruta de prefill y yo solo llevo encima nuestra serie de parches. El
primer token de 4K bajó de 1,75 s a 1,63 s. Promovido a producción el 24-11.

### `0.1.69` vs `0.1.67` (26-11) — base v0.2.22: plano, sin regresión

Prefill −0,4 %/−0,4 %/+0,4 % en 4K/16K/32K; chat y agente dentro del ruido (las parejas
posteriores midieron CV de repetición del 0,5–0,6 % en prefill: estas diferencias no
discriminan). Fue el gate de mantenimiento de la promoción a `.69`. [Serie](benches/0.1.65-0.1.80/2026-11-26-ech69-vs-ech67-iq3-s/).

### `0.1.77` vs `0.1.74.2` (08-12) — base v0.2.29: plano, sin regresión

| Métrica | `0.1.74.2` | `0.1.77` |
|---|---|---|
| 4K prompt tok/s | 2.535 | 2.535 (+0,0 %) |
| 16K prompt tok/s | 3.554 | 3.571 (+0,5 %) |
| 32K prompt tok/s | 3.555 | 3.562 (+0,2 %) |
| chat tok/s | 76,7 | 77,1 (ruido) |

El decode individual varía más (16K +9,4 %, 32K −6,4 %) pero con CV medido del 7–14 % en
esas ventanas no es señal. Nota de honestidad: la promoción previa (`.69` → `0.1.74.2`,
04-12) no tuvo A/B de bench; su gate fue la suite de pruebas del proyecto y la
verificación en runtime con visión. [Serie](benches/0.1.65-0.1.80/2026-12-08-ech77-vs-74c-iq3-s/).

### `0.1.80` vs `0.1.77` (14-12) — base v0.2.31: plano, sin regresión

| Métrica | `0.1.77` | `0.1.80` |
|---|---|---|
| 4K prompt tok/s | 2.399 | 2.564 (+6,9 %, no se sostiene: run1 daba la señal contraria) |
| 16K prompt tok/s | 3.571 | 3.575 (±0,1 %) |
| 32K prompt tok/s | 3.571 | 3.568 (±0,1 %) |
| chat tok/s | 80,2 | 79,2 (ruido) |
| borradores aceptados | 72,9 % | 73,6 % |

La fila de borradores aceptados estaba hasta el 22-12 en la portada y no en esta tabla; son los
valores del `run2` de cada brazo en `audit-ech77c.txt` y `audit-ech80.txt` (el `run1` marcó 72,7 y
72,3). Con un Δ de 0,7 puntos sobre una diferencia de chat que la propia tabla declara ruido, no
constituye señal: va como dato de la serie, no como resultado.

Con el contexto de ruido medido ese mismo día (CV prefill 0,56 %): el prefill estable
(16K/32K) es idéntico; v0.2.31 no trae código de motor sobre v0.2.29, así que el empate es
lo esperado y la serie funciona como gate. [Serie](benches/0.1.65-0.1.80/2026-12-14-ech80-vs-77c-iq3-s/).

### `STRATA_DISK_CACHE_ASYNC` off/on (14-12): sin beneficio medible, cero regresión

Par sobre el mismo motor `0.1.80.1`, la única variable es el flag (caché de conversación
en disco asíncrona, re-porte nuestro de la variante del fork kinoyu).

| Métrica (mediana) | off | on |
|---|---|---|
| chat primer token | 0,47 s | 0,48 s |
| 4K prompt tok/s (run2) | 2.510,5 | 2.470,9 (−1,6 %) |
| 16K prompt tok/s (run2) | 3.544,8 | 3.523,7 (−0,6 %, bajo el CV de 0,56 %: no discriminatorio) |

Decisión (ADR-U10): **se deja activado** — no gana nada medible en el turno normal, pero
tampoco pierde, y es lo que mantiene la conversación escrita en disco ante un corte del
motor. Matiz del incidente del 14-12 ([HISTORIA-CRONOLOGIA-DIC.md](HISTORIA-CRONOLOGIA-DIC.md)): el primer request tras el
reinicio fue frío (cero reuso); la caché dio el relevo desde el siguiente. En reposiciones
de sesión largas sí se vio funcionar al escritor (colisiones «waited» de 192–207 ms).
[Serie](benches/0.1.65-0.1.80/2026-12-14-diskcache-async-iq3-s/).

### Balance del tramo

En 3 semanas y 7 promociones de motor, la única ganancia de velocidad medida fue ajena
(v0.2.21: +7,3 % en 4K). Los demás A/B midieron plano. Lo que la cadena de rebases sí
trajo es mantenimiento: fixes de upstream que nos ahorraron parches (la caché de conversación
nativa de v0.2.27 sustituyó a nuestro porte CacheKV), y controles duros (paridad, suites de
pruebas, A/B sin regresión) en cada salto. La tabla de qué se promocionó y por qué está en
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md).

