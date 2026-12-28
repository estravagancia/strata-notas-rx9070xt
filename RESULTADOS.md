# Resultados y cómo medimos

> Antes de leer ninguna fila: qué vara usa cada tabla y qué la invalida, en
> [COMO-LEER-UNA-TABLA.md](COMO-LEER-UNA-TABLA.md). Los términos, en [GLOSARIO.md](GLOSARIO.md).

Este fichero tiene dos bloques separados, porque la caja cambió de base el 18-11:

- **Era actual** (motores propios `0.1.62.9x` … `0.1.80.1`, bases v0.2.16 → v0.2.31): lo
  publicado desde el 19-11.
- **Histórico — era 0.1.57.x** (base v0.2.11 para el motor, del 21-10 al 16-11): todo lo
  publicado hasta el 17-11, tal cual se publicó. Sigue siendo válido para aquella base.

Por qué hay dos bloques y qué cambió entre uno y otro:
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md). **No comparar cifras entre bloques**: son motores
distintos, otro servidor y controles propios. Dentro de cada bloque vale la regla de siempre:
solo comparables las ejecuciones de la misma suite y el mismo chunk de prompt.

## El método (para que nuestros números se puedan comparar y repetir)

- Herramienta: `tools/strata_bench.py` del propio Strata (3 pasadas por cada prueba;
  el informe guarda `results.json` con el esquema "schema 1"). Vocabulario de estos
  textos: un **brazo** es una ejecución de un lado de un A/B; una **era** es cada bloque
  de la serie con su config; una **ancla** es la ejecución de referencia del protocolo.
- **Consola fría**: producción parada, OpenCode/agentes parados, servidor exclusivo de
  la ejecución con su propio log. Scripts: `scripts/0.1.57.x/run-bench.sh` (era anterior)
  y `scripts/0.1.62.9x/run-bench.sh` con sus brazos de bench (era actual; los brazos del
  tramo `0.1.65`–`0.1.80` en `scripts/0.1.80.x/`).
- 2 ejecuciones por sesión: **run1 = calentamiento (se descarta), run2 = la válida**, tras
  auditar el `server.log` (cero prompts ajenos ≥20k tokens) y el `meta.txt` (engine,
  config con sha256, flags reales).
- Cada celda lleva el estadístico con el que se computó. Donde la tabla no lo dice,
  "chat" es la **media de los 9 requests de conversación** y prefill es la media de sus
  3 pasadas. Las filas del 03-11 y del 05-11 publican **medianas** (de los 9 requests y
  de las 3 pasadas). La línea resumen del script muestra la mediana. No mezclar las dos.
- Del agente se usan dos ventanas distintas según la tabla y cada una lo declara: los
  **18 turnos** completos (3 sesiones de 6) —filas del 14-11— y el agregado del
  `results.json` (`turn_decode_tps`), que **excluye el turno 0 de cada sesión (n=15)**
  —filas del 12-11—. Las dos dan números distintos (p. ej. en el brazo con disco del
  14-11: mediana 79,6 sobre 18 turnos frente a 82,0 sobre n=15).
- No todas las filas tienen muestra publicada en `benches/0.1.57.x/muestras/`: `-anclaje98`,
  `-iqpc1`, toda la serie 27-10→29-10 y las filas del 30-10 no la tienen; esos datos
  viven en el banco privado de la caja.
- Nada de comparar con la serie anterior al 23-10 (aquella se midió "en caliente" y no
  es comparable en absoluto).
- **Cada bloque de la tabla lleva su configuración**: el 26-10 el contexto pasó de
  98.304 a 131.072 y el 27-10 cambió la reserva de VRAM; el 30-10 pasamos a un runtime
  ROCm propio. Comparar entre bloques arrastra esos cambios; dentro de un bloque los
  A/B cambian una sola variable.
- **Visión**: todas las muestras de la serie IQ3_XXS corrieron con visión en GPU
  (`images: true` en su `results.json`) y las de IQ3_S, sin visión (`images: false`).
  La visión en GPU ocupa ~1 GiB de VRAM estable que se resta de la cache de expertos
  (ver [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md) §"Visión (imágenes) en la GPU").
  Dentro de una misma serie el flag es idéntico en todos los brazos y los A/B valen;
  entre series es un factor más de diferencia junto a la cuantización.

# ERA ACTUAL — motores 0.1.62.9x … 0.1.93.2 (bases v0.2.16 → v0.2.41)

## Serie 19-11 (IQ3_S e IQ3_XXS, contexto 94.000, sin visión): control de la era y comparación de compiladores

Cinco ejecuciones con su muestra completa en
[`benches/0.1.62.9x/muestras/`](benches/0.1.62.9x/muestras/) (motivo del corte:
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md)). Los dos motores son **el mismo commit** (`4a7d49cb9`:
v0.2.16 + CacheKV + IL-mmvq); lo único que cambia es el compilador — `0.1.62.90` con el
ROCm del sistema (apt 7.2.1), `0.1.62.91` con el SDK ROCm 10.3 del bundle. Chat = mediana de
los 9 requests; prefill y agente = medianas de sus pasadas.

| Ejecución | Motor | chunk prompt | chat tok/s | 4K tok/s | 16K tok/s | Qué era |
|---|---|---|---|---|---|---|
| `ctrl90-…-iq3-s` (19-11) | 0.1.62.90 | 16.384 | 81,3 | 2.469,9 | 3.476,4 | control de la era con IQ3_S |
| `p5-91b-…-iq3-s` (19-11) | **0.1.62.91** | 16.384 | **84,5** | 2.468,5 | **3.522,5** | pareja del control con el motor nuevo |
| `ctrl90-…-iq3-xxs` (19-11) | 0.1.62.90 | 16.384 | 89,2 | 2.605,7 | 3.531,2 | control con IQ3_XXS |
| `p5-91b-…-iq3-xxs` (19-11) | **0.1.62.91** | 16.384 | **92,7** | **2.650,0** | **3.577,6** | pareja del control con el motor nuevo |
| `p5-91-…-iq3-s` (19-11) | 0.1.62.91 | 8.192 | 82,6 | 2.469,9 | 3.245,8 | primera pasada del brazo nuevo; **no comparable** con las de arriba (chunk distinto) |

Lecturas honestas:

- **.91 contra .90 (misma suite y chunk)**: en chat el `.91` gana en los dos modelos
  (+3,9 % IQ3_S, +3,9 % IQ3_XXS) con aceptación de borradores idéntica (75,9 % vs 75,7 % y
  85,7 % vs 85,5 %), así que la diferencia viene del token por sí mismo, no de los borradores.
  En prefill: +1,3 % en 16K en ambos, −0,1 %/+1,7 % en 4K (ruido). En agente el resultado es
  **desigual**: mediana agrupada de decode −5,2 % con IQ3_S (84,1 → 79,7) y +10,5 % con
  IQ3_XXS (86,7 → 95,8), movida por la aceptación de borradores del agente (61,7→56,9 y
  67,7→71,4 %). Con una sola pareja de ejecuciones **no podemos atribuir ni ganancias ni
  pérdidas**: lo que queda medido es que no hay una caída sistemática en todas las métricas.
- Decisión derivada (allí, ADR-U02): quedarse con el `.91` (SDK 10.3, el entorno real de la
  caja) y conservar el `.90` instalado como vuelta atrás. La verificación que sí fue dura es
  la de paridad: mismo commit compilado de dos formas pasa el control de paridad bit a bit IL.
- **Configuración de estas medidas**: pack del borrador antiguo (`dflash2.q4_0.pack`) y
  temperature 0 del bench. La producción cambió después de pack y muestreo; hasta que no haya
  una serie con esa configuración, estas cifras describen cómo se construyó y validó la era,
  no lo que rinde hoy la producción.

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
v0.2.21 mejoró la ruta de prefill y nosotros solo llevamos nuestros parches encima. El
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
motor. Matiz del incidente del 14-12 ([HISTORIA.md](HISTORIA.md)): el primer request tras el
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

## Series 15-12 → 18-12 (bases v0.2.32/v0.2.33/v0.2.34, motores `0.1.81.1`, `0.1.83.1` y `0.1.84.1`)

Cinco ejecuciones nuevas; todas comparables solo entre sí (otra base y otro protocolo de
brazo que la serie anterior). Mismo método: run1 warm-up, run2 válida, auditor publicado.
La última pareja (cierre de `.34`) es la primera con configuración de producción: ver su
sección al final del bloque.

### A/B largo del escritor asíncrono con visión (`0.1.81.1`, 16-12): sin poder discriminatorio

Suite larga `--long` y brazo de visión (más superficie que el A/B del 14-12): chat run2
82,37 tok/s off / 81,32 on; las Δ de decodificación van en sentido contrario entre runs
(4K +5,0 % en run2, −1,5 % en run1). La métrica objetivo —generaciones lentas (decodificación
≥50 tokens y <55 tok/s)—: **cero en ambas caras** (mínimos 62,7 y 61,7 tok/s). Cerró la
investigación del «escalón»: el flag no era el factor. [Serie](benches/0.1.81-0.1.83/2026-12-16-diskasync-long-vision-iq3-s/).

### Perfil de expertos aprendido vs uniforme — Qwen4 XLQ8 (17-12): sin ganancia neta

El perfil que el motor aprende durante el uso real gana un +8,0 % en decodificación de 4K
(coherente entre runs) pero pierde −3,8 % en 16K; chat plano y agente contradictorio. No se
adopta: los configs siguen con el perfil uniforme. [Serie](benches/0.1.81-0.1.83/2026-12-17-profile-learned-qwen4/).

### Drafter DFlash2 vs MTP — Qwen4 XLQ8 (17-12): adoptado w4

Tres caras con la suite larga: MTP `--spec 3` frente a DFlash2 ventana 6 y ventana 4. La w6
es la más rápida escribiendo (chat run2 98,71 vs 90,79 = +8,7 %) pero pierde en agente
(−2,4 %) y en 32K (−5,7 %). **La w4 gana o empata casi todo**: chat **+3,8 %**, agente
**+2,0 %**, 32K **+3,3 %**, primer token de 4K 1,70→1,44 s. Adoptada como combo de los tres
brazos Qwen4. Efecto colateral: +129 slots del expert cache (la VRAM del cabezal viejo pasa
al cache). [Serie](benches/0.1.81-0.1.83/2026-12-17-draft-dflash2-qwen4/).

### Journal KV propio off/on — IQ3_S (18-12): cero regresión en suite corta; la ganancia está en el >100k

El journal convierte las reescrituras de ~1,9 GB por turno de la caché de conversación en
añadidos de ~10–35 ms. En la suite corta no puede ganar (sus instantáneas son pequeñas): su
A/B demuestra **no-regresión** (chat +1,3 % / −1,1 % entre runs, acierto de caché idéntico).
La ganancia real es la evidencia pasiva con sesión viva de >105.000 tokens: restauración tras
reinicio de 114.693 tokens en 775 ms por segmentos, 167 añadidos en la jornada a 10–35 ms, y
decodificación sin cambio (63–79 tok/s). [Serie](benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/) con el fichero de evidencia y los greps de re-auditoría.

