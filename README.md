# Strata en una RX 9070 XT (Linux): notas de una caja real

Esto **no es un fork ni un parche oficial**: son las notas de lo que hicimos funcionar (y
lo que no) para montar [Strata](https://github.com/Niko1221/Strata) en un PC de casa con
gráfica AMD **Radeon RX 9070 XT** y Linux. Si tienes una tarjeta RDNA 4 o una RDNA 3.5,
seguramente te sirva tal cual: el caso raro de esta caja (la tarjeta se reporta con el
nombre de arquitectura "hermana") es más común de lo que parece.

Todos los números son **medidos en esta caja**, con la fecha y la versión del motor que
los produjo. Donde no hay medida, lo decimos.

### Si llegas nuevo

Empieza por [COMO-EMPEZO-ESTO.md](COMO-EMPEZO-ESTO.md): el relato de esta caja en lenguaje llano, con sus cuentas
y sus fracasos. Si vienes a por números, lee antes [COMO-LEER-UNA-TABLA.md](COMO-LEER-UNA-TABLA.md)
que ninguna tabla. Las palabras que aquí significan algo concreto están en
[GLOSARIO.md](GLOSARIO.md); el mapa de las piezas y dónde toca cada mejora, en
[ARQUITECTURA.md](ARQUITECTURA.md); lo que se puede copiar a tu propia caja, en
[GUIA-RAPIDA.md](GUIA-RAPIDA.md). Y la experiencia del usuario, en su propia voz, en
[NOTAS.md](NOTAS.md).

## Lo que destaca de esta caja: tres anuncios, cada uno con sus hechos

### 1 · El techo casi no se paga. Lo que se paga es la RAM

> # **262.144**
> ### tokens de contexto admitido, en una caja con 64 GB de RAM y una RX 9070 XT
>
> | lo que lo sostiene | la cifra |
> |---|---|
> | conversación real atendida con ese techo | **222.943 tokens** (máximo vivo, 21-12) |
> | el límite de verdad | la guarda de RAM: **294 rechazos** al cerrarse el proceso, con una pendiente de **15.279 bytes por token** |
> | si el espejo en disco no está | relectura en frío ≈ **tokens ÷ 3.300**: 221.955 tokens en **66,9 s** |
>
> *El anuncio sin su letra pequeña: subir el techo no cuesta nada; lo que cuesta es la RAM y la
> relectura en frío. La escalera de techos y sus horas, en
> [RESULTADOS.md](RESULTADOS.md) (21-12).*

### 2 · De reescribir 1,9 GB cada turno a apuntar la jornada

> # **10–35 ms**
> ### lo que cuesta guardar un turno de una conversación de más de 100.000 tokens
>
> | antes | después |
> |---|---|
> | ~1,9 GB reescritos por turno | **167 escrituras de 10 a 35 ms** en una jornada |
> | reiniciar y releer todo | **114.693 tokens restaurados en 775,5 ms** |
> | — | dos deltas grandes rechazados por el tope de diseño: la escritura completa compacta la cadena en **2,1 GB** |
>
> *Letra pequeña: es trabajo nuestro y está medido en **uso real, no en banco**; no tiene un A/B
> de velocidad frente a no tenerlo. Ficha:
> [benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/](benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/).*

### 3 · Un 19 % con una línea de entorno, medido antes de ponerlo

> # **+19,45 %**
> ### en escritura tipo chat: de 75,41 a 90,08 tokens/s
>
> | además de ese titular | resultado |
> |---|---|
> | tareas de agente | 72,62 → 83,33 tokens/s (**+14,75 %**) |
> | decodificación en 4K / 16K | +7,68 % / +6,04 %, con primer token **sin empeoramiento** |
> | el control previo a adoptarlo | perplejidad **4,086 con el knob frente a 4,135 sin él**; acierto top-1 90,05 %, KL medio 0,081 |
>
> *Letra pequeña: el knob lo trae el propio motor y la pista de un tercero; lo nuestro fue medirlo.
> Un control de distribuciones no es una comparación de respuestas generadas: esa cuenta sigue
> abierta. Pareja del 21-12, motor `0.1.87.1`, run2 válido, con una sola variable cambiada:
> [benches/0.1.87/2026-12-21-tailskip-iq3-s/](benches/0.1.87/2026-12-21-tailskip-iq3-s/).*

### Lo que no sacamos como anuncio

**93,0 tokens/s** con la configuración completa de producción es una medida real del 22-12, pero es
n=2 con suite corta y su ganancia no está atribuida entre el vector de control y la vía de visión.
Como titular se leería como una promesa; como fila de tabla, con sus Δ pareados, sirve
([RESULTADOS.md](RESULTADOS.md) 22-12).

La caja cambió de base el 18-11: pasamos de una línea local (motores `0.1.57.x`) a un clon
anclado a los tags oficiales, primero v0.2.16 (motores `0.1.62.9x`) y luego siguiendo a
upstream rebase tras rebase hasta v0.2.36 (hoy motor `0.1.87.2`, adoptado el día que salió cada
base; la última, el 20-12).
Este README abre con la
**era actual**; debajo queda como **Histórico** todo lo publicado hasta el 17-11 sobre la
era anterior, sin reescribir. El porqué del corte y qué se llevó al clon nuevo:
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md); la crónica del tramo 22-11 → 14-12, en su capítulo
de [HISTORIA.md](HISTORIA.md).

