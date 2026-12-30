# Lo que NO funcionó (y no lo repitas)

Todo esto se midió en esta caja con el protocolo en frío. Un negativo documentado vale
tanto como un positivo: son ideas que cualquiera (incluido yo mismo dentro de seis
meses) podría volver a intentar.

Este fichero tiene dos bloques: **era actual** arriba y debajo el **Histórico** de la era
anterior, tal como se publicó. Contexto del corte: [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md).

# ERA ACTUAL — descartes y obstáculos sobre el clon (v0.2.16 → v0.2.46 sondeada; en uso `0.1.93.3` sobre v0.2.41 con tres portes sueltos, desde el 30-12)

## La receta del «espejo» (serve y docs de tags oficiales sobre el checkout viejo) → se rompió con v0.2.16

Durante un mes mantuvimos el servidor y la documentación del checkout local como espejo del
tag oficial, reaplicando encima nuestros parches. v0.2.16 reestructuró el proyecto upstream
(`app/`, `engine/`, `terminal/`) y las rutas del espejo dejaron de existir; el ciclo se cerró
sin hacer el porte (allí, ADR-048). Moraleja: una técnica de mantenimiento que depende de
rutas ajenas caduca sin avisar. La solución fue un clon anclado al tag (ADR-U01), no seguir
re-portando a mano sobre dos historias mezcladas.

## Base v0.2.15 sin IL-mmvq (`0.1.61.90`) → chat −1,35 %/−3,85 %, agente −3,08 %/−1,99 %

Medido el 17-11 en el espacio anterior con su pareja de control: la base nueva **sin** el IL
portado perdía contra nuestro `0.1.57.91` teniendo además mejores borradores. De ahí la regla
fija de esta era: ninguna versión intermedia sin IL-mmvq (allí, T33/ADR-047).

## Compilar con el SDK ROCm 10.3 «a la primera» → los `.cu` se compilaban como CUDA

Los paquetes nuevos no propagan el flag de compilación HIP; sin él la build mezclaba
sintaxis y fallaba. Hubo que añadir ese flag a mano (`p5-rocm-sdk-103-build.patch`). No es
un problema de rendimiento, pero es el obstáculo real si quieres repetir el `.91` en tu caja.

## La verificación de paridad IL de upstream → apagada para HIP

La prueba existe pero está colgada del camino CUDA y el preset HIP la desactiva: tal cual,
no servía para verificar ningún porteo en AMD. Se parcheó (A1/A2 en
[LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md)); sin ese parche no hay forma dura de comprobar la
paridad bit a bit aquí.

## El test de instantánea de conversación → no compilaba en ningún build

Un defecto que encontramos al construir: las fuentes del test leían duplicado y el target no
compilaba (ni en CUDA). Lo arregla `p1-dedupe-snapshot-sources.patch`. Nada que ver con el
rendimiento, pero lo encontrarás si construyes los tests.

## Esperar ganancia de cada tag oficial → casi todos los A/B del tramo midieron plano

Cuatro de las siete promociones entre el 22-11 y el 14-12 (v0.2.20, v0.2.22, v0.2.29,
v0.2.31) dieron A/B plano dentro del ruido medido. No fue tiempo perdido —el gate de
no-regresión es lo que mantiene la producción sana—, pero conviene decirlo sin adornos:
**actualizar mantenimiento no es gratis y casi nunca da velocidad**; la única ganancia del
tramo (la de v0.2.21, +7,3 % en 4K) vino de un cambio ajeno. Tablas: [RESULTADOS-2211-1412-cadena.md](RESULTADOS-2211-1412-cadena.md).

## Seguir subiendo de versión «por si acaso» → v0.2.23/.24/.25 no merecieron fase

Revisadas notas y código: lo único que tocaba nuestra ruta era un opt-in de determinismo que
no pedimos, y ningún fix de nuestros fallos conocidos. La decisión (allí ADR-U06) fue no
abrir fase sin un disparador concreto; el siguiente saltó tres tags de golpe sin coste extra
por los rebases en seco. No toda versión nueva exige trabajo: primero la cuenta de conflictos.

## El desvío a un modelo más grande (Qwen4 35B, 08–10-12) → no entra y la variante pequeña pierde calidad

Con el contexto que uso de verdad (≥64.000), la memoria KV y los expertos residentes de
ese modelo no caben en esta tarjeta; con descargue parcial los datos de la comunidad y las
sondas propias apuntaban a velocidades inhábiles. Y su cuantización más pequeña
(GSQ-RCO-IQ3_XXS), medida con nuestro propio yardstick de top-1/KL contra la Q6, perdió
**~7 puntos de acierto** (86,6 % frente a 93,7 %, con el KL ×3,2; lo peor, en el segmento de
agente). Producción otra vez en IQ3_S el 9-12. El motivo del cambio de vuelta no quedó
escrito en el cuaderno, así que no lo atribuimos.

Posdata (17-12), para que el descarte no se lea como veredicto eterno: Qwen4 volvió como
**familia alternativa** por otra vía —motor principal con geometría q4_lite y cuantización
UD-Q8_K_XL, contexto >64k verificado en vivo—, conviviendo con IQ3_S sin sustituirlo. Lo que
sigue sin entrar es la vía que probé en diciembre. Ver A12 en
[LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md).

## `STRATA_DISK_CACHE_ASYNC` → sin beneficio medible (aun así se queda)

El A/B del 14-12 sobre el mismo motor (única variable: el flag) no mostró ganancia en el turno
normal y sí cero regresión. Se mantiene activo no por velocidad sino por la recuperación de la
conversación ante cortes —que esa misma noche demostró su valor en un incidente real—. Ser
honesto con esto importa: no todos los knobs que se quedan han ganado una medida de
velocidad. [Serie](benches/0.1.65-0.1.80/2026-12-14-diskcache-async-iq3-s/).

Segunda vuelta el 16-12 con la suite larga y brazo de visión: otra vez plano, y la métrica
objetiva —generaciones lentas— dio **cero en ambas caras**. El cierre definitivo llegó con uso
real: 1244 generaciones en un brazo sin el flag y cero lentas bajo presión de RAM. La
hipótesis «el flag async causa el escalón de velocidad» quedó descartada; la investigación
empezó por una sospecha y terminó con datos. [Serie](benches/0.1.81-0.1.83/2026-12-16-diskasync-long-vision-iq3-s/).