### Cierre de era: `0.1.84.1` vs `0.1.83.2` (18-12, base v0.2.34) — sin regresión

Primera pareja de la caja ejecutada **con la configuración de producción**: ambos brazos con el
mismo pack y el mismo drafter que los brazos vivos (`strata1.q4_0-selq4`); la nota «temperature 0,7»
que entonces se escribió sobre el banco no era exacta — la herramienta de banco fija temperature 0 en
todas sus muestras (lo verificamos el 22-12 en su fuente, línea 146); siguen sin visión ni
vector de control, y la suite es corta. Brazos byte-idénticos salvo exe/log/port; ambos con
journal+async ON y chunk forzado 16. Run2 válido; las medias por métrica están en los `audit-*.txt` publicados con la serie.

**Veredicto: sin regresión.** Las diferencias entre motores (chat −1,1 · agente −2,9 ·
4K +4,2) quedan dentro de la variación intra-motor observada entre run1 y run2 del mismo
brazo (`.83.2`: chat 77,91→79,08, agente 76,96→74,09; `.84.1`: chat 78,34→77,97, agente
69,81→71,18). El acierto de caché del agente es idéntico (71,48 vs 71,51). Con los gates
completos en verde (ctest = solo los 5 conocidos por nombre; paridad mmvq propia pasada;
py-serve 2971 OK/0 — los 2 defectos `qwen4_kind` de `.33` los arregló upstream), se aceptó
el A/B y los 7 brazos se alinearon a `0.1.84.1` (backups `*.pre-841`). FATAL=0 en ambos,
cero eventos non-finite, cero rechazos del journal; los 20 `waited` por brazo son la válvula
ADR-U10 funcionando normal. [Serie](benches/0.1.84/2026-12-18-p14-841-vs-832-iq3-s/) con
audits y README de la pareja.

### Balance del tramo nuevo

Dos promociones (`0.1.81.1`, `0.1.83.1`) otra vez planas en velocidad, una decisión de diseño
contra upstream (mmB, con paridad verificada), un drafter adoptado para el brazo grande
(+3,8 % chat) y un subsistema propio que cambia un coste estructural (gigabytes por turno →
milisegundos) sin tocar la velocidad. La tercera promoción del día (`0.1.84.1`, base
v0.2.34) también quedó plana: ver la pareja anterior, ya con configuración de producción.
El journal KV se promovió a todos los brazos tras F6 (tercer addendum de
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md)).

### Observaciones pasivas del 18-12 noche (sin bench: logs EN USO)

- Primer arranque de producción con `0.1.84.1` (14:05): journal F6 sin rechazos, dos caídas
  normales a escritura completa por presupuesto (`exceeds the compaction budget`), `waited` =
  válvula ADR-U10 normal.
- **#879 ×2 en la misma sesión a contextos pequeños** (non-finite en decode positions 28.547
  y 36.199) — antes todos los eventos conocidos estaban entre 52k y 80k; encaja con el
  comentario comunitario del 15-12 (~32k prefills frescos, gfx1201). La recuperación
  diseñada funcionó en ambos (descarte + relectura fría, servicio continuo). Sin fix
  upstream hasta `.34` incluido; sigue siendo el único defecto activo de la caja.
- **Trampa del pase de era**: cambiar solo el serve también descarta la caché en disco (el
  serve nuevo inyecta env nuevas al engine y la clave de compatibilidad incluye argv+env) →
  un prefill en frío por brazo y por pase, ya pagado.

## Referencia de la era con la configuración actual: IQ3_S sin visión ni vector de control (22-12, motor `0.1.87.2`)

No es un A/B: es una **pasada de referencia** para responder a la pregunta que las tablas de esta
era dejaban abierta («¿qué rinde hoy esta caja con su configuración actual?»). El brazo era el
config de producción en uso con **dos exclusiones y solo dos**: fuera `--vision` y fuera todo el
vector de control, para que la serie sea comparable con la serie histórica IQ3_S (todas sus
ejecuciones fueron sin visión ni cvec). Lo demás, intacto: `--spec 5` con el cabezal borrador MTP
vigente, `--max-context 262.144`, K/V int8 con 16.384 celdas residentes y ventana elástica, y el
env completo de la era (tail-skip 7, journal KV, escritor asíncrono, ADAPT_MID, route-win). Chunk
de prompt fijado a 16.384 por env, como en toda la serie. Muestra completa y auditoría en
[`benches/0.1.87/2026-12-22-ref872-iq3-s/`](benches/0.1.87/2026-12-22-ref872-iq3-s/) (run1 =
calentamiento, run2 = la válida; `dlopen=0`, `FATAL=0`, cero prompts ajenos).

| Métrica (run2) | Valor | Comparado con la pareja del 14-12 (`0.1.80`, pack antiguo) — NO es un A/B |
|---|---|---|
| chat decode tok/s (media de n=9) | **88,56** (mediana 82,8; rango 78,6-110,1) | +11,8 % |
| agente media tok/s (n=18 turnos) | **86,56** (mediana de turnos 86,1; hit caché 71,52 %) | +13,4 % |
| relectura 4K prompt tok/s (mediana n=3) | 2.372 (primer token máx 1,75 s) | −7,0 % |
| relectura 16K prompt tok/s | 3.322 (primer token máx 4,90 s) | −7,0 % |
| relectura 32K prompt tok/s | 3.302 (primer token máx 9,75 s) | −7,4 % |
| decodificación sobre 4K / 16K / 32K | 81,0 / 69,4 / 67,4 | +34 % / +4,3 % / +14,4 % |

Lecturas honestas:

- **No es una pareja**: entre el 14-12 y hoy cambian a la vez el motor (siete eras), el drafter
  (dflash2 con pack antiguo → MTP con vocabulario vigente), los knobs adoptados (tail-skip,
  ADAPT_MID) y el techo de contexto. El porcentaje de borradores aceptados no es comparable entre
  drafteres distintos y por eso no se publica junto al del 14-12. Lo que esta tabla responde es:
  «esto es lo que rinde hoy la máquina con su configuración, sin visión ni vector de control».
- run1→run2 quedó dentro de ±4 % en chat y agente, con signo cambiante en las decodificaciones
  (4K +12,7 % y 32K +8,9 % entre pasadas): consistente con la dispersión ya documentada para esos
  índices (CV declarado del chat 8,9 %, del dec 4K 14,5 %). Las cifras se publican como referencia
  puntual, no como medida de precisión.
- El prefill —el índice estable— bajó ~7 % respecto al 14-12 en las tres longitudes, la misma
  dirección en todas. [I] Coincide con el cambio de drafter/knobs; sin A/B no se atribuye. La
  ganancia de chat/agente va en la dirección del tail-skip (su A/B del 21-12: +19,5 % / +14,8 %),
  pero aquí también queda **sin atribuir**.
- Con esto, la etiqueta «configuración de validación» queda solo para las series del tramo
  22-11→14-12 y 15-18/12 (drafter antiguo). La auditoría con visión y lector de imágenes se
  cerró el mismo 22-12, más abajo.

### Auditoría con la configuración completa de producción: visión + lector + vector de control (22-12, motor `0.1.87.2`)

La pareja que faltaba: un A/B de una sola variable entre el config de producción tal cual
(`--vision` + lector de imágenes en CPU + vector de control) y ese mismo config sin visión ni
cvec, con el lector presente en ambos brazos. Protocolo `ventana-limpia`, orden alternado,
semilla de perfil idéntica antes de cada ejecución, flags verificados desde
`/proc/<pid>/cmdline`. **n=2 por brazo (4 ejecuciones válidas y auditadas; slots de expertos
idénticos 4072: el lector en CPU no resta VRAM).** Muestra completa y auditoría en
[`benches/0.1.87/2026-12-22-audvision-iq3-s/`](benches/0.1.87/2026-12-22-audvision-iq3-s/).

| índice | Δ pareja 1 | Δ pareja 2 | lectura |
|---|---|---|---|
| chat media (n=9) | **+2,6 %** | **+2,7 %** | **positivo 2/2**: la producción real rinde ~93 tok/s de chat, por encima de los 88,6 de la referencia sin visión ni cvec |
| borradores aceptados | +3,6 pp | +3,2 pp | positivo 2/2 |
| agente media (n=18) | **−4,6 %** | **−4,5 %** | **negativo 2/2**, causa no dirimida |
| decodificación sobre 4K | **−6,9 %** | **−7,1 %** | **negativo 2/2**, causa no dirimida |
| decodificación sobre 16K | +7,0 % | −6,6 % | signo cambiante: sin señal |
| prefill y primer token | planos | planos | sin efecto |

Los valores absolutos del brazo con la configuración completa, que hasta el 22-12 solo estaban en la
portada y que la tabla de arriba no publica (allí van las Δ, que es lo que la pareja sostiene):

| índice | las dos ejecuciones válidas del brazo `with` |
|---|---|
| chat media (n=9) | 93,03 y 92,89 (la media publicada es **93,0**) |
| agente media (n=18 turnos) | 83,8 y 85,0 (mediana de turnos 86,5 en las dos) |
| relectura 4K prompt | 2.347 y 2.369 (primer token en ~1,8 s) |
| relectura 16K prompt | 3.313 y 3.422 (primer token en ~5,2 s) |
| decodificación sobre 4K | 64,5 y 67,6 |
| decodificación sobre 16K | 71,4 y 72,5 |
| caché de expertos | **4.072 slots en los cuatro brazos**: el lector en CPU no resta VRAM |

Son las dos ejecuciones del mismo brazo, no una pareja: la comparación pareada es la tabla de Δ de
arriba. La suite de esta pareja es la corta, así que sus relecturas no son comparables con las de la
pasada de referencia (suite larga); lo comparable de esta ejecución son las Δ.

Lecturas: el coste de VRAM temido (la nota del lector en GPU) **no aplica a esta configuración**
— el lector va en CPU y la caché de expertos no se reduce. La atribución entre cvec y vía de
visión queda **no dirimida**: separarla requeriría un tercer brazo (`--vision` sin cvec). **Decidido
el 22-12: no se corre** — el orden del usuario fue cerrar ahí la auditoría; la laguna queda abierta de
forma deliberada y este párrafo es su registro. No hay decisión de cambio: la producción sigue con su
configuración, ahora con su rendimiento auditado.

### El vocabulario de borradores re-rankeado: A/B cerrado **sin cambio** (22-12, motor `0.1.87.2`)

