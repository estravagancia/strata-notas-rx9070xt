# Qué es propio nuestro y qué es la idea general

Fecha: 21-12-2026.

Este documento nace de una autocrítica. Al documentar la ventana K/V elástica
([LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A13) dijimos, en esencia, que «nadie hace
lo de subir el techo y pagar por uso». Es una frase que se quedó corta: la economía
que describe es viejísima y la hicimos nuestra por un camino que merece contarse tal
cual. Aquí queda la frontera honesta entre lo nuestro y lo ajeno, con las fuentes
de cada lado.

Nota de método: lo propio está respaldado por mediciones de esta caja con fecha y
versión del motor (igual que en el resto del repo). Lo externo está citado con
fuente directa re-auditable (paper, docs o PR con su fecha). Los negativos dicen
dónde y con qué patrón se buscó.

## Respuesta corta

La idea general **no es nuestra**: la economía de «pagar por uso, no por techo» es
el fundamento del K/V paginado desde 2023 (vLLM, PagedAttention) y, antes de eso,
de los sistemas operativos (memoria virtual y paginación, 1962). Un sistema paginado con pool fijo ya tiene el techo grande gratis: la frontera de contexto es config, no
reserva.

Lo propio, con la cota puesta, son tres cosas acotadas:

1. **La realización en la línea de slots estáticos de llama.cpp.** Nuestro motor
   reserva los slots del contexto al arrancar; activar aquí el crecimiento de la
   ventana en ejecución (VMM, pasos de 8.192 celdas) y medir el ciclo completo en
   esta familia de tarjetas —que upstream había dejado «until they are tested»— no
   lo trae nadie publicado con nuestros números.
2. **La experiencia medida que invierte el consejo habitual.** Con ventana elástica,
   **subir el techo de contexto mejoró la experiencia y no costó memoria por adelantado**; con la ventana estática el consejo contrario («con poca RAM, baja el contexto») era correcto. La inversión está medida el 20-12 y no la publica nadie con esas cifras.
3. **La capa que hace el techo alto asequible.** La caché de conversación en disco
   (kv-disk, port propio del parche CacheKV) y el journal KV propio, con sus guardas de RAM: la sesión sobrevive al reinicio del motor y se restaura en milisegundos. Sin esa capa, el techo alto se paga con re-computación, y de hecho eso es lo que llama.cpp eligió en diciembre de 2026 para el mismo problema.

## Lo que el mundo hace desde hace tiempo

### La paginación, 1962

El propio paper que fundó el K/V paginado declara su ascendencia: PagedAttention
está «inspirado en la idea clásica de paginación (Kilburn et al., 1962)» de los
sistemas operativos («Efficient Memory Management for Large Language Model Serving
with PagedAttention», Kwon et al., SOSP '23, arXiv 2309.06180, §4.1; la referencia
de Kilburn es el paper de los multisistemas operativos, 1962). Separar lo lógico de
lo físico y asignar conforme se usa es un principio de 60 años.

### vLLM, 2023: «pagar por uso» ya era el diseño

El paper de PagedAttention (SOSP '23, 23–26 de octubre de 2023) describe justo la
economía que nosotros redescubrimos: el gestor permite al motor «crecer
dinámicamente la memoria de la caché K/V sin reservarla por adelantado para todas
las posiciones» (original: «dynamically grow the KV cache memory without reserving
it for all positions in advance», §4.2). En vLLM:

- La memoria física es un **pool** de bloques de tamaño fijo que se allocate al
  iniciar el gestor de caché: «allocamos todos los bloques de K/V al inicializar el
  gestor de caché K/V como un pool de bloques» («allocate all KVCacheBlock when
  initializing the KV cache manager to be a block pool»,
  `docs/design/prefix_caching.md` del repo oficial).
- Cada request tiene una **tabla de bloques** (lógico→físico); los bloques físicos
  se toman del pool conforme la secuencia crece y se devuelven al terminar.
- **Subir `max-model-len` no asigna memoria**: es una frontera de config sobre el
  pool. El techo grande ya es gratis por construcción.

Cuando el pool se agota, el scheduler de vLLM hace preemption (pausa la request de
menor prioridad) y la reanuda re-computando; su caché prefija usa hash por bloque y
una LRU que protege las raíces de prefijo (las colas se evacuan antes). En resumen:
techo grande gratis + crecimiento por uso **es el modelo nativo de vLLM desde 2023**
(y el de SGLang desde 2024 con RadixAttention).

### SGLang, LMCache, MLX: la misma economía por otras vías

- **SGLang** mantiene el K/V en un radix tree con LRU («nuestra propuesta retiene
  la caché K/V tanto de los prompts como de los resultados de generación en un
  radix tree», blog LMSYS, 17-01-2024) y desde 2025 lo jeraquiza: «HiCache
  organiza la memoria de la GPU como L1, la memoria del anfitrión como L2 y el
  almacenamiento distribuido como L3» (`docs/advanced_features/hicache_design.md`).
  Eso es lo mismo que hace nuestro kv-disk, pero con índice por contenido y entre
  instancias.
- **LMCache** convierte el K/V en estado persistente fuera del motor: «un KV
  persistent y en niveles (...) habilitando reutilización entre solicitudes,
  sesiones e instancias del motor» y gestiona el K/V como un daemon separado «para
  que la caché K/V no se pierda incluso si el motor de inferencia falla» (README
  oficial). Nuestro kv-disk cae en la misma familia.
- **MLX** (Apple, `mlx-lm`) trae la versión más simple y literal de nuestro
  crecimiento escalonado: su `cache.py` mantiene el buffer «creciendo la caché» en
  incrementos fijos (`new_size = min(self.step, self.max_size - prev)`, §
  `_update_in_place`). El mismo patrón de «pasos» que nosotros usamos con 8.192
  celdas, aplicado a una sola conversación.

Ningún sistema paginado serio necesita «techo elástico» como nombre: para ellos esa
economía es el funcionamiento normal.

## Lo que sí es nuestro (acotado)

Un cuadro para poner cada cosa en su sitio:

| | Techo de contexto | Memoria K/V | Al llenarse |
|---|---|---|---|
| vLLM / SGLang | `max-model-len`: frontera de config sobre pool fijo (subirlo no reserva) | bloques del pool conforme crece la secuencia | preemption + re-compute, o evacuar LRU protegiendo raíces |
| llama.cpp (línea unificada, 12-2026) | fijo, reservado | charco compartido entre slots | pausar y re-computar (PR #33562, fusionado 18-12-2026) |
| esta caja (motor `0.1.85.1`, 19–20-12) | `--max-context` grande (236.000), sin reserva | ventana que **crece en ejecución** (VMM, pasos de 8.192) | la guarda de RAM rechaza **capturas**, no generaciones; la sesión se restaura del disco |

### 1. Esa economía en un motor de slots estáticos

La diferencia de partida: los motores de la línea llama.cpp reservan los slots del
contexto al arrancar. Aquí eso era literal: el motor apagaba la ventana elástica y
lo decía en el log (`--kv-grow is off`) en todos los arranques de la era anterior.
Cuando la activamos (ver «cómo llegamos» abajo), el ciclo completo quedó medido en
esta caja la tarde del 19-12 (base v0.2.34, motor `0.1.84.1`, brazo de prueba):
arranque con `elastic K/V: 16384 of 131072 cells`, crecimientos escalonados hasta
las 131.072 celdas (1,55 GiB) con **cero `could not grow`** en los tres arranques
del experimento, ciclo en ambos sentidos (una sesión re-estiró la ventana desde
65.536 hacia arriba) y restauraciones cross-restart con lo elástico encendido (de
109.824 tokens en 900,5 ms). Como efecto no buscado, la reserva fija de K/V en
VRAM costaba el doble de streameo de expertos que la ventana elástica
(~23,9 swaps/ventana frente a 51,9–55,6), con el decode sin regresión.

Ese terreno estaba sin probar por el propio upstream: su auto-encendido llega hasta
otras familias de tarjetas y la nuestra (Navi 48, que este runtime reporta como
gfx1200/gfx1201) quedaba «hasta que se prueben» («until they are tested»). El
negativo «en la línea llama.cpp nadie sube un techo `n_ctx` estático durante la
ejecución» es un negativo con método (despiece del 21-12 sobre llama.cpp e
ik_llama.cpp con ese patrón): llama.cpp fusionó el 18-12-2026 el PR #33562 «pausar
y re-computar una solicitud cuando la caché K/V unificada está llena» — la política
opuesta para el mismo «cuando se llena», coherente con no tener capa de restauración
persistente; ik_llama.cpp fue por otro lado el 21-12 (PR #3215, checkpoints de
contexto anclados en la frontera del prefijo común —primo hermano de nuestros
checkpoints de cliente—, sin crecer la ventana).

### 2. La lección medida del techo

Con ventana estática el consejo heredado era razonable: con 62 GiB de RAM, bajar el
contexto. Con la ventana elástica se invierte, y lo medimos (entrada del 20-12 en
[RESULTADOS-2012-medida-observacional.md](RESULTADOS-2012-medida-observacional.md), motor `0.1.85.1`, brazo de producción con
`--max-context` 236.000):

- Con el techo anterior (131.072), la conversación que lo cruzaba perdía el prefijo
  de golpe («157.790 tokens = 0 reutilizados», 49 s) y cada turno extra lo pagaba.
- Con el techo subido a 236.000, el mismo tráfico respondió turnos de ~0,5 s a
  ~190.000 de contexto; la sesión llegó a **227.876 tokens vivos** con la cola más
  estrecha medida en esta caja (1 de 262 generaciones por debajo de 45 tok/s).
- El coste existe, es lineal y solo aparece al reiniciar sin foto: el prefill en
  frío midió plano ≈ **tokens ÷ 3.300** (50,2 s a 169.414; 66,9 s a 221.955), y por
  encima de ~170k (con la RAM libre de aquella noche) la guarda rechaza las capturas del
  disco (620 rechazos
  «RAM floor admission refused» en toda la noche; 309 en el proceso largo). Decisión de la caja: asumirlo.

Regla práctica publicada: **techo generoso + vigilar el decode y la guarda de RAM,
no el número del techo.** Que nosotros sepamos, nadie más documenta esta
inversión del consejo con mediciones; el mecanismo (pool + paginación) sí lo inventó
otro.

### 3. La capa que hace asequible el techo alto

En un sistema paginado el pool físico es el techo real: el techo lógico grande es
gratis porque la memoria no puede crecer más que el pool. Aquí la caja va al revés
por construcción: casi todo el modelo vive en RAM de sistema y el K/V puede
sobrevivir al motor. Lo que hace económicamente posible el techo alto es la capa
propia: la caché de conversación en disco (`--conversation-cache-persist` + el
escritor asíncrono), el journal KV incremental propio (A11) y sus guardas de RAM.
Sin esa capa, «techo alto» habría significado pagar re-computación en cada corte —
los ~50 s de prefill frío que medimos cuando la foto falta— y la política de
llama.cpp (#33562, pausa + re-compute) habría sido la correcta también aquí.

## Qué nos diferencia de lo visto fuera, y cuándo importa

La comparación del apartado anterior deja una pregunta legible: si la economía ya
existía, ¿por qué no nos limita lo que limita a los demás, y dónde sí nos ganan? La
respuesta cabe en cuatro diferencias de perímetro, cada una con sus circunstancias.

### 1. El perímetro de hardware: una caja doméstica contra un pool de servidor

vLLM y SGLang asumen el modelo residente en la GPU y el pool de K/V es lo que
sobra de la VRAM. Aquí el modelo **no cabe en la GPU**: el pack IQ3_S ocupa 83,6 GB
en disco y casi todo vive en RAM del sistema (62 GiB en esta caja) mientras los
expertos se streamean hacia 16 GiB de VRAM. La consecuencia es estructural: la
ventaja de paginación de vLLM (partir lo lógico de lo físico dentro del pool) no
tenía dónde aplicarse —no había pool—; lo que faltaba era hacer crecer la ventana
del K/V que **compite con el streaming de expertos**. Y eso está medido aquí: la
reserva fija de K/V en VRAM costaba el doble de streameo de expertos que la ventana
elástica (~23,9 swaps/ventana frente a 51,9–55,6). La guarda que manda en esta caja
es el suelo de RAM, no el techo de VRAM; en los sistemas de servidor el techo sí es
el pool físico.

**Cuándo transplante tiene sentido y cuándo no**: la idea propia (crecer la ventana
en un motor de slots estáticos) importa donde la capacidad es el cuello de botella
—GPU de consumo, modelo que no cabe, RAM de sistema grande—. Si el modelo completo
cabe en la VRAM, el paginado nativo de vLLM ya da la misma economía y no hay nada
que trasplantar. Un dato externo confirma el perímetro, no el método: AMPERE (mismo
motor sobre otra tarjeta AMD de 16 GiB, cifras auto-declaradas) documenta el
thrashing al llenarse la VRAM en el escritorio: «Linux amdgpu TTM evicts allocations
to GTT and decode drops sharply» y lo corrige subiendo «--vram-reserve»; aquí lo
evitamos con VMM y guardas — misma familia de problema, otra vía.

### 2. Una conversación frente a muchos requests

Las políticas de llenado de los sistemas de servidor (preemption de la request de
menor prioridad, evacuación LRU entre conversaciones) son políticas **entre**
requests: existen porque hay varias secuencias compitiendo y alguna se puede
sacrificar. En esta caja hay un usuario interactivo a la vez: no hay request a la
que pausar, y la política coherente es la contraria —rechazar escrituras y capturas
(guarda de RAM, 620 rechazos en la noche medida), nunca generaciones. Los números que
publicamos son decodificación de un solo stream (p5 46,1–52,8 tok/s en los tramos de
~200k a 228k; 59,2 por debajo de 169k) y no son comparables con el throughput agregado que
miden vLLM/SGLang;
tampoco podrían serlo: los despiezamos por mecanismo, no por cifra.

**Cuándo nos ganan fuera**: en tráfico multiusuario concurrente, la preemption con
re-compute y el LRU que protege raíces (vLLM, SGLang, ik_llama) son más maduros que
nada de lo que esta caja pueda ofrecer; nuestro modelo de un solo brazo activo por
arranque no compite ahí.

### 3. La decodificación especulativa como condición habitual de nuestras medidas

Toda la experiencia del techo está medida con decodificación especulativa encendida, y aquí
hay que decir qué cabezal: la cifra que cito abajo (109.714 borradores aceptados de 170.313,
64,4 %, la noche medida: 20-12, motor `0.1.85.1`) la servía el brazo `spec5kv16` con
**cabezal MTP y `--spec 5`** — su config publicada lo dice (`"drafting": "mtp"`). *(Añadido el
30-12: esta frase decía «DFlash2», que es el borrador de otros brazos IQ3_S de eras anteriores,
no el de la ejecución medida; la cifra no cambia, cambia a quién le pertenece.)* DFlash2 sí estuvo
encendido en el IQ3_XXS de octubre-noviembre. Lo que no cambia es la condición que quiero dejar
clara: la interacción que nos importa —crecer la ventana y conservar el
funcionamiento del borrador— salió bien y la verificamos (cabezal de borrador
completo en cada arranque, decodificación plana a 105–123k con la ventana
estirándose), pero es una condición del resultado: **la lección «el techo no cuesta»
está medida con especulación activa**; sin drafter, la cola y el balance del
experimento serían otros y no lo afirmamos fuera de esas condiciones. El estado del
arte externo de borradores (EAGLE, MTP, suffix decoding en vLLM/SGLang) es rico,
pero lo mide sobre serving multi-request; nuestros **+5,5 % de chat con DFlash2** (03-11,
motor `0.1.56`, IQ3_XXS, contra el control MTP) y el
+3,8 % del brazo Qwen4 pertenecen al otro mundo (un usuario, MoE en RAM).

### 4. Nuestra debilidad estructural frente a fuera: el índice, no el crecimiento

Donde fuera son objetivamente mejores que nosotros es en **cómo indexan** la
reutilización: vLLM (hash de bloque encadenado al prefijo), SGLang (radix tree),
LMCache (hashes rolling por chunk), ik_llama (frontera del prefijo común calculada
al promptear). Todos indexan **por contenido**; su K/V sobrevive cambios de flags,
de motor y se comparte entre requests. El nuestro se indexa **por la línea de
mando completa** (argv): cambiar un flag invalida el disco, y lo pagamos medido
(cada cambio de config en el experimento del 19-12 costó un prefill en frío por
brazo). Lo decimos sin adornos: es nuestra mayor desventaja estructural y la idea
transferible nº 1 del despiece (clave por hash de contenido con salt explícito para
cuando toque cuantizar o invalidar).

### Cuándo se aplica todo esto, resumido

| Circunstancia | Qué gana |
|---|---|
| GPU de consumo + MoE que no cabe en VRAM + RAM grande (esta caja) | ventana elástica + guardas + K/V en disco: la economía de pagar por uso traída a slots estáticos |
| Modelo completo residente en VRAM de servidor | paginado nativo (vLLM/SGLang): el techo ya es gratis, el nuestro no aporta nada |
| Muchas conversaciones concurrentes | preemption + LRU protegiendo raíces; nuestra política de «rechazar capturas, no requests» no está diseñada para competir ahí |
| Sin capa de restauración persistente | pausa + re-compute (lo que eligió llama.cpp en #33562) es la decisión correcta |
| Sesión larga de un solo usuario con cortes frecuentes del motor | capa persistente (nuestro kv-disk/journal; LMCache en server): restaurar en ms, no re-computar en decenas de s |

## El filtro en acción: dos ideas externas, un sí y un no (21-12)

La frontera que este fichero defiende no se sostiene con declaraciones, sino con decisiones de
transferencia. Estos días hubo dos casos completos, en direcciones opuestas.

**Sí: `STRATA_ROUTE_TAIL_SKIP`.** La receta viene de un fork que sirve el mismo modelo en una
RTX 2080 Ti y atribuye al knob **+18-24 % de decode**. No transferimos esa cifra: primero leímos
en nuestro fuente qué hace exactamente el knob (omitir el expert no acertado que todos los tokens
de la ventana enrutarían en puesto ≤ 7 — estaba dentro de nuestro motor desde hacía meses, OFF por
defecto; y contra lo que supusimos al encontrarlo, el fuente sí lleva nota del motivo desde el
19-11: fue decisión del propietario al recibir avisos de menor calidad), y después lo medimos aquí con la receta de producción y la identidad
de chunk, slots y perfil auditada: **+19,45 % en chat, +14,75 % en agente**, sin regresión en
prefill ni TTFT. Hubo gate de calidad antes de adoptarlo (top-1 90,05 %, KL medio 0,081, PPL
levemente mejor) y la adopción quedó acotada por el usuario a los brazos donde había evidencia.
La casualidad de que su número y el nuestro se parezcan **no** es una validación: son otras
máquinas, otras suites y otra base de comparación.

**No: la guarda de coste de lectura.** Otro fork decide si compensa leer el espejo en disco o
re-procesar el prefijo. La implementamos con tests, la probamos en dos fases y un caso dirigido y
la calibramos con costes medidos. Conclusión: en esta caja **no tiene caso** — solo compensaría
con entradas de más de 2,3 GiB y las nuestras rondan 1,85 GB. Archivada. La idea no estaba mal:
lo que no transfers fue su forma de usar la máquina (ellos escriben y leen espejos mucho mayores).

**El mismo aviso con un modelo.** La ficha de NemoChonk-Nano-95B-A7B promete 58-67 tok/s en una
RTX 3090 con ~52 GiB de expertos en RAM; aquí, con 16 GiB, midió **2,7 tok/s**. Ninguna cifra
cruza el perímetro: es el punto 1 de este fichero, otra vez, en formato de ficha comercial.

### El filtro al día: tres casos más (22-12)

**No, sin gastar un brazo: Muse-Glimmer-1.5-30B.** Llegaba con el aliciente justo que esta caja
necesita —reside entero en GPU (8,30-10,75 GB «On GPU»), o sea, no paga PCIe— y hasta su motor ya
está dentro de Strata en la rama principal. Aun así no abrió prueba, y conviene ver por qué: decide
la **aritmética de parámetros activos**, no el tamaño del modelo residente. Un denso de 29,6 B a
~3 bpw lee unos 10 GB por token; nuestro MoE activa ~3 B y lee del orden de 1,5 GB. Ese factor ~7
de lectura por token da un techo teórico de 50-60 tok/s frente a los 90+ medidos [inferencia
propia]. Y la calidad no se puede cruzar: las recuperaciones de su ficha están medidas sobre otra
base, y él mismo admite que invertir IQ3_S/IQ3_XXS es ruido. **El filtro funciona sin banco**: hay
descartes que se cierran con aritmética y una ficha leída entera, y así no se gastan los ~30 GB de
un brazo. La postura la fijó el usuario: «lo probaría una vez y volvería a Qwen3.8-Flash-Next».

**Sí medimos y dijimos que no: el vocabulario de borradores re-rankeado.** Una idea externa con
pista concreta (el paper FR-Spec y un hilo abierto de llama.cpp donde reportan +9 % «caliente» con
**este mismo modelo** en otra máquina). La reproducimos con nuestro propio tráfico real de agente y
obtuvimos la mejora que prometía en su mecanismo: **+2,75 puntos de aceptación, consistente 4/4**. Y
no se convirtió en velocidad: el cuello de esta caja está en traer expertos por PCIe, no en el
cabezal del borrador. El propio hilo avisa de dónde deja de pagar. **La lección para la frontera:
aceptar una idea externa hasta su medición y aun así no adoptarla es un resultado**, y la cifra
ajena que «coincide con el mismo modelo» tampoco transfiere —otra máquina, otro cuello—. Descarte
completo en A16 de [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md).

**No a actualizar: la revisión de las bases nuevas (`.37`/`.38`).** Podría parecer lo contrario —
más funciones, más knobs nuevos— pero aquí sí aplica el perímetro propio. La sonda devolvió dos
datos que deciden sin construir nada: **ningún parche nuestro fue absorbido** hasta `.38` (el
journal KV y el interruptor de ruteo seguirían siendo nuestros) y una reconstrucción en seco sobre
esas bases **se detiene en el commit 2/262** de nuestra serie con tres conflictos gordos, todos
atribuibles a un único monolito ajeno. La regla que sale es la contraria a la de «actualizar por
si acaso»: el coste de una era de captura no depende de cuántos commits haya por delante sino de si
upstream tocó **nuestro territorio**; acumular releases que no lo reescriben solo añade trabajo
mecánico. Decisión del usuario: esperar, con dos gatillos explícitos y una sonda de vigilancia de
deriva escrita en el sexto addendum de [CAMBIO-DE-ERA-ADDENDUM-06.md](CAMBIO-DE-ERA-ADDENDUM-06.md).

### Qué hacen otros, y qué toca esto de lo que afirmamos (sondas propias, 21-12)

- **`ik_llama.cpp` #3215** (fusionado 21-12): «add 'lcp' context checkpoint eviction strategy for
  agentic workloads». Su cuerpo nombra los mismos clientes que usamos nosotros (un CLI de agente
  con subagentes que arrancan de un prefijo compartido). Es **nuestro patrón de cliente nombrado
  desde fuera**; la diferencia es que ellos vuelven política explícita la preservación de ese
  prefijo (`--ctx-checkpoints`) y nosotros lo resolvemos con el espejo en disco más el
  checkpoint del cliente, sin política declarada. Verificado con `gh api`.
- **`llama.cpp` #35301** (fusionado 21-12): «moe-cache: Add MoE Cache Warmup», ON por defecto:
  llenar el charco de expertos al cargar el modelo. Es el mismo objetivo que nuestro
  `STRATA_ADAPT_MID` (calentar la cobertura durante el servicio), alcanzado en otro momento: en la
  carga. Verificado con `gh api`.
- **`llama.cpp` #33562** (fusionado 18-12): pausar y re-computar cuando el charco K/V unificado se
  llena. Sigue siendo la decisión contraria a la nuestra, y la que su forma de servir (muchos
  requests compartiendo un pool) hace razonable: ver la tabla del apartado «Cuándo se aplica todo
  esto». Verificado con `gh api`.
- **Nibbler** documenta en su README una tabla de calidad de su caché de conversación en 8 bits:
  «`--kv8` … holds 1.86x the context in the same memory) changes nothing measurable at these
  lengths», con las cifras y sus errores. Es un segundo datapoint externo a favor de llevar K/V en
  int8, como hacemos en el brazo `spec5kv16`. Honestidad obligada sobre el alcance: el propio
  README añade «Its effect at long contexts is **not** measured here» — y el nuestro es justamente
  el caso largo. No nos confirma ni nos desmiente; solo baja el coste del argumento.

Ninguno de estos puntos cambia la frontera de este fichero: sigue estando en el perímetro de
hardware (punto 1), en la forma de una sola conversación larga (punto 2) y en que nuestras medidas
se toman con la especulación funcionando (punto 3).

## ¿Cómo llegamos a esa idea? La genealogía honesta

La idea no nació de imitar a vLLM: el despiece del estado del arte se hizo después
(21-12). Nació de auditorar un flag zombi. La cadena real:

1. **El flag llevaba meses apagado sin que nadie lo supiera (era anterior →
   23-11).** El motor trae el mecanismo desde antiguo (`vmm.cpp` con las llamadas de
   reserva/mapeo de memoria de ROCm) y el argumento `--kv-grow` figuró en nuestras
   configs desde la primera de la era actual. Pero el motor lo apagaba siempre: en el
   histórico de un brazo, `grep -c 'kv-grow is off'` = 46 arranques. Dos blockers lo
   impedían — una reserva fija de K/V residente y un entorno que desactivaba el
   VMM—, y estaban allí «sobrante copiado de receta upstream», sin ningún registro de
   medición o intención. Un borrador nuestro de octubre ya había rozado el tema
   (`patches/era-anterior/C5-borrador-vram-elastic-hip.md`: el motor «incluye la
   ruta HIP VMM para esta plataforma pero deshabilita su uso de K/V en esta
   configuración»); el presagio existió, el camino estaba cerrado.
2. **El disparador fue una pregunta de auditoría (19-12): «¿sobrante o
   intención?»** Al auditar la config, la respuesta fue «sobrante». Y al leer el
   fuente del motor, las piezas encajaron: el gate real de la ventana elástica exige
   quitar esos dos blockers; el defecto de la ruta de crecimiento en ROCm **se había
   arreglado en la base v0.2.34** sin que aquí lo supiéramos; otras familias de
   tarjetas ya lo usaban, con datos publicados en los docs upstream (slots +28 % en
   una R9700; en otra tarjeta, quitar la residencia fija dio la misma velocidad con
   +1,5 GiB libres); y la nuestra quedaba explícitamente «hasta que se pruebe».
3. **Experimento en un brazo de prueba, no producción (decisión del usuario).** Los
   blockers fuera de un brazo de test (con respaldo para volver). Primeras
   evidencias vivas en esta familia de tarjetas: ventana elástica declarada al
   arrancar, crecimientos limpios en una sesión real, cero fallos, coste de entrada
   nulo frente al arranque anterior.
4. **Informe de cierre (19-12, misma tarde):** tres arranques sin una sola alarma,
   techo 131.072 alcanzado y re-estirado en ambos sentidos, restauraciones
   cross-restart por encima de 100k tokens en <1 s, y la mitad de streameo de
   expertos como efecto colateral. Veredicto: la ventana elástica era mejor que la
   reserva fija en esta caja.
5. **El usuario decidió escalar y estirar.** Extenderlo a todos los brazos IQ3_S,
   crear un brazo dedicado (especulación 5, K/V en int8) y **subir `--max-context`
   a 236.000** (20-12). La sesión de 227.876 tokens de uso real convirtió la
   sospecha en la lección publicada: con ventana elástica **se paga por uso, no por
   techo**.
6. **Después vino el estado del arte (21-12)**, para responder a la pregunta
   honesta de «¿esto lo inventamos nosotros?». Respuesta: la economía, no; el
   trasplante y la medición, sí.

La lectura que deja la genealogía: un cambio de config «bueno» puede nacer de
auditar un flag que nadie recordaba por qué estaba ahí; y lo que volvió rentable el
techo alto fue una capa propia (K/V en disco + journal) que el motor base no traía.

## La corrección, declarada como corrección

La frase que dijimos («la idea del techo elástico no la trae nadie») era demasiado
amplia. Lo que sostiene el despiece, con su método explícito, es: **entre los repos
de la línea llama.cpp examinados con el patrón «subir un techo de contexto estático
en ejecución», ninguno lo hace.** Los sistemas paginados (vLLM desde 2023, SGLang)
llegan a la misma economía por otro camino, y en ellos el techo grande ya es gratis.

La afirmación defendible, que es la que queda de pie:

> La economía de crecer-por-uso es vieja (paginación de SO, 1962; K/V paginado,
> vLLM 2023). Propio de esta caja es haberla llevado a un motor de slots estáticos
> de la línea llama.cpp —activando un mecanismo del propio motor que upstream dejó
> sin probar en esta familia de tarjetas— y haber documentado con mediciones que el
> efecto de subir el techo mejora la experiencia y no se paga por adelantado.

## Notas de método y confianza

- **Cifras propias** (19-12, 20-12): medidas en esta caja con la versión del motor
  indicada; los detalles completos, en A13 y en la entrada del 20-12 de
  [RESULTADOS-2012-medida-observacional.md](RESULTADOS-2012-medida-observacional.md). La comparación cross-restart de este documento
  usa la pareja ya publicada (restaurar 109.824 tokens en 900,5 ms frente a prefill
  frío ≈ tokens ÷ 3.300).
- **Citas externas** (todas con su enlace también reunido en [CREDITOS.md](CREDITOS.md)): paper de
  PagedAttention (arXiv 2309.06180, SOSP '23), docs de
  diseño de [vLLM](https://github.com/vllm-project/vllm), blog de LMSYS para
  [SGLang](https://github.com/sgl-project/sglang) (2024) y sus docs de HiCache (2025),
  README de [LMCache](https://github.com/LMCache/LMCache), `cache.py` de
  [`mlx-lm`](https://github.com/ml-explore/mlx-lm), PRs #33562 (llama.cpp, fusionado
  18-12-2026) y #3215 (ik_llama.cpp, fusionado 21-12-2026). Verificadas el 21-12;
  los estados de repos (estrellas, actividad) no se publican porque caducan.
- **Negativos**: el único negativo con alcance («ninguno sube el techo estático en
  ejecución») está acotado a la línea arquitectónica y al patrón de búsqueda
  declarados arriba. No afirmamos precedentes que no hayamos leído.