## Perfil de expertos «aprendido» vs uniforme — Qwen4 XLQ8 (17-12) → sin ganancia neta

El motor puede aprender un perfil de enrutado de expertos durante el uso real y cargarlo en el
arranque siguiente. Medido con A/B: gana +8,0 % en decodificación de 4K (coherente entre runs)
pero pierde −3,8 % en 16K; chat plano y agente contradictorio entre runs. No se adopta: los
configs siguen con el perfil uniforme estático. [Serie](benches/0.1.81-0.1.83/2026-12-17-profile-learned-qwen4/).

## El fallo #879 (valores «no número» en contextos largos) → estuvo años sin arreglo de fuera; existe en `v0.2.46` y ya lo llevamos porteado (cerrado 30-12)

Seis episodios bajo `0.1.69` fueron el disparador que reabrió la fase de rebases; tras la
búsqueda en el código de las versiones siguientes, **no hay fix del NaN** hasta v0.2.34
incluida (buscado `879`, `non-finite` y `NaN` en los commits de cada rango). Lo que sí funciona
es el diseño alrededor: el motor tira el estado, se reinicia, y la conversación vuelve desde
disco en segundos —el incidente del 14-12 a 71.577 tokens bajo `0.1.80.1` se recuperó así, con
un solo reintento visible para el usuario—. Y **el patrón cambió de forma el 18-12**: dos
eventos non-finite en la misma sesión bajo `0.1.84.1` a **28.547 y 36.199** tokens, cuando
todos los episodios previos estaban entre 52k y 80k. La recuperación volvió a funcionar en
ambos. El factor «contexto largo» deja de ser necesario; encaja con el reporte comunitario
del 15-12 (prefills frescos de ~32K en otra gfx12). Sigue sin acción posible nuestra: solo
monitor pasivo sobre el log EN USO.

**Actualizado (22-12, sondeado hasta `v0.2.38` y hasta la cabecera de `origin/main`):** sigue sin
fix. Los negativos con método: `git log v0.2.36..v0.2.38 --grep '#879' -i`, `--grep non-finite -i`
en ese rango, y `git log v0.2.38..origin/main --grep non-finite -i` → los tres vacíos. Lo que sí
lleva `.37` es refuerzo del manejo (no conserva caché al terminar ante un `nonfinite`), que es
contención, no arreglo [atribución abierta: inferencia sobre el contenido del commit monolítico].