Un A/B de una sola variable, ejecutado con el protocolo de la skill `ventana-limpia` (OpenCode y
producción parados, siembra de perfil idéntica antes de cada pasada, flags verificados desde
`/proc/<pid>/cmdline`, orden de brazo alternado). Control A: el vocabulario vigente de 47.047 ids.
Brazo B: un candidato de **55.789 ids** generado con nuestro propio tráfico real de agente (40,8 MB
de noviembre-diciembre: texto del modelo ×3, 19.491 bloques de razonamiento y mensajes de usuario;
11,48 M de ocurrencias), con cobertura del 99,9 % — lo que quedaba fuera pasó del 1,67 % de las
ocurrencias reales al 0,06 %.

**n=4 por brazo, las 8 ejecutaciones válidas y comparables** (chunk 19.456, anillo 96 y tabla
100500 idénticos, 0 FATAL, `audit-bench.py` conforme). Medianas con su dispersión
±(máx−mín)/2:

| índice | A (vigente) | B (re-rankeado) | Δ por pareja | lectura |
|---|---|---|---|---|
| borradores aceptados (%) | 58,0 ±0,5 | **60,75 ±0,65** | **+2,75 puntos** (+1,7/+2,5/+3,6/+3,4) | **consistente 4/4: el mecanismo funciona** |
| chat media (n=9) | 91,0 ±0,4 | 92,8 ±2,45 | +1,97 % | señales 3+/1− — no consistente |
| decodificación 4K | 68,1 ±1,6 | 66,75 ±2,25 | **−1,98 %** | **negativo en las 4 parejas** |
| decodificación 16K | 70,85 ±3,4 | 73,5 ±0,65 | +3,74 % | la dispersión de A es mayor que el Δ |
| agente (media / mediana) | — | — | −0,67 % / −2,43 % | sin ganancia |

**Decisión del usuario tras ver la tabla: sin cambio.** El `rt/draft_vocab.bin` de producción sigue
siendo el vigente (verificado en el arranque de producción posterior a las 11:36). La aceptación
extra no se traduce en velocidad en esta caja; [I] encaja con el aviso externo «where it stops
paying» (contexto largo o verificación dominante) y con la economía de esta máquina, cuyo cuello es
traer expertos por PCIe, no el cabezal del borrador.

**Muestras NO publicadas** en este repo por ser una pareja descartada: quedan en
`~/Strata-upstream/bench/runs/2026-12-22-1100-dvocab-cur`, `-1104-dvocab-new`, `-1114-dvocab-new`,
`-1118-dvocab-cur`, `-1122-dvocab-cur`, `-1125-dvocab-new`, `-1129-dvocab-new`, `-1133-dvocab-cur`.
El candidato y el corpus sí están versionados (`~/Strata-data/mtp/dv-candidates/`, sha del B
`29a18193…`; `~/Strata-data/es-corpus/agent-202611-12/`) para el día que cambie el modelo o mande
un contexto corto. Trampas de herramienta registradas al hacerlo: una extracción de corpus con un
`except` que tragaba un `TypeError` de tuplas sqlite (los 19.492 bloques de razonamiento
desaparecían sin error), y un presupuesto de duración mal estimado —la carga por mapa de memoria
tarda ~3 min, no 40—.

## Medida observacional de producción: una conversación viva de 227.000 tokens (20-12, IQ3_S con visión, motor `0.1.85.1`, base v0.2.35)

**No es una consola fría: es una medida observacional sobre el log EN USO** de la noche del 19
al 20-12. La servía el brazo `strata-iq3_s-vision-up-spec5kv16` (spec 5, KV int8 con ventana
elástica `--kv-grow`, techo de contexto 236.000, perfil de expertos aprendido, proyección de
velocidad, journal KV y escritor asíncrono por env). No comparable con las tablas A/B de arriba:
aquí no hay run1/run2 ni suite fija, y se mezclan turnos de tamaño real. Método re-ejecutable: un
script ancla en los banners `engine started` del log y calcula percentiles del decode sobre todas
las líneas de generación con 2 < tok/s < 400 (el script vive en la caja, efímero; el método queda
aquí). Cifras congeladas al publicar la entrada: 7 arranques, 262 generaciones, 178.636 tokens
generados, conversación viva que llegó a 227.876 tokens de contexto (el techo propio de la caja
hasta ese momento era 94.000-131.000).

**Agregado de la noche:**

| Métrica | Valor |
|---|---|
| decode p5 / p10 / p50 / p95 | 53,8 / 56,9 / 70,2 / 88,1 tok/s |
| decode máx / mín | 98,7 / 43,7 tok/s |
| generaciones por debajo de 45 tok/s | 1 de 262 (0,38 %) |
| borradores aceptados | 109.714 de 170.313 (64,4 %) |

Por segmentos largos: el 00:22→01:08 (n=148, contexto hasta 168.804, varias conversaciones)
p5 59,2 y p50 73,3 con cero lentas; la conversación principal en dos tramos separados por un
reinicio — 01:08→01:38 (n=57, de 169k a 222k): p5 52,8, p50 63,2; 01:38→cierre (n=17 turnos
sobre contexto ≥220k, hasta 227.876): p5 46,1, p50 58,1; en los tres, cero generaciones por debajo de 45. La única de la
noche (43,7) cayó en el tramo corto de las 00:11. Es la cola más estrecha medida en esta caja, a
más del doble de contexto que cualquier época anterior; noviembre tuvo colas similares pero a
~86.000 tokens y otra configuración.

**El coste frío, lineal y predecible.** El prefill en frío tras un reinicio: 169.414 tokens en
50,2 s (3.373 tok/s) y 221.955 en 66,9 s (3.318). Regla práctica: **segundos ≈ tokens ÷ 3.300**,
plano hasta 222k. Por debajo de ~100k la caché de conversación en disco seguía funcionando
(restauraciones de 69.777 tokens en 0,54 s y de 92.159 en 0,70 s); a partir de ~170k la guarda de
RAM rechaza la foto (620 rechazos «RAM floor admission refused» en toda la noche; 309 en
el proceso largo de 01:38:46; pide ~3,2 GiB) y cada reinicio
paga el prefill entero. Decisión de la caja: **asumirlo** — el coste solo aparece al reiniciar;
los turnos cálidos a 224k siguen leyendo solo el delta (15-436 tokens) en 0,44-1,6 s.

**Y el techo de contexto, para subirlo.** Con el techo anterior de 131.072, la conversación que lo
cruzaba perdía el prefijo a mitad de sesión («157.790 tokens = 0 reused», 49 s) y cada turno
extra lo pagaba. Subirlo a 236.000 hizo que el mismo tráfico se sintiera como el de una sesión
corta. Lección registrada: con ventana K/V elástica **se paga por uso, no por techo**; techo generoso
y vigilar el decode y la guarda de RAM, no el número del techo.