## Qué produce hoy esta caja (era actual)

La producción de esta caja es **Qwen3.8-Flash-Next en IQ3_S** (83,6 GB en disco) con el
motor propio **`0.1.87.2`** —base tag v0.2.36 + nuestra serie re-plantada: journal KV propio
F1–F6 + escritor asíncrono de caché en disco + variante mmB de IL-mmvq + **nuestro arreglo del
índice del espejo** (ver [patches/era-actual/](patches/era-actual/)), compilado con el SDK ROCm
10.3—, servido en la red local. Los configs reales alineados están en
[configs/0.1.87.2/](configs/0.1.87.2/); las eras anteriores (`0.1.85.1`, `0.1.84.1`) quedan
documentadas en sus carpetas. El brazo en producción al documentarse esta era usa **contexto
262.144** con vector de control, la **ventana K/V elástica** encendida en todos los brazos IQ3_S
(con ella **se paga por uso, no por techo** — ver [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A13) y
el knob `STRATA_ROUTE_TAIL_SKIP=7`, que dio **+19,45 % en chat** (A/B con su gate de calidad en
[benches/0.1.87/](benches/0.1.87/), ver [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A14); como
familia alternativa sirve también **Qwen4-35B-A3B UD-Q8_K_XL** con visión (motor principal,
geometría q4_lite, drafter DFlash2 w4); el usuario elige el brazo en cada arranque.

La ejecución auditada **más cercana a la configuración actual** es la pareja del 21-12 del knob
externo (motor `0.1.87.1`, ver [benches/0.1.87/](benches/0.1.87/)): los dos brazos llevaban los
mismos argumentos y entorno del engine que el brazo de producción —mismo pack, mismo vector de
control, `--spec 5` con 16.384 celdas K/V residentes, mismo suelo de RAM libre— y solo se
diferenciaban en el techo del banco (200.000 frente a 262.144), el fichero del perfil de expertos,
el directorio del espejo y que el banco no usa el lector de visión del servidor; el muestreo es el
de la herramienta de banco, no el de un cliente. En esa pareja **chat 90,08 tok/s y agente 83,33
tok/s** con el knob puesto (run2 válido; medias de `audit-bench.py`). La ejecución auditada con la
configuración de producción completa (con visión y vector de control; sigue sin haber una con
cliente real) llegó el mismo 22-12: ver más abajo y en
[benches/0.1.87/2026-12-22-audvision-iq3-s/](benches/0.1.87/2026-12-22-audvision-iq3-s/). Lo más
cerca de un cliente real sigue siendo la **medida observacional del 20-12** —uso real a 228k de conversación
viva, no banco en frío—, publicada con su método y sus avisos en la entrada del 20-12 de
[RESULTADOS.md](RESULTADOS.md).

Las cifras auditadas de esta era están en [RESULTADOS.md](RESULTADOS.md). Desde el 22-12 hay una
**pasada de referencia con la configuración actual** (motor `0.1.87.2`, los mismos argumentos y
entorno del brazo de producción menos visión y vector de control, chunk 16.384; muestra en
[benches/0.1.87/2026-12-22-ref872-iq3-s/](benches/0.1.87/2026-12-22-ref872-iq3-s/)):

| Métrica | Valor (medida 22-12, `0.1.87.2`, configuración de producción sin visión ni vector de control) |
|---|---|
| Escritura tipo chat | **88,6 tokens/s** (media de los 9 requests; mediana 82,8; rango 78,6-110,1) |
| Relectura de un texto de 4.000 tokens | **2.372 tokens/s** (primer token en ~1,75 s) |
| Relectura de 16.000 tokens | **3.322 tokens/s** (primer token en ~4,9 s) |
| Relectura de 32.000 tokens | **3.302 tokens/s** (primer token en ~9,7 s) |
| Contexto máximo | 262.144 tokens en IQ3_S |
| Tareas de agente | **86,6 tokens/s** de media (mediana de turnos 86,1; acierto de caché de expertos 71,5 %) |
| Reinicio o corte del motor | El cliente reenvía la conversación y el motor la relee en frío en segundos (coste medido: ≈ tokens ÷ 3.300 — 169.414 tokens en 50,2 s tras un reinicio real del 20-12); con el espejo en disco activo el relevo es directo: **152.351 tokens restaurados en 929,5 ms** (reinicio real del 21-12) |

Y la misma medición **con la configuración completa tal cual la lleva la producción** — el config
real con `--vision`, el lector de imágenes en CPU y el vector de control —: es una pareja A/B de
una sola variable (el mismo config sin visión ni cvec, lector presente en ambos brazos), n=2 por
brazo, orden alternado; muestra en
[benches/0.1.87/2026-12-22-audvision-iq3-s/](benches/0.1.87/2026-12-22-audvision-iq3-s/)):

| Métrica | Valor (medida 22-12, `0.1.87.2`, configuración completa: visión + lector CPU + vector de control) | Δ sobre la tabla de arriba (suite corta vs larga: no directamente comparable) |
|---|---|---|
| Escritura tipo chat | **93,0 tokens/s** (media de los 9 requests; dos ejecuciones válidas 93,03 / 92,89) | **+2,6 % / +2,7 % en el A/B pareado** (señal consistente 2/2; borradores aceptados +3,2/+3,6 puntos) |
| Tareas de agente | **83,8–85,0 tokens/s** de media (n=18; mediana de turnos 86,5 / 86,5) | **−4,6 % / −4,5 % en el A/B pareado** (consistente 2/2, causa no dirimida) |
| Relectura de un texto de 4.000 tokens | 2.347–2.369 tokens/s (primer token en ~1,8 s) | plano (−1,9 % / −1,1 %) |
| Relectura de 16.000 tokens | 3.313–3.422 tokens/s (primer token en ~5,2 s) | plano (−3,1 % / +0,9 %) |
| Decodificación sobre contexto de 4.000 tokens | 64,5–67,6 tokens/s | **−6,9 % / −7,1 %** (consistente 2/2, causa no dirimida) |
| Decodificación sobre contexto de 16.000 tokens | 71,4–72,5 tokens/s | signo cambiante (+7,0 % / −6,6 %): sin señal |
| Coste de VRAM de la visión | **cero en esta configuración**: caché de expertos idéntica (4.072 slots en los cuatro brazos) porque el lector corre en CPU | — |

Los valores son las cifras del `run2` válido que publica `audit-bench.py` sobre las cuatro
ejecuciones (`audit-audvision.txt`); donde hay dos números es porque las dos ejecuciones del brazo
difieren, y cada Δ es el de una pareja (orden alternado with→no / no→with). La suite de esta
pareja es la corta, por eso sus relecturas no son directamente comparables con las de la tabla de
arriba (suite larga): lo comparable es el Δ del A/B. Dos lecturas: la atribución entre el vector de
control y la vía de visión **no está dirimida** (haría falta un tercer brazo `--vision` sin cvec,
no corrido), y no hay decisión de cambio: la producción sigue con su configuración, ahora con su
rendimiento auditado. La tabla anterior sigue siendo la comparable con la serie histórica del repo;
esta dice lo que rinde por encima la configuración real (~93 de chat).

Dos avisos de comparabilidad: la columna anterior del banco (la pareja del 14-12, motor `0.1.80`
vs `0.1.77`) seguía marcada como **configuración de validación** porque usaba el pack de borrador
antiguo (`dflash2.q4_0.pack`) y un drafter distinto; la pasada del 22-12 usa el motor y el drafter
actuales (MTP) con los knobs adoptados. Y una corrección: donde esas notas decían que «la
producción usa temperature 0,7» en el banco, no era exacto — **la herramienta de banco fija
temperature 0 en todas sus muestras desde siempre**; el muestreo 0,7 es del uso con clientes, y
todas las tablas de este repo miden a temperature 0. La fila y la tabla anteriores son esa
ejecución auditada con visión y vector de control (la configuración completa tal cual la lleva la
producción): pareja A/B con el lector de imágenes presente en ambos brazos, muestras y detalle en
[benches/0.1.87/2026-12-22-audvision-iq3-s/](benches/0.1.87/2026-12-22-audvision-iq3-s/) y en
RESULTADOS.

Motor `0.1.80`, valores del run2 válido que publica el README de la serie ([benches/0.1.65-0.1.80/](benches/0.1.65-0.1.80/)) — medias
reportadas por `audit-bench.py` — (instantánea histórica, ya no es el estado del arte):

| Métrica | Valor (medida 14-12, configuración de validación) |
|---|---|
| Escritura tipo chat | **79,2 tokens/s** (media de los 9 requests; borradores aceptados 73,6 %) |
| Relectura de un texto de 4.000 tokens | **2.564 tokens/s** (primer token en ~1,6 s) |
| Relectura de 16.000 tokens | **3.575 tokens/s** (primer token en ~4,5 s) |
| Relectura de 32.000 tokens | **3.568 tokens/s** (primer token en ~9,1 s) |
| Contexto máximo | 94.000 tokens en IQ3_S (el techo actual es 262.144; esta fila describe la instantánea del 14-12) |
| Reinicio o corte del motor | El cliente reenvía la conversación y el motor la relee en frío en segundos (71.577 tokens en 21,6 s, incidente real del 14-12); la caché en disco (`--conversation-cache-persist` + `STRATA_DISK_CACHE_ASYNC`) da el relevo desde el request siguiente |

Desde el motor `0.1.67` (24-11, +7,3 % en 4K sobre su control) los siguientes saltos de
versión midieron **plano**: esta caja no ha vuelto a ganar velocidad, y las últimas
promociones se justifican por mantenimiento. Es un resultado honesto y lo decimos tal cual.
La única ganancia de velocidad del tramo final (15–18/12) es para el brazo alternativo Qwen4:
el drafter DFlash2 w4 le dio **+3,8 % en chat**; IQ3_S sigue plano.

Lo que hizo posible esta caja no desapareció con el corte: la ruta GDN chunked, el drafter
DFlash2 y el anillo de prompt vienen ahora **dentro de la base oficial**; CacheKV e IL-mmvq
los portamos nosotros sobre v0.2.16. Las ganancias originales están medidas en su día, en la
era anterior, con sus tablas abajo y en [RESULTADOS.md](RESULTADOS.md).

## Estado actual (21-12-2026)

Motor **propio `0.1.87.2`** = tag oficial v0.2.36 + nuestra serie re-plantada (journal KV propio
F1–F6, escritor asíncrono con ajuste ADR-U10, IL-mmvq variante mmB, guards y stamp local, **más el
arreglo del índice del espejo en disco**; los dos diffs publicados en
[patches/era-actual/](patches/era-actual/)), SDK ROCm 10.3. El rebase sobre v0.2.36 no dio ni un
conflicto y los gates quedaron verdes (ctest con los 5 fallos conocidos del baseline sobre 439;
suite del servidor 3.199 OK / 0 defectos). Como vueltas atrás instaladas: `0.1.87.1`, `0.1.85.1`,
`0.1.84.1` y `0.1.83.1`. En uso dos familias, a elección del usuario: **IQ3_S** —el brazo en uso
lleva contexto **262.144**, ventana K/V elástica, `STRATA_ADAPT_MID=1`, journal KV + escritor
asíncrono, vector de control y el knob `STRATA_ROUTE_TAIL_SKIP=7` adoptado tras su A/B y su gate de
calidad— y **Qwen4-35B-A3B UD-Q8_K_XL con visión** (geometría q4_lite, drafter DFlash2 w4). Lo
medido en esta era: el A/B del knob (**chat +19,45 %**, agente +14,75 %, sin regresión) con su
muestra y su gate de calidad, el control negativo que exoneró al knob de otro fenómeno, la guarda de
lectura **archivada** por no tener caso en esta caja y el arreglo del índice del espejo (de 102
fallos a 0 en la ejecución de verificación). El agotamiento de RAM del 21-12 con siete sesiones
concurrentes queda documentado **sin atribución cerrada**. El trabajo vive en `~/Strata-upstream`,
rama `local/up14-rebase-0236`. Lo abierto: la lista de deseos del capítulo 13 de
[HISTORIA.md](HISTORIA.md) (la capa caliente estática de expertos), seguir #879 (sin arreglo
oficial) y decidir qué hacer si se repite la presión de RAM. Y decidir la siguiente base: al cerrar
estas notas existía **`v0.2.37` (motor `0.1.89`, publicado el 21-12 a las 17:24, incluye el hotfix
`v0.2.36.1`)** — 11 commits sobre nuestra base, sin re-plantar todavía; la sonda y su contenido, en
[PASOS.md](PASOS.md).

