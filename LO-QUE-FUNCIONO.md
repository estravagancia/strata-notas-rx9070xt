# Lo que funcionó (medido en esta caja)

Este fichero tiene dos bloques: **era actual** (clon v0.2.16 → v0.2.41 + portes, motores
`0.1.62.9x` … `0.1.93.3`) arriba y debajo el **Histórico** de la era anterior, tal como se publicó. El
contexto del corte: [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md).

> Los términos de estas entradas están en [GLOSARIO.md](GLOSARIO.md); el mapa de piezas donde
> cada una actúa, en [ARQUITECTURA.md](ARQUITECTURA.md).

# ERA ACTUAL — lo que funcionó sobre el clon (v0.2.16 → v0.2.41; `v0.2.46` sondeada y su rebase aparcado; en uso `0.1.93.3` con tres portes desde el 30-12)

## A1. Portear CacheKV e IL-mmvq a la base v0.2.16 — la era entera depende de esto

**Qué:** CacheKV (el KV en disco que sobrevive a los reinicios, del fork ajeno kinoyu-ai) y
el IL-mmvq portado a la ruta HIP forman el commit base `4a7d49cb9` de los motores nuevos. El
porteo IL no fue copiar tres commits: upstream ya había absorbido nuestro fix de cabeceras,
pero las familias de kernels seguían cerradas para HIP; hubo que abrirlas y traer las celdas
IQ3 de las tablas gfx12 del fork ajeno (bsorensen110, ver [CREDITOS.md](CREDITOS.md)).

**Verificación:** los dos motores (`0.1.62.90` y `0.1.62.91`, mismo commit con dos
compiladores) pasan el control de **paridad bit a bit IL**, y la suite de CacheKV no muestra
regresión entre ellos. El porteo funciona en producción desde el 18-11. La ganancia del
−92,7 % tras reinicio está medida en la era anterior; aquí no se re-midió.

## A2. Extender a HIP el control de paridad IL (`p1-hip-gate-y-shim-l2`)

**Qué:** en v0.2.16 esa prueba está colgada del camino CUDA y el preset HIP la apaga. Sin
extenderla a HIP no había forma de verificar el porteo. Con el parche, la prueba corre aquí y
es lo que da la verificación de A1.

## A3. Compilar con el SDK ROCm 10.3 del bundle (`p5-rocm-sdk-103-build`)

**Qué:** los paquetes nuevos no propagan el flag de compilación HIP y sin él los `.cu` se
compilaban como CUDA (error). Con el parche, `install-016291.sh` produce `0.1.62.91`, que fue
el motor en producción del 19-11 hasta la cadena de rebases del 22-11 (addendum en
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md)). Comparado con el `.90` (ROCm apt): sin caída
sistemática; tablas en [RESULTADOS-19-11-control-era.md](RESULTADOS-19-11-control-era.md).

## A4. El servidor nuevo (`terminal/serve`) con el endurecimiento local reaplicado

**Qué:** v0.2.16 organiza el proyecto en `app/`, `engine/` y `terminal/`; el servidor se
arranca de ahí con las configs de [configs/0.1.62.91/](configs/0.1.62.91/). El endurecimiento
de imágenes y el control gfx1201 se re-portaron (`serve-local-hardening-v0.2.16.patch`) y se
verificaron en vivo el 19-11 en el puerto de visión.

## A5. El protocolo de bench en frío funciona igual en el espacio nuevo

**Qué:** `run-bench.sh` portado el 19-11 (brazos `bench-arms/`, chunk forzado). Las 5 muestras
publicadas en [benches/0.1.62.9x/muestras/](benches/0.1.62.9x/muestras/) salieron de ahí, con
la misma disciplina de consola fría que la era anterior.

## A6. Rebase en seco antes de tocar nada (22-11 → 14-12)

**Qué:** cuando sale un tag oficial nuevo, el primer paso es un rebase de prueba que no se
compila ni se usa: solo cuenta cuántos de nuestros commits siguen haciendo falta y cuántos
absorbió upstream. Con esa cuenta se decide si la fase vale la pena.

**Verificación:** en los dos últimos saltos del tramo la sonda dio 101/101 y 102/102 sin
paradas, y el rebase real de v0.2.31 dio **103 commits, 0 conflictos**; en el de 08-12 solo 2
de 74 commits hicieron parada, y eran artefactos generados (se regeneran, no se fusionan).
Nuestro código propio, pequeño y bien anclado, se re-lava barato: es la razón por la que la
cadena de rebases fue barata en horas, no en días.

## A7. El gate como no-regresión, no como promesa

**Qué:** para promocionar un motor basta con (a) suites de pruebas del proyecto verdes y (b)
un A/B sin regresión contra el motor en uso, misma suite y chunk. Si mide plano se promociona
igual —es mantenimiento—; si baja algo, se para. Y si la sonda en seco dice que el tag no
aporta nada a lo que traigo entre manos, lo dejo pasar sin abrir fase (v0.2.23/.24/.25, ADR-U06; v0.2.30).

**Verificación:** siete promociones y dos rechazos entre el 22-11 y el 14-12 sin una sola
regresión en producción detectada tarde; todas las parejas medidas están en
[benches/0.1.65-0.1.80/](benches/0.1.65-0.1.80/).

## A8. Dejar que upstream se coma tu parche (CacheKV → `--conversation-cache-*`)

**Qué:** v0.2.27 (04-12) trajo su propia caché de conversación en disco, la misma idea que
llevábamos portada del fork kinoyu-ai desde el 18-11. Nuestro parche CacheKV se retiró y la
config de producción usa la bandera nativa. Lo único que upstream aún no trae es la variante
asíncrona: ese sigue siendo nuestro (parche 0009 en [patches/era-actual/](patches/era-actual/)).

**Verificación:** la caché nativa funciona en producción desde el 04-12, y su prueba llegó
sola, con un matiz que preferimos contar: el 14-12 a las 22:09 un incidente real (valores
«no número» a 71.577 tokens) tiró el engine; el request siguiente reconstruyó la conversación
**completamente en frío** (cero reuso de caché) y el motor la leyó a 3.317 tok/s en 21,6 s;
la caché en disco dio el relevo desde el request siguiente (72.005 tokens reutilizados). El
usuario solo vio un reintento. Es el mismo patrón que en la era anterior:
la mejor suerte para un parche local es dejar de necesitarlo.

## A9. Visión en la misma caja, sin pagar el error de octubre

**Qué:** el descarte de la era anterior («Visión en la GPU → 1 GiB que se paga en chat») no
era contra la visión: era contra ir sin medir. Con el motor `0.1.74.2` montamos el brazo de
visión (`strata-vision` + mmproj Q8_0) y lo pasamos al verificador en runtime antes de
promoverlo. Producción con visión desde el 05-12, conviviendo con el brazo de texto puro.

## A10. Decirle «no» a upstream con datos delante (variante mmB, 15-12)

**Qué:** v0.2.32 trajo su propio knob de instrucción extendida para el camino de expertos
cuantizados en AMD (`STRATA_HIP_MMVQ_IL`), una estructura que chocaba con nuestra portación
gfx12 de IL-mmvq (verificada bit a bit desde la era anterior). En vez de plegarnos, montamos
**las dos variantes en paralelo** —adoptar el knob oficial vs mantener el nuestro («mmB»)— y
verificamos la paridad del mmvq en ambas con un test dedicado. Elegimos mmB y declaramos la
diferencia: si upstream demuestra ser mejor ahí, se reabre.

**Verificación:** el test de paridad pasó en las dos variantes (ejecutando los binarios, no
solo compilando); gates completos de mmB verdes —ctest con solo los 5 fallos conocidos del
baseline y suite del servidor 2868 OK—; el motor `0.1.81.1` entró en producción el 15-12 y su
serie re-plantada sigue en `0.1.83.1` ([patches/era-actual/series-engine-v0.2.33.patch](patches/era-actual/)).

