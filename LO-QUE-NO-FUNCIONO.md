# Lo que NO funcionó (y no lo repitas)

Todo esto se midió en esta caja con el protocolo en frío. Un negativo documentado vale
tanto como un positivo: son ideas que cualquiera (incluido yo mismo dentro de seis
meses) podría volver a intentar.

Este fichero tiene dos bloques: **era actual** arriba y debajo el **Histórico** de la era
anterior, tal como se publicó. Contexto del corte: [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md).

# ERA ACTUAL — descartes y obstáculos sobre el clon (v0.2.16 → v0.2.33)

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
tramo (la de v0.2.21, +7,3 % en 4K) vino de un cambio ajeno. Tablas: [RESULTADOS.md](RESULTADOS.md).

## Seguir subiendo de versión «por si acaso» → v0.2.23/.24/.25 no merecieron fase

Revisadas notas y código: lo único que tocaba nuestra ruta era un opt-in de determinismo que
no pedimos, y ningún fix de nuestros fallos conocidos. La decisión (allí ADR-U06) fue no
abrir fase sin un disparador concreto; el siguiente saltó tres tags de golpe sin coste extra
por los rebases en seco. No toda versión nueva exige trabajo: primero la cuenta de conflictos.

## El desvío a un modelo más grande (Qwen4 35B, 08–10-12) → no entra y la variante pequeña pierde calidad

Con el contexto que usamos de verdad (≥64.000), la memoria KV y los expertos residentes de
ese modelo no caben en esta tarjeta; con descargue parcial los datos de la comunidad y las
sondas propias apuntaban a velocidades inhábiles. Y su cuantización más pequeña
(GSQ-RCO-IQ3_XXS), medida con nuestro propio yardstick de top-1/KL contra la Q6, perdió
**~7 puntos de acierto** (86,6 % frente a 93,7 %, con el KL ×3,2; lo peor, en el segmento de
agente). Producción otra vez en IQ3_S el 9-12. El motivo del cambio de vuelta no quedó
escrito en el cuaderno, así que no lo atribuimos.

Posdata (17-12), para que el descarte no se lea como veredicto eterno: Qwen4 volvió como
**familia alternativa** por otra vía —motor principal con geometría q4_lite y cuantización
UD-Q8_K_XL, contexto >64k verificado en vivo—, conviviendo con IQ3_S sin sustituirlo. Lo que
sigue sin entrar es la vía que probamos en diciembre. Ver A12 en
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

## El fallo #879 (valores «no número» en contextos largos) → sigue sin arreglo de fuera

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

## Portar los PRs abiertos del fork de las guardas (#9857 etc.) → no: esperar a v0.2.35+ (18-12, ADR-U12)

El fork ajeno que nos dio las guardas de bucle del agente tiene PRs nuevos aún abiertos
(WrittenCalls: re-renderiza el texto escrito por el modelo en los argumentos de herramienta y
preserva el prefijo KV; sus medidas: 3–5 fallos de caché de 24 → 0). No los portamos: su
beneficio está orientado al brazo Qwen4 y el uso principal de la caja es IQ3_S; además están
abiertos y «dirty» contra main. Si upstream los absorbe en v0.2.35+, el rebase los trae sin
trabajo nuestro. Descarte documentado, no olvido.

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

## Borradores "dflash2" → descartado de oídas, adoptado al medirlo

Esta es la historia de un negativo que resultó falso, y por eso va aquí y no en
[LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) §8.

- **Antes del 03-11** no lo intentamos: lo descartamos de oídas, fiados de un supuesto
  reporte de upstream en RDNA 4 (*"gfx1201 (R9700): slower on every prompt"*) que nunca
  replicamos. **Comprobado el 17-11: esa frase no está en la documentación actual de
  upstream**, y su release v0.2.10 medía DFlash2 en R9700 **+6,6 % en prompts cortos y
  +4,2 % en largos**. De dónde salió aquel recuerdo no lo sabemos; el descarte inicial no
  se apoyó en ninguna medida verificada.
- **El 03-11 sí lo medimos**, con el motor 0.1.56 y A/B en frío del mismo día contra el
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
[RESULTADOS.md](RESULTADOS.md).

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