**Actualizado el 22-12 con la sonda de las bases nuevas:** la escalera oficial llegó hasta
**`v0.2.38` (motor `0.1.90`)** — linaje lineal `.36 → .36.1 → .37 → .38`, verificado con
`merge-base --is-ancestor`. Aclaramos lo que decíamos arriba: `.36.1` no es ancestro de nuestra
rama, pero **sí lo es de `.37` y `.38`**, así que las tres quedan absorbidas y la candidata única
es `.38`. **Decidido por el usuario (22-12): no se avanza.** El beneficio medido hoy para IQ3_S es
cero, y una reconstrucción en seco sobre esas bases se detiene en el commit 2/262 de nuestra serie
con tres conflictos gordos. Ningún parche nuestro fue absorbido: el journal KV y el interruptor de
ruteo seguirían siendo nuestros hasta la `.38`, y #879 sigue sin arreglo (los tres negativos, con su
mando, en el sexto addendum de [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md)).

### Estado a 20-12 (publicado el 20-12)

Motor **propio `0.1.85.1`** = tag oficial v0.2.35 + nuestra serie re-plantada (journal KV
propio F1–F6, escritor asíncrono con ajuste ADR-U10, IL-mmvq variante mmB, guards y stamp
local; los dos diffs publicados en [patches/era-actual/](patches/era-actual/)), SDK ROCm
10.3. La adopción fue el día del lanzamiento: gates completos verdes y un A/B de era contra
`0.1.84.1` **sin regresión** (decisión del usuario: sin más mediciones). Como vueltas atrás
instaladas: `0.1.84.1`, `0.1.83.1` y `0.1.81.1`. En uso dos familias, a elección del
usuario: **IQ3_S** —el brazo en uso lleva contexto **236.000**, y todos los brazos IQ3_S
funcionan con la **ventana K/V elástica** (sin reserva fija de K/V), el calentamiento del
expert-cache `STRATA_ADAPT_MID=1`, journal KV + escritor asíncrono y vector de control— y
**Qwen4-35B-A3B UD-Q8_K_XL con visión** (geometría q4_lite, drafter DFlash2 w4). La primera
medida observacional a 228k de conversación viva (1 sola generación lenta en 262 —0,38 %—,
coste en frío ≈ tokens ÷ 3.300) está en [RESULTADOS.md](RESULTADOS.md). El trabajo vive en
`~/Strata-upstream`, rama de la era re-baseada sobre el tag v0.2.35.