## A11. El journal KV: un subsistema completamente nuestro (16–18/12)

**Qué:** con sesiones de >100.000 tokens, la caché de conversación en disco reescribía
~1,9 GB **por turno**. El journal convierte eso en append del trozo nuevo: fichero de sesión
v2 con base de filas por capa, entradas segmentadas con índice propio, commit atómico y
recuperación; diseño **fail-closed** (un delta que no encaja se rechaza y cae el write
completo — nunca se guarda nada sospechoso). Seis fases en rama aparte, opt-in por env
`STRATA_JOURNAL_KV=1`, camino por defecto byte-idéntico.

> # **10–35 ms**
> ### lo que cuesta ahora guardar el turno de una conversación de más de 100.000 tokens
>
> | antes | después |
> |---|---|
> | ~1,9 GB reescritos por turno | **167 escrituras de 10 a 35 ms** en una jornada |
> | reiniciar y releer la conversación entera | **114.693 tokens restaurados en 775,5 ms** |
> | — | dos deltas grandes rechazados por el tope de diseño: la escritura completa compacta la cadena en **2,1 GB** |
>
> *Letra pequeña: medida en **uso real de la caja, no en banco** (18-12, brazo experimental con el
> ejecutable del árbol `build-rocm103d-0233-journal`); no tiene A/B de velocidad frente a no
> tenerlo, y así queda declarado. Ficha:
> [benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/](benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/).*

**Verificación:** gates por fase (suitas de engine y del servidor verdes); A/B sin regresión
en suite corta; y la prueba dura, uso real con sesión viva de >105.000 tokens (sus cifras, en la
tarjeta de arriba), con los rechazos del log funcionando como diseño. Evidencia cruda y greps de
re-auditoría: [benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/](benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/).

**Cierre y promoción (18-12 noche):** dos fases más, F5 (gates de era + A/B off/on) y **F6**,
que corrigió su propio bug de planificación: el presupuesto del delta se comprobaba con un
estimate *antes* de capturar pero se rechazaba en el commit *después*, así que una sesión viva
quedó congelada en 77.515 tokens pagando cada turno captura y staging condenados (~100 GB de
SSD desperdiciados; cero corrupción, el fail-closed aguantó). F6 comprueba los bytes reales
antes de capturar y cae a write completo con aviso legible. Promovido a motor instalado: forma
parte de `0.1.83.2` y de `0.1.84.1`, y está activado en los siete brazos por decisión del
usuario. Las fases completas, como parches por fase, en
[patches/era-actual/journal-kv-0234/](patches/era-actual/journal-kv-0234/).

**La restauración más grande medida en la caja, por tokens recuperados (22-12, uso real).** Con el
journal ya promovido a los siete brazos y el escritor asíncrono en producción, el registro dejó la comparación más clara del subsistema:
una conversación entera vuelve del espejo en disco en menos de un segundo, frente a los casi 67 s que
cuesta volver a procesar un prefijo de ese tamaño:

> **0,73 s: lo que tardó en volver una conversación de 209.242 tokens**
>
> | valor | fecha | motor | ficha |
> |---|---|---|---|
> | **209.242 tokens restaurados en 727,8 ms** (`parked=1 bytes=1019422684`: 1,02 GB) | 22-12 | `0.1.87.2` en producción | `strata-iq3_s-vision-up.log`, línea 107110; el mando está en [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) §6 |
> | procesar desde cero un prefijo comparable: **221.955 tokens en 66,9 s** | 20-12 | `0.1.85.1` | [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) §4 |
> | la lectura vecina más lenta del mismo subsistema: **208.778 tokens en 1.017,8 ms** | 22-12 | `0.1.87.2` | mismo registro |
> | confirmación en la era actual, conversación real de trabajo: **112.458 tokens en 673,1 ms** (lectura previa `read 112458 reusable tokens in 593.1 ms`; la petición siguiente fue `112458 reused + 17 read`) | 26-12 | `0.1.93.2` en producción | `strata-iq3_s-vision-up.log`, líneas 150355-150357 y 150374; mando en [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) §6 |
> | el subsistema sigue bien con el motor `0.1.93.3` (comprobación de arranque, no una restauración medida): Espejo en disco declarado en la cmdline (`--conversation-cache-dir`, `--conversation-cache-persist`, 4096 MiB / 4 slots, suelo 256 MiB) y cabezal MTP cargado (`draft layer loaded (Q2_0 S2), 836 MiB`) sobre 3.984 huecos | 30-12 | `0.1.93.3` | mismo registro, línea 264408 de los 267.347 que tiene al re-sondear hoy; mando en [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) §1 y §6. **La cota mayor de restauración no se ha vuelto a medir en `.93.3`**: sigue en vigor la del 22-12, medida en `0.1.87.2` |
>
> *Letra pequeña: **una sola lectura de uso real**, no una media ni un tiempo garantizado — ahí va la
> vecina de 1,02 s, y el titular de la portada («200k+ tokens restaurados en 0,73 s») describe este hecho
> puntual, no una cota. El proceso está acotado por su arranque (`2026-12-22 14:49:27`) y su banner de
> salida; la comparación con el prefijo en frío usa la tasa medida en otro motor y otra fecha, y así queda
> declarada. La fila del 26-12 es una lectura posterior del mismo tipo con el motor actual: **dos lecturas
> separadas, no una media**, y ninguna de las dos es una cota.*
>
> **La misma palanca en la familia Qwen4, serie de escala (23-12, árbol `0236b` q4_lite):** cuatro
> reinicios reales del brazo devolvieron **25.494 tokens en 87,2 ms → 121.658 en 255,6 ms → 141.391 en
> 361,7 ms → 174.162 en 440,1 ms**: coste lineal con el tamaño, sin saltos, y la generación se mantuvo
> plana (mediana ~95 tok/s de 25k a 179k de contexto). Su ficha con los registros, en
> [RESULTADOS-2312-qwen4.md](RESULTADOS-2312-qwen4.md).
>
> **La secuencia entera, grabada en la pantalla de la caja (29-12):** apagué producción y el cliente, cerré
> las ventanas de la consola, las volví a abrir, lancé producción y retomé la sesión que estaba abierta. Escribí
> algo y respondió **en menos de un segundo**. La grabación dura 2 min 06 s —la mayor parte son los arranques—
> y no lleva sonido ni marca la hora en pantalla: lo que prueba es el orden de los pasos, no una medida. Su
> acotación en el registro está más abajo.
>
> [![Grabación de la restauración: cerrar todo y volver a la misma sesión](img/2026-12-29-1047-restauracion-sesion-cierre-consola.mp4)](img/2026-12-29-1047-restauracion-sesion-cierre-consola.mp4)
>
> **La misma grabación, editada y con sus cifras en pantalla (97 s), en YouTube:**
> [youtu.be/8EJrGdBdQSo](https://youtu.be/8EJrGdBdQSo). El montaje añade los dos rótulos con las medidas de
> abajo (455 ms / 67 s) y recorta el centro; no cambia ninguna cifra ni añade mediciones.

**La lectura del registro que corresponde a esa grabación (29-12, `0.1.93.2` en producción).** El arranque
grabado es el proceso abierto a las **10:48:47**: la grabación empieza a las 10:47:42 y este proceso arrancó a
los 65 s de empezar ella, que es lo que se ve en pantalla. Antes de ese hubo dos arranques más a las 10:45:36
y 10:46:41 —la ventana de la grabación los incluye— y cada uno restauró su propia lectura. Las tres líneas del
proceso de la grabación, acotado por su `engine started` (línea 234101) y sin banner de salida todavía a las
11:03:

| valor | línea del registro |
|---|---|
| lee el espejo: `disk cache: read 71939 reusable tokens in 632.8 ms` | 234183 |
| lo restaura: `disk cache: restored 71939 tokens in 455.4 ms` y `conversation cache: restored 71939 tokens (live) in 455.4 ms; parked=0 bytes=0` | 234184-234185 |
| mi primera petición tras el arranque: `prompt 71955 tokens = 71939 reused + 16 read in 1443 ms (11.1 tok/s), 88 generated in 1334 ms (65.9 tok/s)` | 234201 |

*Letra pequeña: **el reloj de la grabación no está en el registro** — solo el arranque lleva hora, así que el
«menos de un segundo» es lo que se ve en pantalla y no puedo acotarlo con una marca de tiempo del log. Lo que sí
queda acotado: los 455,4 ms de restauración son anteriores a mi petición, y la primera respuesta tardó **1.443 ms
de prefijo** (16 tokens nuevos) más **1.334 ms de generación**: por eso la frase publicable es «la conversación
vuelve en menos de medio segundo y la primera respuesta llega en el segundo siguiente», no «respondió en menos de
un segundo». Los otros dos arranques de la misma ventana dieron `71688 tokens en 426,6 ms` (líneas 233947-233949)
y `71815 en 436,7 ms` (234059-234061): **tres lecturas del mismo tipo en cinco minutos**, no una media. El
tamaño de esta conversación (~72k tokens) es un orden mucho menor que el titular de arriba: no lo sustituye.*

## A12. Qwen4 como familia alternativa — y el drafter DFlash2 w4 (17-12)

**Qué:** el descarte de diciembre («Qwen4 35B no entra») sigue siendo cierto para la vía que
probé entonces, pero el modelo grande revivió por otra ruta: servido por el **motor
principal con geometría q4_lite** (no el host separado), en su cuantización máxima
UD-Q8_K_XL, como brazo alternativo del usuario. El 17-12 se le cambió el drafter tras un A/B
de tres caras: DFlash2 ventana 4 sustituyó al cabezal MTP.

**Verificación:** sesiones vivas >64.000 tokens sin errores y aguja enterrada a 26.000
tokens encontrada 3 de 3; el A/B del drafter (suite larga, dos runs por cara): w4 chat
**+3,8 %**, agente **+2,0 %**, relectura 32K **+3,3 %** sobre MTP — y la ventana 6, más rápida
en chat (+8,7 %) pero peor en agente y 32K, descartada. Tablas completas en
[benches/0.1.81-0.1.83/2026-12-17-draft-dflash2-qwen4/](benches/0.1.81-0.1.83/2026-12-17-draft-dflash2-qwen4/).

Aviso de homonimia (30-12): el DFlash2 medido y **rechazado** el 30-12 en el **QFN IQ3_S** es otra
decisión sobre otro modelo y otro perfil de coste (allí acepta +29 puntos y rinde −13 %; ver
[LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md)); esta adopción en los brazos Qwen4 **no se toca ni se
reabre** sin una razón nueva.

## A13. Ventana K/V elástica y el techo de contexto alto: pagar por uso, no por techo (19–20-12)

**Qué:** dos cambios que van juntos. Primero, quitar `--kv-resident` y el env
`STRATA_HIP_VMM=0` de los brazos IQ3_S deja que la ventana de K/V **crezca a demanda**
(crecimientos escalonados de 8.192 celdas, cedidos por el expert-cache) en lugar de
reservar un bloque fijo. Segundo, con eso, **subir `--max-context`** (el brazo en uso llegó a
236.000) deja de costar memoria por adelantado. El consejo heredado —«con poca RAM, baja el
contexto»— solo vale con asignación estática.

**Verificación:** el ciclo completo quedó probado con un brazo de prueba (cuatro arranques:
crecimientos escalonados sin un solo «could not grow», restauraciones cruzadas de 84k a
114k, decodificación plana a 105–123k). Y el 20-12, la **medida observacional** con uso real
a ~228k de conversación viva sobre `0.1.85.1` (262 generaciones, en
[RESULTADOS.md](RESULTADOS-2012-medida-observacional.md)): **1 de 262 por debajo de 45 tok/s (0,38 %)** — la cola más
estrecha registrada, al doble de contexto que ninguna época anterior — y el coste en frío resultó
predecible: **prefill ≈ tokens ÷ 3.300** (50,2 s a 169k; 66,9 s a 222k, plano hasta ahí).
Dónde termina lo propio y empieza la idea general (K/V paginado desde 2023), y cómo llegamos
a esto: [LO-PROPIO.md](LO-PROPIO.md).

**El coste, medido y aceptado (decisión del usuario):** por encima de ~100k con la caja de
62 GiB llena, la guarda de RAM rechaza las capturas del disco («need ~3,2 GiB») y cada
reinicio paga el prefill en frío completo — 50 s a 169k. Es una espera, no una pérdida.
Y el efecto contrario también es real: con el techo viejo (131k), cruzarlo en una
conversación perdía el prefijo de golpe («0 reused», 49 s); con el techo alto, los mismos
turnos se responden en ~0,5 s. Regla práctica que deja esto: **techo generoso + vigilar el
decode y la guarda de RAM, no el número del techo.**

## A14. El knob externo que llevaba meses dentro del motor y no probábamos: `STRATA_ROUTE_TAIL_SKIP` (21-12)

**Qué:** un flag del propio motor, OFF por defecto en upstream, que un fork ajeno
([pemwong/2080ti-strata-swift](https://github.com/pemwong/2080ti-strata-swift), el mismo modelo en
una RTX 2080 Ti 22 GB) pone en 7 y le atribuye +18-24 % de decode. Su propio README pone la frontera
de esa cifra («a mixed effect … not separable, pending interleaved ≥3 re-tests») y retira un titular
anterior: se cita aquí porque el aviso es tan útil como el número. Antes de tocar nada se leyó la
semántica en el fuente: con `=7` el motor
omite el expert que no acierta y que **todos** los tokens de la ventana de verificación enrutarían
en puesto ≤ 7; el propio fuente avisa de que «answers differ slightly». En esta caja no lo llevaba
ningún brazo (grep del registro de knobs y de los configs: vacío).

**Verificación:** pareja de brazos derivados de la receta de producción de ese día, con identidad
auditada por `bench/audit-bench.py` (mismo chunk 19.456, anillo 96, tabla 100500 y 4.127 slots) y
la activación visible solo en la cara ON. **Chat +19,45 %, agente +14,75 % (mediana de turnos
+14,03 %)**, decode 4K +7,68 % y 16K +6,04 %, prefill y TTFT sin empeoramiento, acierto del
expert-cache sin cambio. Y **gate de calidad antes de adoptarlo**: top-1 90,05 % sobre 4.995
posiciones, KL medio 0,081 (p99 1,055) y PPL levemente mejor con el knob (4,086 vs 4,135). Muestra
completa, auditoría y artefactos del gate en
[benches/0.1.87/2026-12-21-tailskip-iq3-s/](benches/0.1.87/2026-12-21-tailskip-iq3-s/).

**Decisión:** el usuario eligió probarlo «unos días» en uso real, aplicado a los cinco brazos
IQ3_S (con sus backups para volver atrás) y **no** al brazo experimental del journal ni a los
Qwen4 (el knob es de la vía de ruteo; allí no hay evidencia). Después el mismo par de brazos sirvió
para exonerarlo de otro fenómeno (copias literales largas): ver
[benches/0.1.87/2026-12-21-longcopy-ab/](benches/0.1.87/2026-12-21-longcopy-ab/).

**Trampa que costó tiempo:** la nota del registro de knobs decía que el flag está «ON salvo que se
ponga a 0». Es falsa para esta versión; la fuente manda sobre el registro.

**Ampliado a toda la familia (23-12):** la pregunta «¿podemos aplicar a Qwen4 los extras?» llevó a
construir el árbol `0236b` de la geometría `q4_lite` (que no llevaba ni el arreglo del índice) y a
medir allí. El control de calidad del solo knob en Qwen4 reproduce el perfil aceptado: top-1
**91,43 %** / KL medio **0,0817** / PPL +1,05 % sobre el set fijo de 4.995 posiciones (tabla
segmento a segmento en [RESULTADOS-2312-qwen4.md](RESULTADOS-2312-qwen4.md); `compare.txt` en
[benches/0.1.87/2026-12-23-q4-tailskip-qq/](benches/0.1.87/2026-12-23-q4-tailskip-qq/)). La
pareja de velocidad de esa familia **no es de una sola variable** (también cambiaron binario y
techo), así que su +6,5 % de chat se lee como mejora de la receta completa, no del knob. Con la
calidad medida y cinco días de uso real en el otro modelo, el usuario adoptó el knob **como
definitivo para toda la familia**: ya no se trata como experimental. Trampa nueva de
herramienta: en el control de calidad, el entorno interno de la herramienta pisa el env del config
y fija el knob a 0 — lo único que lo enciende es su flag `--env`; el primer intento dio dos
salidas byte-idénticas (top-1 100 %, KL 0) y quedó registrado como intento inválido.

**Probado en 6 en uso real (27-12): cerrado sin medición.** El usuario puso `STRATA_ROUTE_TAIL_SKIP`
a 6 en el brazo de producción y lo devolvió a 7 en el config antes de volver a medir; la prueba se
cerró sin medición (el config queda como estado deseado para el próximo arranque y el proceso vivo
puede llevar el valor anterior). Los contadores de saltos de los dos arranques no son comparables
entre sí (ventanas y tráfico distintos: 94,30 % con 7 frente a 92,64 % con 6) y la dirección
medida —más saltos con 6, menos entradas calculadas en CPU— no tiene magnitud atribuible sin
bench; el fuente avisa de que «only 7 is measured». Sigue en 7 en los nueve brazos operativos.

## A15. Encontrar un fallo nuestro usándolo, y cerrarlo con el mismo método de siempre (21-12, `0.1.87.2`)

**Qué:** el espejo en disco dejaba de indexar en sesiones muy largas. Síntoma en producción: la
captura se escribía y fallaba al commitear (`disk index exceeded reservation`), y el siguiente
arranque encontraba `indexed 0 entries` → **prefill en frío completo (47 s una vez y 52 s en otros
dos arranques)**. La causa
estaba en nuestro subsistema: la reserva de la escritura completa añadía **1 MiB fijos por etapa** y
el índice serializado de la entrada lo reventaba; la ruta del journal sí reservaba el tamaño real
del índice, y esa asimetría delataba el bug.

**Verificación:** primero reproducir con material real (la conversación exportada, 153 mensajes, y
extendida turno a turno hasta ~170k): último éxito `committed 130801`, primer fallo `failed 133683`,
**102 fallos** en esa ejecución. Arreglo mínimo: 15 líneas en una cabecera, calcular el tamaño real del
índice antes de reservar. Comprobación en dos niveles: los cinco tests del subsistema, 5/5, y la
ejecución dirigida con el binario reconstruido → **0 fallos (antes 102)**, `committed 149675` y
62/62 capturas. Promovido a componente instalado (`0.1.87.2`) para que estuviera en producción, con
la versión anterior conservada como vuelta atrás.

**Promovido también a la familia Qwen4 (23-12):** la evaluación de esa familia encontró que su
binario `q4_lite` era **anterior al arreglo** (sonda de `mtime` del ejecutable frente al commit);
se construyó el árbol `0236b` con el arreglo y se validó en el árbol nuevo con el mismo método:
replayer extendido hasta `último prompt=153243` — cruza la frontera ~131k donde el binario viejo
fallaba — y tras reinicio `persistent disk cache: indexed 8 entries, 12.818.817.320 bytes`, con
**cero** `exceeded reservation`. En esta familia queda por observar la reutilización efectiva en
una sesión larga posterior (se leerá como línea `reused` en el uso real). Artefactos de la
validación en [benches/0.1.87/2026-12-23-q4-tailskip-qq/](benches/0.1.87/2026-12-23-q4-tailskip-qq/).

**Qué deja como método:** nuestros subsistemas se auditan igual que las ideas ajenas —reproducir con
material real, acotar la frontera, arreglar mínimo, verificar en dos niveles— y exportar la
conversación antes de parar la producción merece la pena: el corpus de ese fallo quedó versionado
para futuros ensayos.

## A16. Re-rankear el vocabulario de borradores con nuestras propias generaciones: la aceptación mejora y no se traduce en velocidad (22-12, `0.1.87.2`) → **sin cambio**

**Qué:** una idea externa medida hasta el final. El debate llama FR-Spec (paper arXiv:2502.14856;
en el hilo llama.cpp #25187 alguien replica con este mismo modelo en una Strix y un +9 % «caliente»
rankeando el subset del cabezal con trazas de agente, no con texto humano). Reproducido aquí:
generar el subset con **nuestro propio tráfico real** (40,8 MB del registro de conversaciones de
noviembre-diciembre: texto del modelo ×3, 19.491 bloques de razonamiento y mensajes de usuario;
11,48 M de ocurrencias) en vez de texto humano moderno. El candidato B quedó en **55.789 ids**
frente a los 47.047 vigentes del §11 (`es-modern`), con una cobertura del 99,9 %: lo que quedaba
fuera pasó de representar el 1,67 % de las ocurrencias reales al 0,06 %.

**Cuánto (protocolo limpio, n=4 por brazo, orden alternado, `audit-bench.py` conforme):** la
aceptación de borradores sube **de 58,0 a 60,75 (+2,75 puntos), consistente en 4 de 4 parejas**.
Es una mejora real y reproducible. Y no se convierte en velocidad: chat +1,97 % con señales
3+/1− (no consistente), decodificación a 4K **−1,98 % negativa en las 4 parejas**, 16K +3,74 %
con dispersión del control mayor que la diferencia, agente −0,67 %/−2,43 %. Veredicto: **sin
cambio**; el `rt/draft_vocab.bin` vigente sigue siendo el `es-modern` de 47.047 (verificado en el
arranque de producción posterior).

**Por qué no paga (nuestra lectura, etiquetada como inferencia):** encaja con el aviso externo del
propio hilo («where it stops paying»: contextos largos o verificación dominante) y con la economía
de esta caja, cuyo cuello es traer expertos por PCIe, no el cabezal del borrador. Aceptar más
borradores que además se verifican contra un cuello que no se mueve no añade tokens por segundo.

**Qué queda accionable:** el candidato B está versionado en `~/Strata-data/mtp/dv-candidates/`
(sha `29a18193…`) junto al corpus (`~/Strata-data/es-corpus/agent-202611-12/`) y el par de brazos
de bench. El día que mande un modelo sucesor o un contexto corto, el A/B ya está montado. Muestras
del banco: ejecutadas en `~/Strata-upstream/bench/runs/` (8 válidas), **no publicadas** en este
repo por ser una pareja descartada; su recuento completo, en la memoria de la fuente.

---

## A17. Devolver 1.006 huecos al caché de expertos apagando el empaquetado que la base nueva trajo de fábrica (24-12, `0.1.93.2`)

**Qué:** al cambiar de base a v0.2.41 (P17) descubrimos midiendo que el caché de expertos en VRAM
había bajado **de 4.058 a 2.969 slots (−26,8 %, −2,07 GiB)** sin que tocáramos la config. La causa
se leyó comparando dos arranques con la MISMA cmdline (`0.1.87.2` a las 10:53 vs `0.1.93.2` a las
11:38): v0.2.37+ empaqueta en VRAM 128 matrices densas (+1.293,5 MiB), el cabezal de salida Q6_K
(+497,3 MiB) y el cabezal del borrador MTP (+94,2 MiB), y sube la reserva tras el caché de 256 a
512 MiB. Todo eso es obra del overhaul ajeno `642d27b6a`, no un defecto nuestro.

**Qué hace el knob:** `STRATA_Q6_PACKED=0` es una opción del propio motor (default-ON en esta
arquitectura) que desactiva los tres empaquetados Q6_K. el fuente lo documenta así: «the same bytes …
bitwise equal outputs» (`native_mmvq.hpp:133`), o sea **salidas idénticas bit a bit**; al apagarlo
el motor vuelve al kernel Q6_K de layout GGUF. Lo que libera, medido en banco (dos arranques con
el flag en cada valor): **1.885,0 MiB** y **+1.002 slots** de caché. En producción confirmado igual:
el arranque de las 12:25 con el flag a 0 dio **3.975 slots / 7,59 GiB** frente a los 2.969 / 5,69
de las 12:17 con el default — **+1.006**, muy cerca de la previsión del banco. Sondeado el 26-12:
el arranque vivo sigue en **3.976 slots / 7,59 GiB** con el flag en el entorno del proceso.

**El coste en velocidad NO está medido, y lo decimos:** el A/B mínimo que corrimos el mismo día
(n=1 por brazo, run2) salió **NO COMPARABLE por el audit**: con el packing activo el prefill
automático elegía chunk 15616 y sin él 16.384, así que la diferencia de tokens/s no es atribuible
al flag. Las observaciones brutas daban +11–17,8 % sin el packing, pero quedan como anecdóticas y
confundidas con el chunk; **la comparación con chunk fijado (`STRATA_GFX12_CHUNK=16`) quedó
aplazada por decisión del usuario** (cerrada el 27-12: no se corre; ver el párrafo final). Verificarlo exige además mirar el hit-rate del caché de
expertos, porque devolver slots y cambiar el chunk mueven las dos cosas.

**Coste real que sí se pagó, una sola vez:** cambiar el `env` cambia la clave del espejo en disco y
**lo descarta una vez**; el primer arranque pagó 98.041 tokens en frío (32,9 s) y el turno siguiente
ya restauraba 98.584 desde el espejo. Quedó comprobado en el rearme posterior: `indexed 2
entries` y restauración normal.

**Adopción:** la decisión de dejarlo a 0 en el brazo de producción fue del usuario tras ofrecerse;
el registro de la config publicada está en [configs/0.1.93.2/](configs/0.1.93.2/) *(la config publicada
en producción desde el 30-12 es la de [configs/0.1.93.3/](configs/0.1.93.3/); el diff entre las dos es
solo los dos `exe` — el knob `STRATA_Q6_PACKED=0` sigue igual)*. La lección de
método vale más que el knob: **un cambio de base puede cambiar la geometría de la VRAM sin tocar
ninguna config**, y por eso los valores absolutos de una era no son comparables a través del corte
(avisado en el séptimo addendum de [CAMBIO-DE-ERA-ADDENDUM-07.md](CAMBIO-DE-ERA-ADDENDUM-07.md)).

**Cierre del pendiente (27-12) y espejo a todos los brazos (28-12):** el usuario decidió **no
correr** el A/B de velocidad con `STRATA_GFX12_CHUNK=16`; el pendiente queda cerrado. Lo medido es
el lado de VRAM y acierto: con `=1`, el mismo `0.1.93.2` deja 2.969 slots / 5,69 GiB y h
61,9–65,3 % en runs de ~2.900 slots, frente a 3.975–3.984 slots / 7,59 GiB y h global 75,1 % con
`=0` (dos lecturas a 4 min: 75,15 % y 75,13 %; los globales se mueven mientras producción escribe
su log) — ≈ **−10 pp de acierto por el empaquetado**. La mitad de velocidad (si el camino
empaquetado aporta tok/s) queda **sin medir por decisión**, no por aplazamiento: tras ADR-U17 subir
h no se tradujo en velocidad, el control A-A propio es ±4,4 % y con `=0` en producción desde el
24-12 no apareció degradación en los runs propios. El 28-12 `"STRATA_Q6_PACKED": "0"` se **espejó
a los 9 brazos operativos** (5 IQ3_S + 4 Qwen4; quedan fuera `journal-test` y el brazo glimmer),
con rollback por brazo en `terminal/_old/<config>.pre-q6packed-mirror`; ningún brazo en uso cambió
y un brazo recién espejado descarta su espejo en disco una vez al arrancar.

---

# HISTÓRICO — era 0.1.57.x (publicado hasta el 17-11)

## 1. Tabla de ajuste hipBLASLt recalibrada (C2) — la mayor ganancia limpia

**Qué:** una tabla de 67 filas de algoritmos matriciales elegidos para esta tarjeta,
generada con el afinador del propio Strata (`tune_hipblaslt --workspace-mib 32`) y
colocada en `tools/hip/gfx1200-hipblaslt-100200.txt`. *(Aclaración del 30-12 para quien intente
reproducir: esa ruta es la del **árbol de la caja**, no la de este repo. Lo publicado aquí es el parche
[C2-tabla-gfx1200-hipblaslt-100200-67filas.patch](patches/era-anterior/C2-tabla-gfx1200-hipblaslt-100200-67filas.patch),
que añade ese fichero. En el árbol de hoy esa carpeta tiene tablas por (arquitectura, versión de
hipBLASLt) y para gfx1200 solo queda `gfx1200-hipblaslt-100202.txt` — 69 líneas (cabecera + 67 filas,
el mismo formato y el mismo número de filas que la nuestra, **sin que pueda afirmar que son las mismas
medidas**), porque el sufijo del nombre sigue la versión de hipBLASLt: el propio fichero dice que los ids
de solución están acotados a su versión y a la arquitectura [inferencia a partir de esa cabecera y del
nombre]. La nuestra era para 1.2.0 / `100200`.)*

**Cuánto:** prefill 4K **+1,2 %**, 16K **+2,0 %** (motor 0.1.47, 21-10; tabla arriba en
[RESULTADOS.md](RESULTADOS-HISTORICO.md)).

**Trucos que importan:**
- Calibrar contra la hipBLASLt que el motor **realmente carga** (la de los wheels,
  1.2.0), no contra la del sistema: si no, el motor rechaza la tabla.
- El parche C1 (buscar la tabla de la arquitectura hermana) es lo que hace que una
  tarjeta que se reporta gfx1200 *encuentre* su tabla gfx1201 y viceversa.

## 2. Subset de vocabulario en español para el cabezal MTP

**Qué:** el cabezal predictor de borradores (MTP) lleva su propio vocabulario. El
estándar cubre 106.299 entradas; recortamos a **50.847 ids** frecuentes en español
(medio corpus real de chats, ver [data/README.md](data/README.md)) y el motor lo acepta
sustituyendo `Strata-data/mtp/rt/draft_vocab.bin`.

**Cuánto (1 ejecución limpia, 26-10):** chat **+0,8 %**, borradores aceptados **+2,8
puntos porcentuales**, y **−93 MiB** de VRAM del cabezal. Una segunda ejecución se
contaminó y no cuenta: señal positiva pero de una sola muestra.

**Formato** (por si quieres generar el tuyo en tu idioma): el fichero es un array
`int32` **sin cabecera**; el motor calcula cuántas entradas hay dividiendo el tamaño
entre 4. Nuestro `draft_vocab_es.bin` mide 203.388 bytes = 4 × 50.847.

**Actualizado (16-11):** desde el drafter DFlash2 este vocabulario es también el del drafter,
y lo sustituimos por uno nuevo generado con criterios modernizados — ver §11.

**Re-medido y sin cambio (22-12, `0.1.87.2`):** un candidato re-rankeado con nuestro propio
tráfico de agente (55.789 ids) mejoró la aceptación de borradores **+2,75 puntos, consistente
4/4**, pero no dio ganancia de velocidad (dec 4K incluso −1,98 % en las cuatro parejas). La
producción conserva `es-modern`. El detalle y el porqué se descartó, en A16 de
[LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md); el candidato queda versionado fuera de este repo.

## 3. Ajustes de la config final (26-10)

Cambiados a mano y en conjunto (no es un A/B de uno a uno):

| Flag | Efecto observado |
|---|---|
| `--spec-min-p 0.5` (antes 0.70) | más borradores aceptados en chat; con MTP español no salió el problema de aceptaciones del experimento `--spec-min-p 0.75` |
| `--vram-reserve-mib 1536` (antes 2940 libres) | liberó VRAM para la cache de expertos: de 3.777 a **4.471 ranuras** |
| `STRATA_SELECT_WMMA=1` (warp-level matrix multiply en HIP) | el usuario midió **+17 % a 16K** el mismo día (cifra informal, nunca replicada en un A/B; sigue en producción como decisión anterior a la evidencia — ver el aviso en [RESULTADOS.md](RESULTADOS-HISTORICO.md)) |
| `--conversation-cache-mib 5376` + `--prompt-cache-tail` | chats largos que siguen donde estaban; parte del salto 74→78 de chat entre series |

Nota de estado (17-11): estos ajustes son los de la era 26-10. `--prompt-cache-tail`
**no está en las configs actuales** de [configs/](configs/), y las muestras del bench
registran `tail_role_token: -1`: el efecto atribuido corresponde a aquella config, no a
la producción de hoy.

## 4. El protocolo de medida en frío

No es un flag, pero fue lo que desmontó la mayoría de las falsas mejoras (±3 % de ruido
entre ejecuciones "en caliente"). Sin él, habríamos adoptado cuatro cosas que no mejoraban
nada. Ver [scripts/0.1.57.x/run-bench.sh](scripts/0.1.57.x/run-bench.sh).

## 5. Endurecimiento del servidor (19-10)

Sin coste de rendimiento medido; tres refuerzos de robustez (cabeceras con tiempo
límite, backlog 256, límites de imágenes/SSRF) que van en
[patches/era-anterior/endurecimiento-server-v0.1.45.patch](patches/). Nunca hemos tenido un
incidente desde entonces (lo cual no prueba nada, pero 12 conexiones colgadas y ráfagas
de 40 clientes sí ocurrieron antes).

## 6. El motor oficial sobre wheels de ROCm más nuevos (sin recompilar)

**Qué:** los paquetes oficiales de Strata traen sus propios wheels (7.10 en las releases
de octubre). El motor **no está atado a ellos**: se puede apuntar `lib_dirs` a otro
runtime ROCm instalado aparte y el binario oficial carga ese en su lugar. Sin recompilar.

**Cuánto (A/B en frío, 30-10, mismo motor 0.1.54, misma config):**

| Runtime | chat tok/s | 4K tok/s | 16K tok/s | agente |
|---|---|---|---|---|
| wheels 7.10 de la release | 80,4 | 2.009,3 | 2.793,5 | 80,6 |
| ROCm 10.1 (estable) + tabla 100401 | **83,3** | 1.919,0 | 2.763,1 | 87,2 |
| ROCm 10.3 (nightly) + tabla 100500 | **83,2** | 1.961,6 | 2.805,1 | 81,1 |

**Cómo:** runtime autocontenido ("pip install" de los wheels en un venv aparte y copia de
las librerías), `lib_dirs` en la config del motor y **tabla de hipBLASLt regenerada**
contra la versión nueva (las tablas son por versión de hipBLASLt). El procedimiento
exacto está en el script `bench/rocm-runtime-rebuild.sh` del clon local (script propio,
no publicado en [scripts/](scripts/)).

**Aviso:** esto no es una configuración soportada por la release. Funciona porque el
binario resuelve todas las dependencias por `lib_dirs`; si algún día no carga, el
rollback es volver a los wheels de la release (un cambio de dos líneas en la config).

## 7. GDN chunked con tensor cores en gfx12 (motor 0.1.55, `STRATA_GDN_CHUNKED=1`)

**Qué:** la recurrencia GDN del prefill (la que da memoria "de estado" a las capas
lineales) tiene desde el 0.1.55 un kernel nuevo para gfx12 que usa los tensor cores
(WMMA). Se activa por variable de entorno; el umbral bajó a 64 tokens, así que también
mejoran prompts medianos.

**Cuánto (A/B en frío, 31-10, dos ejecuciones por brazo, IQ3_XXS, contexto 131.072):**

| Métrica | GDN off | GDN on | Diferencia |
|---|---|---|---|
| 4K tok/s | 1.932,6 / 1.953,0 | **2.050,8 / 2.025,1** | **+6,1 % / +3,7 %** |
| 16K tok/s | 2.791,1 / 2.801,6 | **2.977,0 / 2.966,1** | **+6,7 % / +5,9 %** |
| primer token 4K / 16K | 2,10 / 5,78 s | 1,98 / 5,42 s | −4 % / −6 % |
| chat | 81,8 / 82,3 | 80,5 / 81,7 | dentro del ruido (±1,5 %) |
| agente | 80,4 / 81,8 | 79,6 / 82,3 | sin cambio |

**Lo que hay que saber:** en esta caja el motor reporta **gfx1200** y la ganancia es la
misma que upstream midió en gfx1201 (R9700), así que el kernel cubre las dos variantes.
El contrato de la ruta (`docs/GDN_CONTRACT.md` de v0.2.9) dice que usa **un único buffer
de trabajo por dispositivo**: no está pensada para dos prefills simultáneos en la misma
tarjeta. En mi servidor los requests se encolan, así que antes de adoptarla hice
un *soak* de 3 clientes concurrentes (12 requests) y 10 minutos de carga continua
(872 requests, 0 fallos, primer token mediano 2,0 s) — prueba informal en el servidor
de la caja, sin muestra publicada en `benches/0.1.57.x/muestras/` y sin protocolo desglosado —.
Si algún día se usa `parallel` > 1
a nivel de motor, revisar esto primero.

## 8. Drafter DFlash2 en lugar del cabezal MTP (motor 0.1.56, `--draft dflash2`)

**Qué:** desde el 0.1.56 el borrador para la decodificación especulativa puede ser un
modelo DFlash2 con pack propio (`qwen3.8-flash-next-dflash2.q4_0.pack`, ya cuantizado en
cuartos) en lugar del cabezal MTP entrenado junto al modelo. Config: `--draft dflash2`,
`--draft-model <pack>`, `--draft-fallback none`, `--draft-conf 0.7`.

**Cuánto (A/B en frío, 03-11, IQ3_XXS, contexto 131.072; los valores son **medianas**
— de los 9 requests de chat y de las 3 pasadas de prefill —):**

| Métrica | Control MTP | DFlash2 | Diferencia |
|---|---|---|---|
| chat tok/s | 77,0 (71,2-97,7) | **81,2** (69,4-126,2) | **+5,5 %** en la mediana |
| 4K tok/s | 2.046,1 | 2.040,8 | plano |
| 16K tok/s | 3.041,5 | 3.071,4 | plano |

**Lo que hay que saber:** la ganancia es de mediana, no de peor caso: el rango del
drafter es mucho más ancho (69,4-126,2); con las medias de esos mismos 9 requests la
diferencia sería +13,5 % (82,3→93,4) y a 16K la media daría +1,2 % en lugar de plano —
publicamos la mediana, el estadístico más conservador—. En el dominio favorable el techo sube de ~98 a
~126 tok/s; en el desfavorable puede bajar del control. Aun así se adoptó por el
balance. Con `--draft-fallback none` no hay vuelta al MTP en caliente: el rollback es
quitar el `--draft` de la config.

## 9. Anillo de preparación de prompt más profundo (motor 0.1.57, `STRATA_GFX12_RING`)

**Qué:** el 0.1.57 profundiza el anillo de preparación (*staging ring*) por el que pasan
los trozos del prompt antes de leerlos en la GPU: 256 ranuras por debajo de ~6K tokens,
192 hasta 12K y 96 por encima (antes: 96 en todos los tamaños). La ganancia es
bit-exacta (upstream la documenta en `DETAILS.md` de v0.2.11 con +16 % en 4K en un R9700).
No hace falta activar nada: viene de serie. El control del A/B se hizo desactivándolo con
`STRATA_GFX12_RING=0` (la otra vuelta atrás documentada es `STRATA_PREFILL_RING=96`).
En los binarios se comprueba el cambio de familia: la variable no existe en 0.1.55/0.1.56
y sí en 0.1.57.

**Cuánto (A/B en frío, 05-11, IQ3_XXS, contexto 131.072, `--long`):**

| Métrica | Anillo 0 (control) | Anillo profundo | Diferencia |
|---|---|---|---|
| 4K tok/s | 2.098,0 | **2.322,6** | **+10,7 %** |
| 16K tok/s | 3.099,6 | 3.098,8 | dentro del ruido |
| 32K tok/s | 3.067,2 | 3.055,5 | dentro del ruido |
| primer token 4K | 1,94 s | **1,75 s** | −10 % |
| chat tok/s | 79,3 (76,3-126,9) | 82,2 (74,7-125,3) | dentro del rango |

**Lo que hay que saber:** la ganancia se concentra en los 4K; a 16K y 32K el cuello ya
es otro (PCIe/swap de expertos) y el anillo no lo mueve. Es la mayor ganancia de prefill
desde GDN; nuestro +10,7 % en 4K queda por debajo del +16 % que mide upstream en R9700,
pero en la misma dirección. Si algún día da problemas, el rollback es una variable:
`STRATA_GFX12_RING=0`.

## 10. El KV de la conversación sobrevive a un reinicio (motor 0.1.57.90, parche CacheKV de un fork)

**Qué:** Strata aparca el KV de las conversaciones inactivas en un anillo de RAM
(`--conversation-cache-mib`), que se pierde al apagar el motor. Un parche de un fork
ajeno — [kinoyu-ai/Strata-CacheKV-kinoyu](https://github.com/kinoyu-ai/Strata-CacheKV-kinoyu) —
añade un nivel de disco que **sobrevive al reinicio**: dos flags nuevas,
`--conversation-cache-dir <dir>` y `--conversation-cache-persist`, que espejan al final de
cada respuesta las conversaciones aparcadas y las restauran al volver a arrancar.
**No es un parche de Strata y no está enviado arriba**: lo apliqué yo sobre la
etiqueta v0.2.11 (el diff está en [patches/](patches/era-anterior/CacheKV-fork-kinoyu-sobre-v0.2.11.patch)).

**Cómo se monta sin recompilar a mano:** `scripts/0.1.57.x/install-01590.sh` aplica el diff sobre el
checkout de la etiqueta y compila con el `packaging/build_hip_linux.sh` del propio tag →
componente `0.1.57.90-linux-x86_64-hip-rx9070` (~6 min en esta caja). Un detalle que
descoloca: el binario se declara **`0.1.57`** en `--version` y en los logs (el `.90` solo
consta en su `BUILD.json`), así que `engine_version: 0.1.57` en el health del servidor es
lo esperado, no un fallo. La config con las flags activas es la de
[configs/0.1.57.90/strata-iq3_s.json](configs/0.1.57.90/strata-iq3_s.json).

**Cuánto — el test es con reinicio, así que no lo hace `strata_bench.py`:** hay un script
aparte, `scripts/0.1.57.x/kv-persist-test.sh` (arranca el motor → conversación larga → apagado
normal → segundo arranque → reenvío del mismo prompt). Con el mismo prompt de 29.347
tokens tras el reinicio (12-11, IQ3_S, contexto 94.000):

| | 0.1.57 oficial (control) | 0.1.57.90 con CacheKV |
|---|---|---|
| restaurar desde disco | no existe | **29.340 tokens en 245,5 ms** |
| leer el prompt | 0 reused + 29.347 read en **8.662 ms** | **29.340 reused + 7 read en 634 ms** |
| prefill | — | **−92,7 %** |

En el uso de verdad (no un bench), en la sesión real más larga que teníamos abierta:

```
disk cache: restored 41612 tokens in 191.6 ms
prompt 41648 tokens = 41612 reused + 36 read in 894 ms
```

O sea: el primer request después de encender el PC vuelve a coste de un request normal.
En frío ese prompt costaría ~9 s de prefill (es lo que mide el control del test anterior);
aquí son 894 ms, de los cuales 191,6 ms son restaurar del disco. El ahorro **no está en el
tok/s**, está en el primer token tras cada arranque — por eso la métrica útil es esta y no
la tabla del A/B.

**Los dos niveles en la práctica (13-11, logs de producción en vivo — no protocolo de
bench frío; fuente: `strata-iq3_s.log`):** al día siguiente de publicarlo lo probé en
vivo y quedó clara la frontera entre el nivel de RAM y el de disco:

| Situación real (13-11 00:14–00:16, IQ3_S) | Lo que mostró el log |
|---|---|
| Sin reiniciar, sesión de 55.208 tokens con la capa de RAM desalojando (`evictions=12` en esa sesión) | `0 reused + 55208 read en 15800 ms` — prefill frío completo (~3.494 tok/s) |
| Reinicio 00:14, sesión de ~60k | `restored 59944 tokens in 279.8 ms` → primer request `61708 = 59944 reused + 1764 read en 2297 ms` (~2,3 s frente a ~17-18 s esperados en frío a ese tamaño, estimado sobre los 3.494 tok/s medidos arriba) |
| Reinicio 00:16, la misma sesión ya en 64k y el disco lleno | `indexed 12 entries, 10.85 GB`; dos expulsiones `LRU capacity` (entradas de 63.851 y 85.148 tok); `restored 64212 tokens in 353.7 ms` → primer request `64244 = 64212 reused + 32 read en 1122 ms` (~1,1 s frente a ~18 s estimado en frío) |

Qué se sigue de esto, y qué no:

- **Durante una sesión viva manda la capa de RAM** (`--conversation-cache-mib`): si se
  agota, el request va completamente frío y el nivel de disco no la sustituye a mitad de
  sesión — su papel documentado es espejar al final de cada respuesta y restaurar al
  arrancar. (El caso de 55k fue un error de prueba: se esperaba reutilización sin
  reiniciar.) Que el disco no atienda mid-sesión es lo observado, no un mecanismo afirmado.
- **Al reiniciar, el disco persiste y devuelve la conversación en cientos de ms**, con el
  primer request a coste casi normal incluso con el disco por encima del techo y expulsión
  LRU en curso.
- **Techo medido, no solo declarado**: con el default de 12.288 MiB (≈12 GiB) y sesiones de 60k–85k
  (1,1-1,5 GB por entrada) caben ~8-10 entradas y **las expulsiones LRU ya empezaban en
  ese arranque**. Si trabajas con varias sesiones grandes a la vez y no quieres que se
  desalojen entre ellas, sube el techo: `--conversation-cache-disk-mib 30720`
  (`df /` medido el 17-11: ~195 GB libres, no urge; HARDWARE.md registraba 184 GB a 13-11).
- **Matiz del umbral, sin afirmar mecanismo**: el motor declara el nivel de disco en el
  arranque como `minimum 60001 tokens; mirrors RAM-eligible conversations at reply
  boundaries`, pero en el mismo log se aparca una entrada de 55.656 tokens y se restaura
  una de 59.944 (etiquetada `(checkpoint)`, por debajo del mínimo declarado). El
  comportamiento exacto de ese umbral no lo aclara el log: no afirmamos por qué una
  sesión de ~55-60k se espeja o no.
- **Récords de restauración citados en [HISTORIA-CIFRAS-Y-APRENDIDO.md](HISTORIA-CIFRAS-Y-APRENDIDO.md)** (77.944 tokens en
  287 ms y 81.166 tokens en 629 ms, 13-11): salen de los logs de uso real de la caja,
  en arranques distintos al de la tabla de arriba; **no hay muestra de bench publicada**
  de esos dos arranques.

**Cuánto cuesta en lo demás (A/B en frío, 12-11, IQ3_S, contexto 94.000, run2 auditada en
ambos brazos, en `benches/0.1.57.x/muestras/cachekv-0.1.57-ctrl-iq3s/` y
`cachekv-0.1.57.90-iq3s/`):**

| Métrica | Control 0.1.57 | 0.1.57.90 | Diferencia |
|---|---|---|---|
| 4K tok/s | 2.441,8 | 2.437,8 | −0,2 % (plano) |
| 16K tok/s | 3.457,1 | 3.461,1 | +0,1 % (plano) |
| primer token 4K / 16K | 1,67 s / 4,67 s | 1,67 s / 4,67 s | sin cambio |
| chat tok/s | 78,0 (70,1-109,3) | 79,0 (74,6-110,1) | dentro del rango |
| agente tok/s | 86,8 (71,5-112,4) | 88,0 (70,1-114,6) | dentro del rango |
| agente acierto de caché % | 69,78 | 69,74 | sin cambio |

Sin las flags el código nuevo no toca nada y con ellas el camino caliente es el mismo: los
números decían que el coste era cero y el beneficio solo aparece al reiniciar. Es la primera
vez en esta caja que una mejora no se ve en el bench estándar y hay que medirla con un
protocolo propio.

**Re-medido el 14-11 con más memoria en el banco** (brazo con disco idéntico a la producción
contra control sin disco, chunk 16.384 forzado, run2 auditada en los dos): el coste real es
**~1 % en la media del chat** (88,1 vs 89,1; las medianas 79,5 vs 79,8 quedan dentro del
ruido) y **1,4–2,9 % en el agente** (18 turnos: media 82,5 vs 83,7; mediana 79,6 vs 82,0). El coste está
en escribir el espejo al cerrar cada respuesta: 79 escrituras de 120-140 ms en el log del
brazo con disco. Decisión del 14-11: **se mantiene el disco**, con el coste medido y conocido
(es una prima de seguro: lo que cubre —el prefill tras el reinicio— no aparece en un bench
que no reinicia a mitad). Muestras:
[benches/0.1.57.x/muestras/cachekv-0.1.57.90-disk-16384-iq3s/](benches/0.1.57.x/muestras/cachekv-0.1.57.90-disk-16384-iq3s/)
y su control sin disco. Tabla completa en [RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md).

**Lo que hay que saber:**
- El disco **se autolimita**: `--conversation-cache-disk-mib` (default 12.288 MiB ≈ 12 GiB) es un
  techo duro con autoexpulsión, y `--conversation-cache-disk-min-free-mib` deja siempre
  512 MiB libres. No hace falta ninguna política de limpieza nuestra: tras un día de uso
  real con varias sesiones abiertas ocupaba **10,8 GiB con 10 entradas**, por debajo del
  techo y sin que tengamos que hacer nada. Si alguna vez trabajas con varias sesiones de
  ~1,5 GB a la vez y quieres que no se desalojen entre ellas, sube el techo (p. ej.
  `--conversation-cache-disk-mib 30720`).
- La restauración es de la **conversación aparcada**, no de un prompt cualquiera: si el
  prompt no coincide con lo espejado, no hay nada que reutilizar.
- No probado sobre motores 0.1.58/0.1.59 (que aquí se rechazaron por otro motivo). En 32K
  la pareja del A/B no usó `--long`; la única ejecución posterior con `--long` sobre esta
  config (13-11, en frío) dio 3.161 tok/s — cota baja, porque el motor le bajó el chunk de
  prompt por falta de RAM libre — y el CacheKV no mostró regresión a esa longitud (ver
  [RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md)).
- El rollback: quitar las dos flags y volver al componente `0.1.57` (nuestro backup de la
  config es `strata-iq3_s.json.pre-cachekv-20261112.bak`).

## 11. Vocabulario de borradores en español moderno para el drafter (16-11)

**Qué:** `data/draft_vocab_es-modern.bin` (188.188 bytes = 4 × 47.047 ids; mismo formato
que §2) sustituye en la producción al vocabulario de borradores por defecto del drafter.
Generado a partir de corpus de español moderno; cómo se hizo, en
[data/README.md](data/README.md).

**Cuánto (16-11, run2 auditada, chunk 16.384, sin disco):** borradores aceptados **+1,7
puntos** (79,1 % frente a 77,4 % del control anterior), pero chat en media **−1,7 %** y
agente entre **−5,9 % y −7,2 % según la ventana de turnos** (18 turnos: 78,5 vs 83,7 =
−6,2 %; agregado n=15 del JSON: −7,2 %). Todos los brazos del 16-11 comparten el vocab
nuevo y el control es de otro día: **la atribución no es separable** y la duda queda
declarada. Adoptado (el fichero se instaló el 15-11, con el head nuevo verificado en el
log; la decisión de mantenerlo se registró el 16-11 — ver [data/README.md](data/README.md)).
Control vigente de la serie:
`2026-11-16-1502-ctrl-nuevo-vocab-chunk16384-iq3-s`. Muestra:
[benches/0.1.57.x/muestras/vocab-es-nuevo-0.1.57.90-iq3s/](benches/0.1.57.x/muestras/vocab-es-nuevo-0.1.57.90-iq3s/).

## 12. `STRATA_HC_Q8=0`: un knob de calidad deliberado (mantenido, no una ganancia)

En gfx12 el motor lee por defecto las proyecciones down/up de las hyper-connections
cuantizadas Q8_0. Aguas arriba eso vale **+7,9…+10,7 % de velocidad de decodificación
medida en Strix Halo (gfx1151)** (en gfx12 es el valor por defecto, pero upstream no
publica ahí esa ganancia). Nosotros
forzamos `=0`: lectura **bf16 exacta**. El coste en esta caja **no está medido** (ningún A/B
con `=1` en la serie); lo documentado es el coste de upstream. Aguas arriba sí está medida
la pérdida de calidad del Q8 (KL medio 0,0251, top-1 igual en 95,4 % de las posiciones;
medida por upstream en una RTX A4000), al
nivel del ruido de redondeo ordinario del motor: `=0` no arregla una degradación medida, es
una **preferencia deliberada por la lectura exacta** a cambio de un +8…+10,7 % de velocidad de
decodificación que aquí no hemos probado. La serie completa de bench lleva `=0` desde la era 0.1.50, así que no
afecta a la comparabilidad de ninguna tabla de este repo.