**Salud**: cero non-finite (#879) en todos los tramos, cero rechazos del journal KV, `waited` = 21
en la noche (11 en el proceso previo al reinicio + 10 en el de 01:38:46; válvula ADR-U10 normal), cero alarmas de crecimiento. La cache de expertos subió del 70-77 % del
arranque a máximos del 86 % en la sesión larga; las lecturas K/V acertaron VRAM un 84-98 % y el
resto se sirvió de RAM sin caídas perceptibles de velocidad.

**Capturas de la sesión** (aportadas por el autor; panel de control del propio servidor con el
motor `0.1.85.1` en marcha, 02:01–02:02 de la noche medida). Son las pestañas del panel de
recursos durante la conversación larga: Procesador, Memoria, GPU (en dos momentos) y la unidad
de disco. El techo que muestran las tarjetas es el de la sesión medida (236.000) y el panel llega
a marcar 173,2k como máximo acumulado de contexto. Atención: los contadores del panel son
lecturas vivas del motor y no la misma vara de medir que el método del banner, así que sus
cifras no son comparables con las tablas de arriba (los valores concretos se leen en las
propias imágenes):

- [Procesador](img/2026-12-20-0201-procesador.png): CPU al 1 %, GPU al 40 % con 20,2/32 GB de
  VRAM, RAM 42,9/62 GB; 198,3k tokens de conversación marcados por el panel.
- [Memoria](img/2026-12-20-0201-memoria.png): uso máximo de memoria del proceso (50,5 GiB: el
  techo que motiva la guarda de RAM) y el detalle de procesos.
- [GPU, primer momento](img/2026-12-20-0201-gpu.png): el panel marca 173,2k de contexto máximo
  acumulado sobre el techo de 236.000.
- [Unidad de disco de 1 TB](img/2026-12-20-0201-disco-unidad-1tb.png): lecturas y escrituras por
  segundo de la unidad donde escriben el journal KV y el escritor asíncrono (inferencia).
- [GPU, dos minutos después](img/2026-12-20-0202-gpu-cierre.png): mismo panel en un segundo
  momento de la misma conversación.

## Series 21-12 (base v0.2.36, motores `0.1.87.1` y `0.1.87.2`): un knob externo que gana, y dos cosas que no

La serie propia se re-plantó sobre `v0.2.36` **sin un solo conflicto** (20-12, noche) y los gates
quedaron verdes: ctest con los 5 fallos conocidos del baseline sobre 439 y suite del servidor con
**3.199 pruebas OK / 0 defectos / 39 saltos** en 4 shards (registros `bench/p16-ctest-1220-2220.log`
y `bench/p16-pyserve-1220-2220.txt` en la caja de trabajo). En esta era **no se corrió A/B de
cierre**: la regla del espacio de trabajo es hacerlo solo si se pide. Lo medido aquí es otra cosa:
una idea externa que pasó el filtro, un control negativo que sirvió para exonerar, una guarda que
no tenía caso en esta caja y un fallo propio encontrado usándolo.

### `STRATA_ROUTE_TAIL_SKIP` off/on — IQ3_S, motor `0.1.87.1` (21-12): **+19,45 % chat, +14,75 % agente**, sin regresión

Un knob del propio motor, OFF por defecto en upstream, que un fork externo (el mismo modelo en una
RTX 2080 Ti) pone en 7 y atribuye +18-24 % de decode. La semántica se leyó del fuente antes de
nada: con `=7` se omite el expert no acertado que **todos** los tokens de la ventana de
verificación enrutarían en puesto ≤ 7.

Pareja de brazos derivados de la receta de producción de ese día (mismo pack, mismo drafter, mismo
perfil de expertos, `--max-context 200.000`, suelo de RAM libre 128 MiB); la única diferencia es
el env. El auditor confirma identidad de chunk (19.456), anillo (96), tabla de ajuste (100500) y
slots (4.127), y la activación aparece solo en la cara ON (`route tail skip: 3471 missed experts
skipped`). Muestra completa y su `audit-tailskip.txt` en
[benches/0.1.87/2026-12-21-tailskip-iq3-s/](benches/0.1.87/2026-12-21-tailskip-iq3-s/).

> # **+19,45 %**
> ### es lo que dio el knob en escritura tipo chat: de 75,41 a 90,08 tokens/s, con una sola
> ### variable cambiada
>
> | además del titular | resultado |
> |---|---|
> | tareas de agente | 72,62 → 83,33 tokens/s (**+14,75 %**; mediana de turnos +14,03 %) |
> | decodificación 4K / 16K | +7,68 % / +6,04 %, con primer token **sin empeoramiento** |
> | control previo a adoptarlo | perplejidad **4,086 con el knob frente a 4,135 sin él**; top-1 90,05 %, KL medio 0,081 |
>
> *Letra pequeña: par del 21-12, motor `0.1.87.1`, run2 válido, n=2 por brazo con orden alternado.
> El control es de distribuciones, no de respuestas generadas: esa cuenta sigue abierta. La tabla
> completa, campo a campo, debajo.*

| métrica (run2 = válida) | OFF | ON | Δ |
|---|---|---|---|
| chat media de 9 (tok/s) | 75,41 | 90,08 | **+19,45 %** |
| agente media (tok/s) | 72,62 | 83,33 | **+14,75 %** |
| agente mediana de turnos (tok/s) | 75,90 | 86,55 | +14,03 % |
| decode 4K / 16K (tok/s) | 62,5 / 66,8 | 67,3 / 70,8 | +7,68 % / +6,04 % |
| prefill 4K / 16K | — | — | +1,48 % / +1,49 % (dentro de ruido) |
| TTFT máximo 4K / 16K (s) | 1,837 / 5,136 | 1,788 / 5,126 | sin empeoramiento |
| borradores aceptados | 53,8 % | 59,1 % | +5,3 pt |
| acierto del expert-cache | 71,47 % | 71,49 % | sin cambio |

**Gate de calidad antes de adoptarlo** (corpus fijo de 4.995 posiciones en 5 segmentos, mismo exe):
top-1 90,05 %, KL medio 0,081 (p99 1,055) y PPL 4,086 con el knob frente a 4,135 sin él. En la
escala de estas notas —sin umbral propio— un KL de 0,08 es del orden del paso de una
recuantificación. El `compare.txt` y los argumentos y env de ambas ejecuciones están en `calidad/`
de la muestra.

Trampa de documentación que costó un mal planteamiento: la nota del registro de knobs decía que
el knob está «ON salvo que se ponga a 0»; es **falsa** para esta versión (el fuente y el registro
de knobs regenerated lo desmienten: OFF por defecto). Manda siempre el fuente.

### El mismo par como control negativo: copias literales largas (21-12)

Días antes habían fallado sondas que pedían al motor copiar un texto largo. Con payloads **fijos y
versionados** (13k y 20k tokens) y los dos brazos alineados al motor `0.1.87.2`: **8/8 copias
exactas con el knob y 8/8 sin él**, más 4/4 de control en la producción viva. El knob queda
exonerado y el fenómeno no se reproduce con la receta actual. La afirmación previa («las copias
largas fallan siempre») queda corregida: las fallas viejas se concentraban en textos de sesiones
reales que **no se versionaron**, así que el único eje no probado es el contenido del payload.
Muestra en [benches/0.1.87/2026-12-21-longcopy-ab/](benches/0.1.87/2026-12-21-longcopy-ab/).

### La guarda de coste de lectura (idea externa): funciona, y en esta caja no tiene caso (21-12)

Un fork externo decide si compensa leer el espejo en disco o volver a procesar el prefijo. Lo
implementamos como knob propio opt-in y lo medimos en dos fases y un caso dirigido. La cadena
completa sí funciona y da la magnitud de lo que ahorra: el espejo restaura **81.135 tokens en
641 ms** frente a **23.550 ms** de prefill en frío del mismo binario. Pero la primera versión de
la puerta saltó la lectura y **perdió ~0,7 s**: no conocía ni el coste fijo de una pasada ni la
tasa real de lectura. Corregida con costes medidos (coste fijo por medición + tasa aprendida de
la propia ruta), la puerta pasa a leer correctamente (**52.090 tokens en 369,1 ms**).

Con esos costes realistas, saltar la lectura solo compensaría con entradas de más de **2,3 GiB**, y
las entradas de esta caja rondan **1,85 GB**: la guarda no tendría caso nunca aquí. **Archivada**
sin promoverla a la rama de la era, con la rama de estudio conservada. Lo que sí se quedó es el
suelo de RAM libre para el espejo (`--conversation-cache-min-free-mib`), que sí tenía caso: el flag
**viene de la rama de Vop3p que estábamos portando**, y lo nuestro fue bajar su suelo de fábrica
(2.560 → 1.024 y, por decisión del usuario, 128 MiB), porque con el suelo de fábrica el espejo nunca
escribía. Autorías completas en [CREDITOS.md](CREDITOS.md).

### El índice del espejo en disco: un fallo nuestro, encontrado usándolo (21-12, `0.1.87.1` → `0.1.87.2`)

En la conversación viva de la caja, a ~163k tokens, la captura en disco se escribía y fallaba al
commitear (`disk index exceeded reservation`); el siguiente arranque encontrabas
`indexed 0 entries` y **pagabas el prefill en frío completo: 47 s una vez y 52 s en otros dos
arranques**. La causa estaba
en nuestro propio subsistema: la reserva de la escritura completa usaba **1 MiB fijos por etapa** y
el índice serializado de la entrada lo reventaba; la ruta del journal sí reservaba el tamaño real
del índice, y esa asimetría delataba el bug.

Frontera medida con la conversación real exportada y extendida turn a turn hasta ~170k (run
`2026-12-21-1347-diskindex-repro`): último éxito `committed 130801`, primer fallo `failed 133683`,
**102 fallos** en esa ejecución. Arreglo: 15 líneas en una cabecera (calcular el tamaño real del
índice antes de reservar). Verificación en dos niveles: los cinco tests del subsistema **5/5** con
el cabecero parcheado, y la ejecución dirigida con el binario reconstruido
(`2026-12-21-1415-diskindex-rerun`): **0 fallos**, `committed 149675`, journal vivo a 150k y
**62/62 capturas**. Promovido a componente instalado (`0.1.87.2`, stamp `52ff5940d`) para que
estuviera en producción; `0.1.87.1` queda como vuelta atrás.

### NemoChonk-Nano-95B-A7B Ultra: descartado con la medición en la mano (20-12)

Un MoE de 95 B con ~7 B activos por token, probado como posible modelo de un cliente de código.
Con prompt corto: **2,7 tok/s estables** (388 tokens en 160 s, desde el token ~10). El prefill del
contexto residente de ese cliente (**44.318 tokens**) no terminaba en más de 110 s; en el log, cada
superchunk desalojaba el 32 % del charco caliente. Motivo coherente con
sus propios registros: en 16 GiB caben **1.810-2.186 de 3.584 expertos**, así que cerca de un tercio
de los fallos se sirve por PCIe a los 38-46 GB/s que mide la caja. **La cifra de su documentación no
transfiere**: el propio motor publicó 58-67 tokens/s para este modelo en una **RTX 3090 (24 GiB)** con
el pack Compact y ~52 GiB de expertos en RAM del host —esta caja tiene 16 GiB de VRAM y 64 GB de RAM
nominales, y el pack probado fue el Ultra, que es el que venía descargado con el motor. Aviso de fuente (21-12): al
re-visar su ficha de Hugging Face hoy, la tabla que publica es otra (64-77 con Ultra, 78-90 con
Compact, en máquinas distintas a la nuestra) y ese par 58-67/3090 ya no aparece; no lo usamos como
argumento en ningún sentido. **Descartado** y purgado. No es un defecto del motor ni un error de
configuración: es el coste propio de ese modelo con esta VRAM. Su procedencia y su licencia, en
[CREDITOS.md](CREDITOS.md).

### La escalera de techos y el episodio de memoria (20→21-12, observacional, sin banco)

El techo de contexto del brazo en uso subió por decisión del usuario en cuatro escalones, y cada
uno quedó registrado en el log del brazo con su hora (línea `KV streaming: 16384 of <techo> cells
per QSA` en cada arranque):

| hora | `--max-context` |
|---|---|
| 20-12 00:18 | 131.072 |
| 20-12 00:21 | **236.000** (la sesión medida de 227.876 tokens, ver más arriba) |
| 20-12 09:15 | 256.000 |
| 21-12 12:20 | 200.000 |
| 21-12 19:36 | **262.144** |

Mantener el techo alto confirmaba la lección del 20-12 (con ventana elástica se paga por uso, no
por techo). El contrapunto llegó el 21-12: con el techo en 262.144 y **siete sesiones concurrentes**
de trabajo sobre el brazo, la caja llegó a ~2,4 GiB disponibles, la guarda de RAM rechazó capturas
(«RAM floor admission refused need 1,5-2,4 GiB», ocho entradas aparcadas sumando 10,9 GB) y el
kernel mató cuatro procesos (`oom_kill 4` en el `/proc/vmstat` de ese arranque): la cadena de
producción entera murió a las 20:31 y volvió a arrancar a las 20:32. Tras el relanzamiento, las
restauraciones volvieron a funcionar (106.910 tokens en 1,07 s) y el decode siguió a 73-80 tok/s.

**Qué afirma esto y qué no**: que el precio de la ventana elástica se paga por uso **y el uso
incluye la concurrencia**; que la guarda de RAM hizo su trabajo rechazando capturas en vez de
hundir el servicio. **La causa exacta de la muerte no está dirimida** (sin acceso al registro del
kernel no se puede atribuir la muerte concreta; los candidatos, etiquetados como inferencia en la
caja de trabajo, son la concurrencia de siete sesiones y el techo nuevo). Decisión pendiente del
usuario si se repite: menos concurrencia o bajar `--conversation-cache-slots` / `-mib`.

La misma guarda volvió a presentarse **sin concurrencia**, y aquí va la corrección de método, porque
casi nos engaña escribiéndola: la primera versión de este párrafo sacaba sus números de un `grep` sobre
el fichero completo, sin acotar por línea de arranque, y mezclaba **tres sesiones distintas**. Con las
lecturas acotadas (los mandos están en [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md)), cada cifra queda en su
sitio. Son tres ejecuciones del mismo brazo, y lo interesante es que **sus curvas coinciden**:

- **Proceso abierto el 20-12 a las 01:38:46** (el de la medida observacional publicada más arriba, líneas
  44324..47122 del log): llegó a **227.876 tokens vivos** y acumuló **309 rechazos**. Su curva va de
  `skipped 27534 tokens … (need 1139 MiB)` a `skipped 228101 tokens … (need 4060 MiB)`.
- **Proceso abierto el 21-12 a las 18:49:51** (uno de los siete concurrentes, líneas 76397..78034): ahí
  están los rechazos que citábamos como «de la noche del asistente» — `skipped 159541 tokens: RAM floor
  admission refused (need 3061 MiB)` — y solo **30 rechazos**, con máximo de 192.190 tokens y extremo
  alto en `skipped 192783 tokens … (need 3546 MiB)`.
- **Proceso abierto el 21-12 a las 20:32:19** (líneas 79919..86562), **cerrado con su banner de salida
  poco antes del relanzamiento de las 22:35:06, que pidió el usuario**: **294 rechazos** ya en cerrado,
  con máximo de **222.943 tokens**. La lectura intermedia de esta nota marcaba 214.012 y luego 220.539:
  un proceso vivo sube mientras lo mides. Su curva va de `skipped 56200 tokens … (need 1556 MiB)`
  a `skipped 223192 tokens … (need 3988 MiB)`. La última captura que sí aceptó fue
  `committed 127090 tokens`, con el suelo pedido en solo 128 MiB.

Y dentro de ese último proceso, la conversación más larga **no empezó con él**: fue la abierta a las
21:14:40 en este workspace. Se nombrea así por correlación entre dos fuentes (mando en
[MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md)): su paso más grande, a las 22:23:36, tiene en la base de datos
de OpenCode `cache.read = 222706`, y la línea 85335 del log del motor dice `prompt 222943 tokens =
222706 reused + 237 read`. Una línea de `engine started` acota un **proceso**, no una conversación: entre
las 20:32 y las 21:14 de la misma tarde hubo otras conversaciones más cortas servidas por ese proceso.

Dos avisos más sobre esas curvas, porque se ordenan por tamaño y no por reloj:

- El extremo pequeño del proceso de las 20:32 (56.200) aparece **después** del grande en el fichero
  (línea 85346 frente a 85334), justo antes de un `prompt 56027 tokens = 0 reused`: al final de aquella
  jornada el mismo proceso atendió un prefijo en frío pequeño. Ordenar por tamaño es lo que da la curva;
  el orden de las líneas es otra cosa.
- La pareja `11314 → 903 MiB` que la primera versión de esta nota atribuía a la jornada del 20-12 está en
  **otro proceso** (línea 48051, del abierto a las 09:15:55). Al acotar, el extremo bajo real de aquella
  jornada es `27534 → 1139 MiB`.

El dato transferible es la **curva de la solicitud de la guarda**, y ahora sale de dos procesos acotados, en
veces de un `grep` suelto: **1.139 MiB para 27.534 tokens → 4.060 MiB para 228.101** (proceso del 20-12)
y **1.556 MiB para 56.200 → 3.988 MiB para 223.192** (proceso del 21-12). En el tramo comparable, de
140.000 a 210.000 tokens, la pendiente medida es de **15.279 bytes por token** en el primero (de 140.017 →
2.777 MiB a 188.676 → 3.486 MiB) y de **15.268 bytes por token** en el segundo (de 140.511 → 2.784 MiB a
209.738 → 3.792 MiB). Difieren en un **0,07 %**: redondeando, **la entrada que la guarda evalúa pide del
orden de 15 KB por token de conversación**, y crece con el tamaño. Que dos jornadas independientes den la
misma pendiente es lo que hace creíble la curva. Las cifras que publicamos antes, ~14,2 y ~15,1 KB/token,
salían de tramos que cruzaban la frontera de un proceso a otro; al acotar por `engine started` las dos
caen en el mismo valor.

Con el espejo sin capturar, esa conversación pagaría en un reinicio el prefijo en frío completo:
**~65 s estimado** para 214k con la tasa medida el 20-12 (÷3.300) — **[estimación trasladada de una
medida anterior, no una medición de esa sesión]**. Lo que
sí se midió el 21-12 es el caso contrario, con el espejo operativo: la restauración viva más grande
del día fue `restored 188861 tokens (live) in 171.2 ms` (sesión de las 10:46, **lanzada por el
usuario al compactar la conversación**, dato que él confirmó; no afirmamos qué hizo el motor por
dentro), y tras el relanzamiento de las 20:32 la suya volvió desde disco: `restored 163882 tokens
(live) in 144.4 ms`.

Traducción práctica: con esta caja y `--conversation-cache-min-free-mib` en 128, **las conversaciones
de ~160k tokens hacia arriba dejan de ir al espejo en disco** porque la propia entrada pide varios
GiB libres. Las palancas siguen siendo las mismas: dejar aire en la RAM (menos concurrencia, menos
`--conversation-cache-slots`) o aceptar pagar el prefijo en frío al reiniciar.

Para que no se confundan dos cifras cercanas: los **227.876 tokens** publicados más arriba son la
medida observacional del proceso abierto el **20-12 a las 01:38:46** (con el techo en 236.000); los
**222.943** de la nota de cierre son el máximo alcanzado por la conversación más larga atendida por el
proceso abierto el **21-12 a las 20:32:19** (esa conversación empezó a las 21:14:40). Ninguna de las dos
lleva banco ni auditoría: se citan solo como observación de cómo se comporta la guarda y el prefijo
reaprovechado en uso real.

### Nota de cierre (21-12, misma sesión): la caja llegó a 222.943 tokens sin errores

Pedida expresamente por el autor al cerrar la jornada («estamos con 220k+ de contexto y no ha habido
errores»), va con sus lecturas, hechas con los mandos de [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) sobre
el mismo registro, acotando al arranque de las 20:32:19 (línea 79919) y, ya cerrado el proceso, hasta su
banner de salida (línea 86562). Cuando se escribió esta nota el proceso seguía vivo, así que cada cifra
llevaba la hora de su sonda y se quedaba corta: la primera pasada daba 220.539 tokens, la de cierre
222.943, y los rechazos fueron leyéndose 191 → 230 → **294 al cerrar**. Es la lección de la guarda: un
contador de proceso vivo no es un dato, es una instantánea.

- **Máximo vivo: 222.943 tokens** (línea 85335), por encima del techo con el que trabajó la era anterior
  (236.000) y dentro del límite del brazo (`--max-context 262.144`). El último request muestra el
  aprovechamiento funcionando: `222706 reused + 237 read in 929 ms`, y las generaciones de la sesión van a
  **62–76 tok/s** de decodificación (con especulación aceptada: 356 borradores aceptados en el tramo
  muestreado). La conversación que lo alcanzó se abrió a las **21:14:40** en este workspace, no con el
  arranque del motor: su último paso grande (22:23:36) tiene `cache.read = 222706` en la base de datos de
  OpenCode, que es exactamente el `reused` de esa línea del log.
- **Cero fallos en la sesión.** Buscados por nombre (`failed N tokens`, `disk index exceeded`,
  `indexed 0 entries`, `could not`, `prefill failed`, `request failed`, `abort`): **0 coincidencias**,
  repetido sobre la ventana ya cerrada (líneas 79919..86562). Las 7 líneas que contienen la palabra
  «error» son las verificaciones de arranque de la ventana K/V (`upload no error, sync no error`), es
  decir, lo contrario de un fallo. El proceso terminó con su banner de salida normal (`expert profile
  saved … (exit)`), no caído: el relanzamiento de las 22:35:06 lo pidió el usuario.
- **La guarda de RAM siguió diciendo que no hasta el final: 294 rechazos** en el proceso cerrado, con su
  banner de salida poco antes de las 22:35:06. Su
  propia curva, leída de principio a fin, va de `skipped 56200 tokens (need 1556 MiB)` a
  **`skipped 223192 tokens: … (need 3988 MiB)`**, con puntos intermedios en 94.163 → 2.109 MiB,
  150.833 → 2.935 MiB y 209.410 → 3.788 MiB. La pendiente medida en el tramo comparable (140.511 →
  209.738 tokens, 2.784 → 3.792 MiB) es de **15.268 bytes por token**; la de la sesión del 20-12 abierta
  a las 01:38:46, en el mismo tramo (140.017 → 188.676 tokens, 2.777 → 3.486 MiB), es de **15.279 bytes
  por token**. Difieren en un 0,07 %. Las cifras anteriores (~14,2 y ~15,1 KB/token) salieron de tramos
  que cruzaban la frontera entre dos procesos del mismo brazo: al acotar por `engine started` ambas caen
  en el mismo número, así que la corrección refuerza el resultado en vez de debilitarlo.
- **Lo que sí cuesta es arrancar de cero**: 9 prefijos en frío en la sesión, todos pequeños o medianos
  (530 → 93.134 tokens, de 1,3 s a 27,7 s). Ningún prefijo grande se quedó en frío porque aún cabía en
  la memoria del proceso; el coste del escenario peor (perder la conversación y re-procesarla) sigue
  estimado en unos 67 s a ~223k, con la regla **tokens ÷ 3.300** medida el 20-12, y va marcado como
  estimación trasladada, no como medida del día.
- **La máquina sigue en el límite de RAM, no de VRAM**: la última lectura de aquella nota daba **1,4 GiB
  disponibles** (`MemAvailable 1359496 kB`, antes 2,0 GiB) y el contador del kernel seguía en `oom_kill 4`
  (sin nuevos muertos). Al día siguiente de cerrar ese proceso y relanzar, la misma caja marcaba
  **3.463.704 kB libres** a las 22:50:48 con un solo engine en marcha (pid 619421) y `oom_kill 4` sin
  moverse: el gigas y medio que faltaba se había liberado al cerrar la conversación larga, tal como predice
  que lo que consume la ventana sea RAM del proceso.

Lectura honesta de la nota: a ~220k de contexto una sola conversación larga **funciona bien** (prefijo
reaprovechado, 62–76 tok/s) y el punto de rotura no es el contexto ni la GPU sino la RAM libre del
sistema, que decide qué entra al espejo en disco. Subir el techo sin dejar aire en la RAM cambia lo que
va al disco, no lo que se puede hablar. Y la advertencia de método se quedó corta cuando la escribimos: no
basta con acotar por línea de `engine started`, porque **esa línea acota un proceso, no una conversación**.
Los números de esta nota son del proceso **abierto a las 20:32:19**, y dentro de él la conversación grande
empezó a las 21:14:40; los de la sección anterior, del proceso de la noche del 20-12. En el mismo fichero,
separados solo por esa línea, un `grep` sin acotar mezcla las dos jornadas; y sin cruzar con la base de
datos de OpenCode, una cifra de 222.943 tokens queda huérfana de dueño.

### Balance del tramo

- Lo externo no se adopta por venir de fuera ni se rechaza por venir de fuera: se mide con la
  receta de producción y con la identidad auditada. Así ganamos **+19,45 % de chat** con un knob
  que ya existía y archivamos una guarda que en esta caja no tendría caso.
- Un subsistema propio también falla en uso real y se arregla con el mismo método: reproducir con
  el material real exportado, acotar la frontera, arreglar mínimo, verificar en dos niveles.
- Publicamos el control negativo: la exoneración del knob y la corrección de un «fallan siempre»
  que no aguantó payloads versionados.
- Dos límites quedan escritos: la atribución abierta del agotamiento de RAM del 21-12 y que la
  caché de byte-code corrupta de la librería estándar de Python (que tumbó el servidor sin tocar
  la GPU) es un fallo de la máquina, no del motor: quedó una herramienta de diagnóstico propio.

## Qwen4 al día con la receta completa (23-12, base v0.2.36 con geometría `q4_lite`): comprobación de mejora en la familia alternativa

La familia alternativa de la caja (Qwen4-35B-A3B UD-Q8_K_XL, ver A12) estaba quedando descolgada
de todo lo ganado en diciembre. La pregunta del usuario fue directa: «¿podemos aplicar a Qwen4 los
extras que hemos aplicado a IQ3_S?». La evaluación encontró primero un detalle que cambia el
alcance: **el arreglo propio del índice del espejo (A15) no estaba en su binario** — la sonda del
`mtime` del ejecutable daba una fecha anterior al commit del arreglo. Así que la pasada no fue solo
encender knobs: fue construir un árbol nuevo de la familia (`build-rocm103d-0236b-mmb-q4lite`,
geometría `q4_lite` sobre la base con el arreglo) y medir la receta vieja contra la nueva. Y una
lección de protocolo corregida en el momento: **la compilación también necesita la ventana
limpia** — el build corrió con la producción residente y enlazó durante horas en vez de minutos.

**Pareja de configuración** (brazos derivados del config vivo de Qwen4, ventana limpia, la
activación auditada por `/proc` y el diff de los configs de brazo publicado en la muestra): la
cara OFF es la receta anterior (árbol sin el arreglo, techo 131.072, sin knobs), la cara ON la
receta nueva (árbol `0236b`, 262.144, suelo 256, `STRATA_ROUTE_TAIL_SKIP=7` +
`STRATA_ADAPT_MID=1`). **No es una pareja de una sola variable**: sus Δ se leen como «receta vieja
contra receta nueva en esta familia», y atribuir la ganancia al tail-skip es una inferencia
apoyada en el A/B limpio del 21-12 en IQ3_S y en que ADAPT_MID no mueve velocidad según su
propio gate; aquí no está separada. Suite corta: lo comparable son solo los Δ pareados entre
estas dos caras. Muestra, auditoría y diff en
[benches/0.1.87/2026-12-23-q4-tailskip-qq/](benches/0.1.87/2026-12-23-q4-tailskip-qq/).

| métrica (run2 = válida) | OFF | ON | Δ run2 | Δ run1 |
|---|---|---|---|---|
| chat media de 9 (tok/s) | 93,68 | 99,73 | **+6,46 %** | +10,60 % |
| agente media (tok/s) | 104,83 | 108,39 | **+3,40 %** | +4,94 % |
| agente mediana de turnos (tok/s) | 104,45 | 109,40 | +4,74 % | +7,51 % |
| decode 4K (tok/s) | 88,0 | 92,9 | +5,57 % | +11,16 % |
| decode 16K (tok/s) | 108,9 | 100,1 | −8,05 % | +2,74 % |
| prefill 16K (tok/s) | 5.219 | 5.163 | −1,09 % | −0,96 % |
| borradores aceptados | 57,0 % | 58,4 % | +1,4 pt | +2,0 pt |

Avisos de lectura, como siempre: el signo de `16K_dec` **cambia entre pasadas** (+2,74 % frente a
−8,05 %) → se declara **no consistente**, igual que los predecibles del espacio de trabajo; el
prefill de 16K baja un ~1 % **en ambas pasadas** (coste pequeño y consistente, a vigilar).
La muestra de esta pareja **no sube a anuncio**: es la misma palanca ya anunciada (el +19,45 % del
tail-skip en IQ3_S) replicada en otra familia, y aquí la variable está mezclada con el cambio de árbol
y de techo.

**Control de calidad del solo knob en Qwen4** (mismo exe, REF `TAIL_SKIP=0` / RUN `=7`, set fijo
de 4.995 posiciones en 5 segmentos; `compare.txt` en `calidad/` de la muestra):

| segmento | top-1 | KL (REF‖RUN) | PPL RUN | PPL ref |
|---|---|---|---|---|
| code | 97,00 % | 0,0171 | 1,936 | 1,957 |
| docs | 90,69 % | 0,0365 | 8,628 | 8,632 |
| english | 87,79 % | 0,0617 | 5,610 | 5,512 |
| multilingual | 94,59 % | 0,0343 | 2,993 | 3,023 |
| agent | 87,09 % | 0,2590 | 31,49 | 29,76 |
| **todo** | **91,43 %** | **0,0817** (p99 1,619) | **6,154** | **6,090** |

El perfil es el mismo que el del precedente IQ3_S aceptado el 21-12 (top-1 90,05 %, KL medio
0,081): el desvío se concentra en el tráfico más ramificado (`agent`, KL 0,259) y el PPL global
sube un 1,05 %, dentro de lo despreciable. Con esta evidencia y cinco días de uso real en el otro
modelo, el usuario declaró el knob **adoptado como definitivo para toda la familia** (23-12): deja
de tratarse como experimental. El rollback previsto está en los backups `.pre-q4fix`; cambiar el
env descarta el kv-disk del brazo una vez.

**La serie de escala del espejo en disco, medida en uso real** (cuatro reinicios reales del brazo
Qwen4, registros `terminal/strata-qwen4-xlq8-vision.log` de la caja de trabajo con líneas citadas
en la memoria de la fuente): **25.494 tokens restaurados en 87,2 ms → 121.658 en 255,6 ms →
141.391 en 361,7 ms → 174.162 en 440,1 ms**: el coste del restore crece de forma lineal con el
tamaño, sin saltos. La generación se mantiene plana mientras: los prompts medidos entre 25k y
179k de contexto dan **84,5-117,8 tok/s con mediana ~95**, la misma banda a un cuarto que al 66 %
del techo. Lo que sí cambia (inferencia del registro, no medido a fondo): la **primera lectura**
sobre el KV restaurado procesa los tokens nuevos a 15,8-32,6 tok/s antes de la primera respuesta.

**El arreglo del índice, validado en la familia** (replayer en el árbol nuevo, puerto aparte con
producción arriba): extendido hasta `último prompt=153243` (cruza la frontera ~131k donde el
binario viejo fallaba), tras reinicio `persistent disk cache: indexed 8 entries,
12.818.817.320 bytes` y **cero** `exceeded reservation`. Queda pendiente de observación en esta
familia la reutilización efectiva en una sesión larga posterior (se leerá como línea `reused` en
el uso real).

## Experts en VRAM y presupuesto de adaptación (27-12, motor `0.1.93.2`)

Medidas observacionales del registro de producción y un A/B en ventana limpia; ninguna de estas
cifras es una serie publicada de banco, y la pareja A/B tiene sus muestras en la fuente, **no
publicadas aquí**.

- **Calentamiento:** desaparecido en producción — d0 **76,65 %** frente a **76,31 %** de media del
  resto (78 informes, 40,0 M lookups). Lo cerró la cadena del perfil aprendido (el serve sustituye
  la base por el perfil aprendido si encaja, `engines.py:999`, y el motor rellena el nivel entero
  desde él), no un cambio de ranking; una semilla derivada de prompts de OpenCode no aporta señal
  nueva.
- **Capacidad: zona plana** (pendiente observacional sobre 159 arranques del brazo con ≥15 informes
  y ≥200k lookups; confusores declarados: versión del motor y carga):

| nivel (runs) | acierto global h |
|---|---|
| 2.969 slots (Q6_PACKED ON) | 62–65 % |
| 3.959–3.976 (`=0`) | 75,20 % |
| 4.043–4.111 (`0.1.87.2`) | 79,40 % |
| 4.255–4.397 (`0.1.84.1`) | 73,20 % |

  Rodilla por debajo de ~3,5k slots y plana por encima de ~3,9k (16,1 % de los 24.576 pares):
  bajar `--vram-reserve-mib 1280` para ganar ~850 slots no se espera que mueva nada y esa reserva
  es el hueco de `strata-vision` → no se toca.
- **Coste de cada fallo** (21.990 ventanas del run vivo): **35,91 ms/ventana**, de los que **10,06
  ms = 28,0 %** son CPU calculando experts fuera de VRAM; reparto por layer-ventana: VRAM 22,71 ·
  CPU 4,87 · PCIe 0,92 (h por cómputo 79,7 %). Proyección **[I]** (lineal, no medición): h 85 % ⇒
  +7,9 % tok/s; h 90 % ⇒ +16,6 %.
- **A/B del presupuesto de adaptación** (`--adapt-every 1 --adapt-swaps 384` vs `every 2`/`192`,
  ventana limpia, ambos con `chunk=16384`, anillo 96, tabla 100500, 4.040 slots): acierto global
  77,25 % → 78,78 % (**+1,53 pp**), d0 69,72 % → 74,95 % (**+5,23 pp**); velocidad run2: **chat
  −2,89 % · 4K_dec −7,53 % · 16K_dec −10,40 % · 4K_prompt −1,42 % · 16K_prompt −4,52 % · agente
  −5,22 %** → no adoptar (ADR-U17, entrada en [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md)).

# HISTÓRICO — era 0.1.57.x (publicado hasta el 17-11)

Todo lo que sigue es la documentación de la era anterior, tal como se publicó. Es válido para
aquellos motores (línea local con base v0.1.45; los últimos sobre etiquetas oficiales hasta
v0.2.11 + CacheKV + IL-mmvq). **No comparar estas tablas con las de arriba.**

## Serie 23-10 → 25-10 (IQ3_XXS, contexto 98.304, wheels 7.10)

| Ejecución (etiqueta) | Motor | chat tok/s | 4K tok/s | 16K tok/s | Qué era |
|---|---|---|---|---|---|
| `-anclaje98` (23-10) | 0.1.48 | 74,6 | 1.957,7 | 2.409,4 | referencia del protocolo |
| `-iqpc0` (24-10) | 0.1.49 | **78,1** | 1.924,1 | 2.375,1 | control A/A del día del popcount |
| `-iqpc1` (24-10) | 0.1.49 | 76,9 | 1.926,2 | 2.384,3 | + `STRATA_IQ_POPCOUNT=1` → descartado |
| `-iq3-0150` (25-10) | **0.1.50** | 77,8 | **1.949,3** | **2.385,5** | motor oficial → **neutral, adoptado** |
| `-iqgather` (25-10) | 0.1.50 | 77,2 | 1.949,7 | 2.383,0 | + `STRATA_IQ_GATHER=1` → descartado |

Lecturas honestas:

- **No mezcles la columna "chat" entre días**: `-anclaje98` publica la mediana del
  script y `-iqpc0`/`-iq3-0150` publican la media de los 9 requests; restarlas tal cual
  da falsos +4 %. La comparación cuidada de ese cruce de días dio chat **+0,3 %**
  (y −1,7 % / −1,4 % en prefill), arrastrando además un cambio de flags de caché
  posterior al `-anclaje98`. Ese ancla solo sirve dentro de su propio día.
- Los dos A/B limpios (mismo día, misma config, una sola variable) son
  `-iqpc0` vs `-iqpc1` (24-10) y `-iq3-0150` vs `-iqgather` (25-10).
- 0.1.49 → 0.1.50 (comparando los controles de cada día, con la reserva de "días
  distintos"): chat −0,3 %, 4K +1,3 %, 16K +0,4 % → **neutral**, y por eso el motor
  oficial se quedó.
- Las muestras completas de `-iqpc0`, `-iq3-0150` e `-iqgather` están en
  [benches/0.1.57.x/muestras/](benches/0.1.57.x/muestras/) (cada una con su `results.json`).

## La ganancia de las tablas de ajuste (el 21-10, motor 0.1.47)

Comparativa publicada en el parche C2 (medida antes del protocolo en frío; los dos runs
usaron contexto distinto, 100.000 vs 105.000, por eso el "chat" sale mezclado y solo los
números de prefill son limpios):

| Métrica | sin tabla | con tabla (67 filas) |
|---|---|---|
| prefill 4K tok/s | 1.965,9 | **1.989,5 (+1,2 %)** |
| prefill 16K tok/s | 2.398,4 | **2.445,9 (+2,0 %)** |
| primer token (4K) | 2,065 s | 2,042 s |
| chat tok/s | 71,4 | 70,6 (mezclado con el contexto, achacar con cuidado) |

## Serie 27-10 → 29-10 (IQ3_XXS, contexto 131.072, wheels 7.10, config "ADR-017")

La config pasa a: contexto 131.072, `--spec-min-p 0.50`, reserva 1.536 MiB, `--kv int8`,
`--kv-resident 16384`, `STRATA_EXPDEC=0`, `STRATA_PLE_AUTO_RAM=0`, `STRATA_HIP_WMMA=1`.

| Ejecución (etiqueta) | Motor | chat tok/s | 4K tok/s | 16K tok/s | Qué era |
|---|---|---|---|---|---|
| `-0150-control` (27-10) | 0.1.50 | 79,1 | 2.002,4 | 2.789,8 | control de la config nueva |
| `-0152-new` (27-10) | 0.1.52 | 72,1 | — | — | defaults nuevos de gfx12 → **−8,8 % chat**, no adoptado |
| `-0152-026` (27-10) | 0.1.52 | 79,3 | — | — | `STRATA_DEFAULTS=026` → neutro |
| `-0152-kernelsoff` (27-10) | 0.1.52 | 77,7 | — | — | sin kernels nuevos |
| `0152-off-expdec` (27-10) | 0.1.52 | 79,4-82,1 | — | — | `STRATA_EXPDEC=0` → **+2,1 % chat, adoptado** |
| `-ctrl0152c` (29-10) | 0.1.52 | 78,1 / 78,1 | 1.988,4 | 2.778,1 | control del día |
| `-262k-a` / `-262k-b` (29-10) | 0.1.52 | 56,0 / 56,6 | 1.988 | 2.778 | contexto 262k + `--pcie-frac 0` + `--adapt-every 0` → **−28 % chat**, rollback |

## Serie 30-10 → 31-10 (runtime ROCm propio, tabla 100500)

El 30-10 el motor oficial corre sobre un runtime ROCm propio (10.1 y luego 10.3 nightly,
hipBLASLt 1.5.0) sin recompilar; el 31-10 llega el motor 0.1.55 con la ruta GDN chunked
en gfx12.

| Ejecución (etiqueta) | Motor | chat tok/s | 4K tok/s | 16K tok/s | Qué era |
|---|---|---|---|---|---|
| `-0154-plain` / `-b` (30-10) | 0.1.54 | 80,4 / 79,2 | 2.009,3 / 1.974,0 | 2.793,5 / 2.783,9 | wheels 7.10, control |
| `-0154-specp70-a/-b` (30-10) | 0.1.54 | −0,1 % / +2,4 % | plano | plano | `--spec-min-p 0.70` → neutro, se queda 0,50 |
| `-rocm10-100401` (30-10) | 0.1.54 | 83,3 | 1.919,0 | 2.763,1 | ROCm 10.1 + tabla 100401 |
| `-rocm103-100500` (30-10) | 0.1.54 | 83,2 | 1.961,6 | 2.805,1 | ROCm 10.3 + tabla 100500 → **adoptado** |
| `-0155-off-a/-b` (31-10) | 0.1.55 | 81,8 / 82,3 | 1.932,6 / 1.953,0 | 2.791,1 / 2.801,6 | GDN apagado (control del día) |
| `-0155-gdn-a/-b` (31-10) | 0.1.55 | 80,5 / 81,7 | **2.050,8 / 2.025,1** | **2.977,0 / 2.966,1** | `STRATA_GDN_CHUNKED=1` → **+6,1 %/+3,7 % 4K, +6,7 %/+5,9 % 16K, adoptado** |

De las filas del 31-10 hay muestra publicada (`off-0.1.55-control/`, `gdn-0.1.55-gdn/`,
corresponden a las ejecuciones `-b`); sus celdas de chat y prefill son **medias** (de los
9 requests y de las 3 pasadas). Las cuatro filas del 30-10 no tienen muestra publicada.

Lecturas:

- **GDN chunked gfx12** (motor 0.1.55) es la ganancia de prefill más grande de todas las
  medidas aquí, y viene de serie en A/B del mismo día: 4K **+6,1 %/+3,7 %**, 16K
  **+6,7 %/+5,9 %**, primer token −4 %/−6 %, chat −1,6 %/−0,7 % (dentro del ruido de
  ±1,5 % del motor) y agente sin cambio.
- El runtime ROCm propio (30-10) dio chat **+3,5 %** y agente **+2,5 %** con prefill casi
  igual (el +2,5 % no se deriva de la tabla de [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) §6,
  donde el agente va de 80,6 a 81,1: +0,6 %; queda como cifra adicional sin desglose
  publicado, porque estas ejecuciones no tienen muestra en `benches/0.1.57.x/muestras/`);
  el 10.1 pagaba −4,4 % en 4K y el 10.3 lo recuperó (+2,2 % de 4K sobre el 10.1).
  Ver [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) y la premisa gfx1201 desmentida en
  [HARDWARE.md](HARDWARE.md).
- `0155-off` cae dentro de la banda del control `-rocm103-100500` (−1,7 % de chat como
  peor caso): el motor nuevo no aporta ni cuesta por sí solo; lo que aporta es GDN.

## Serie 03-11 → 05-11 (0.1.56: drafter DFlash2; 0.1.57: anillo de prompt)

El 03-11, A/B en el mismo día del drafter **DFlash2** (pack `q4_0` dedicado,
`--draft-fallback none`, `--draft-conf 0.7`) contra el cabezal MTP de siempre. El 05-11,
con el motor **0.1.57** instalado, A/B del **anillo de preparación de prompt de gfx12**
(256/192/96 ranuras por defecto; control: `STRATA_GFX12_RING=0`). Las ejecuciones del 05-11 usan `strata_bench.py --long`,
que añade el prompt de 32K; las anteriores no son comparables en esa métrica. Muestras
completas en [benches/0.1.57.x/muestras/](benches/0.1.57.x/muestras/).

| Ejecución (etiqueta) | Motor | chat tok/s | 4K tok/s | 16K tok/s | Qué era |
|---|---|---|---|---|---|
| `-mtp-0156-control` (03-11) | 0.1.56 | 77,0 | 2.046,1 | 3.041,5 | cabezal MTP (control del A/B) |
| `-df2-0156-draft` (03-11) | 0.1.56 | **81,2** | 2.040,8 | 3.071,4 | `--draft dflash2` → **+5,5 % chat (mediana)**, 4K/16K planos, **adoptado** |
| `-ring0-0157` (05-11) | 0.1.57 | 79,3 | 2.098,0 | 3.099,6 | `STRATA_GFX12_RING=0` (control); 32K: 3.067,2 |
| `-anillo-0157` (05-11) | 0.1.57 | 82,2 | **2.322,6** | 3.098,8 | anillo por defecto de 0.1.57 (256/192/96) → **4K +10,7 %**, **adoptado**; 32K: 3.055,5 |

Lecturas:

- **DFlash2** sube la mediana de chat un +5,5 % pero con rangos anchos (69,4-126,2
  frente a 71,2-97,7 del control): la ganancia existe, y la varianza del
  borrador también. 4K y 16K quedan planos.
- El **anillo profundo** solo se nota en 4K (+10,7 %); en 16K y 32K queda dentro del
  ruido (±0,2 %). El primer token de 4K baja de 1,94 a 1,75 s; el de 32K se queda en
  ~10,5 s.

## Medida de producción y coste del KV en disco (14-11, con **IQ3_S**, contexto 94.000, chunk 16.384)

Producción: motor **0.1.57.90** con el parche CacheKV y sus dos flags de disco activas
(`--conversation-cache-dir`, `--conversation-cache-persist`), drafter **DFlash2**, sin visión,
ROCm 10.3 propio. El 14-11 se corrió la pareja que mide lo que cuesta llevar el KV en disco:
brazo con disco (idéntico a la producción) contra brazo sin disco, misma config salvo los
3 argumentos de disco, suite `--long` y `STRATA_GFX12_CHUNK=16` forzado. Los dos brazos
quedaron auditados: chunk 16.384, ring 96, cero fallos de carga. Números del run2 (el válido):

| Métrica | con disco (producción) | sin disco |
|---|---|---|
| chat tok/s (media de los 9) | 88,1 | **89,1** |
| chat tok/s (mediana) | 79,5 (72,2-112,4) | 79,8 (71,9-115,0) |
| borradores aceptados | 78,5 % | 77,4 % |
| prefill 4K tok/s · primer token | 2.499,5 · 1,63 s | 2.507,9 · 1,63 s |
| prefill 16K tok/s · primer token | 3.502,0 · 4,61 s | 3.499,7 · 4,62 s |
| prefill 32K tok/s · primer token | 3.463,3 · 9,29 s | 3.461,0 · 9,28 s |
| agente tok/s (media, 18 turnos) | 82,5 | **83,7** |
| agente tok/s (mediana, 18 turnos) | 79,6 | 82,0 |

Lectura: el disco cuesta alrededor de **un 1 % de chat en la media** (las medianas quedan
dentro del ruido) y en el agente entre un 1,4 % (media) y un 2,9 % (mediana), ambas sobre
los 18 turnos. El mecanismo se
ve en el log del brazo con disco: **79 escrituras de espejo de 120-140 ms** al cerrar cada
respuesta. El coste está en escribir el espejo, no en leer: el prefill y el acierto de expertos
quedan planos entre brazos (acierto de expertos 69,7 % en los dos). Y es una prima de seguro:
lo que cubre no aparece en un bench en frío, porque el bench no reinicia a mitad. Con las
flags activas, tras un arranque en frío el primer request deja de pagar el prefill de la
conversación: 894 ms de relectura desde disco frente a ~9 s de prefill en frío de un prompt
equivalente (medido con reinicio, no con `strata_bench.py`). Decisión del 14-11: **se mantiene
el disco**, con el coste medido y conocido. Muestras:
[benches/0.1.57.x/muestras/cachekv-0.1.57.90-disk-16384-iq3s/](benches/0.1.57.x/muestras/cachekv-0.1.57.90-disk-16384-iq3s/)
y [benches/0.1.57.x/muestras/cachekv-0.1.57.90-nodisk-16384-iq3s/](benches/0.1.57.x/muestras/cachekv-0.1.57.90-nodisk-16384-iq3s/).
Controles de la serie: `2026-11-14-1128-kvdisk-chunk16384-iq3-s` y
`2026-11-14-1138-nodisk-chunk16384-iq3-s`.

## Gate del motor 0.1.60 y barrido de `--draft-conf` (15-11)

**Motor 0.1.60 (el de v0.2.14/0.2.15): instalado y NO adoptado.** El brazo corrió con la copia
exacta del control sin disco del 14-11 (misma config, solo motor y librerías nuevos; chunk
16.384 auditado; suite `--long`). Frente a ese control, en el run2 válido (positivo = brazo
más lento): chat **+0,78 %**, 16K +1,37 %, 32K **+9,36 %**, agente **+5,28 %**. Estos
cuatro números son **medias** (chat: media de los 9 requests; 16K/32K: media de la
**decodificación** de esos requests en sus 3 pasadas; agente: media de los 18 turnos).
Por medianas la señal de 32K se invierte: la decodificación mediana del brazo es 63,9
frente a 63,4 del control —un 0,8 % **más rápido**—, y el +9,36 % lo fabrica la pasada 1
(51,1, con solo 5/11 borradores aceptados, frente a 62,5 del control). La «segunda
ejecución» donde se repetiría la señal no está entre las muestras publicadas.
El gate
pre-registrado de no-regresión falló por el agente y el 16K, y la señal más fuerte se repite
en las dos ejecuciones realizadas: decodificación a 32K entre −6,7 % y −9,4 %. A cambio, los
borradores aceptados subieron +1,0/+1,4 puntos y el resto quedó dentro del ruido. Vista la
dependencia del estadístico, la decisión de no adoptar se sostiene sobre el agente y el
16K; la señal de 32K requiere re-ejecutar 0.1.60 con dos brazos válidos antes de citarse.
La producción sigue en 0.1.57.90. Muestra: [benches/0.1.57.x/muestras/engine-0.1.60-iq3s/](benches/0.1.57.x/muestras/engine-0.1.60-iq3s/).

**`--draft-conf` 0,55 y 0,85: rechazados, se mantiene 0,7.** Pareja del 15-11 (23:28 y 23:33)
contra el mismo control sin disco (chunk 16.384 auditado; cada brazo difiere en una sola
variable). Run2 frente al control (positivo = más lento): 0,55 → chat **+1,85 %**, agente
+2,74 %, borradores 68,3 %; 0,85 → chat **+3,01 %**, agente +6,58 %, borradores 87,8 % (control
77,4 %). Los dos brazos fallan el gate; ambos prefills quedan neutros. Inferencia (etiquetada,
no medida): 0,7 está cerca del óptimo local. Muestras:
[benches/0.1.57.x/muestras/dconf055-0.1.57.90-iq3s/](benches/0.1.57.x/muestras/dconf055-0.1.57.90-iq3s/) y
[benches/0.1.57.x/muestras/dconf085-0.1.57.90-iq3s/](benches/0.1.57.x/muestras/dconf085-0.1.57.90-iq3s/). Una pareja previa de 23:13/23:20
quedó inválida: el motor del bench bajó el chunk a 8.192 porque la ventana de producción
ocupaba RAM. Regla que quedó de ahí: cerrar la ventana de producción antes de cada bench.

## Vocabulario de borradores nuevo y el lever `SPEC_ADAPT` (16-11)

**Vocab nuevo del drafter (español moderno), adoptado con atribución incompleta.** El
archivo `data/draft_vocab_es-modern.bin` (47.047 ids) sustituyó en la producción al vocabulario
en inglés del drafter. El control vigente de la serie es desde el 16-11 la ejecución
`2026-11-16-1502-ctrl-nuevo-vocab-chunk16384-iq3-s` (chunk 16.384 auditado, sin disco): chat media 87,6,
mediana 80,0, borradores aceptados 79,1 %. Frente al control anterior sin disco (14-11):
borradores **+1,7 puntos** (79,1 vs 77,4), pero chat −1,7 % y agente entre **−5,9 % y
−7,2 % según la ventana de turnos** (18 turnos: 78,5 frente a 83,7 = −6,2 %; agregado
n=15 del JSON: −7,2 %). Son días
distintos y todos los brazos del 16-11 comparten el vocab nuevo: **la atribución no es
separable** y la duda queda declarada. Muestra: [benches/0.1.57.x/muestras/vocab-es-nuevo-0.1.57.90-iq3s/](benches/0.1.57.x/muestras/vocab-es-nuevo-0.1.57.90-iq3s/).

**`STRATA_SPEC_ADAPT_EVERY`/`_WARM`: sin efecto, lever cerrado.** Dos parejas independientes
del mismo día (14:37/14:48 y 15:02/15:12) dieron signos invertidos entre pasadas del propio
bench (la pasada 1 marcaba el brazo más lento y la 2 más rápido, con magnitudes de 1-9 %):
firma de ruido, comparable al spread interno del control. Nada que llevar a la producción.
Muestra: [benches/0.1.57.x/muestras/specadapt-0.1.57.90-iq3s/](benches/0.1.57.x/muestras/specadapt-0.1.57.90-iq3s/).

**Regla de eras que quedó de este día:** la pareja de las 14:37/14:48 no alcanzó chunk 16.384
(el guard de RAM del motor lo bajó a 8.192 pese a la ventana cerrada: faltaban ~2,7 GiB
libres) y no es comparable con las ejecuciones de 16.384. Las muestras publicadas de
16-11 son las de la pareja re-lanzada a 16.384.

## Medida de producción anterior (12-11, con **IQ3_S**, contexto 94.000)

Motor **0.1.57.90** (v0.2.11 + el parche CacheKV del fork kinoyu, ver
[LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) §10) + `STRATA_GDN_CHUNKED=1` + `STRATA_EXPDEC=0` +
`STRATA_PREFILL_CPU_SHARE=0` + drafter **DFlash2**, **sin visión**, sobre ROCm 10.3 propio.
Números de la ejecución auditada `run2` de la pareja del 12-11 (muestra
`benches/0.1.57.x/muestras/cachekv-0.1.57-ctrl-iq3s/`; la otra columna es el brazo `.90`, y entre
ellas todas las diferencias están dentro del ruido — lo que aporta el parche es el
prefill tras reinicio, no el tok/s):

| Métrica | 0.1.57 oficial | 0.1.57.90 (producción) |
|---|---|---|
| chat tok/s (mediana de 9) | 78,0 (70,1-109,3) | 79,0 (74,6-110,1) |
| chat tok/s (media de los 9) | 86,6 | 88,2 |
| prefill 4K tok/s · primer token | 2.441,8 · 1,67 s | 2.437,8 · 1,67 s |
| prefill 16K tok/s · primer token | 3.457,1 · 4,67 s | 3.461,1 · 4,67 s |
| prefill 32K tok/s · primer token † | — | 3.161,1 · 10,17 s |
| agente tok/s (mediana, 15 turnos) | 86,8 | 88,0 |
| agente acierto de caché | 69,78 % | 69,74 % |

† El 32K no lo midió la pareja del 12-11 (no usó `--long`). Lo midió el 13-11 una ejecución
de banco en frío con `--long`, con la misma config de producción y la producción intacta
en otro puerto
([benches/0.1.57.x/muestras/long-0.1.57.90-iq3s/](benches/0.1.57.x/muestras/long-0.1.57.90-iq3s/): media
3.163,4, rango 3.156,7-3.172,5). Ojo con la comparación: en esa ejecución quedaban ~8,8 GiB
libres de RAM al arrancar (en la del 12-11, ~9,8) y el motor bajó solo el tamaño de chunk
de prompt de 16.384 a 8.192; en ese mismo run el 16K dio 3.220 tok/s, un 7 % por debajo
del valor de la tabla. El 32K hay que leerlo como **cota baja** en esas condiciones de
memoria. Aun así supera en ~3,4 % al 3.055,5 de la config anterior con IQ3_XXS y anillo
profundo (05-11). El resto de métricas de esa ejecución cuadra con la tabla: chat 88,4 de
media y 80,3 en la mediana, acierto del agente 69,74 %; la decodificación por turno del
agente salió más baja (79,6 de mediana frente a 88,0), pero es la métrica más ruidosa de
todas (depende de cuántos borradores acepta el drafter en cada turno) y no la usamos para
nada.

Y la consecuencia práctica, comprobada el 14-11 a las 09:35: la producción se había
relanzado a las 09:22 y llevaba ~13 min con **3,3 GiB disponibles** y 53 GB de RSS. Con tan poca RAM libre al arrancar,
lo esperable es que el motor también le haya bajado el chunk de prompt. El endpoint no
expone ese estado (solo `/health` y `/v1/models`), así que lo dejamos como sospecha sin
afirmar: para confirmarlo habría que relanzar la producción con más RAM libre o mirar el
log de esa sesión.

Con las dos flags del CacheKV
activas, el primer request tras un arranque en frío deja de pagar el prefill de la
conversación: `41612 reused + 36 read en 894 ms` frente a los ~9 s de prefill frío de un
prompt equivalente (medido con reinicio, no con `strata_bench.py`).

## Medida de producción anterior (05-11, con IQ3_XXS, contexto 131.072)

Motor **0.1.57** + `STRATA_GDN_CHUNKED=1` + `STRATA_EXPDEC=0` + drafter **DFlash2** sobre
ROCm 10.3 propio (medias de `-anillo-0157`, con `--long`): chat **82,2** tok/s (rango
74,7-125,3), prefill **2.322,6** (4K), **3.098,8** (16K) y **3.055,5** (32K), primer
token **1,75 s / 5,21 s / 10,52 s**.

Nota: desde el 12-11 la producción es **IQ3_S** (ver la sección anterior). Las medidas de
las secciones de series corresponden a **IQ3_XXS**; la única excepción son las dos ejecuciones
del 12-11, sobre IQ3_S con contexto 94.000. La medida informal del 26-10 (sobre
**IQ3_XXS**, con la config de entonces; unos días antes de que IQ3_S entrara en
producción; ~+17 % en 16K) quedó desfasada: ver [PASOS.md](PASOS.md).
La flag `STRATA_SELECT_WMMA=1` que la acompañaba sigue activa en las dos configs de
producción como decisión anterior a esa evidencia: el A/B formal nunca se hizo.

El estado anterior (31-10, motor 0.1.55): chat 80,5-81,7, prefill 2.025-2.051 (4K) y
2.966-2.977 (16K), primer token 1,98-2,01 s / 5,42-5,46 s; medida puntual del servidor
real (no del bench) aquel día: respuesta completa en ~1,2 s para un prompt corto.