### Estado a 18-12 (publicado el 18-12, noche)

Motor **propio `0.1.84.1`** = tag oficial v0.2.34 + nuestra serie re-plantada (journal KV
propio F1–F6, escritor asíncrono de caché en disco con ajuste ADR-U10, IL-mmvq variante
mmB, guards y stamp local; ver [patches/era-actual/](patches/era-actual/)), SDK ROCm 10.3.
El A/B de cierre de era (`0.1.84.1` vs `0.1.83.2`, con configuración de producción) quedó
**sin regresión** y el motor se adoptó con los gates completos en verde. Como vueltas atrás
instaladas: `0.1.83.1` y `0.1.81.1`. En uso dos familias, a elección del usuario en cada
arranque: **IQ3_S** (caché de conversación en disco con escritor asíncrono y journal KV
activo en los siete brazos, vector de control, contexto hasta 131.072) y **Qwen4-35B-A3B
UD-Q8_K_XL con visión** (motor principal con geometría q4_lite, drafter DFlash2 w4
adoptado el 17-12, contexto >64k verificado en vivo). El trabajo vive en
`~/Strata-upstream`, rama de la era re-baseada sobre el tag v0.2.34. El journal KV propio,
nacido en rama aparte, quedó promovido a motor instalado el 18-12 por la noche. La
siguiente base oficial aún no existe: la decisión abierta es esperar a v0.2.35+ (ADR-U12).

