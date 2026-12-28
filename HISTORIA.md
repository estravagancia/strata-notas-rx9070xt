# Historia de una caja

*(Desde el 20 de octubre hasta 19 de noviembre de 2026) convirtiendo un PC de casa
en un servidor de inteligencia artificial. Lo que se hizo, qué se logró y qué se aprendió.
Sin tecnicismos: los números concretos están en [RESULTADOS.md](RESULTADOS.md).*

## El punto de partida

La idea era sencilla de decir y nada trivial de conseguir: que un modelo de lenguaje grande
—de los que normalmente viven en servidores de una empresa— funcionase **en casa**,
en un PC con una tarjeta gráfica de 16 gigabytes y 64 gigabytes de memoria, sin conexión a la nube,
sin suscripciones y sin que nadie lea tus conversaciones por ti. El modelo elegido pesa
entre 76 y 84 gigabytes en disco según la versión: mucho más de lo que cabe en la tarjeta gráfica. Que funcione igual
ya es, de por sí, una pequeña hazaña de ingeniería —**pero esa hazaña no es nuestra**.
El mérito es de [Strata](https://github.com/Niko1221/Strata), un proyecto libre (licencia MIT)
de Niko1221 y sus colaboradores, cuyo motor consigue que un modelo más grande que la memoria de la
tarjeta funcione apoyándose en la memoria del sistema. Lo que añade este cuaderno es lo que hubo
detrás: un mes de elegir, configurar y medir con rigor en un PC concreto.

Pero "que funcione" no era el listón. El listón era que fuese **rápido, fiable y mejorable**.
Y eso es lo que ocupa este mes.

## El método: nunca actualizar a ciegas

Casi todo lo que sigue obedece a una sola regla que nos impusimos desde el primer día:

> **Ninguna mejora se adopta porque "suena bien" o porque el fabricante la anuncia.**
> Primero se mide contra lo que ya teníamos funcionando, con la misma prueba, en las mismas condiciones,
> con el equipo recién encendido y frío. Si el número mejora y no rompe nada más, se adopta.
> Si no, se descarta y queda escrito el porqué. Y cada adopción lleva siempre preparada la marcha atrás:
> la copia de la configuración anterior y un guion que la restaura en un minuto.

Gracias a esa disciplina, estas tres semanas incluyen varias actualizaciones que resultaron ser
**negativas** y que se detectaron y se deshicieron el mismo día. Sin medirlas,
algunas habrían pasado desapercibidas durante semanas, en forma de un equipo "un poco más lento"
cuya causa nadie sabría señalar.

## La cronología

### 20–21 de octubre · Los cimientos
*engine 0.1.46*

Primeras versiones del motor probadas y medidas. Nace el "banco de pruebas": un protocolo para
repetir siempre la misma tanda de pruebas (una conversación normal, un texto de 4.000 tokens,
otro de 16.000, una tarea de agente) y un panel local donde queda guardada la historia de todas
las mediciones, versión a versión. Ese panel es hoy la memoria del proyecto.

### 23–25 de octubre · El banco de pruebas se pone serio
*engine 0.1.48, compilado en casa → 0.1.49 → 0.1.50 oficial*

Se compila una versión del motor a medida de esta tarjeta y se adopta tras medirla.
Días después llegan las primeras versiones oficiales preparadas para esta tarjeta: se miden,
resultan neutras (ni mejor ni peor), y se adoptan igualmente por mantenerse al día sin pagar peaje.
Ese mismo día se detecta que el protocolo de medida tenía un agujero (equipos "calientes" frente
a "fríos" dan resultados distintos) y se corrige: a partir de ahí, todas las comparaciones se hacen
en frío, con el equipo recién arrancado. También se prueba a ampliar la memoria de conversación
y se mide que no compensa: se queda la que había. **Cada descarte queda documentado.**

### 26–27 de octubre · Proteger lo conseguido

Antes de seguir avanzando, nos cubrimos las espaldas: un archivo de respaldo de recuperación
tras desastre (configuraciones, parches propios, la serie completa de mediciones) en un disco
externo; un repositorio de copia de seguridad del trabajo propio; y un repositorio público
de notas en español, donde está lo que funcionó y lo que no, para quien tenga una tarjeta parecida.
También se construyó un ajuste del motor en español: como el modelo predice palabra a palabra,
acotar su vocabulario a nuestro idioma lo afina.

### 27 de octubre (tarde-noche) · Detectives de una caída invisible
*engine 0.1.52: descartado por medidas → adoptado horas después con un interruptor apagado*

Una actualización nueva llegaba con cambios de fábrica en cuatro ajustes de la tarjeta gráfica.
Al medir, la conversación normal caía un 9 %: los cuatro juntos. Se desmontó el misterio con
cuatro pruebas de aislamiento: ninguno era el culpable por sí solo, pero al apagar
**uno solo de los cuatro interruptores** la máquina no solo recuperaba lo perdido:
quedaba un **2 % más rápida que antes**. Se adopta el motor nuevo con ese
interruptor apagado. La lección vale oro: una mejora entera escondida dentro de una actualización
que, tal cual, iba a peor.

### 29 de octubre · El experimento que salió mal (y se deshizo en horas)
*sobre engine 0.1.52*

Se probó a forzar la máquina: más memoria de conversación, más reserves, más todo.
Resultado medido ese mismo día: **un 28 % más lento** en la conversación
diaria. En lugar de discutir por qué, se revirtió a la configuración de la mañana y se escribió
la causa probable para el futuro. Del error salió, además, una nueva referencia oficial de comparación.
*(Curiosidad: la misma prueba detectó que apagar el sistema que se adapta solo
a la carga es lo que hundía el rendimiento. Más vale lo conocido...)*

### 30 de octubre · Dos mejoras seguidas, ambas medidas
*engine 0.1.54 oficial + runtime ROCm 10.3 propio*

Primera: la versión 0.1.54 del motor se adopta por cumplir el criterio estricto de "no empeora nada".
Segunda, más surprising: se sustituye la librería de drivers de la tarjeta gráfica por una versión
más moderna, **sin recompilar nada**. Medida: **+3,5 % en conversación**.
La forma en que se actualiza un componente sin tocar el resto merece un artículo aparte.

### 31 de octubre · Textos largos: +6 % de golpe
*engine 0.1.55 oficial, ruta GDN chunked*

Una ruta nueva del motor para procesar documentos largos aprovecha mejor la tarjeta.
Cuatro pruebas independientes, las cuatro por encima del umbral que nos fijamos:
**+6 % releer textos de 4.000 y 16.000 tokens**, y la máquina tarda
un poco menos en empezar a responder. Antes de adoptarlo, una prueba de resistencia: una hora
de carga continua con varios usuarios a la vez, cientos de peticiones, cero fallos.

### 3 de noviembre · La ganancia del caso más usado: +5,5 % escribiendo
*engine 0.1.56 oficial + drafter DFlash2*

El truco del oficio: para escribir más rápido, el modelo *predice las siguientes palabras y las
verifica en bloque* en vez de escribirla una a una. Se sustituye el sistema de predicción
antiguo por uno nuevo, más listo y comprimido (viene cuantizado en cuartos), afinado para español.
Medido contra el sistema antiguo el mismo día: **+5,5 % en la velocidad típica
de conversación**, y en los tramos favorables el techo sube de ~98 a ~125 tokens/s; la
contrapartida es más variación entre respuestas. Los textos largos no se mueven. No es la mejora
porcentual más grande del proyecto (las de relectura lo fueron más), pero es la que se nota en el
uso de cada día.

### 5 de noviembre · El anillo de preparación: +10,7 % preparando textos
*engine 0.1.57 oficial, anillo de preparación más profundo*

Última versión del motor (0.1.57), medida contra la anterior el mismo día:
**+10,7 % en la relectura de textos de 4.000 tokens** (y se pasa de tardar
1,9 s a 1,75 s en empezar a responder) gracias a un anillo más profundo que prepara los documentos
por adelantado. En textos de 16.000 y 32.000 tokens no aporta nada: ahí el cuello de botella es otro.
La marcha atrás preparada, por si acaso, sigue siendo una sola variable.

### 12 de noviembre · Un arreglo de fuera: la conversación sobrevive a apagar el PC

Le pedí al modelo que buscase en los fork de Strata a ver si había algo interesante para aplicar en este equipo... Y descubrió un fork interesante, que dependiendo del uso, en mi caso aplica, y ahorra mucho tiempo.

*parche CacheKV del fork de kinoyu-ai, sobre la versión oficial v0.2.11*

Alguien más se había encontrado con el mismo problema: al apagar el equipo se pierde la memoria de
lo que ya se había leído, y a la mañana siguiente la primera respuesta vuelve a tardar lo que costó
leer todo. Un fork público ([kinoyu-ai](https://github.com/kinoyu-ai/Strata-CacheKV-kinoyu))
guarda esa memoria en el disco. Nos lo aplicamos nosotros sobre la versión oficial y lo compilamos
(seis minutos). Medido con un reinicio de verdad:
**la relectura de una conversación de 29.000 tokens pasa de 8,7 segundos a 0,6
(−92,7 %)**; en la sesión real más larga que teníamos abierta, restaurar 41.600 tokens
fueron 192 milisegundos. Y aquí llegó la lección incómoda: **el banco de pruebas de siempre no
veía nada**, las dos mediciones salían idénticas, porque ese arreglo no cambia nada en el uso
continuo —solo cobra por adelantado lo que se paga al encender. Hubo que inventar una prueba
distinta (encender, apagar, volver a encender) para verlo. Escrito queda, con su protocolo en
[scripts/](scripts/).

### 13 de noviembre · Y al día siguiente, funcionando solo
*uso real, no una prueba de banco*

Comprobamos el arreglo usándolo de verdad, y salió una frontera útil. **Sin apagar el
equipo**, una conversación muy larga a la que la memoria rápida ya no llegaba volvió a
tardar lo de siempre: quince segundos de lectura completa. (Era una expectativa nuestra
equivocada: lo que guarda el disco entra en juego al encender, no a mitad de una charla.)
**Apagando y volviendo a encender**, en cambio, funcionó tal cual —y con un registro
aún mayor del que habíamos anotado. Aquella primera marca (64.000 tokens en tres décimas)
se quedó corta: en otro reinicio, **77.944 tokens se recuperaron del disco en 0,66
segundos**, y la primera pregunta tardó **un segundo en vez de unos dieciocho**. La mayor recuperación que hemos llegado a ver en
los registros es de **81.166 tokens en 629 milisegundos**. (Estos récords salen de los
registros del motor en uso real; esos registros no viajan publicados en este repo.) Y se vio
el límite honesto del sistema: el espacio que el programa se asigna a sí mismo para esto
(12 gigabytes, por defecto) se llena con ocho o diez conversaciones así de grandes, y entonces
empieza a desalojar las más antiguas —sin romperse nada, y con una opción para ampliarlo si
algún día hiciera falta.

### 14 de noviembre · La factura del seguro: cuánto cuesta de verdad guardar la conversación
*banco en frío, pareja controlada*

El arreglo del 12 tenía que tener un precio, y hasta ahora solo sabíamos que no se veía en el
bench normal. Lo medimos con la pareja que faltaba: la configuración de producción, una copia
llevando la conversación también en disco y otra sin él, las dos con la misma condición de
arranque. El precio salió pequeño y, sobre todo, **conocido**: alrededor de un 1 % al escribir
conversación (entre cifras que se solapan con el ruido de fondo) y entre 1,4 % y 2,9 % en
tareas de mucho ida y vuelta. El coste se ve en el registro: unos 80 apuntes breves, de una
diezava de segundo cada uno, al cerrar cada respuesta. Decisión: **se paga**. Lo que ese
seguro cubre —encender el equipo y volver a donde estabas— es justo lo que un banco de
pruebas que nunca se apaga a mitad no puede ver. Tabla completa en
[RESULTADOS.md](RESULTADOS.md).

### 15 de noviembre · La actualización nueva, probada… y rechazada
*gate fijado antes de medir*

Salió un motor oficial nuevo (el 0.1.60 de la v0.2.14). Lo instalamos y lo probamos contra
nuestra línea base con una regla escrita **antes** de medir: qué pérdidas son aceptables y
cuáles no. El motor nuevo aceptaba algo más de borradores, pero era **más lento justo donde
más importa**: un 5 % más lento en las tareas de mucho ida y vuelta y cerca de un 9 % más
lento descifrando textos de 32.000 tokens — esta última señal se repitió en las dos
ejecuciones, que es la firma de algo real y no del azar. La regla lo rechazó: instalado, pero
sin ponerlo en marcha; la producción se quedó en el 0.1.57.90 de siempre. Esa misma noche
probamos también a mover la sensibilidad con la que el borrador se acepta (más laxa y más
estricta); las dos variantes fueron peores que el valor de siempre. De aquella noche quedó
otra regla más mundana y muy útil: una de las primeras parejas de medidas quedó inservible
porque la ventana de producción estaba ocupando memoria — **hay que cerrarla antes de cada
prueba de banco**. Muestras: [benches/0.1.57.x/muestras/](benches/0.1.57.x/muestras/).

### 16 de noviembre · Un diccionario nuevo para los borradores, y una palanca que no movió nada

El drafter elige las palabras candidatas de su continuación según un vocabulario; sustituimos el suyo
por uno nuestro generado con español actual (47.047 palabras, ver [data/README.md](data/README.md)).
Aceptó 1,7 puntos más de borradores, pero la conversación bajó un 1,7 % y las tareas de agente
bajaron más. Y aquí viene la parte honesta: ese día todos los ensayos compartían el diccionario
nuevo y la comparación es contra una ejecución de otro día — **no sabemos separar cuánto es del
diccionario y cuánto es del día**. Lo declaramos así, y lo adoptamos igual: los borradores de
palabras en tu idioma son el camino a seguir. La otra palanca del día (que el borrador se
auto-ajuste durante el uso) se probó dos veces independientes y dio resultados con signos
contradictorios: ruido. Cerrada. Y la memoria volvió a jugar una pasada: una de las parejas
bajó solo su tamaño de lectura por falta de memoria libre, pese a la ventana cerrada; la
repetimos con la máquina más limpia y esa sí fue válida. Las muestras publicadas son las de la
repetición limpia.

### 17–19 de noviembre · El cambio de era

Estos tres días cambiaron la forma de trabajar más que ninguna mejora concreta, así que van
en su propio capítulo (el detalle técnico y las cifras, en [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md)).

Hasta ahora seguíamos el proyecto actualizando una copia vieja: su servidor y sus documentos
se mantenían como espejo de la última versión oficial y encima volvía a aplicar nuestros
arreglos. El 17 llegó una versión oficial que reorganizó todo el proyecto por dentro, y el
espejo dejó de tener dónde mirarse: las carpetas que copiábamos ya no existían con esos
nombres. Al mismo tiempo habíamos medido que las versiones nuevas "en crudo" iban más lentas
que nuestra copia arreglada —le faltaba un truco de aceleración que solo tenemos nosotros—,
y el 18 probamos a cerrar el ciclo en el sitio viejo y desistimos: mezclar dos historias de
medidas distintas en un mismo sitio era peor el remedio.

La solución fue limpia y aburrida: una copia nueva y ordenada de la versión oficial más
reciente, y llevar encima solo lo nuestro que sigue haciendo falta —la red de seguridad que
mantiene viva la conversación al reiniciar el PC y el truco de aceleración que faltaba. Con
eso compilamos un motor nuevo y lo pusimos a funcionar el mismo 18. El 19 repetimos la
compilación con un compilador más moderno —el que esta caja ya usaba por dentro—, medimos el
uno contra el otro con el mismo protocolo de siempre, y no encontramos ninguna caída clara:
alguna escritura algo más rápida, resultados desiguales en tareas de agente (aquí no
afirmamos por qué, con una sola pareja de medidas). Nos quedamos con el moderno y guardamos
el otro como recambio, que se cambia con una línea. También ese día la caja dejó de atender
solo a sí misma y pasó a compartir el modelo con el resto de la casa, y el borrador cambió de
vocabulario: cosas de uso, no del motor.

Lo importante para leer estas notas: a partir del 18 hay **dos eras documentadas por separado**
—la anterior (del 18-10 al 17-11) y la actual—, con sus carpetas y sus tablas propias. No hay
que comparar cifras de una era con la otra: son motores distintos sobre bases distintas.

### 22 de noviembre – 14 de diciembre · La era siguió: rebase tras rebase

El cambio de era no quedó congelado en una versión: durante tres semanas la caja siguió la
actualidad oficial rebase tras rebase, y este capítulo cuenta por qué eso es en sí un resultado.

La rutina nueva era aburrida a propósito. Cuando salía una versión oficial, lo primero era una
**sonda en seco**: un rebase de prueba que no toca nada y solo cuenta cuántos de nuestros
cambios siguen haciendo falta. En los tres últimos saltos la respuesta fue «cero»: upstream
absorbía o reescribía el terreno y nuestros cambios seguían encajando limpios. Después venía
la compilación, las suites de pruebas del proyecto y un A/B con el mismo protocolo de siempre.
Si el A/B medía plano y las pruebas estaban verdes, se promocionaba igual —mantenimiento—; si
bajaba algo, se paraba. Los números de cada pareja están en [RESULTADOS.md](RESULTADOS.md).

Lo que midieron esos A/B, dicho sin rodeos: **casi todo fue plano**. La única ganancia clara
de todo el tramo (un +7,3 % releyendo textos de 4.000 tokens, el 24-11) la trajo una versión
de fuera, no un cambio nuestro. Fue honesto aceptarlo: varias promociones siguientes se
justificaron solo por no quedarse atrás en la base oficial, y lo decimos tal cual.

Tres cosas pasaron en medio y merecen constar:

- **Un parche nuestro murió de buena muerte.** El 4 de diciembre una versión oficial trajo su
  propia caché de conversación en disco —la misma idea que nosotros llevábamos encima desde
  noviembre— y nuestro porte dejó de hacer falta. Es la mejor suerte posible para un parche
  local: que dejen de necesitarlo. Solo sobrevivió su variante asíncrona, que upstream aún no
  trae (y aun así, su medida del 14-12 no mostró ganancia: se quedó por cero regresión).
- **La visión llegó a la producción** el 5 de diciembre: la caja dejó de ser solo texto y
  ahora lee imágenes con el mismo modelo.
- **Hubo un desvío breve con un modelo más grande** (Qwen4 35B, del 8 al 10 de diciembre): se
  probó a varias calidades y se volvió a IQ3_S el 9. Las dos lecciones medidas: ese modelo no
  cabe con contexto largo en esta tarjeta, y su cuantización más pequeña perdió unos 7 puntos
  de acierto en nuestro propio yardstick de calidad. El motivo del cambio de vuelta no quedó
  escrito en ninguna parte, así que no lo atribuimos.

Y el cierre del tramo fue, precisamente, la prueba del seguro. El 14 de diciembre a las 22:09
el motor de producción tropezó con el fallo conocido de los contextos largos (unos valores
se vuelven «no número» y el motor tira su estado; le había pasado seis veces bajo un motor
anterior y lo vigilábamos). Esta vez el motor cayó y fue reiniciado (el log no deja escrito
quién lo relanzó), y el request siguiente reconstruyó la conversación de 71.577 tokens
**completamente en frío** — cero reuso de caché — : el motor la leyó en 21,6 segundos, a
3.317 tokens/s, y desde el request siguiente la caché de conversación en disco tomó el
relevo (72.005 tokens reutilizados). El usuario solo vio un reintento. **La recuperación
que se diseñó en noviembre funcionó de punta a punta en un corte real** — con el matiz
honesto de que el primer golpe lo amortiguó el prefill en frío, no la caché; la caché dio
el relevo a partir del segundo request. Ese mismo día se promovía el motor `0.1.80.1`, con el
escritor de disco asíncrono encima, tras un rebase de 103 commits sin un solo conflicto y un
A/B sin regresión.

### 15–18 de diciembre · Dos motores más, una decisión contra upstream y un subsistema propio

El tramo final de estas notas añade dos promociones rápidas (`0.1.81.1` el 15-12 y
`0.1.83.1` el 16-12, ambas con la rutina ya rodadita: sonda en seco, gate completo, A/B sin
regresión) y tres historias que importan más que las versiones.

**Decirle «no» a upstream con datos delante.** El 15-12 la base nueva trajo su propia palanca
para el camino de expertos cuantizados (un knob de instrucción extendida para AMD). Chocaba
con nuestra portación de ese camino, que viene de la era anterior y está verificada bit a bit.
En vez de plegarnos automáticamente, montamos **las dos variantes en paralelo** —la de adoptar
el knob oficial y la de mantener el nuestro— y medimos paridad en ambas. Elegimos mantener el
nuestro (variante «mmB»), con la diferencia declarada: si algún día upstream demuestra ser
mejor ahí, esto se reabre. Es la primera vez en estas notas que una decisión va explicitamente
*a contracorriente* de la versión oficial, y por eso queda escrita.

**Qwen4 volvió por su fuero propio — con un drafter nuevo.** El modelo grande que se había
descartado en diciembre asoma ahora como familia alternativa servida por el motor principal
(geometría q4_lite) a su máxima calidad (UD-Q8_K_XL): sesiones vivas por encima de 64.000
tokens y una aguja enterrada a 26.000 tokens encontrada 3 de 3. El 17-12 se le cambió el
drafter: DFlash2 (ventana 4) sustituyó al cabezal MTP tras un A/B de tres caras — chat
**+3,8 %**, agente **+2,0 %**, relectura de 32K **+3,3 %**, con la ventana más rápida (6)
descartada porque ganaba en chat y perdía en agente y 32K. Las tablas completas, en
[benches/0.1.81-0.1.83/](benches/0.1.81-0.1.83/).

**Y la idea loca medida: el journal KV.** El problema apareció solo, por usar la caja en serio:
con una conversación de más de 100.000 tokens, la caché que guarda la conversación en disco
para sobrevivir a los reinicios reescribía **~1,9 GB en cada turno**. La idea era obvia y nadie
la traía: no reescribir el fichero entero, solo añadir el trozo nuevo. Cuatro fases de código
en una rama aparte, con diseño fail-closed (si un delta no encaja, se rechaza y se vuelve al
write completo; nunca se guarda nada sospechoso), gates completos y un A/B sin regresión. La
prueba final fuimos nosotros: un día entero de trabajo real sobre una sesión viva que llegó a
**más de 105.000 tokens**, con los añadidos costando **10–35 ms** en lugar de gigabytes, la
restauración tras reinicio leyendo **114.693 tokens en 775 ms**, y la velocidad de escritura
del modelo sin tocar (63–79 tokens/s a 105k de contexto, la banda normal). Los dos rechazos
que el log mostró son el diseño funcionando: un salto grande de un turno superó el tope de
seguridad y cayó un write completo. El veredicto del usuario esa tarde: «ha superado la
prueba». Todavía no es un motor instalado: es una rama con su brazo de prueba, y ese es el
siguiente paso pendiente.

**El mismo 18-12, por la noche, el salto se hizo solo.** Lo que a mediodía era una sonda en
seco era por la tarde la era nueva: rebase de nuestra serie sobre v0.2.34 (187 commits) con
exactamente los cuatro conflictos que la sonda había anunciado, gates completos verdes —con
una sorpresa: los dos defectos del servidor que arrastrábamos desde v0.2.33 los había
arreglado upstream—, y un A/B de cierre de era que por primera vez se corrió **con la
configuración de producción** (el mismo pack de borrador y el mismo muestreo que los brazos
vivos): sin regresión, motor `0.1.84.1` adoptado, siete brazos alineados, swap lanzado por el
usuario a las 14:05.

El journal KV cerró el mismo día con una lección propia: su planificador creía en un cálculo
aproximado del tamaño y rechazaba los deltas *después* de pagar la captura. Una sesión viva
quedó congelada en 77.515 tokens, pagando cada turno una escritura condenada —unos 100 GB de
SSD desperdiciados en un día, sin corrupción alguna porque el diseño fail-closed aguantó—. La
sexta fase comprueba ya los bytes reales antes de tocar nada. Promovido a motor instalado y
encendido en todos los brazos: «está funcionando bien, así que en todos».

Quedaron dos avisos nuevos en el cuaderno: cambiar solo el programa del servidor también
resetea la caché de conversación (su clave incluye hasta las variables de entorno), y el fallo
de los «no número» cambió de forma —dos episodios a 28.547 y 36.199 tokens, cuando todos los
anteriores estaban por encima de 52.000— con la recuperación funcionando en ambos. Y una
decisión de no-hacer: los parches abiertos del fork amigo que nos dio las guardas no se
portan; si upstream los absorbe en la siguiente versión, los traemos gratis. Con esto sigue la
crónica; el método es el mismo desde octubre.

### 19 y 20 de diciembre: la versión del día, la ventana elástica y la prueba de los 236.000

El viernes 19 salió **v0.2.35** (595 commits sobre la base que teníamos) y por primera vez no
esperamos: la sonda en seco no encontró ningún parche nuestro absorbido y anunciaba los cuatro
conflictos de siempre, así que la serie se re-plantó el mismo día. Gates completos verdes —la
suite del servidor, **3.177 comprobaciones, cero defectos**— y el motor `0.1.85.1` instalado.
El A/B de adopción contra `0.1.84.1` no mostró regresión; quedó una duda (un posible −10 %
en relecturas cortas) y el usuario la cerró con un criterio que ya es costumbre de esta caja:
**no gastar más mediciones en una diferencia que no pasa del ruido entre ejecuciones.** También
se revisaron los PRs abiertos del fork amigo que nos dio las guardas: `v0.2.35` no los
absorbió, siguen en lista de espera, no los portamos.

Esa misma semana cerró el experimento de reciclaje de expertos con un veredicto honesto: la
política de recencia **no** ganaba nada (el perfil de expertos ya decide por frecuencia, y
esa es la política). De diez brazos de prueba quedó una sola cosa: un interruptor de
calentamiento de la cache (`STRATA_ADAPT_MID`), que subió los aciertos en los arranques
difíciles sin mover la velocidad. Se quedó con eso y se dejó lo demás.

Y apareció algo nuevo en esta historia: una receta **venida de fuera**. Leyendo **PolyStrata**
([simplexai-labs/PolyStrata](https://github.com/simplexai-labs/PolyStrata))
—otro proyecto, independiente, construido sobre el motor de Strata— probamos su combinación de
especulación y memoria (lo que aquí se convirtió en el brazo `spec5kv16`): primero en su
campo, luego con nuestros bancos. No cambió la cifra media; mejoró la cola (nadie se cae de
velocidad), que es donde se nota en el uso.

El 20 se encendió la última pieza del tramo: la **ventana K/V elástica** en todos los brazos
del modelo principal (la memoria de conversación crece a demanda cediendo huecos de la cache
de expertos, en lugar de reservarse de golpe) y, con eso, el techo de contexto subido a
**236.000**. La caja publicó entonces su primera **medida observacional**: no un banco en
frío, sino el registro completo de una jornada de uso real con una conversación viva de
casi 228.000 tokens —262 generaciones, **ninguna por debajo de 45 tokens/s en el corte por
segmentos del pase de 26 días; en esta noche, 1 de 262 (0,38 %)**, y el coste de
empezar de cero resultó ser una fórmula simple: unos **3.300 tokens por segundo**, medida a
169.000 y a 222.000, plana hasta donde probamos—. La lección invierte el consejo que se da
siempre cuando la memoria es el límite: con ventana elástica **se paga por uso, no por
techo**, y el techo bajo era lo que hacía daño (a 131.000, cruzarlo en una conversación
perdía el trabajo hecho de golpe: 49 segundos para volver a leerlo todo).

Para cerrar el mes, el presentimiento del usuario sobre los «bajones» de velocidad se convirtió
en dato: un pase de 26 días de registros de la caja (165 arranques, unas 14.000
generaciones) mostró que las caídas eran reales y dependían de la configuración —el peor
tramo histórico tenía un 16 % de generaciones lentas, pegado a su techo de memoria—, y que
la receta actual tiene la cola más estrecha que hemos medido nunca **al doble de contexto**
que cualquier época anterior. Qué factor exacto lo consigue quedó sin dirimir, y se dice tal
cual: habría hecho falta un banco controlado y no se pidió.

### 21 de diciembre: un arreglo propio, un regalo ajeno y la factura de la RAM

La base siguiente (v0.2.36) salió al día siguiente de cerrar la anterior, y el re-plantado de nuestra
serie dio **cero conflictos**: lo que la sonda anunciaba como único choque —nuestras guardas de
bucle del agente contra un cambio de upstream— se fusionó solo. Los gates volvieron a quedar verdes
en los dos árboles de la era (5 fallos sobre 439, y son los 5 que esta caja ya conoce **por nombre**;
suite del servidor 3.199 OK, cero defectos). Dos avisos de método, que costaron dos ejecuciones
contaminadas antes de verlos: el conteo total de la suite sube solo porque la versión nueva trae
tests nuevos —**hay que comparar los fallos por nombre, no los totales**—, y los árboles de la era
compilan el worktree de la re-plantación, no el checkout principal, así que un parche puesto en el
sitio equivocado no llegaba al binario.

Ese mismo día encontramos **un defecto nuestro**, y es la parte de la historia que más nos interesa
como método: el espejo en disco dejaba de indexar en conversaciones muy largas. Se veía en producción
(captura escrita, commit fallido, y al arrancar `indexed 0 entries` → prefijo en frío completo, dos
veces, 46-47 s). Primero reproducimos con material real —exportar la conversación de verdad antes de
tocar nada y alargarla turno a turno hasta cruzar la frontera—; apareció la curva: el último éxito
con 130.801 tokens, el primer fallo con 133.683, **102 fallos** en esa ejecución. La causa estaba en
nuestro propio subsistema: la reserva añadía 1 MiB fijos por etapa y el índice serializado de la
entrada lo reventaba, mientras la otra ruta del mismo subsistema ya reservaba el tamaño real. El
arreglo fueron **15 líneas en una cabecera**, y la verificación fue en dos niveles: los cinco tests
del subsistema (5/5) y la ejecución dirigida con el binario reconstruido, de **102 fallos a 0**. Ese
mismo día llegó a producción como componente `0.1.87.2`, con el anterior guardado como marcha atrás.

Después llegó lo mejor del día: un **regalo ajeno que ya estaba dentro de nuestra máquina**. Otro
proyecto, que sirve el mismo modelo en una tarjeta mucho más modesta, publica un interruptor del propio
motor (`STRATA_ROUTE_TAIL_SKIP`) y le atribuye un subidón de decodificación. Nuestro registro de
configuración decía una cosa sobre ese interruptor y el fuente de la versión decía otra: mandó el
fuente. Lo medimos con la receta de producción y la identidad auditada (mismo pack, mismo contexto
recidente, mismo perfil): **+19,45 % en escribir conversación, +14,75 % en tareas de agente**, sin
tocar la relectura ni el primer token. Antes de encenderlo en la máquina de diario se le hizo un
**control de calidad**: en 4.995 posiciones del mundo real, el modelo con el interruptor sigue
acertando la misma palabra en el 90,05 % de los casos y la desviación media de sus probabilidades es
de 0,081; la perplejidad, incluso, salió levemente mejor. Con eso el usuario lo encendió en los brazos
donde había evidencia. Que su número y el nuestro se parezcan **no** es una validación: son otras
máquinas y otras suites.

Y su reverso, para que el inventario esté entero: otra idea externa (decidir si compensa leer el
espejo en disco o volver a procesar el prefijo) se portó, se testeó y se midió dos veces. Calibrada
con costes de esta caja, **solo compensaría con entradas de más de 2,3 GiB y las nuestras rondan
1,85 GB**: no tiene caso aquí. Quedó archivada sin activarse, con la rama de estudio conservada. La
idea no estaba mal; lo que no cruzó fue la forma de usar la máquina.

También hubo un control negativo que desdijo algo que **nosotros** habíamos dicho: que las copias
literales largas se rompían. Con textos fijos y versionados, la misma pareja de brazos hizo **8/8
copias exactas con el interruptor sospechoso y 8/8 sin él**, más 4/4 en la producción viva. La
afirmación queda corregida y el interruptor exonerado; el aviso que queda es de proceso: **el material
de una sonda hay que versionarlo en el momento**, si no, la atribución no se puede cerrar después.

La última lección del día es la más incómoda: **el límite de esta caja es la RAM, no la tarjeta**.
Con el techo subido a 262.144 y siete clientes a la vez, la caja llegó a ~2,4 GiB libres, la guarda
del espejo rechazó capturas y el kernel tenía cuatro muertes por memoria acumuladas desde que la
máquina está encendida (`oom_kill 4`, un contador que no sabemos repartir entre esa noche y lo anterior);
la cadena de producción entera murió y volvió a arrancar sola. La causa exacta no la dimos por
demostrada (sin el registro del kernel no se
puede señalar al muerto), y se dice así. Sin concurrencia, la misma guarda apareció igual, en dos
jornadas distintas: el proceso abierto la madrugada del 20-12 llegó a 227.876 tokens con **309 capturas
rechazadas**, y el proceso abierto a las 20:32 del 21-12, cuya conversación más larga (empezada a las
21:14) llegó a 222.943, acumuló
**294 rechazos**, ya en cerrado. La entrada rechazada ya pide gigas por sí sola (de 1,1 GiB a 27.500 tokens
hasta ~4 GiB a 228.000, en las dos), y la pendiente coincide hasta el 0,07 %. Aquí no rompió nada —
la guarda protegió el servicio— pero queda la cuenta clara: **techo alto sostenido, y hay que dejar
aire en la RAM sabiendo cuántos clientes van a entrar y de qué tamaño van a quedar sus fotos.**

Hubo además un fallo que parecía del motor y no lo era: un arranque caído por un byte-code de la
librería estándar corrupto (`bad marshal data`). Nada que ver con la GPU: Python no lo regeneraba
porque su cabecera coincidía con la del fuente. Antes de culpar al motor de un arranque que no sube,
comprobar el canal por el que arranca.

## 22 y 23 de diciembre: medir la foto entera, decidir esperar y poner al día a la segunda familia

Estos días empezaron cerrando una laguna que habíamos declarado nosotros: hasta entonces, todo lo
comparado se medía **sin** lo que el motor de diario usa de verdad (la visión y su lector de
imágenes, el vector de control). Corrió el config real tal cual y su gemelo despojado, dos veces
cada uno con el orden alternado: la configuración completa **dio 2,6 y 2,7 % más en conversación**
(≈93 tokens/s reales) y **4,5 % menos en tareas de agente**, con un 7 % menos en decodificación
corta. Qué pieza de las dos decide cada signo **queda sin dirimir**: separarlas costaba otro brazo y
decidimos no gastarlo. Lo que la foto sí dejó claro: la visión en CPU **no roba VRAM** al modelo —
los huecos K/V de la tarjeta no se movieron ni un punto.

Segunda decisión de esos días: **no movernos**. Sondeamos las bases nuevas del proyecto madre (.37 y
.38): ningún parche nuestro absorbido, nuestro arreglo del índice seguía sin estar arriba, y
replantarse sobre la primera significaba tres conflictos grandes en el commit que reescribió las
tripas del generador. La regla que quedó escrita: **el coste de actualizar es proporcional a lo que
arriba toque tu territorio propio**. Días después apareció un .39 sin publicación en la rama de
desarrollo: sigue sin haber nada que invite a moverse.

La tercera cosa de esos días fue una pregunta sobre los cimientos: «¿cómo es posible que
compilemos con un ROCm que no existe en ningún índice público?». La respuesta fue nuestra propia
arqueología: los builds **no descargan** ROCm; compilan contra un bundle de 4,4 GB preservado en
disco desde octubre, y ese snapshot ya no está en ningún feed público (los índices nightly se podan).
Aquí corregimos nuestra propia redacción: «no es reproducible desde fuera» era ambiguo y mezclaba
tres cosas distintas, que ahora tienen nombre: **repetir el build en esta caja** (posible mientras
el bundle sobreviva), **llevárselo a otra caja** (técnicamente posible, sujeto al entorno) y
**volver a descargarlo** (no garantizado). Y para que la copia sea identificable: 16.878 ficheros,
su recuento exacto de bytes y un hash de manifiesto con el mando para calcularlo. Desde entonces el
bundle y su entorno van, además, al respaldo USB: lo que antes vivía en un solo disco ya no.

Y la segunda familia, al día. El usuario preguntó si al Qwen4 alternativo se le daba lo dado al
modelo principal, y la evaluación encontró un detalle poco glamuroso: **su binario era anterior a
nuestro arreglo del índice** — la fecha del ejecutable lo delataba. Hubo que construir un árbol de
su geometría con el arreglo incluido (y aprender que **la compilación también necesita la consola
fría**: con la producción residente, enlazó horas en vez de minutos). La pareja midió receta vieja
contra receta nueva: **+6,5 % en conversación** en una familia que no se tocaba desde diciembre, con
la advertencia que corresponde decir: esa pareja **no era de una sola variable** — cambiaron también
el binario y el techo—, así que atribuirlo al interruptor de ruteo es inferencia apoyada, no medida.
Lo que sí fue limpio fue su **control de calidad del solo interruptor**, y reprodujo el perfil de la
familia principal (sigue acertando la misma palabra en el 91,43 % de las posiciones, desviación
media 0,082): con eso y cinco días de uso real, el usuario lo declaró **definitivo para toda la
familia**. La serie de escala del espejo cerró la jornada con sus números de uso real: cuatro
ciclos de reinicio y relectura fueron devolviendo **25.494 tokens en 87 ms, 121.658 en 256 ms,
141.391 en 362 ms
y 174.162 en 440 ms**: el coste crece **lineal** con el tamaño y la respuesta se mantiene plana
(~95 tokens/s de 25.000 a 179.000 de contexto). La lección transversal de estos dos días es simple:
**lo que no se cuida se descuelga** — la segunda familia había quedado fuera de todo lo ganado en
diciembre sin que nadie lo decidiera; la cuenta del toolchain se encontró porque alguien la
preguntó.

> [!NOTE]
> Las cifras del 22 y 23 de diciembre (la auditoría con la configuración completa, la pareja Qwen4 y
> la serie de escala del espejo) no forman columna en la tabla de abajo: sus varas son otras (una
> foto de configuración completa, un par que no es de una sola variable y un registro de uso real).
> Están contadas con la suya en [RESULTADOS.md](RESULTADOS.md).

## 24 de diciembre: todo vuelve a plantarse, y la base nueva pasa una factura de VRAM

Estas notas llevaban un día diciendo «no avancemos a `.38`». El 24 de diciembre upstream publicó
seis versiones nuevas de golpe y una de ellas tocó justo el sitio de nuestro código: la revisión
grande del motor para la otra familia de modelos reescribe la capa de conversación, que es donde
vive nuestro cuaderno (el journal KV). Esperar dejó de ser lo barato. El usuario decidió avanzar
sobre la última, y el nombre del tramo fue volver a plantar: nuestras mejoras se trasladaron una a
una sobre el terreno nuevo, y la nuestra de siempre del rendimiento (la variante mmB) se re-plantó
desde cero porque el entrelazado que llegó de fuera solo sirve para otras tarjetas.

La traducción honesta del coste: de nuestros casi 300 commits, **doce chocaron** de frente. Doce
contra doscientos ochenta y pico que copiaron solos: eso es lo que significa que alguien reescriba
tu zona. Los filtros de siempre funcionaron: la prueba de paridad del entrelazado apareció roja en
165 celdas y una sola sonda dijo dónde —todas del mismo formato de pesos, que en esta caja no usa
nadie—; apagarlo para ese formato y enseñar al test a saltarse lo que el motor no va a usar dejó el
filtro en verde. Los otros dos rojos eran desajustes ajenos entre su prueba y su código: documentar
esos dos también es parte del trabajo.

Y entonces, al relanzar, apareció una factura que nadie había pedido: **el cajón de expertos en la
memoria de la gráfica se había encogido un 27 %** (de 4.058 a 2.969 huecos) sin tocar ninguna
configuración nuestra. Comparar dos arranques con los mismos argumentos del día anterior con los del
día siguiente lo explicó: la base nueva guarda en la gráfica casi dos gigabytes extra en formatos
empaquetados. Apagamos uno de esos guardados —una opción del propio motor, con salida bit a bit
idéntica según su fuente— y **devolvimos 1.006 huecos**. Lo que no devolvimos fue el veredicto de
velocidad: la primera comparación salió inválida porque el propio motor eligió un tamaño de bloque
distinto en cada brazo, y eso no se disimula: queda declarado y con la repetición pendiente.

Quedó también medida la lección que manda desde hace meses: **algunas mejoras son reales y no llegan
al usuario final si no actúan sobre el cuello de la caja**. El entrelazado gana un 32 % donde gana
(en familias de pesos que aquí no usamos); en nuestro brazo completo, la comparación con cuatro
repeticiones alternadas dio **paridad**. Se queda encendido igual, porque tampoco cuesta nada
medido, pero la ficha lo cuenta como lo que es.

Lo que aún no hicimos, declarado: repetir la foto de referencia con la base nueva, mover o no a la
segunda familia, y el A/B de velocidad del apagado con el bloque fijado. El 26 de diciembre se
barrieron tres versiones más por si había prisa: no la hay (veredicto: esperar otra vez, y si algún
día se rebasa, la única candidata es la última). Y la restauración del cuaderno siguió funcionando
en la era nueva en uso real: 112.458 tokens recuperados en 673 milisegundos, contado en su ficha.

## 27 y 28 de diciembre: cerrar pendientes sin cambiar de motor

Tres días después de la factura de VRAM, la caja se dedicó a cerrar lo que había quedado abierto,
sin tocar la base. El apagado del empaquetado Q6 cerró su cuenta sin la prueba de velocidad que
quedaba pendiente: se decidió no correrla, porque lo que sí está medido —unos diez puntos de
acierto de caché a favor del apagado— ya justifica dejarlo apagado, y la mejora de velocidad que
quedaba por saber era pequeña frente al ruido del banco; además, el interruptor se extendió a
todos los brazos de la caja para que no quedara uno solo arrancando de fábrica. La otra mitad del
día miró donde de verdad se va el tiempo: la cadena que mantiene calientes los expertos más usados
ya funcionaba (el calentamiento de antes había desaparecido), la capacidad en VRAM estaba en zona
plana, y el 28 % del tiempo de generación se iba en la CPU calculando los expertos que no caben;
subir el presupuesto de intercambio dio más acierto pero **perdió velocidad** en todas las
medidas, así que se descartó. El nightly nuevo de ROCm tampoco pasó: el A/B no era comparable y
quedaban pruebas rojas sin atribuir, así que el toolchain de siempre se queda. Y el journal, ya
fuera del motor, recibió su veredicto honesto: como semilla pública queda archivado; la
estabilidad la dan los meses de uso real y la maquinaria de esta caja, no el código extraído.

## Qué se logró, en números comprensibles

Estos son los números que ha ido publicando esta misma caja, columna a columna como se
fueron midiendo: la columna central es la era anterior (motor `0.1.57.90`, ejecutada el
14-11), las siguientes son los bancos del 18-12 (`0.1.84.1`) y del 21-12 (`0.1.87.1`, la
pareja del interruptor de ruteo), y la última es una **foto de uso real, no un banco**: la
medida observacional del 20-12 (motor `0.1.85.1`). Cada fila dice qué ejecución dio
el número, porque las cifras solo son comparables dentro de su era y su configuración: leer
la tabla de izquierda a derecha tiene trampa (entre columnas cambiaron modelo, configuración
y protocolo — ver el asterisco), y la última columna lo es aún más: es uso real con métricas
distintas a propósito. La ejecución auditada con la configuración completa de producción actual
(visión + lector de imágenes + vector de control) llegó el mismo 22-12, después de escribirse
esta tabla: está en `benches/0.1.87/2026-12-22-audvision-iq3-s/` y su resumen en RESULTADOS;
sus cifras de chat (~93 tok/s) quedan por encima de las de la columna del banco, que seguía sin
visión ni cvec. Para quien
no conozca la unidad: un token es aproximadamente
media palabra en español; 78–90 tokens por segundo vienen a ser unas 40-45 palabras por segundo,
más rápido que la mayoría de nosotros tecleamos.

| Qué hace | Antes (ancla del 23-10, `-anclaje98`) | Era anterior (14-11, `0.1.57.90`) | Era `0.1.84.1` (18-12) | Lo medido más reciente con la receta de producción (banco del 21 al 22-12, `0.1.87.1`/`0.1.87.2`) | Lo más reciente en uso real (20-12, `0.1.85.1`, sin banco) |
|---|---|---|---|---|---|
| Escribir una conversación normal | 74,6 tokens/s | **88 de media, 79,5 de mediana** *(el uso diario típico ronda ~94 y los mejores tramos de la ejecución llegan a ~112\*)* | **78,0 tokens/s de media** (A/B de cierre de era del 18-12, run2 válido — primera vez con el pack y el muestreo de producción; sin visión ni vector de control, suite corta). Con la config de validación del 14-12 (`0.1.80.1`) fueron 79,2: el tramo completo quedó **plano en velocidad** | **90,1 tokens/s de media** con el interruptor de ruteo puesto, 75,4 sin él (**+19,45 %**), en la pareja auditada del 21-12 (techo del banco 200.000, suite corta). La **pasada de referencia del 22-12 con la configuración actual completa menos visión y vector de control** (`0.1.87.2`, techo real 262.144, suite larga): **88,6 tokens/s de media** (mediana 82,8). Era lo que rendía entonces la caja en una ejecución limpia | Sin banco en frío nuevo (el A/B de adopción: sin regresión). La medida de uso real del 20-12 da **70,2 de mediana escribiendo con una conversación de ~228k abierta**, y **cero caídas por debajo de 45 tokens/s en 262 generaciones**: otra métrica a propósito (contexto extremo, no banco), comparable solo con sus propias entradas |
| Tareas de agente (ida y vuelta con herramientas) | — (no se medía) | — (no se medía) | 71,2 tokens/s de media (mismo banco del 18-12; en `0.1.83.2` fueron 74,1) | **83,3 tokens/s de media** con la suite corta (mediana de turnos 86,6) frente a 72,6 sin el interruptor: **+14,75 %**; y **86,6 de media** en la referencia del 22-12 con la suite larga (mediana de turnos 86,1), que es la cifra actual | Sin banco; el uso real del 20-12 se midió por percentiles de generación, no por suite de agente |
| Releer y entender un texto de 4.000 tokens | 1.957,7 tokens/s | **~2.500 tokens/s** (responde en ~1,6 s) | **2.372 tokens/s** (responde en ~1,75 s; referencia del 22-12 con `0.1.87.2`, configuración actual sin visión ni vector de control; la del 14-12 con `0.1.80` fue 2.564) | Decodificación sobre contexto de 4.000: **67,3 tokens/s con el interruptor, 62,5 sin él (+7,7 %)**; la relectura y el primer token, sin empeoramiento (primer token en 1,79 s). En la referencia del 22-12 la decodificación sobre 4K marcó 81,0 | Igual que la fila anterior |
| Releer un texto de 16.000 tokens | 2.409,4 tokens/s | **~3.500 tokens/s** (responde en ~4,6 s) | **3.322 tokens/s** (responde en ~4,9 s; referencia del 22-12 con `0.1.87.2`; la del 14-12 fue 3.575) | Decodificación sobre 16.000: +6,0 % con el interruptor, primer token sin empeoramiento (5,13 s). En la referencia del 22-12, dec 16K: 69,4 | Igual que la fila anterior |
| Releer un texto de 32.000 tokens | — (no se medía) | **~3.460 tokens/s** (responde en ~9,3 s) | **3.302 tokens/s** (responde en ~9,7 s; referencia del 22-12 con `0.1.87.2`; la del 14-12 fue 3.568) | No medido en esta era. En la referencia del 22-12, dec 32K: 67,4 | Igual que la fila anterior |
| Memoria de conversación | 98.000 tokens | **94.000 tokens** con IQ3_S (131.000 con IQ3_XXS) | **131.072 tokens** en la config actual (con vector de control); sesiones vivas de más de 105.000 tokens verificadas con el journal KV en uso real | Banco a 200.000 (techo del banco); **en producción, 262.144** con la ventana K/V elástica | **236.000 tokens** con la ventana K/V elástica (sin reserva fija): sesión viva de **227.876 tokens** verificada en uso real (20-12) |
| Recuperar del disco una conversación larga | — (no existía) | **81.166 tokens en 629 ms** † | **114.693 tokens en 775 ms** con el journal KV (18-12, uso real, no banco de pruebas) † | Restauraciones vivas del 21-12 leídas del registro: **188.861 tokens en 171 ms** y **163.882 en 144 ms**. El arreglo del índice del espejo (A15) eliminó **102 fallos de indexación → 0** en la ejecución de verificación, que era lo que obligaba a pagar el prefijo en frío. Y su límite, medido el mismo día: la guarda de RAM deja de capturar a partir de ~160k de conversación (depende de la RAM libre del momento) porque la propia entrada pide ~19 KB por token (3,7 GiB a 202k) | Por debajo de ~100k la restauración sigue siendo de cientos de ms (**69.777 tokens en 542 ms**, reinicio real del 20-12); por encima, con 62 GiB de RAM llenos, la guarda de RAM congela las capturas y cada arranque paga la relectura en frío completa — cuyo coste resultó ser una fórmula: **~3.300 tokens/s** (50,2 s a 169k, 66,9 s a 222k, plano hasta ahí) |
| Aguantar una caída del motor | — (no había relevo) | El motor relee la conversación desde disco en segundos (caso real del 13-11: primer request en ~2,3 s tras reiniciar, frente a ~17 s esperados en frío) | Lo mismo, con el journal por delante; el relevo en frío también funciona: **71.577 tokens releídos en 21,6 s** (incidente real del 14-12) y el servicio sigue desde el request siguiente | Lo mismo, probado de verdad el 21-12: tras una muerte por agotamiento de RAM la cadena volvió a arrancar sola y la conversación del asistente **volvió desde disco (163.882 tokens en 144 ms)**; los turnos siguientes siguieron a 67-70 tokens/s | Lo mismo, con el coste en frío ya predecible: **169.414 tokens releídos en 50,2 s** tras un reinicio real (20-12). Y con el techo alto ya no hay «cruzar el techo y perder el prefijo»: a 131k eso costaba 49 s de golpe |

† Capacidad añadida tras la baseline del 5 de noviembre, con el parche CacheKV de la era ajena.
La cifra de la columna central (81.166 en 629 ms, 13-11) viene de los registros del motor en
uso real, no de un banco de pruebas, sin log crudo publicado en este repo; la restauración más
rápida por debajo del segundo fue de 77.944 tokens en 0,66 s (detalle en la sección del
13 de noviembre). La cifra de la columna `0.1.84.1` (18-12) es del journal KV propio, con greps de
re-auditoría publicados en
[benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/](benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/).
Las de la columna del 21-12 vienen del registro del motor en uso real (líneas `restored … tokens`,
con su hora y su sesión emparejada con el `engine started` más próximo), no de un banco de pruebas.

\* La comparación entre columnas tiene trampa: en medio cambiaron el modelo, la configuración
y el protocolo de medida. Cada escalón dentro de una misma era sí está medido contra su
inmediato anterior; el recorrido completo es una orientación, no una medida. Los escalones de
la era anterior (entre sus dos primeras columnas), medidos en frío y con control: +2 % (27 oct, engine 0.1.52
con un interruptor apagado), +3,5 % (30 oct, runtime ROCm 10.3), +6 % releyendo (31 oct, engine 0.1.55),
+5,5 % escribiendo (3 nov, engine 0.1.56 con DFlash2), +10,7 % releyendo 4.000 tokens (5 nov, engine 0.1.57).
En la era actual no hay escalones de versión que sumar: las promociones del tramo (de `0.1.57.90` a
`0.1.87.1`) midieron **planas** una tras otra; lo que cambió entre columnas no fue la velocidad sino
la capacidad y la resistencia (contexto, journal, recuperación, y desde el 20-12 las colas:
la configuración actual no tiene generaciones lentas ni al doble de contexto). La **única excepción
medida en toda la era** es la columna del 21-12, y no viene de una versión nueva: viene de un
interruptor de configuración que ya existía en el motor (+19,45 % escribiendo, +14,75 % en agente).
De eso trata [LO-PROPIO.md](LO-PROPIO.md) en su apartado de transferencia: la ganancia estuvo en
medir lo que había dentro de la máquina, no en actualizar la máquina.

*12 de noviembre: la producción cambió de modelo (IQ3_S, con contexto de
94.000 en lugar de 131.000). Ese cambio **bajó la velocidad** —un 5,5 % escribiendo y
un 5,3 % en tareas de agente— a cambio de conocer 3,2 puntos porcentuales más de palabras: se
publicó con su medición y su criterio de aceptación fijados de antemano (techo de pérdida: 20 %).
Sus dos ejecuciones completas y las del arreglo del párrafo anterior están en
[RESULTADOS.md](RESULTADOS.md) y en [benches/0.1.57.x/muestras/](benches/0.1.57.x/muestras/).*

Además de la velocidad, hay dos logros silenciosos que valen tanto como los números:

- **Cero sorpresas en producción.** En el mes de trabajo hubo varios intentos que salieron mal.
  Todos se detectaron con las mediciones del mismo día y se revirtieron en minutos, no en días.
  Nunca se estuvo "un poco raro" sin saber por qué.
- **Un método que se puede repetir.** Cada decisión tiene su fecha, su prueba y su marcha atrás
  escrita en un cuaderno. Cualquiera con un PC parecido puede copiar el camino o discutir cada paso
  con datos delante.

## Lo aprendido (que sirve para más que para esto)

- **Medir antes de creer.** La actualización que parecía mejor no lo era; la que parecía
  neutra escondía un +2 %. Sin banco de pruebas, ambas habrían pasado por "cosas del equipo".
- **Tener siempre marcha atrás preparada** convierte cualquier actualización en una apuesta
  barata: si va mal, se deshace y no pasa nada.
- **Aislar las variables.** Cuando algo va mal y han cambiado cinco cosas a la vez,
  la respuesta casi nunca es "culpa de X"; hay que apagar X una a una.
- **Escribir los descartes** es igual de valioso que escribir los éxitos: evita repetir
  el mismo error dos semanas después. Aquí los descartes están escritos:
  [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md) recoge los negativos de las dos eras
  (veinte bloques en la actual, diecisiete en la histórica) y **alguna rectificación propia**,
  y [PASOS.md](PASOS.md) documenta cada adopción con su
  marcha atrás.
- **El banco de pruebas no lo ve todo.** La mejora más grande de noviembre en cifras
  (−92,7 %) no aparece en ninguna de las tablas de velocidad: solo se manifiesta al encender el
  equipo. Si la prueba que tienes no puede ver el cambio, el problema puede ser la prueba.
- **Ajustes de fuera.** La solución a un problema propio ya la tenía otra persona en otro
  sitio: estaba en el fork público de un desconocido, y aquí solo ha hecho falta aplicarlo, medirlo y
  darle la autoría. También hay que decir lo que eso significa: no es código del proyecto original y no
  está enviado arriba.
- **Actualizar la máquina y mejorar la máquina son dos cosas distintas.** En toda la era actual,
  subir versiones dio **cero ganancia medible** y la única ganancia de velocidad grande (el +19,45 %
  del 21-12) salió de un interruptor que ya estaba en el motor, sin tocar la versión. Y al revés: una
  idea externa perfectamente implementada puede no tener caso en tu forma de usar la máquina (la
  guarda de lectura quedó archivada por eso). Antes de buscar fuera, grep; después de traer algo de
  fuera, medirlo aquí.
- **Nuestros subsistemas también se auditan.** El único defecto serio encontrado en la era era
  nuestro y apareció **usándolo**, no buscándolo: se reprodujo con material real, se acotó la
  frontera (130.801 sí / 133.683 no), se arregló en quince líneas y se verificó en dos niveles.
  Exportar la conversación antes de tocar nada fue lo que permitió cerrarlo.
- **Hay dos techos, y el que duele no está en la tarjeta.** Con la ventana elástica se paga por uso,
  y el uso incluye cuántos clientes entran a la vez y de qué tamaño quedan las fotos del espejo
  (a ~200k de conversación, la captura pide ~3,7 GiB libres). La cuenta de la RAM hay que hacerla
  antes, no cuando el kernel ya mató procesos.

Tampoco fue perfecto: al cerrar estas notas estaba abierto un caso raro —una respuesta sin sentido
en una conversación muy larga, justo al comprimir su memoria—, sin causar daños y con la solución de
momento conocida (comprimir antes). Queda abierto y documentado, como todo lo demás: aquí no se
esconde nada.

---

*Crónica escrita el 5 de noviembre de 2026 y ampliada el 12, el 13, del 14 al 16 y el 19-20 de noviembre
y los días 15, 18, 19-20 y 21 de diciembre con las últimas entradas,
a partir del cuaderno de sesiones del proyecto (append-only,
desde el 20 de octubre). Todas las cifras son mediciones de esta caja con RX 9070 XT y el motor que
se indica en cada fecha; donde algo no está medido, se dice. Todo esto se sostiene sobre hombros
ajenos: el motor y el servidor son de [Strata](https://github.com/Niko1221/Strata) (MIT,
Niko1221 y contribuidores), y el modelo y el borrador los instala su propio setup —su procedencia
pieza por pieza, en [CREDITOS.md](CREDITOS.md). Si quieres repetir el camino:
[PASOS.md](PASOS.md) y [RESULTADOS.md](RESULTADOS.md).*

### 22 de diciembre: una referencia con lo que usamos hoy, y dos puertas que cerramos sin abrirlas

El día empezó pidiendo una cosa práctica: la tabla del README llevaba desde el 14-12 con cifras de
otra configuración. Se corrió una pasada de **referencia** con la configuración actual —el brazo de
producción menos visión y menos vector de control, para que fuera comparable con la serie histórica—
con OpenCode parado y la producción parada: **88,6 tokens/s de media en chat (mediana 82,8), 86,6 en
tareas de agente, relectura de 4.000 a 2.372 tokens/s**. Su muestra está publicada en
[benches/0.1.87/2026-12-22-ref872-iq3-s/](benches/0.1.87/2026-12-22-ref872-iq3-s/) y la tabla de la
portada es esa desde hoy. La comparación contra el 14-12 **no es un A/B**: cambiaron a la vez motor,
drafter, interruptores y techo.

Al hacerla salió una corrección que afectaba a todas las tablas del repo: decíamos que el banco
muestreaba a temperatura 0,7. Falso — la herramienta de banco **fija temperatura 0 en cada request**;
el campo `temperature` de los ficheros de configuración del brazo es decorativo y nunca se usó. Son
notas que dábamos por ciertas porque estaban escritas: corregidas en PASOS y RESULTADOS, con su
historial a la vista. Y con ello cayó otra frase obsoleta: la producción no usa el pack de borradores
`strata1` desde hace eras, produce con el cabezal MTP (verificado en la línea de mandos del motor en
marcha).

Después, dos puertas que se cierran **sin** gastar una prueba cara:

- **Un modelo nuevo, no.** Apareció Muse-Glimmer-1.5-30B con el aliciente justo para esta caja:
  cabe entero en la tarjeta (8,30-10,75 GB «On GPU») y su motor ya estaba dentro de Strata en la rama
  principal. No abrió brazo: es un modelo **denso** de 29,6 B, y lo que decide la velocidad al
  escribir no es cuánto ocupa sino cuántos parámetros se leen por token — unos 10 GB frente a los ~1,5
  GB de nuestro MoE [nuestra aritmética, no una medida]. Su calidad tampoco se puede cruzar con la
  nuestra: sus recuperaciones están medidas sobre otra base y él mismo declara que un par de sus
  números es ruido. Queda como recuerdo, con la postura del usuario por escrito: «lo probaría una vez
  y volvería a lo que tengo».
- **Actualizar a la base nueva, no.** La escalera oficial llegó hasta `v0.2.38` (motor `0.1.90`). La
  revisión en seco devolvió dos datos que deciden solos: **ningún parche nuestro fue absorbido** (el
  journal KV y el interruptor de ruteo del capítulo anterior seguirían siendo nuestros) y una
  reconstrucción de nuestra serie sobre esas bases **se detiene en el commit 2 de 262** con tres
  conflictos gordos, todos atribuibles a un único cambio ajeno de 136.000 líneas. La regla que
  queda: el coste de actualizar no depende de cuántos commits haya por delante, sino de si tocaron
  **nuestro territorio**. Se espera, con dos condiciones explícitas para cambiar de opinión y una
  sonda para vigilar que ese territorio no se mueva.

Y una tercera cosa, esta sí medida de principio a fin: probamos la idea de **re-ranquear el
vocabulario de los borradores con nuestras propias conversaciones** en vez de texto genérico (viene
de un paper y de un hilo donde reportan +9 % con este mismo modelo en otra máquina). Funcionó en lo
que prometía: **los borradores aceptados subieron 2,75 puntos, consistente en las cuatro parejas del
A/B**. Y no dio ni un token por segundo más: en esta caja el cuello está en traer expertos por el
PCIe, no en el cabezal que propone los borradores. Veredicto: se queda como está. Vale la pena
escribirlo así porque es el tipo de resultado que no deja de ser útil por ser negativo —una mejora
real y reproducible en un subsistema que no es el cuello no llega al usuario final—, y ahí queda su
medida y su candidato guardado para el día que cambie el modelo.

Lo que **no** pasó a estas notas: cuatro deslizamientos de caracteres sueltos en una sesión larga del
asistente (con su recuento, su reproductor y un resultado limpio), el orden interno de sus ficheros
de memoria y un barrido de proyectos ajenos sin consecuencia para esta caja. Nada de eso es una
afirmación sobre esta máquina.
