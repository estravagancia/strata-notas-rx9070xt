# Series del 21-12 (base v0.2.36): un knob externo que gana, y dos cosas que no

> Índice de la serie (con el método completo): [RESULTADOS.md](RESULTADOS.md).
> Anterior: [Medida observacional de producción: una conversación viva de 227.000 tokens](RESULTADOS-2012-medida-observacional.md) · Siguiente: [Qwen4 al día con la receta completa (geometría `q4_lite`)](RESULTADOS-2312-qwen4.md)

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
implementé como knob propio opt-in y lo medí en dos fases y un caso dirigido. La cadena
completa sí funciona y da la magnitud de lo que ahorra: el espejo restaura **81.135 tokens en
641 ms** frente a **23.550 ms** de prefill en frío del mismo binario. Pero la primera versión de
la puerta saltó la lectura y **perdió ~0,7 s**: no conocía ni el coste fijo de una pasada ni la
tasa real de lectura. Corregida con costes medidos (coste fijo por medición + tasa aprendida de
la propia ruta), la puerta pasa a leer correctamente (**52.090 tokens en 369,1 ms**).

Con esos costes realistas, saltar la lectura solo compensaría con entradas de más de **2,3 GiB**, y
las entradas de esta caja rondan **1,85 GB**: la guarda no tendría caso nunca aquí. **Archivada**
sin promoverla a la rama de la era, con la rama de estudio conservada. Lo que sí se quedó es el
suelo de RAM libre para el espejo (`--conversation-cache-min-free-mib`), que sí tenía caso: el flag
**viene de la rama de Vop3p que yo estaba portando**, y lo nuestro fue bajar su suelo de fábrica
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
Compact, en máquinas distintas a la mía) y ese par 58-67/3090 ya no aparece; no lo uso como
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