## Por dónde empezar

1. [COMO-EMPEZO-ESTO.md](COMO-EMPEZO-ESTO.md) — el relato de la caja, en lenguaje llano: cómo empezó, qué
   falló, qué quedó en marcha. Si llegas ahora, empieza aquí. Después,
   [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md) — el corte entre las dos eras: por qué, qué se llevó,
   qué está medido en cada una.
2. [HARDWARE.md](HARDWARE.md) — qué PC es este y la rareza de la arquitectura gfx1200/gfx1201.
3. [PASOS.md](PASOS.md) — la cronología, con su bloque histórico debajo.
4. [RESULTADOS.md](RESULTADOS.md) — las tablas de rendimiento y cómo medimos (para que
   puedas comparar tus propios números con los nuestros). **No comparar cifras entre eras.**
   Si usas OpenCode y quieres correr estos benches tú mismo sin contaminar la medida, el
   protocolo como skill lista para instalar: [skills/bench-limpio.md](skills/bench-limpio.md).
5. [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) y [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md) —
   el resultado de cada experimento, positivos y negativos. Y si te interesa dónde está la
   línea entre lo nuestro y lo que el mundo hace desde hace tiempo (con las fuentes de cada
   lado): [LO-PROPIO.md](LO-PROPIO.md).
6. [patches/](patches/) — separados por era: los propios de la época 0.1.57.x y los de la
   actual, con las generaciones completas (las divergencias sobre v0.2.16, las 4 sobre
   v0.2.31, y las series acumuladas sobre v0.2.33 —con el journal KV propio fase a fase—,
   v0.2.34, v0.2.35 y v0.2.36).
