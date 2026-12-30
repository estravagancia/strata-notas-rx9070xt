# Strata en una RX 9070 XT (Linux): la historia de una caja

Esta caja sirve un modelo de 83,6 GB (Qwen3.8-Flash-Next en IQ3_S) con 16 GB de VRAM y una ventana
de 262.144 tokens, y en lugar de volver a procesar las conversaciones las recupera del disco: la
restauración más grande que leí de su registro son **209.242 tokens en 727,8 ms** (22-12, motor
`0.1.87.2`). Hay dos condiciones que van delante del número, no detrás: el journal KV propio
encendido y RAM de sobra en la máquina. Sin ellas el número no ocurre, y lo que ocurre en su lugar
es procesar un prefijo de ese tamaño desde cero, que cuesta **66,9 s** (221.955 tokens, medidos el
20-12 con el motor `0.1.85.1`). Los mandos para leer cada cifra están en
[MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) §4 y §6, y el mecanismo que la hace posible, en
[LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A11.

Esto **no es un fork ni un parche oficial**: son las notas de lo que hice funcionar (y de lo que
no) para montar [Strata](https://github.com/Niko1221/Strata) en un PC de casa con gráfica AMD
**Radeon RX 9070 XT** y Linux. No soy ingeniero ni trabajo en esto: probé, rompí cosas y fui
apuntando qué salía y qué no. Todos los números son **medidos en esta caja**, con la fecha y la
versión del motor que los produjo. Donde no hay medida, lo digo.

Es una sola máquina, y lo dice ella misma. A quien tenga una RDNA 4 o una RDNA 3.5 con Linux
probablemente le ahorre semanas: el caso raro de esta caja (la tarjeta se reporta con el nombre de
arquitectura "hermana") es más común de lo que parece. Para cualquiera fuera de ese nicho, lo
transportable son las decisiones y el método, no los valores. La tabla de abajo dice cuál es cuál,
y esta portada no necesita que leas ningún otro documento para saber qué estás mirando.

## Si llegas nuevo

Empieza por [COMO-EMPEZO-ESTO.md](COMO-EMPEZO-ESTO.md): el relato de esta caja en lenguaje llano, con sus cuentas
y sus fracasos. Si vienes a por números, lee antes [COMO-LEER-UNA-TABLA.md](COMO-LEER-UNA-TABLA.md)
que ninguna tabla. Las palabras que aquí significan algo concreto están en
[GLOSARIO.md](GLOSARIO.md); el mapa de las piezas y dónde toca cada mejora, en
[ARQUITECTURA.md](ARQUITECTURA.md); lo que se puede copiar a tu propia caja, en
[GUIA-RAPIDA.md](GUIA-RAPIDA.md). Si lo que quieres es saber qué cambia todo esto en el uso
diario de una IA en tu casa, sin tecnicismos y sin números nuevos,
[README.md](README.md). El subsistema propio más grande —el journal KV— tiene su
página propia, [JOURNAL-KV.md](JOURNAL-KV.md). Y la experiencia del usuario, en su propia voz, en
[NOTAS.md](NOTAS.md).

Tres documentos largos del repo se partieron el 29-12 por sus fronteras naturales, sin mover una
cifra: cada uno conserva su portada con el índice de sus piezas. Son [RESULTADOS.md](RESULTADOS.md)
(el método y las fichas de cada tramo), [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md) (el corte original y
sus ocho addenda) y [HISTORIA.md](HISTORIA.md) (la crónica por tramos). Si buscas una cifra
concreta, entra por el índice: cada pieza es un tramo.

## Lo que está medido y lo que no

| afirmación | estado | dónde está la cuenta |
|---|---|---|
| Rendimiento de chat, agente y relectura con la configuración actual | **medido con banco en la base anterior (`0.1.87.2`, 22-12), SIN re-medir con la base en uso**: la referencia enlazada es la pasada del 22-12, sin visión ni vector de control, y sus valores absolutos **no cruzan** la frontera a `0.1.93.3`. La referencia con la receta `.41`+portes está declarada pendiente (es obligada si quiero cifras absolutas actuales) | [RESULTADOS-2212-referencia.md](RESULTADOS-2212-referencia.md) (instantánea del 22-12) y el aviso de no-comparabilidad, en [CAMBIO-DE-ERA-ADDENDUM-08.md](CAMBIO-DE-ERA-ADDENDUM-08.md) |
| Coste por turno y restauraciones del journal KV | **medido en el registro, no en banco**: es una cifra observacional y se lee con otras varas | [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) y [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A11 |
| `STRATA_ROUTE_TAIL_SKIP=7` en chat | **medido en A/B pareado**, con su gate de calidad delante de la tabla | [RESULTADOS-2112-series.md](RESULTADOS-2112-series.md) |
| De dónde sale el `+2,6 %` de chat con visión y vector de control | **no está dirimida** la atribución entre el vector de control y la vía de visión: separarla pide un tercer brazo que decidí no correr | [RESULTADOS-2212-referencia.md](RESULTADOS-2212-referencia.md) |
| Uso con un cliente real | **no medido con banco**. Sí medido como **cuenta observacional**: desde el 28-12 tengo un guion de producción (`bench/uso-real.py`) que pasa el registro del brazo por semanas y reproduce las cuentas del 20 y 21-12. Cada semana mezcla motores y techos, así que describe el uso de la caja, no una serie comparable | informe en `~/Strata-upstream/bench/results/uso-real/`; método en [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) y entrada del 20-12 en [RESULTADOS-2212-referencia.md](RESULTADOS-2212-referencia.md) |
| Nuestros parches en upstream | **ninguno absorbido hasta `v0.2.46` y ninguno enviado todavía**: viven en la rama `local/up15-rebase-0241`, ahora con tres portes sueltos encima | [patches/README.md](patches/README.md) y el octavo addendum de [CAMBIO-DE-ERA-ADDENDUM-08.md](CAMBIO-DE-ERA-ADDENDUM-08.md) |
| Que esto valga para tu máquina | **n=1**. Lo que sí puedo decir es qué parte se puede copiar: la tabla siguiente | [GUIA-RAPIDA.md](GUIA-RAPIDA.md) |

Lo que no está en esa tabla no lo afirmo. Y una cifra sí medida puede aun así no salir como titular:
**93,0 tokens/s** con la configuración completa de producción es una medida real del 22-12, pero es
n=2 con suite corta y su ganancia no está atribuida entre el vector de control y la vía de visión.
Como titular se leería como una promesa; como fila de tabla, con sus Δ pareados, sirve
([RESULTADOS-2212-referencia.md](RESULTADOS-2212-referencia.md)).

## Si tienes otra caja: qué se copia y qué no

| qué | se copia | por qué |
|---|---|---|
| El método de medir: las dos varas, dos ejecuciones, el control negativo y la frase de «qué era lo único que difería» | **sí**, en cualquier caja | no depende de este hardware; es lo que hace refutables las cifras de abajo |
| Las decisiones: no aceptar nada porque prometa, no actualizar sin disparador, publicar lo que falló | **sí**, están contadas con su motivo | [GUIA-RAPIDA.md](GUIA-RAPIDA.md) |
| Los configs y lanzadores de la era actual | **a medias**: como plantilla, no como receta | llevan rutas y tamaños de esta caja; hay que adaptarlos ([configs/0.1.93.3/](configs/0.1.93.3/)) |
| La receta de compilación con ROCm `10.3.0a20261030` | **no** | no hay vía pública garantizada para volver a descargar ese snapshot (los índices nightly se podan): el toolchain está preservado en la caja y en su respaldo USB, pero desde fuera no se obtiene ([HARDWARE.md](HARDWARE.md)) |
| Las cifras | **no** | son de esta tarjeta, su RAM y su cuantización; en otra caja son tu primera hipótesis, no tu resultado |

> [!IMPORTANT]
> El techo de esta caja lo pone la RAM, no la VRAM: unos 15.300 bytes de espejo por token de
> conversación. Con 64 GB, las conversaciones de 150.000 tokens ya se quedan sin margen. Antes de
> copiar ningún config, mira tu RAM: la cuenta y sus sondas, en [HARDWARE.md](HARDWARE.md).

## Los tres anuncios de esta caja, y dónde están

Cada uno vive junto al texto del que sale, no agrupados en la portada: aquí solo van los enlaces,
porque la portada enlaza y no repite cifras.

- **262.144 tokens admitidos, y lo que de verdad acota** → [HARDWARE.md](HARDWARE.md),
  «el límite de esta caja es la RAM, no la VRAM», con los rechazos de la guarda y la cuenta por token.
- **El journal KV: escribir cada turno y releer la conversación desde el disco** →
  [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A11, la entrada del mecanismo con las escrituras de una
  jornada y la restauración más grande medida.
- **Una línea de entorno que cambia el ruteo de expertos** → [RESULTADOS-2112-series.md](RESULTADOS-2112-series.md), la
  pareja del `STRATA_ROUTE_TAIL_SKIP` del 21-12, con su control de calidad delante de la tabla.
  Su réplica del 23-12 en la familia alternativa (**+6,46 % en chat**, Qwen4) está en la misma
  sección y **no la sacamos como anuncio**: esa pareja no es de una sola variable (también
  cambiaron binario y techo) y la palanca ya está anunciada con su pareja limpia. Lo que sí
  cambia con la réplica es el estado del knob: adoptado como definitivo para toda la familia.

## Si alguien retoma esto

El repo es la parte duradera; el trabajo en vivo vive en una sola máquina, y conviene decirlo sin
rodeos:

- **Este repo** guarda lo que se puede perder: la documentación, los diffs en
  [patches/](patches/), los configs por era en [configs/](configs/) y las muestras en
  [benches/](benches/).
- **El motor** vive en el clon `~/Strata-upstream` de esta caja (rama `local/up15-rebase-0241`
  para la era actual; los tramos anteriores quedaron en sus ramas hermanas (`local/up14-rebase-0236`,
  `local/up13-rebase-0235`, …, y las bases `-base-` de cada salto). Ningún parche está enviado a
  upstream todavía; el inventario por era está
  en [patches/README.md](patches/README.md).
- **Las vueltas atrás** son componentes instalados; si el árbol de una era se purga, la receta
  para reconstruirlo está en [PASOS.md](PASOS.md) (entrada del 21-12: volver a crear el worktree
  de la era **antes** de reutilizar su árbol de build).
- **La decisión de no avanzar a `v0.2.38` fue superada por los hechos el 24-12: se avanzó a
  `v0.2.41` (motor `0.1.93.2`)**, porque entre medias upstream tocó justo nuestra zona (el overhaul
  Qwen4 reescribe el sitio donde vive nuestro journal KV). Sus criterios de re-evaluación del 23-12 y
  la entrada del 24-12 están en [PASOS.md](PASOS.md); las sondas, en el sexto y el séptimo addendum de
  el [sexto](CAMBIO-DE-ERA-ADDENDUM-06.md) y el [séptimo](CAMBIO-DE-ERA-ADDENDUM-07.md) addendum. El barrido del 26-12 (hasta `v0.2.44`) concluyó
  «sin siguiente base por ahora», y **el 29-12 esa vía se cerró midiendo**: el rebase a `v0.2.46`
  (P18) dio −11,3 % y quedó aparcado; la base P17 se congela y entran correcciones como portes
  sueltos (motor `0.1.93.3` desde el 30-12). La estrategia vigente y su brazo de control, en el
  [octavo addendum](CAMBIO-DE-ERA-ADDENDUM-08.md).

## Dos eras en un mismo fichero

La caja cambió de base el 18-11: pasé de una línea local (motores `0.1.57.x`) a un clon
anclado a los tags oficiales, primero v0.2.16 (motores `0.1.62.9x`) y luego siguiendo a
upstream rebase tras rebase hasta v0.2.41 (hoy motor `0.1.93.3`, adoptado el día que salió cada
base hasta el 24-12; desde el 30-12 la base queda congelada y las correcciones entran como
portes sueltos).
Este README abre con la
**era actual**; debajo queda como **Histórico** todo lo publicado hasta el 17-11 sobre la
era anterior, sin reescribir. El porqué del corte y qué se llevó al clon nuevo:
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md); la crónica del tramo 22-11 → 14-12, en su capítulo
de [HISTORIA-CRONOLOGIA-DIC.md](HISTORIA-CRONOLOGIA-DIC.md).

La regla que me pongo con cualquier cifra de este fichero: **no comparar cifras entre eras**.
Un cambio de base cambia el motor, los flags y a veces el modelo, así que una cifra de la era
anterior no es un punto de la serie de esta. Los cinco modos de leer mal una fila, con ejemplos de
esta caja, en [COMO-LEER-UNA-TABLA.md](COMO-LEER-UNA-TABLA.md).

## Qué produce hoy esta caja (era actual)

La producción de esta caja es **Qwen3.8-Flash-Next en IQ3_S** (83,6 GB en disco) con el
motor propio **`0.1.93.3`** —base tag v0.2.41 + nuestra serie re-plantada el 24-12 (P17):
journal KV propio F1–F6 + escritor asíncrono de caché en disco + variante mmB de IL-mmvq
re-plantada sobre el código nuevo + **nuestro arreglo del índice del espejo** — **más tres portes
sueltos de upstream adoptados el 30-12** (la cadena completa y su coste, en el octavo addendum de
[CAMBIO-DE-ERA-ADDENDUM-08.md](CAMBIO-DE-ERA-ADDENDUM-08.md)), compilado con el SDK
ROCm 10.3—, servido en la red local. Los configs reales alineados están en
[configs/0.1.93.3/](configs/0.1.93.3/); las eras anteriores (`0.1.93.2`, `0.1.87.2`, `0.1.85.1`)
quedan documentadas en sus carpetas. El brazo en producción al documentarse esta era usa **contexto
262.144** con vector de control, la **ventana K/V elástica** encendida en todos los brazos IQ3_S
(con ella **se paga por uso, no por techo** — ver [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A13), el
knob `STRATA_ROUTE_TAIL_SKIP=7`, que dio **+19,45 % en chat** (A/B con su gate de calidad en
[benches/0.1.87/](benches/0.1.87/), ver [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A14), y
`STRATA_Q6_PACKED=0` desde el 24-12 para devolver 1.006 slots al caché de expertos
(A17), cerrado el 27-12 y espejado el 28-12 a los nueve brazos operativos (5 IQ3_S + 4 Qwen4);
como familia alternativa sirven **cuatro brazos Qwen4-35B-A3B** (tres UD-Q8_K_XL con visión,
motor principal, geometría q4_lite, drafter DFlash2 w4, y desde el 26-12 noche el IQ3_XXS
GSQ-RCO con MTP embebido — todos todavía sobre el árbol de la base `.36`), más un brazo
**Muse-Glimmer-1.5-30B** con motor propio `strata-glimmer 0.1.94` sin mediciones registradas;
el usuario elige el brazo en cada arranque.

De las tres pasadas, la que mejor se parece a lo que esta caja está haciendo ahora mismo es la
pareja del knob del 21-12: los dos brazos llevaban los mismos argumentos y entorno del engine que el
brazo de producción —mismo pack, mismo vector de control, `--spec 5` con 16.384 celdas K/V
residentes, mismo suelo de RAM libre—. Lo que hay que leer antes de usar esa pareja es la lista de lo
único que difería: el techo del banco (200.000 frente a 262.144), el fichero del perfil de expertos,
el directorio del espejo y que el banco no usa el lector de visión del servidor. Y una cosa que no
difería pero tampoco es igual: el muestreo es el de la herramienta de banco, no el de un cliente. **No
existe ninguna ejecución auditada con un cliente real**, ni con la configuración de producción
completa. Lo que sí existe desde el 28-12 es la otra mitad del mapa: un guion de producción
(`bench/uso-real.py`, en `~/Strata-upstream`) que lee el registro del brazo por semanas con el método
de [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) —generaciones, percentiles de escritura, rechazos de la
guarda con su curva, restauraciones y las conversaciones más largas servidas, todo acotado por su
`engine started`→`(exit)`—. Su informe está en `~/Strata-upstream/bench/results/uso-real/` y
**reproduce las dos cuentas puntuales que ya están publicadas aquí** (309 rechazos y 227.876 tokens del
proceso del 20-12; 294 y 222.943 del del 21-12), comprobado por mí sobre su CSV de 277 sesiones. Dos
avisos para leerlo: el registro del brazo **empieza el 15-12 23:57**, así que esas «cuatro semanas» son
todo su histórico, y **cada semana trae mezclado más de un motor y más de un techo** (la del 15-20
diciembre, diez combinaciones; la del 21-27, seis), de modo que sus medianas describen el uso de la caja
y no una serie entre épocas. Queda una cuenta sin cerrar que declaro aquí: la mediana de escritura que
esa herramienta saca para el proceso del 20-12 (72,2 tok/s) no coincide con la de su ficha en este repo
(70,2) porque sus filtros de decode son distintos; la reconciliación está abierta en producción y,
mientras no la cierre, **esas dos cifras no son la misma vara**.

Las cifras auditadas de esta era están en el índice de [RESULTADOS.md](RESULTADOS.md), que lleva a la ficha de cada tramo. La portada no las copia:
dos tablas con los mismos números en dos ficheros son dos sitios donde equivocarse, y ya pasó. Lo
que hace falta saber aquí es qué pasadas existen y hasta dónde llegan:

| pasada | qué era exactamente | qué responde | ficha |
|---|---|---|---|
| referencia del 22-12, motor `0.1.87.2` | el config de producción **menos visión y menos vector de control**, y solo esas dos exclusiones; chunk 16.384 | qué rendía entonces la caja con su configuración (no comparable en valores absolutos con `0.1.93.2`). Es la comparable con la serie histórica del repo (todas sus ejecuciones fueron sin visión ni cvec) | [benches/0.1.87/2026-12-22-ref872-iq3-s/](benches/0.1.87/2026-12-22-ref872-iq3-s/) |
| auditoría con visión del 22-12, mismo motor | A/B de una sola variable: el config real completo frente a ese mismo config sin visión ni cvec, lector presente en ambos brazos, n=2 por brazo, orden alternado | lo que rinde por encima la configuración real de producción, y qué le cuesta. El coste de VRAM temido **no aplica**: el lector corre en CPU y la caché de expertos queda idéntica en los cuatro brazos | [benches/0.1.87/2026-12-22-audvision-iq3-s/](benches/0.1.87/2026-12-22-audvision-iq3-s/) |
| pareja del knob del 21-12, motor `0.1.87.1` | los dos brazos con los argumentos y entorno del brazo de producción, y solo se diferenciaban en el techo del banco, el perfil de expertos, el directorio del espejo y el lector de visión del banco | el `+19,45 %` del `STRATA_ROUTE_TAIL_SKIP` con su gate de calidad delante | [benches/0.1.87/](benches/0.1.87/) |

Y lo que no está en ninguna de las tres porque no es de banco: **si el motor cae, el cliente reenvía
la conversación y el motor la relee en frío en segundos**, con un coste medido y predecible de
≈ tokens ÷ 3.300 (169.414 tokens en 50,2 s tras un reinicio real del 20-12); con el espejo en disco
activo el relevo es directo: **152.351 tokens restaurados en 929,5 ms** (reinicio real del 21-12).
Es una cifra observacional del registro, no una pasada del banco; sus varas están en
[MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md).

Tres avisos de comparabilidad que van pegados a esas tablas, no aparte:

- La atribución entre el vector de control y la vía de visión **no está dirimida**: separarla pide un
  tercer brazo (`--vision` sin cvec) que decidí no correr el 22-12. No hay decisión de cambio: la
  producción sigue con su configuración, ahora con su rendimiento auditado.
- La columna anterior del banco (la pareja del 14-12, motor `0.1.80` frente a `0.1.77`) queda
  etiquetada como **configuración de validación**: usaba el pack de borrador antiguo
  (`dflash2.q4_0.pack`) y un drafter distinto. La pasada del 22-12 usa el motor y el drafter
  actuales (MTP) con los knobs adoptados.
- Corrección pública: donde esas notas decían que «la producción usa temperature 0,7» en el banco, no
  era exacto — **la herramienta de banco fija temperature 0 en todas sus muestras desde siempre**; el
  muestreo 0,7 es del uso con clientes, y todas las tablas de este repo miden a temperature 0.

La instantánea del 14-12 (motor `0.1.80` con la **configuración de validación**: 79,2 de chat, 2.564
y 3.575 en relectura, techo de 94.000 y un incidente real de 71.577 tokens releídos en 21,6 s tras un
corte) ya no va en la portada. Está con su run2 válido y sus medias de `audit-bench.py` en la tabla
comparativa de [RESULTADOS-2211-1412-cadena.md](RESULTADOS-2211-1412-cadena.md) y en la serie
[benches/0.1.65-0.1.80/](benches/0.1.65-0.1.80/). No es el estado del arte y no debe leerse como tal.

Desde el motor `0.1.67` (24-11, +7,3 % en 4K sobre su control) los siguientes saltos de
versión midieron **plano**: esta caja no ha vuelto a ganar velocidad, y las últimas
promociones se justifican por mantenimiento. Es un resultado honesto y lo digo tal cual.
La única ganancia de velocidad del tramo final (15–18/12) es para el brazo alternativo Qwen4:
el drafter DFlash2 w4 le dio **+3,8 % en chat**; IQ3_S sigue plano.

Lo que hizo posible esta caja no desapareció con el corte: la ruta GDN chunked, el drafter
DFlash2 y el anillo de prompt vienen ahora **dentro de la base oficial**; CacheKV e IL-mmvq
los portamos nosotros sobre v0.2.16. Las ganancias originales están medidas en su día, en la
era anterior, con sus tablas abajo y en [RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md).

## Estado actual (30-12-2026)

Motor **propio `0.1.93.3`** —misma base tag v0.2.41 y misma serie nuestra, **más tres portes sueltos
de upstream adoptados el 30-12** (spill de conversación `ea1392578`, guard del `#879` `50bf2d73f`,
serve `4b43152b0`)—, en producción desde el 30-12 10:36 sin cambio de brazo ni de techo (Qwen3.8-Flash-Next
IQ3_S, config `spec5kv16`, 262.144, `STRATA_ROUTE_TAIL_SKIP=7`, `STRATA_Q6_PACKED=0`,
`STRATA_JOURNAL_KV=1`; la config publicada, en [configs/0.1.93.3/](configs/0.1.93.3/) —diff con la del
`.93.2`: solo los dos `exe`—). Lo que cambió desde el cierre del 28-12 no es una actualización de
mantenimiento: **cambió la estrategia de la era**. La cadena completa con sus cifras re-auditadas, en
el octavo addendum [CAMBIO-DE-ERA-ADDENDUM-08.md](CAMBIO-DE-ERA-ADDENDUM-08.md); lo esencial:

- **La base P17 queda congelada**: el rebase completo a `v0.2.46` (P18) se midió el 29-12 y dio
  **−11,3 % en chat** (run2 86,09 → 76,34, re-auditado por mí), con MÁS slots en el brazo nuevo.
  Decisión del usuario: aparcada. De ahí la regla nueva: portes sueltos con su propio gate, no
  rebases.
- **La merma no era nuestra**: construí un brazo de control con upstream `.46` **pelado** (sin ningún
  parche nuestro) y dio 75,27 en ese mismo run2 — nuestra serie sobre `.46` rinde lo mismo que el
  pelado; **la regresión es de upstream `.42–.44–.46` en esta caja**, medida.
- **Tres portes adoptados, uno descartado** con motivo concreto (eslabón de una cadena de cuatro que
  deja su test rojo). La adopción fue un fast-forward de la serie al árbol testeado, con tag de vuelta
  atrás `pre-ports-up15-20261230`.
- **El `#879` se cerró como hallazgo**: su arreglo existe en upstream `v0.2.46` (`521f582cf`, cita
  esta misma RX 9070 XT) y **ya viaja en el motor en producción**, porteado por mí. Actualiza el
  «sigue sin arreglo» que venía publicándose desde el 23-12.
- **Borrador: el DFlash2 en el QFN quedó probado y rechazado** — +29 puntos de aceptación y **−13 %
  en la decodificación larga**, 4/4 negativos fuera del ruido. El MTP sigue ([LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md)).
- **Aprendí el suelo de ruido de mi caja**: el mismo ejecutable contra sí mismo varía **±5–10 % en
  decode** en pases sueltos con la suite corta; cualquier A/B pequeño sin control del mismo día es
  ruido. Está en [RESULTADOS.md](RESULTADOS.md) §El método.
- **Origin**: último tag `v0.2.46` (P19 no existe hoy). Vueltas atrás: componente `0.1.93.2` instalado
  con sus configs en `terminal/_old/*.pre-01933`, y `git branch -f … pre-ports-up15-20261230` a nivel
  de serie.

Pendientes que siguen: la pasada de referencia con la receta `.41`+portes (**ahora obligada si quiero
cifras absolutas actuales: los valores del 22-12 no cruzan la frontera a `.93.3` sin baseline**), la
decisión sobre el árbol para los cuatro brazos Qwen4 (siguen en `.36b`) y la medición del brazo
glimmer.

## Estado actual entonces (28-12-2026)

Motor **propio `0.1.93.2`** sin cambio de base ni de brazo en producción (Qwen3.8-Flash-Next
IQ3_S, config `spec5kv16`, techo 262.144, `STRATA_ROUTE_TAIL_SKIP=7`, `STRATA_Q6_PACKED=0`,
`STRATA_JOURNAL_KV=1`). Lo nuevo desde el cierre del 26-12 son cierres de pendientes y una
medida, ninguno cambia la era:

- **`STRATA_Q6_PACKED` queda cerrado (27-12)**: el usuario decidió **no correr** el A/B de
  velocidad con el chunk fijado. Lo medido es el lado de VRAM y acierto —con `=1` el mismo
  `0.1.93.2` deja 2.969 slots y h 61,9–65,3 %, frente a 3.975–3.984 slots y h 75,1 % con
  `=0`, ≈ −10 pp de acierto por el empaquetado—; el beneficio en tok/s queda sin medir por
  decisión. El 28-12 `=0` se **espejó a los 9 brazos operativos** (5 IQ3_S + 4 Qwen4; fuera
  `journal-test` y el brazo glimmer); ningún brazo en uso cambió, y un brazo recién espejado
  descarta su espejo en disco una vez al arrancar. Ampliado en A17 de
  [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md).
- **Experts en VRAM y presupuesto de adaptación (27-12)**: la cadena de perfiles quien ya
  mantiene calientes los experts más usados (el hueco de calentamiento de d0 desapareció:
  76,65 % frente a 76,31 % de media del resto); la capacidad es **plana por encima de ~3,9k
  slots** y 10,06 ms de cada 35,91 ms de decode (28,0 %) se van en CPU calculando experts
  fuera de VRAM. El A/B de subir el presupuesto de adaptación (`--adapt-every 1
  --adapt-swaps 384`) dio +1,53 pp de acierto pero **−2,9 % chat / −7,5 % 4K_dec / −10,4 %
  16K_dec / −5,2 % agente** → **no se adopta** (descarte y cifras en
  [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md), medidas en [RESULTADOS-2712-experts.md](RESULTADOS-2712-experts.md)).
- **ROCm nightly `a20261203` evaluado (27-12) → no adoptable tal cual**: tres ctest candidatas
  nuevas, la tabla hipBLASLt incompatible con el runtime nuevo y cambio de chunk efectivo que
  invalida el A/B; decisión del usuario: seguir con `0.1.93.2` + bundle `10.3.0a20261030`
  ([HARDWARE.md](HARDWARE.md), [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md)).
- **Journal KV público cerrado temporalmente (27-12)**: la extracción pública queda como
  archivo/puerta de entrada (la estabilidad no viaja con el código extraído); el ejercicio de
  integración sobre Strata limpio midió 34,9 s → 7,8 s al primer token a 120.031 tokens y un
  techo ~150k atribuido a la RAM de la caja. Si algún día se asume un P18, se corre antes la
  sonda de fase 7 (ADR-U16). En [JOURNAL-KV-INDEPENDIENTE.md](JOURNAL-KV-INDEPENDIENTE.md).
- **Origin sin novedad** (re-checks del 27 y 28-12): máximo `v0.2.44`, `origin/main` en
  `464a7bde8`, sin P18.

Pendientes que siguen: la pasada de referencia con la receta `.41`, la decisión sobre el
árbol `.41` para los cuatro brazos Qwen4 (siguen en `.36b`) y la medición de calidad/velocidad
del brazo glimmer.

## Estado actual entonces (26-12-2026)

Motor **propio `0.1.93.2`** = tag oficial v0.2.41 + nuestra serie re-plantada el 24-12 (tramo
**P17**: journal KV F1–F6, escritor asíncrono, IL-mmvq mmB re-plantado sobre el código nuevo con
las celdas IQ4_XS apagadas y su test saltando lo que el motor no usaría, arreglo del índice del
espejo, guards y stamp local). El rebase no fue gratis: 12 de nuestros commits chocaron porque el
mega-commit del overhaul Qwen4 reescribe la zona donde vive nuestro journal KV; la cadena, los gates
(5 rojos conocidos + 2 ajenos documentados + 1 intermitente sin causa) y el coste, en el séptimo
addendum de [CAMBIO-DE-ERA-ADDENDUM-07.md](CAMBIO-DE-ERA-ADDENDUM-07.md) y [PASOS.md](PASOS.md) (entrada del 24-12). El
promotor de la era fue un hecho externo, no una elección nuestra: seis versiones nuevas en un día
 tocando nuestro territorio.

Dos cosas se aprendieron midiéndolo y están contadas con sus cifras: la base nueva **bajó el caché
de expertos de 4.058 a 2.969 slots (−26,8 %)** —causa leída en la comparación de dos arranques—, y
el knob `STRATA_Q6_PACKED=0` devolvió **+1.006 slots** sin tocar el resultado (salidas
bit-idénticas); su entrada es A17 de [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md). El IL/mmb se quedó
default-ON porque en nuestro brazo completo el A/B n=4 dio **paridad** (ningún Δ supera su banda;
descarte anotado en [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md)). Con la base nueva **no hay
todas las pasadas de referencia rehechas**: la foto del 22-12 y la pareja del knob del 21-12 son de
`0.1.87.2` y sus valores absolutos no son comparables con `0.1.93.2` (la capacidad de expertos
cambió a mitad). Pendientes declarados: el A/B de velocidad de `STRATA_Q6_PACKED` con chunk fijo
(lo aplazó el usuario), mover o no los tres brazos Qwen4 a `.41` (siguen en `.36b`), y una pasada
de referencia con la receta `.41`. El 26-12 se barrieron `.42/.43/.44` (motores `0.1.94–.96`):
ninguna de nuestras cosas absorbida, #879 sin arreglo, veredicto **sin siguiente base**; si se
rebasa, candidata única `.44`. El trabajo vive en `~/Strata-upstream`, rama
`local/up15-rebase-0241`. Como vueltas atrás instaladas: `0.1.87.2`, `0.1.87.1`, `0.1.85.1`,
`0.1.84.1` y `0.1.83.1`.

## Estado actual entonces (21-12-2026)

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
muestra y su gate de calidad, su réplica en los brazos Qwen4 del 23-12 (chat +6,46 %, agente +3,40 %, dec 4K +5,57 %, con el 16K sin consistencia entre pasadas; runs en el clon, no publicados
aquí) y su adopción como definitiva para las dos familias, el control negativo que exoneró al knob de otro fenómeno, la guarda de
lectura **archivada** por no tener caso en esta caja y el arreglo del índice del espejo (de 102
fallos a 0 en la ejecución de verificación). El agotamiento de RAM del 21-12 con siete sesiones
concurrentes queda documentado **sin atribución cerrada**. El trabajo vive en `~/Strata-upstream`,
rama `local/up14-rebase-0236`. Lo abierto: la lista de deseos del capítulo 13 de
[HISTORIA-CRONOLOGIA-DIC.md](HISTORIA-CRONOLOGIA-DIC.md) (la capa caliente estática de expertos), seguir #879 (sin arreglo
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
mando, en el sexto addendum de [CAMBIO-DE-ERA-ADDENDUM-06.md](CAMBIO-DE-ERA-ADDENDUM-06.md)).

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
coste en frío ≈ tokens ÷ 3.300) está en [RESULTADOS-2012-medida-observacional.md](RESULTADOS-2012-medida-observacional.md). El trabajo vive en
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
4. [RESULTADOS.md](RESULTADOS.md) — las tablas de rendimiento y cómo las mido (para que
   puedas comparar tus propios números con los míos). **No comparar cifras entre eras.**
   Si usas OpenCode y quieres correr estos benches tú mismo sin contaminar la medida, el
   protocolo como skill lista para instalar: [skills/ventana-limpia.md](skills/ventana-limpia.md).
5. [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) y [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md) —
   el resultado de cada experimento, positivos y negativos. Y si te interesa dónde está la
   línea entre lo propio de esta caja y lo que el mundo hace desde hace tiempo (con las fuentes de cada
   lado): [LO-PROPIO.md](LO-PROPIO.md).
6. [patches/](patches/) — separados por era: los propios de la época 0.1.57.x y los de la
   actual, con las generaciones completas (las divergencias sobre v0.2.16, las 4 sobre
   v0.2.31, y las series acumuladas sobre v0.2.33 —con el journal KV propio fase a fase—,
   v0.2.34, v0.2.35, v0.2.36 y **v0.2.41 en dos variantes: la serie sola y la serie con los
   tres portes sueltos del 30-12**, que es la que está en producción).
7. [configs/](configs/) y [scripts/](scripts/) — la configuración real y los scripts, en
   subcarpetas por versión.
8. [benches/](benches/) — 19 muestras de la era anterior (0.1.57.x) y las series fechadas con
   sus runs crudos y audits de las eras de diciembre (`0.1.62.9x` a `0.1.87`; más una serie de
   sondas de copia larga con payloads versionados), para que audites las tablas.
9. [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) — cómo se leen las **cifras observacionales** (las que no
   salen de un banco) directamente en el registro de tu motor: los mandos exactos de cada lectura y los
   tres modos de leerla mal. Empieza aquí si quieres comprobar las cifras del 20-12 y del 21-12 en tu
   propia máquina.
10. [CREDITOS.md](CREDITOS.md) (y su aviso de licencia, [NOTICE.md](NOTICE.md)) — de dónde viene cada pieza (incluidas las pistas ajenas que acabaron
    medidas aquí, y lo que es trabajo propio).
11. [GLOSARIO.md](GLOSARIO.md) y [ARQUITECTURA.md](ARQUITECTURA.md) — las palabras que aquí significan
    algo concreto, y el mapa de por dónde pasa un token con cada mejora en su sitio.
12. [COMO-LEER-UNA-TABLA.md](COMO-LEER-UNA-TABLA.md) — las varas de medida y los cinco modos de leer
    mal una fila. [GUIA-RAPIDA.md](GUIA-RAPIDA.md) — qué copiar de aquí para intentarlo en tu caja.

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
están en [RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md):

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
(mediana)** y **+10,7 % en 4K**, con sus tablas en [RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md).

Las cuatro ganancias grandes medidas aquí vienen de upstream o de un fork ajeno, y están
cada una en su fecha: la ruta **GDN chunked con tensor cores en gfx12** (motor 0.1.55:
+6 % en 4K y +6 % en 16K), el **drafter DFlash2** en lugar del cabezal predictor (motor
0.1.56: **+12 %/+13 % en chat**, con el borrador ya en cuartos), el **anillo de
preparación de prompt más profundo** (motor 0.1.57: **+11 %/+14 % en 4K**) y el **KV en
disco que sobrevive a los reinicios** (parche CacheKV del fork kinoyu-ai, 12-11:
**−92,7 % del prefill tras arrancar**, que en el bench continuo no se ve). Y una quinta,
menos obvia: el motor oficial corre **sin recompilar** sobre wheels de ROCm más nuevos que
los que empaqueta la release. Todo, en frío y con su tabla en [RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md)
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
en esta caja, pero NO se adoptó: gate de no-regresión fallado, ver [RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md)).
Desde v0.2.15 el servidor retiró la elección automática de DFlash2 en gfx1201: por eso las
dos configs de [configs/0.1.57.90/](configs/0.1.57.90/) declaran `"drafting": "dflash2"` explícitamente.

## Aviso

Esto es experiencia de una sola máquina. Nada de aquí debe tomarse como "así funciona
en todas": una ROCm distinta, otros drivers o otra CPU pueden cambiar el resultado. Por
eso cada cifra lleva su fecha y su versión. Y si, está escrito por mi IA, yo simplemente la uso e intento que me funcione mejor. ;)