**Cerrado (30-12): el arreglo existe — y ya lo llevamos puesto.** `git log --oneline
v0.2.41..v0.2.46 --grep '#879' -i` → **`521f582cf`**, que entra solo en **`v0.2.46`** (`git
tag --contains` no deja duda). Mi negativo del 30-12 hasta `.45` era correcto: el fix vive un tag más
allá de lo barrido, por eso lo pasé por alto. Su mensaje describe el mecanismo tal cual: en tarjetas
de ≤20 GiB (cita la RX 9070 XT) el empaquetado in-place de Q8_0 hacía que el kernel de matmul-vector
leyera pesos int8 como escalas FP16 → «NaN/Inf logits (#879)». Lo porteé el 30-12 como `50bf2d73f` y
viaja en el motor en producción `0.1.93.3`. Con nuestros pesos densos en Q6_K el guard es inerte en
nuestra config (inferencia por la auditoría de interruptores default-ON del 26-12, sin sonda
específica), pero el defecto era real y a partir de `.46` su activación automática sí cubre a quien use
Q8_0. La historia completa del hallazgo, en el octavo addendum de
[CAMBIO-DE-ERA-ADDENDUM-08.md](CAMBIO-DE-ERA-ADDENDUM-08.md). El issue de upstream está cerrado desde
el 15-12; el arreglo público llegó después.

## Un vocabulario de borradores re-rankeado con tráfico real de agente → aceptación +2,75 puntos reales, velocidad sin ganancia (22-12, `0.1.87.2`)

La idea venía de fuera y parecía barata: rankear el subset del cabezal MTP con generaciones
propias y trazas de agente en vez de texto humano (paper FR-Spec arXiv:2502.14856; en el hilo
abierto llama.cpp #25187 alguien reporta +9 % «caliente» con este mismo modelo en una Strix). Con
nuestro corpus real de noviembre-diciembre (40,8 MB) generamos un candidato de 55.789 ids que
cubría el 99,9 % del tráfico: las ocurrencias fuera del subset caían del 1,67 % al 0,06 %.

**Medido con protocolo limpio (n=4 por brazo, orden alternado, flags verificados desde `/proc`,
producción y OpenCode parados):** la hipótesis era cierta en su mecanismo y falsa en su beneficio.
Aceptación de borradores **58,0 → 60,75 (+2,75 puntos), consistente 4/4**. Y la velocidad no se
mueve: chat +1,97 % (3+/1−), decodificación a 4K **−1,98 % en las 4 parejas**, 16K +3,74 % con
dispersión del control mayor que el Δ, agente sin ganancia. El veredicto del usuario tras ver la
tabla: **sin cambio**.

**La lección (vale más que la cifra):** una mejora de aceptación real y reproducible puede no
convertirse en tokens por segundo si el cuello de la máquina está en otro sitio —aquí, traer
expertos por PCIe, no el cabezal del borrador [nuestra lectura, inferencia]. El propio hilo
externo avisa de «where it stops paying»: contextos largos o verificación dominante. Antes de
invertir en un subsistema, localizar el cuello. Artefactos conservados fuera de este repo para el
día que cambie el modelo: `~/Strata-data/mtp/dv-candidates/` y el corpus versionado. El detalle
completo, con sus números por pareja, en A16 de [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md).

## Portar los PRs abiertos del fork de las guardas (#9857 etc.) → no: esperar a v0.2.35+ (18-12, ADR-U12)

El fork ajeno que nos dio las guardas de bucle del agente tiene PRs nuevos aún abiertos
(WrittenCalls: re-renderiza el texto escrito por el modelo en los argumentos de herramienta y
preserva el prefijo KV; sus medidas: 3–5 fallos de caché de 24 → 0). No los portamos: su
beneficio está orientado al brazo Qwen4 y el uso principal de la caja es IQ3_S; además están
abiertos y «dirty» contra main. Si upstream los absorbe en v0.2.35+, el rebase los trae sin
trabajo nuestro. Descarte documentado, no olvido.

**Re-sondeado el 22-12 hasta `v0.2.38` (motor `0.1.90`) y la cabecera de `origin/main`:** siguen
sin absorberlos. La sonda: `git ls-tree -r --name-only v0.2.38 | grep -iE 'conversation_disk|journal'`
→ solo un fichero ajeno del panel de control; `STRATA_JOURNAL_KV` y `STRATA_DISK_CACHE_ASYNC`
ausentes en `.37` y `.38` (`git grep -c`, sin salida). Nuestro trabajo de espejo/journal **sigue
siendo nuestro** en cualquier base hasta la `.38`: los env que lo activan harían falta también
después de una adopción. El descarte se mantiene, ahora con la comprobación hecha sobre las bases
nuevas.

## El knob de prefill para gfx12 `STRATA_PF_FUSED_IQD` (PR abierto #10909) → no: nuestra quant no entra en su condición (22-12, sonda antes de gastar brazo)

Llegaba en un PR abierto de fuera (rama del autor sobre `origin/main`; 4 ficheros, +44/−2): un
opt-in de HIP para gfx12 — nuestra arquitectura — que permite que los `down` en i-quant,
`IQ4_XS` o `Q4_K` tomen el `native_w11_kernel` en **cualquier** gfx12, cuando hoy solo las
R9700 ≥28 GiB llegan a esas instancias (línea añadida por el diff, dentro de `d_covered_on`:
`if ((iq_down_format(t) || t == T_IQ4_XS || t == T_Q4_K) && d.w12 && …) return true;`, leída con
`gh api repos/Niko1221/Strata/pulls/10909/files`). El autor mide en una RX 9060 XT 16 GB (gfx1200,
Windows) prefill **+9,5 % / +16,3 % / +17,2 % / +17,9 %** en prompts de 1.124 a 24.484 tokens y
decode de −4,8 % a +6,2 %. Suena a nuestra caja. No la es, y se decide sin encender un brazo:

- **No está en nuestra base**: `git grep -c STRATA_PF_FUSED_IQD HEAD` sobre `v0.2.36` → solo
  aparece en nuestros propios archivos de memoria, en ninguna línea de `engine/`. No es
  encendible sin portar (su condición en `d_covered_on` + su entrada en el registro de ajustes).
- **Ningún `ffn_down` de nuestro modelo cumple la condición.** Sonda propia, leyerendo la
  cabecera GGUF de las dos partes del artefacto (`python3`, GGUF v3, 1.223 tensors; los ids de
  tipo son los de `ggml.h:390-432` de este árbol): `ffn_down*` = **86 `IQ4_NL`** (id 20),
  **48 `BF16`** (id 30), **9 `Q2_0`** (id 42), **1 `Q8_0`** (id 8). La condición del parche es
  `iq_down_format(t) || IQ4_XS || Q4_K`, y `iq_down_format` en nuestro árbol
  (`engine/src/prefill/moe_fused_iq.cu:179-181`) es solo `IQ2_XXS | IQ2_XS | IQ2_S | IQ3_XXS | IQ3_S`.
  Intersección: **vacía**.
- **Y ya estamos cubiertos por otra vía**: el propio motor lo declara en el registro de
  producción, en el arranque de las 23:27:44 — `línea 117665`: «chunks of 1024 tokens or more
  run **48 of 48 layers on the fused kernels**». No hay nada que re-rutear.

**[I] Conclusión**: el port saldría cero; el PR concierne a un brazo con `down` en
`IQ3_XXS`/`IQ3_S`/`Q4_K` (el del autor), no al nuestro. Se anota y no se gasta brazo. Menor y
por si acaso: `Q2_0` **sí** aparece entre nuestros `down` (9) y el knob tampoco lo cubre, así
que no hay un subconjunto aprovechable.

## Un modelo nuevo y llamativo: Muse-Glimmer-1.5-30B (ISTA GSQ-RCO) → descartado por aritmética, sin brazo abierto (22-12)

Apareció el 21-12 en el catálogo de Hugging Face (38.854 descargas al mes) y trae un detalle que
lo hacía interesante para esta caja: **reside entero en GPU** — los builds GSQ-RCO ocupan 8,30 a
10,75 GB «On GPU», con la embedding de tokens (2,69 GB) siempre en RAM. Es decir, evitaría justo
nuestro cuello de PCIe, por el que cayeron NemoChonk y el brazo Qwen4. El motor limpio de ese
modelo ya existe dentro de Strata: grepeando `origin/main` aparece un motor propio (`engine/src/
glimmer/hip/muse_q4_hip.cuh`, conversor, dialecto y visión) fusionado en `a722845c7`. Con sonda:
`git tag --contains dcdffb052` (el commit que lo anuncia) → **vacío**: no está en ningún tag,
tampoco en `.38`. Hoy no se puede instalar desde una release.

> [!NOTE]
> **Actualizado el 30-12, y la actualización cambia un hecho, no el descarte.** Re-sondeado con el
> mismo mando: `git tag --contains dcdffb052` ya **no** está vacío — aparecen `v0.2.39`, `v0.2.40`,
> `v0.2.41`, `v0.2.42`, `v0.2.43`, `v0.2.44`, `v0.2.45` y `v0.2.46`. O sea: el motor glimmer entró
> en las releases a partir de `v0.2.39` (y nuestro árbol, que parte de `v0.2.41`, también lo lleva:
> `git ls-tree -r --name-only v0.2.41 -- engine/src/glimmer` devuelve sus ficheros). Y en la caja hay
> montado un brazo para esa familia — `terminal/strata-glimmer-gsq-rco-iq3_xxs.json`, cuyo `exe` apunta
> a `component:strata-glimmer` (instalado el 26-12 como `shapes/glimmer/engine/0.1.94-linux-x86_64-hip-rx9070`)
> — **sin una sola medición registrada**. Así que la condición que planteaba abajo («si alguna release
> empaqueta el motor glimmer») ya se cumplió. Lo que no cambió: la aritmética del modelo denso de esta
> sección, que es el motivo del descarte, y el hecho de que seguir adelante exige pasar por la batería
> de calidad nuestra. El brazo glimmer queda como pendiente declarado en la portada, no como acierto.

**Por qué no abre una prueba (razonamiento explícito, no medición):** es un modelo **denso** de
29,6 B. La aritmética de parámetros activos decide el decode: nuestro Qwen3.8-Flash-Next activa
~3 B y lee del orden de 1,5 GB por token; un denso a ~3 bpw leería unos 10 GB por token, techo
teórico de **50-60 tok/s** en esta tarjeta frente a los 90+ medidos con especulación. Su ventaja
de residencia no compensa multiplicar por ~7 la lectura por token [inferencia propia, etiquetada].

Y **no hay evidencia cruzada de calidad posible**: las recuperaciones de cuantización que publica
su ficha (98,8 % en IQ3_S frente a 99,7 % en IQ3_XXS, con su propia admisión de que invertir esa
pareja es ruido) se miden sobre bases distintas a las nuestras; restarlas no vale. Su DeepSWE es
de una pasada y él mismo lo declara poco fiable. Para que un modelo entre aquí pasa por nuestra
batería (top-1/KLD, Divergence-300, MMLU/Aider/LCB, aguja en pajar), el trámite con el que
cayeron Inkling, Hy4 y NemoChonk.

**Postura del usuario, fijada el 22-12:** «lo probaría una vez y volvería a Qwen3.8-Flash-Next».
Queda como recuerdo, sin brazo ni prueba. Lo único accionable difuso: si alguna release empaqueta
el motor glimmer, eso sería contenido para una fase de modelos — no un motivo por sí solo. *(Esa
condición se cumplió el 26-12 con `v0.2.39` en adelante y el brazo montado sin medir: ver la nota de
arriba. El descarte por aritmética del denso sigue en vigor.)*

## NemoChonk-Nano-95B-A7B Ultra como modelo interactivo → descartado con la medición en la mano (20-12)

Un MoE de 95 B con ~7 B activos por token, probado porque **la documentación del propio motor** le
atribuía 58-67 tok/s (en una RTX 3090 de 24 GiB con su pack Compact y ~52 GiB de expertos en RAM del
host; la cifra y su fuente, con el aviso de que la ficha de hoy publica otros números, en
[RESULTADOS.md](RESULTADOS-2112-series.md) y [CREDITOS.md](CREDITOS.md)). En esta
caja: **2,7 tok/s estables** con prompt corto (388 tokens en 160 s) y el prefill del contexto
residente de un cliente de código (**44.318 tokens**) sin terminar en más de 110 s. El porqué está
en la aritmética de la VRAM: en 16 GiB caben **1.810-2.186 de 3.584 expertos**, así que alrededor
de un tercio de los fallos se sirve por PCIe a los 38-46 GB/s que mide la caja; su ficha mide en
una máquina con ~52 GiB de expertos en RAM. **La cifra no transfiere**: no es un defecto del motor
ni un error de configuración. Descartado y purgado (los packs pesan ~50 GB).

Nota aparte que sí es de esta tarjeta: al pedirle al motor el borrador DMTP-5 con un flag en la
clave de config correspondiente, el servidor lo **descartaba** mientras el propio motor detectaba
la GPU sin problema. La puerta del servidor lee el nombre del producto en `/sys/class/drm/…`, y en
la RX 907 XT ese fichero no existe (la tarjeta aparece como «AMD GPU 0»). Workaround verificado:
poner el flag en `args` del config, que el servidor sí respeta. No llegó a importar: sobre 2,7
tok/s ningún borrador lo hace usable.

## La guarda de coste de lectura del fork de Vop3p → archivada: en esta caja no tiene caso (21-12)

Un fork ajeno ([Vop3p/Strata](https://github.com/Vop3p/Strata), rama `prod/q4dec-readpool`) decide si
compensa leer el espejo en disco o volver a procesar el prefijo. Lo portamos como knob propio opt-in, con tests y dos fases de bench. La cadena funciona —el espejo
restaura **81.135 tokens en 641 ms** frente a **23.550 ms** de prefill en frío del mismo
binario— pero la primera versión de la puerta **perdía ~0,7 s** al saltarse la lectura: no
conocía el coste fijo de una pasada ni la tasa real de lectura. Calibrada con costes medidos,
**saltar la lectura solo compensaría con entradas de más de 2,3 GiB y las de esta caja rondan
1,85 GB**: la guarda no se activaría nunca aquí. Archivada sin promoverla, con la rama de estudio
conservada. Lo que sí se quedó fue el suelo de RAM libre para el espejo
(`--conversation-cache-min-free-mib`), que sí tenía caso — pero **el flag es de la rama portada de
Vop3p**, no nuestro: lo nuestro fue bajar su suelo de fábrica (2.560 → 1.024 → 128 MiB) porque con el
de fábrica el espejo nunca escribía. Moraleja: una idea externa puede estar
bien implementada y aun así no tener caso en otra forma de usar la máquina.

## «Las copias literales largas fallan siempre» → no se reproduce con payloads versionados (21-12)

Lo dije, a partir de sondas que pedían al motor copiar textos de sesiones reales del
asistente: a partir de cierto tamaño la copia se truncaba a la mitad o devolvía un texto
incompleto. Con payloads **fijos y versionados** (13k y 20k tokens) y la receta actual: **8/8
copias byte-exactas con el knob sospechoso y 8/8 sin él**, más 4/4 en la producción viva. La
afirmación queda corregida y el knob exonerado; el único eje no probado es el *contenido* del
payload, y para cerrarlo hace falta haber versionado el material de la sonda **en el momento**.
Muestra: [benches/0.1.87/2026-12-21-longcopy-ab/](benches/0.1.87/2026-12-21-longcopy-ab/).

## Techo alto + conversaciones largas → agotamiento de RAM (21-12, causa no dirimida)

Con `--max-context` en 262.144 y **siete sesiones concurrentes** de trabajo sobre el brazo, la caja
llegó a ~2,4 GiB disponibles: la guarda de RAM rechazó capturas («RAM floor admission refused need
1,5-2,4 GiB», ocho entradas aparcadas, 10,9 GB) y el kernel mató cuatro procesos (`oom_kill 4`).
La cadena de producción entera murió y volvió a arrancar; las restauraciones y el decode volvieron
normales. **No afirmamos la causa** (sin acceso al registro del kernel no se puede atribuir la
muerte concreta; los candidatos quedan etiquetados como inferencia en la caja de trabajo). Lo que
sí queda: con ventana elástica se paga por uso, y el uso incluye la concurrencia. Si se repite, las
palancas son menos concurrencia o bajar `--conversation-cache-slots` / `-mib`. Medida observacional
en [RESULTADOS.md](RESULTADOS-2112-series.md).

Y **sin concurrencia también**, en dos jornadas distintas y con curvas que coinciden: el proceso abierto
el 20-12 a las 01:38:46 llegó a **227.876 tokens vivos y 309 rechazos** de captura, y el proceso abierto
el 21-12 a las 20:32:19 (cerrado ya con su banner de salida antes del relanzamiento de las 22:35:06, que
pidió el usuario) llegó a **222.943 tokens y 294 rechazos**, sin concurrencia ninguna. La entrada
rechazada ya pide varios GiB libres: de `27534 tokens → need 1139 MiB` a `228101 → 4060 MiB` en el
primero, y de `56200 → 1556 MiB` a `223192 → 3988 MiB` en el segundo. En el tramo comparable de los dos
(140.000 a 210.000 tokens) la pendiente sale **15.279 y 15.268 bytes por token**: la misma pendiente en
días distintos, con una diferencia del 0,07 %. Es decir, el límite no es solo «cuántos clientes entran a la vez» sino
**de qué tamaño van a quedar las entradas del espejo**. Aquí no rompió nada: la guarda hizo su trabajo y
la conversación siguió servida desde RAM.

## Un fallo de la máquina que pareció del motor: byte-code de la librería estándar corrupto (21-12)

El lanzador del brazo agotó sus tres reintentos con `ValueError: bad marshal data (invalid
reference)` al importar la librería estándar. Nada que ver con la GPU ni con el motor: un
`__pycache__` de la librería estándar estaba corrupto, y como su cabecía coincidía con la del
fichero fuente, Python no lo re-generaba solo. Se verificó que fallaba con **cualquier**
intérprete de la máquina y que el fuente re-compilaba limpio; el arreglo fue re-compilar ese
fichero. Quedó una herramienta de diagnóstico independiente (intérprete → importaciones →
re-paración de byte-code → puerto y procesos → últimos errores del registro del config) para no
perder tiempo la próxima vez. Moraleja: antes de culpar al motor de un arranque caído, comprobar
el canal por el que arranca.

---

## El interleaved de pesos que sí gana en otras familias de pesos: en nuestro brazo es paridad (24-12, `0.1.93.2`, A/B n=4) → **mmB sigue default-ON, pero sin beneficio en esta caja**

**Qué probamos:** la variante mmB del interleaved (IL) de pesos, nuestra desde la era `.31`,
re-plantada sobre v0.2.41. Con el micro-banco (`--bench`, dos pasadas frias) la tabla `1202`
re-plantada muestra ganancias reales **en otras familias**: mediana Q5_K **+32,7 %**, Q4_K
**+19,4 %**, Q3_K **+16,6 %**, Q6_K **+14,1 %**. En nuestro formato, IQ3_S, **+0,0 %**.

**El A/B de brazo completo (n=4 por brazo, orden alternado on-first en 1 y 3, `audit-bench.py`
conforme: chunk idéntico en los 8, run2 válido en todos):** ON vs OFF dio **paridad**: chat
+3,1 % ±3,2, 4K dec −1,3 % ±5,5, 16K dec +1,4 % ±6,2, agente −0,9 % ±2,5. **Ninguna métrica
supera su propia banda de dispersión.** En `run1` (calentamiento, no valida por la regla del repo)
tampoco cuenta. La lectura encaja con el fuente de la base nueva, etiquetada como inferencia: en
QFN las tablas no dan IL en T=1 ni en la verificación de spec 5 (6 columnas), y los tipos de
nuestros expertos no están entre los que ganan. Los Qwen4 ni se pueden probar: sus tipos (Q8_0,
BF16, F32) no pasan la puerta `native_mmvq_il_supported()`.

**Veredicto y estado:** mmB **se queda default-ON** (ni beneficio ni coste medido en QFN; la
ganancia medida sirve a quien use la familia K). El caso queda anotado porque es la segunda vez que
una mejora real de un subsistema que no es el cuello de esta caja no llega al usuario final (el
precedente es A16, el re-rankeo del vocabulario de borradores). Muestras del banco: 8 ejecuciones
válidas en la fuente, **no publicadas aquí** por ser un resultado neutro. El caso del apagado de
IQ4_XS y del test con saltos pertenece a la cadena del rebase y está en el séptimo addendum de
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA-ADDENDUM-07.md).

---

## Subir el presupuesto de adaptación de experts (`--adapt-every 1 --adapt-swaps 384`) → no: +1,5 pp de acierto y −3 a −10 % de velocidad (27-12, `0.1.93.2`, ADR-U17)

**Qué probamos:** si aumentar el presupuesto de adaptación del caché de experts (`--adapt-every 1
--adapt-swaps 384` frente a `every 2 / swaps 192`) mejora la tasa de acierto en VRAM y con ella la
velocidad, sobre el brazo de producción (`spec5kv16`, chunk fijado 16.384, perfil sembrado idéntico
en los dos brazos, ventana limpia).

**Lo que se midió:** el acierto global sube **+1,53 pp** (77,25 % → 78,78 %) y el primer decil
**+5,23 pp** (69,72 % → 74,95 %), pero la velocidad en run2 **baja**: chat −2,89 %, 4K_dec −7,53 %,
16K_dec −10,40 %, agente −5,22 % (16K_prompt −4,52 %). En el mecanismo medido, las ventanas sí
aceleran (`ms_win` −2,7 %, `verify` −6,8 %) pero el intercambio sube (`swaps/ventana` 53,35 → 91,07,
rondas ×1,94) y el coste de adaptación cae fuera de las ventanas (`adapt wait` 0,17 → 0,34 ms,
`draft` +37,7 %). La hipótesis de que el límite era el presupuesto de swaps queda refutada en este
brazo; el punto actual (`every 2`/`192`) está cerca del óptimo local.

**Veredicto y estado:** **no se adopta** (decisión registrada como ADR-U17); la producción no cambia.
A/B ejecutado en ventana limpia; muestras en la fuente, **no publicadas aquí**. Contexto de la
auditoría de experts y las cifras observacionales en [RESULTADOS-2712-experts.md](RESULTADOS-2712-experts.md).

---

## ROCm nightly `a20261203` → no adoptable tal cual (27-12)

**Qué probamos:** el SDK nightly `rocm-10.3-a20261203` frente al bundle `10.3.0a20261030` de la
caja, con árboles de ambas familias (`-1203`), ctest de engine y q4_lite, py-serve y un A/B en el
brazo QFN con `STRATA_GFX12_CHUNK=16` forzado en ambos.

**Lo que se midió:** engine ctest 10/524 (5 conocidas + 5 nuevas; dos de las nuevas pasaron en
re-ejercicio suelto — intermitentes ya documentadas — y **tres candidatas reales**:
`arch_defaults_test`, `native_dense_types_parity`, `r9700_suffix_sam_test`, con la atribución
SDK-vs-era pendiente); py-serve 4/4 shards verde; q4_lite 18/475 sin baseline de era. El A/B salió
**no comparable**: con el mismo env el chunk efectivo difiere (15.616 vs 15.360) y el runtime nuevo
no usa la tabla de ajuste hipBLASLt (`tabla=None`); los números brutos (chat 79,11 → 72,87) no
tienen valor de conclusión.

**Veredicto y estado:** **no adoptar**; decisión del usuario del 27-12: «dejamos la actual». La
producción sigue con `0.1.93.2` + bundle `rocm-10.3` (`10.3.0a20261030`); la línea nightly queda
cerrada por ahora sin más pasos. En [HARDWARE.md](HARDWARE.md).

## El rebase completo a `v0.2.46` (P18) → medido −9…−11 % y aparcado; la base se congela (29-12, `0.1.93.2` vs motor `0.1.98` de la rama)

**Qué probé:** la serie propia re-plantada completa sobre `v0.2.46` (rama `local/up16-rebase-0246`)
contra la producción P17: gates completos y A/B en ventana limpia, chunk 16 fijado y `Q6_PACKED=0` en
ambos brazos. Y como el resultado pedía separar culpas, construí además un brazo de control con
**upstream `.46` pelado, sin ningún parche nuestro**.

**Lo que se midió** (run2, re-auditado por mí el 30-12 con `bench/audit-bench.py` sobre las ejecuciones
de la fuente): chat **86,09 → 76,34 (−11,3 %)**, decode 4K −9,5 %, 16K −8,8 % — con MÁS slots el
brazo nuevo (4095 vs 3984). Y el control pelado dio **75,27**: nuestra serie sobre `.46` rinde lo
mismo que upstream solo, así que **la merma es de upstream `.42–.46` en esta caja**, no de lo nuestro.
Como anécdota de fricción: el `.46` pelado no enlazaba su test de layouts de expertos y no conocía
nuestro flag del espejo en disco.

**Veredicto y estado:** **P18 aparcada** (decisión del usuario), producción fuera de peligro en todo
momento. De ahí la estrategia vigente: base P17 congelada + portes sueltos con su propio gate (llegaron
tres; su historia, el brazo de control completo y la lección del suelo de ruido ±5–10 %, en el octavo
addendum [CAMBIO-DE-ERA-ADDENDUM-08.md](CAMBIO-DE-ERA-ADDENDUM-08.md)). Las muestras quedan en la
fuente, no publicadas.

## Borrador DFlash2 en el QFN IQ3_S → acepta +29 puntos y RINDE −13 %: rechazado con este ajuste (30-12, `0.1.93.3`, A/B n=2 pareado)

**Qué probé:** la promesa que dejé abierta el 23-12 («el dflash2 no se toca en el QFN») se puso a
medir con el mismo ejecutable en los dos brazos (componente `0.1.93.3`), orden A-B-B-A en una sola
ventana, chunk 16 y perfil sembrado idéntico. El gate de drafting real se verificó por el método de
siempre: el log de cada brazo declarando su cabezal.

**Lo que se midió** (mis re-auditorías sobre las cuatro ejecuciones de la fuente; Δ df−mtp con el orden
invertido entre mitades):

| métrica | MTP (`--spec 5`) | DFlash2 | efecto |
|---|---|---|---|
| aceptación de borradores | 57,0–58,2 % | **84,3–87,8 %** | +29 pp a favor de dflash2 |
| decodificación 4K | 65,3–67,7 tok/s | 56,4–60,5 tok/s | **−10,6…−14,5 % (4/4 negativas, fuera del ruido)** |
| agente | ruido propio ±12 % | — | direccional en contra (4/4), no concluyente |
| chat | — | — | neutro (±3,7 %, dentro de su banda) |

Y el confuso de capacidad NO explica la derrota: dflash2 carga menos VRAM (505 MiB + cabezal, frente a
836 del MTP) y saca MÁS slots (4.112 vs 3.984) — el déficit es el coste del borrador en sí: un modelo
de 505 MiB haciendo un forward por ventana contra una capa barata [inferencia coherente con el
resultado y con la documentación de upstream, que mide −18 % en otra máquina: mismo signo y orden].

**Veredicto y estado:** **mantener MTP en el QFN.** La aceptación ganada no compra nada cuando el
cuello no es la aceptación; bajar el spec solo empeoraría la aceptación. No reabrir con otro
`--spec`/`--draft-conf` sin una razón nueva. **Los Qwen4 no se tocan**: allí dflash2 sigue adoptado
(A12) — otro modelo, otro perfil de coste, decisión aparte. Muestras (4 ejecuciones) en la fuente, no
publicadas; la ventana y su guion, sí salvados allí. Y quedó registrada una anomalía sin explicar: el
primer run1 de 16K del primer brazo (57,1 frente a ~68 en sus demás lecturas), warm-up del orden.

---

# HISTÓRICO — era 0.1.57.x (publicado hasta el 17-11)

## `STRATA_IQ_POPCOUNT=1` — popcount Zen 5 en los expertos IQ3 → **−1,5 % chat**

El atajo: sustituir una tabla de signos por `_mm256_popcnt_epi32` (instrucción que la
CPU tiene). Micro-medida pura del kernel: **15-30 % más rápido**. Servidor completo
(A/B mismo día, `-iqpc0` vs `-iqpc1`): chat **−1,5 %**, prefill plano.
Moraleja: con el cuello en el PCIe (55 GB/s observados en los registros del motor de esta
caja; cifra de logs, no una muestra de bench publicada aquí), acelerar el decode CPU de los
cuantizados no mueve el total — y el overhead de la bandera sí.

## `STRATA_IQ_GATHER=1` — gathers AVX-512 → **−1,4 % chat**

Arriba (upstream) lo midieron en Zen 4: 3-5 % más LENTO. Hipótesis local: Zen 5 (9800X3D)
tiene gather por hardware y se invertirá. Medido (A/B mismo día `-iq3-0150` vs
`-iqgather`): **−1,5 % / −1,4 %** en dos ejecuciones. No se invierte. Segundo flag de CPU
que se estrella contra el mismo muro.

## Subir el contexto (131k o 163k) → chat −4 % para +1 % de prefill

Ejecuciones del 23-10 contra la ancla del día (98.304):

| Contexto | 4K | 16K | chat |
|---|---|---|---|
| 131.072 | +1,0 % | +0,8 % | **−4,2 %** |
| 163.840 | −1,5 % | +0,3 % | **−3,9 %** |

Ninguno superó nuestro umbral de adopción (subida de prefill >1,5 % sin perder >2 % de
chat). Se mantenía 98.304… hasta que el 26-10 el usuario subió a 131.072 por necesidad
de contexto real aceptando el coste. Si solo necesitas contexto largo, 131.072 es el
paso menos caro.

## `--kv k8v4` (cuantización de la memoria KV) → desastre en AMD

4K **−23,7 %**, 16K **−31,7 %** (medida propia; sin muestra publicada en
`benches/0.1.57.x/muestras/`). Lo que upstream documenta para CUDA (RTX 3090) es un prompt
«2-5 % más lento»; calificarlo de casi neutro es valoración nuestra. Que la rotación
Hadamard de la clave V es mucho más lenta en HIP es inferencia, no medida propia. Dato a
tener en cuenta en cualquier RDNA 3/4: lo que está medido en NVIDIA no vale aquí.

## Wheels ROCm nuevos (7.14) + motor experimental → −22 % a 4K

El experimento "Plan B": motor de laboratorio 0.1.47.14 con wheels **7.14.0a20260612**
y su tabla 100400, corriendo en paralelo (puerto 8082) contra la baseline del momento.
Prefill 4K **−22 %** (1.547 vs 1.990), 16K −1,3 %. Se quedó la combinación vieja:
wheels 7.10.0a20251120 + su tabla 100200. Buscar lo nuevo no pagó aquí.

## Caché de expertos "por capa" (`--expert-cache-per-layer`) → ruido

+0,8/+0,1/+1,2 % (4K/16K/chat), dentro de la varianza entre ejecuciones. No adoptado.

## `--spec-min-p 0.75` → neutro

Chat +4,7 % pero 4K −2,2 % y 16K −1,0 %. (Ojo: ese +4,7 % es del día sin el subset
español; la historia cambió cuando el subset entró — ver [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md).)

## `--pcie-frac 0.6` (ajuste de la ventana de carga por PCIe) → nada

Modo determinista, mismo día, única variable: −0,2/−0,1/−0,3 %. El auto-valor de la
sonda (0.55) ya era correcto; tocarlo no sirve.

## Visión (imágenes) en la GPU → 1 GiB de VRAM que se paga en chat

El lector de imágenes en GPU (`strata-vision-hip`) es rápido (1,06 s por imagen
768×768) pero ocupa ~1 GiB de VRAM estable que se resta de la cache de expertos. Con
16 GiB justos, mejor lector en CPU (el valor por defecto de Strata para tarjetas de
menos de ~23 GB). Coincide con lo que recomienda upstream.

**Confirmado en la configuración real (22-12)**: la auditoría con la configuración completa de
producción (visión + lector en CPU + vector de control) dejó **los mismos 4072 slots de
expertos en ambos brazos** — el lector en CPU no resta VRAM, así que el descarte de arriba
aplica solo al lector en GPU. Lo que sí apareció en esa pareja fue una señal negativa
consistente en agente (−4,5 %) y decodificación sobre 4K (−7 %) cuya atribución entre el vector
de control y la vía de visión queda **no dirimida** (haría falta un brazo `--vision` sin cvec);
y una señal positiva consistente en chat (+2,6/+2,7 %). Muestras y detalle en
[`benches/0.1.87/2026-12-22-audvision-iq3-s/`](benches/0.1.87/2026-12-22-audvision-iq3-s/).

## Borradores "dflash2" → descartado de oídas, adoptado al medirlo

Esta es la historia de un negativo que resultó falso, y por eso va aquí y no en
[LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) §8.

- **Antes del 03-11** no lo intenté: lo descarté de oídas, fiado de un supuesto
  reporte de upstream en RDNA 4 (*"gfx1201 (R9700): slower on every prompt"*) que nunca
  repliqué. **Comprobado el 17-11: esa frase no está en la documentación actual de
  upstream**, y su release v0.2.10 medía DFlash2 en R9700 **+6,6 % en prompts cortos y
  +4,2 % en largos**. De dónde salió aquel recuerdo no lo sé; el descarte inicial no
  se apoyó en ninguna medida verificada.
- **El 03-11 sí lo medí**, con el motor 0.1.56 y A/B en frío del mismo día contra el
  cabezal MTP (IQ3_XXS, contexto 131.072): chat **+5,5 % en la mediana** (81,2 vs 77,0),
  4K y 16K planos. **Se adoptó** y es hoy la config de producción (`--draft dflash2`,
  `--draft-fallback none`, `--draft-conf 0.7`).

Moraleja, la misma del aviso del final de este fichero: la cifra ajena que nos hizo
descartarlo no era de esta caja. Aquí sigue habiendo un coste real —el rango del borrador
es mucho más ancho (69,4-126,2 frente a 71,2-97,7 del control)—, pero el balance salió a
favor. Si algún día quieres volver atrás, el rollback es quitar el `--draft` de la config.


## Los defaults nuevos de gfx12 del motor 0.1.52 → **chat −8,8 %**

El lanzamiento v0.2.7 (motor 0.1.52) traía cuatro interruptores de decodificación nuevos
para gfx12 y un reparto distinto de la ventana PCIe. Con los defaults tal cual: chat
**91,7 → 71,5 tok/s (−8,8 %)** y borradores aceptados 81,9 % → 56,9 %. Probamos apagar los
cuatro de uno en uno: **cada uno recupera el prompt 0** (ningún culpable único; el daño
necesita los cuatro activos). Con `STRATA_DEFAULTS=026` (los defaults viejos) queda
neutro (+0,2 %). La solución que se adoptó fue más fina: **solo `STRATA_EXPDEC=0`** da
+2,1 % sobre el control (6 de 6 ejecuciones), y los otros tres se quedaron como vinieron.
Lección: un default de upstream no está medido en tu tarjeta; apágalo si tu A/B lo pide.

## Contexto 262.144 + `--pcie-frac 0` + `--adapt-every 0` → **chat −28 %**

El 29-10 se subieron a mano tres knobs a la vez (contexto 262k, `--kv-resident 32768`,
reserva 1.024 MiB) y se apagaron dos mecanismos (`--pcie-frac 0`, `--adapt-every 0`). En
frío: chat **56,0-56,6 vs 78,1** del control (−28 %) y agente −21 %, con prefill plano. El
trio contexto/reserva no era el culpable (los contadores de KV salen idénticos); lo que
mata es la **capa adaptativa apagada** (acierto de la caché de expertos 85 % → 60-68 %)
sumada a **cero lecturas PCIe** (sin ellas no se repone la caché). Rollback hecho el mismo
día. Si alguien quiere contexto 262k, que suba primero el contexto solo y mida; no toque
`--adapt-every` sin A/B.

## `--spec-min-p 0.70` sobre el motor 0.1.54 → neutro (y por qué se queda 0,50)

A/B del 30-10 con dos ejecuciones por brazo: chat **−0,1 % / +2,4 %** (gate ≥ +1,5 % en las
dos, no cumplido). Un detalle bonito: los borradores aceptados suben **+11 puntos**
(61-63 % → 72,6-74,3 %) pero el rendimiento no, porque aceptar más tarde no compra
tokens extra. El primer token mejora un pelo en 4K/16K (≈50-70 ms). Se queda 0,50.

## Motor 0.1.60 (la v0.2.14/0.2.15 oficial) → instalado y NO adoptado: gate fallado (15-11)

Se instaló y se corrió su pareja de gate contra el control sin disco del 14-11 (misma config,
solo motor y librerías nuevos; chunk 16.384 auditado). En el run2 válido (positivo = más
lento): chat **+0,78 %**, decodificación 16K **+1,37 %**, 32K **+9,36 %**, agente **+5,28 %**.
El gate pre-registrado de no-regresión falló por el agente y el 16K, y la decodificación a
32K peor se repitió en las dos ejecuciones realizadas. A cambio, los borradores aceptados
subieron +1,0/+1,4 puntos. Sin swap: la producción sigue en 0.1.57.90. Muestra:
[benches/0.1.57.x/muestras/engine-0.1.60-iq3s/](benches/0.1.57.x/muestras/engine-0.1.60-iq3s/); tabla en
[RESULTADOS.md](RESULTADOS-HISTORICO.md).

## `--draft-conf` 0,55 y 0,85 → los dos peores que 0,7 (15-11)

Pareja del 15-11 contra el mismo control sin disco (cada brazo cambia una sola variable,
chunk 16.384 auditado). Run2 frente al control: 0,55 → chat **+1,85 %** más lento con solo
68,3 % de borradores aceptados (control: 77,4 %); 0,85 → chat **+3,01 %** más lento pese a
87,8 % de borradores. Inferencia (etiquetada, no medida): el 0,7 de siempre está cerca del
óptimo local. Muestras: [benches/0.1.57.x/muestras/dconf055-0.1.57.90-iq3s/](benches/0.1.57.x/muestras/dconf055-0.1.57.90-iq3s/)
y [dconf085-0.1.57.90-iq3s/](benches/0.1.57.x/muestras/dconf085-0.1.57.90-iq3s/).

## `STRATA_SPEC_ADAPT_EVERY`/`_WARM` (adaptación del borrador en vivo) → sin efecto (16-11)

Dos parejas independientes el mismo día (una a chunk 8.192 y otra re-lanzada a 16.384) dieron
signos invertidos entre pasadas del propio bench, con magnitudes propias del ruido: nada que
llevar a la producción. Lever cerrado. Muestra:
[benches/0.1.57.x/muestras/specadapt-0.1.57.90-iq3s/](benches/0.1.57.x/muestras/specadapt-0.1.57.90-iq3s/).

## Y un aviso sobre el propio proceso

Dos notas de rendimiento que dábamos por ciertas resultaron ser falsas en su día (una
porque citaba documentación de una versión vieja que la documentación nueva contradice,
otra porque usaba cifras ajenas que no aplicaban a esta ruta). Regla que aprendimos:
**nada de decisiones con cifras que no hayas medido tú en tu caja**, y medir siempre en frío.