7. [configs/](configs/) y [scripts/](scripts/) — la configuración real y los scripts, en
   subcarpetas por versión.
8. [benches/](benches/) — 19 ejecuciones de la era anterior y 28 de la actual (más una serie de
   sondas de copia larga con payloads versionados), para que audites las tablas.
9. [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) — cómo se leen las **cifras observacionales** (las que no
   salen de un banco) directamente en el registro de tu motor: los mandos exactos de cada lectura y los
   tres modos de leerla mal. Empieza aquí si quieres comprobar las cifras del 20-12 y del 21-12 en tu
   propia máquina.
10. [CREDITOS.md](CREDITOS.md) — de dónde viene cada pieza (incluidas las pistas ajenas que acabaron
    medidas aquí, y lo que es trabajo propio).
11. [GLOSARIO.md](GLOSARIO.md) y [ARQUITECTURA.md](ARQUITECTURA.md) — las palabras que aquí significan
    algo concreto, y el mapa de por dónde pasa un token con cada mejora en su sitio.
12. [COMO-LEER-UNA-TABLA.md](COMO-LEER-UNA-TABLA.md) — las varas de medida y los cinco modos de leer
    mal una fila. [GUIA-RAPIDA.md](GUIA-RAPIDA.md) — qué copiar de aquí para intentarlo en tu caja.
    [GUIA-DE-ESTILO.md](GUIA-DE-ESTILO.md) — la regla de formato de estos documentos.

### Estado a 15-12 (publicado el 15-12)

Motor **propio `0.1.80.1-linux-x86_64-hip-local`** = tag oficial v0.2.31 + nuestros 4
parches actuales (ver [patches/era-actual/](patches/era-actual/)), SDK ROCm 10.3. Como
vueltas atrás instaladas: `0.1.80`, `0.1.77` y `0.1.74.2`. Sirve IQ3_S con visión
(`strata-vision` + mmproj Q8_0) en la red local, contexto 94.000, KV int8 con
16.384 residentes y caché de conversación en disco persistente con el escritor asíncrono
(`STRATA_DISK_CACHE_ASYNC=1`), drafter DFlash2 con pack `strata1.q4_0-selq4`, y vector de
control de velocidad (`experimental-speed-projection`, capa 4–44) activo. Flags de siempre:
`STRATA_GDN_CHUNKED=1`, `STRATA_EXPDEC=0`, más `STRATA_ROUTE_WIN=1` (efecto en este modelo
sin verificar, posible no-op). El trabajo vive en `~/Strata-upstream`, rama re-baseada
`local/up8-rebase-0231` sobre el tag v0.2.31.

### Estado a 20-11 (publicado el 20-11)

Motor **propio `0.1.62.91`** = tag oficial v0.2.16 + commit propio `4a7d49cb9` (CacheKV del
fork kinoyu-ai + IL-mmvq portado a HIP + 5 parches propios, ver [patches/era-actual/](patches/era-actual/)),
compilado con el SDK ROCm 10.3 del bundle. Está instalado como vuelta atrás el `0.1.62.90`
(mismo commit, ROCm apt 7.2.1). Flags de siempre: `STRATA_GDN_CHUNKED=1`, `STRATA_EXPDEC=0`,
`STRATA_PLE_AUTO_RAM=0`, `STRATA_PREFILL_CPU_SHARE=0`, `STRATA_HC_Q8=0`, KV en int8 con
16.384 residentes, anillo de prompt, CacheKV en disco, drafter **DFlash2** con el pack nuevo
`strata1.q4_0-selq4`. Modelo **IQ3_S** en producción (contexto 94.000, sin visión, servido
en la red local), **IQ3_XXS** como alternativa. El trabajo vive en un clon nuevo anclado a
v0.2.16 (`~/Strata-upstream`); el checkout anterior sigue en su sitio con su historia, sin
tocar. Comparten datos y carpeta de motores; no comparten benches ni configs.

---

# HISTÓRICO — era 0.1.57.x (publicado hasta el 17-11)

Todo lo que sigue es la portada tal como estaba el 16-11, para la era anterior. Es válido
para aquellos motores; su descripción del proyecto (clon v0.1.45 con serve y documentación
espejo de los tags oficiales) quedó sustituida por la del bloque de arriba.

## Qué consiguió esta caja

La producción de esta caja es hoy **Qwen3.8-Flash-Next en IQ3_S** (83,6 GB en disco), con
**IQ3_XXS** (75,8 GB) como alternativa para contexto más largo; las dos configs están en
[configs/0.1.57.90/](configs/0.1.57.90/). Los números siguientes están medidos en **IQ3_S** con el motor
**0.1.57.90** (la etiqueta v0.2.11 + un parche de un fork ajeno, ver
[LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) §10), 16 GiB de VRAM y ~60 GB de RAM, sobre un
runtime **ROCm 10.3 propio** (ver más abajo). Es la ejecución auditada `run2` del brazo de
producción con disco del 14-11 (`benches/0.1.57.x/muestras/cachekv-0.1.57.90-disk-16384-iq3s/`, con su
control sin disco del mismo día al lado); el control vigente del 16-11 y las series completas
están en [RESULTADOS.md](RESULTADOS.md):

| Métrica | Valor |
|---|---|
| Escritura tipo chat (dominio común) | **~88 tokens/s** de media de la ejecución (mediana 79,5; rango 72,2-112,4; borradores aceptados 78,5 %) |
| Relectura de un texto de 4.000 tokens | **~2.500 tokens/s** (empieza a responder en ~1,63 s) |
| Relectura de 16.000 tokens | **~3.500 tokens/s** (primer token en ~4,61 s) |
| Relectura de 32.000 tokens | **~3.460 tokens/s** (primer token en ~9,3 s; chunk de prompt 16.384 forzado en la misma ejecución) |
| Contexto máximo | 94.000 tokens en IQ3_S (131.072 con IQ3_XXS) |
| Reinicio con la conversación abierta | prefill **−92,7 %** (el KV se restaura del disco) |

Sobre esas cifras: el chat es la media y la mediana de la misma ejecución auditada; en el uso
diario con borradores aceptados se cae en la parte alta del rango (ese ~94 tokens/s que
publicamos antes era una estimación típica del uso, no una medida). Las tres filas de
relectura vienen de esa misma ejecución del 14-11 (suite `--long`, chunk de prompt 16.384
forzado). Como contraste, la muestra del 13-11
([benches/0.1.57.x/muestras/long-0.1.57.90-iq3s/](benches/0.1.57.x/muestras/long-0.1.57.90-iq3s/)) se hizo con ~8,8 GiB
libres de RAM al arrancar: el motor bajó solo el chunk de 16.384 a 8.192 y dio 3.163 en 32K,
cifra que hay que leer como **cota baja** en esas condiciones de memoria.
Como referencia histórica: la config anterior con IQ3_XXS y anillo profundo (05-11) daba
~3.055 tokens/s en 32K. Los porcentajes de DFlash2 (+12 %/+13 %) y del anillo (+11 %/+14 %) son
estimaciones previas al A/B; las ganancias auditadas de esos A/B son **+5,5 % de chat
(mediana)** y **+10,7 % en 4K**, con sus tablas en [RESULTADOS.md](RESULTADOS.md).

Las cuatro ganancias grandes medidas aquí vienen de upstream o de un fork ajeno, y están
cada una en su fecha: la ruta **GDN chunked con tensor cores en gfx12** (motor 0.1.55:
+6 % en 4K y +6 % en 16K), el **drafter DFlash2** en lugar del cabezal predictor (motor
0.1.56: **+12 %/+13 % en chat**, con el borrador ya en cuartos), el **anillo de
preparación de prompt más profundo** (motor 0.1.57: **+11 %/+14 % en 4K**) y el **KV en
disco que sobrevive a los reinicios** (parche CacheKV del fork kinoyu-ai, 12-11:
**−92,7 % del prefill tras arrancar**, que en el bench continuo no se ve). Y una quinta,
menos obvia: el motor oficial corre **sin recompilar** sobre wheels de ROCm más nuevos que
los que empaqueta la release. Todo, en frío y con su tabla en [RESULTADOS.md](RESULTADOS.md)
y [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md).

Lo interesante no es la cifra, sino **por qué** se llegó a ella y qué experimentos
quedaron por el camino: hay una lista de cosas que mejoraron de verdad y una lista, más
larga y más útil, de cosas que se midieron y **no** mejoraron nada.

## Estado actual entonces (16-11-2026)

Motor **propio `0.1.57.90`** = etiqueta oficial v0.2.11 (motor 0.1.57) + el parche CacheKV
del fork kinoyu-ai, con las flags `--conversation-cache-dir` y `--conversation-cache-persist`
activas; `STRATA_GDN_CHUNKED=1`, `STRATA_EXPDEC=0`, `STRATA_PLE_AUTO_RAM=0`,
`STRATA_PREFILL_CPU_SHARE=0`, `STRATA_HC_Q8=0` y drafter **DFlash2** (`--draft dflash2`,
pack `q4_0` dedicado, con el vocabulario de borradores en español
`data/draft_vocab_es-modern.bin`, instalado el 15-11 y adoptado el 16-11), sobre **ROCm 10.3 propio** (hipBLASLt 1.5.0, tabla de 168 filas
regenerada aquí). Modelo **IQ3_S** en producción (contexto 94.000, sin visión), **IQ3_XXS**
como alternativa (contexto 131.072). El proyecto Strata sigue sobre el clon v0.1.45 con el
endurecimiento propio; el servidor y la documentación del clon son espejo de **v0.2.15** con
el endurecimiento local reaplicado (ojo: los docs describen v0.2.15 mientras el motor en
marcha es el 0.1.57 parcheado; el 0.1.60 de v0.2.14/0.2.15 está instalado
en esta caja, pero NO se adoptó: gate de no-regresión fallado, ver [RESULTADOS.md](RESULTADOS.md)).
Desde v0.2.15 el servidor retiró la elección automática de DFlash2 en gfx1201: por eso las
dos configs de [configs/0.1.57.90/](configs/0.1.57.90/) declaran `"drafting": "dflash2"` explícitamente.

## Aviso

Esto es experiencia de una sola máquina. Nada de aquí debe tomarse como "así funciona
en todas": una ROCm distinta, otros drivers o otra CPU pueden cambiar el resultado. Por
eso cada cifra lleva su fecha y su versión. Y si, está escrito por mi IA, yo simplemente la uso e intento que me funcione mejor. ;)
