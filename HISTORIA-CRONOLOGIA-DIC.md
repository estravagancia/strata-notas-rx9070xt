# La crónica, del 17 de noviembre al 30 de diciembre

El cambio de era y todo lo que vino después: la cadena de rebases, la decisión contra upstream,
el journal KV nacido en una noche, el arreglo propio encontrado usándolo, los techos altos y sus
facturas de RAM y VRAM. La portada con el punto de partida y el método está en [HISTORIA.md](HISTORIA.md).

> Índice de la serie: [HISTORIA.md](HISTORIA.md).
> Anterior: [La crónica, del 20 de octubre al 16 de noviembre](HISTORIA-CRONOLOGIA-OT-NOV.md) · Siguiente: [Qué se logró, en números comprensibles, y lo aprendido](HISTORIA-CIFRAS-Y-APRENDIDO.md)

### 17–19 de noviembre · El cambio de era

Estos tres días cambiaron la forma de trabajar más que ninguna mejora concreta, así que van
en su propio capítulo (el detalle técnico y las cifras, en [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md)).

Hasta entonces seguía el proyecto actualizando una copia vieja: su servidor y sus documentos
se mantenían como espejo de la última versión oficial y encima volvía a aplicar nuestros
arreglos. El 17 llegó una versión oficial que reorganizó todo el proyecto por dentro, y el
espejo dejó de tener dónde mirarse: las carpetas que copiaba ya no existían con esos
nombres. Al mismo tiempo había medido que las versiones nuevas "en crudo" iban más lentas
que nuestra copia arreglada —le faltaba un truco de aceleración que solo tengo yo—,
y el 18 probé a cerrar el ciclo en el sitio viejo y desistí: mezclar dos historias de
medidas distintas en un mismo sitio era peor el remedio.

La solución fue limpia y aburrida: una copia nueva y ordenada de la versión oficial más
reciente, y llevar encima solo lo nuestro que sigue haciendo falta —la red de seguridad que
mantiene viva la conversación al reiniciar el PC y el truco de aceleración que faltaba. Con
eso compilé un motor nuevo y lo puse a funcionar el mismo 18. El 19 repetí la
compilación con un compilador más moderno —el que esta caja ya usaba por dentro—, medí el
uno contra el otro con el mismo protocolo de siempre, y no encontré ninguna caída clara:
alguna escritura algo más rápida, resultados desiguales en tareas de agente (aquí no
afirmo por qué, con una sola pareja de medidas). Me quedé con el moderno y guardé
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
bajaba algo, se paraba. Los números de cada pareja están en [RESULTADOS-2211-1412-cadena.md](RESULTADOS-2211-1412-cadena.md).

Lo que midieron esos A/B, dicho sin rodeos: **casi todo fue plano**. La única ganancia clara
de todo el tramo (un +7,3 % releyendo textos de 4.000 tokens, el 24-11) la trajo una versión
de fuera, no un cambio nuestro. Fue honesto aceptarlo: varias promociones siguientes se
justificaron solo por no quedarse atrás en la base oficial, y lo digo tal cual.

Tres cosas pasaron en medio y merecen constar:

- **Un parche nuestro murió de buena muerte.** El 4 de diciembre una versión oficial trajo su
  propia caché de conversación en disco —la misma idea que yo llevaba encima desde
  noviembre— y nuestro porte dejó de hacer falta. Es la mejor suerte posible para un parche
  local: que dejen de necesitarlo. Solo sobrevivió su variante asíncrona, que upstream aún no
  trae (y aun así, su medida del 14-12 no mostró ganancia: se quedó por cero regresión).
- **La visión llegó a la producción** el 5 de diciembre: la caja dejó de ser solo texto y
  ahora lee imágenes con el mismo modelo.
- **Hubo un desvío breve con un modelo más grande** (Qwen4 35B, del 8 al 10 de diciembre): se
  probó a varias calidades y se volvió a IQ3_S el 9. Las dos lecciones medidas: ese modelo no
  cabe con contexto largo en esta tarjeta, y su cuantización más pequeña perdió unos 7 puntos
  de acierto en nuestro propio yardstick de calidad. El motivo del cambio de vuelta no quedó
  escrito en ninguna parte, así que no lo atribuyo.

Y el cierre del tramo fue, precisamente, la prueba del seguro. El 14 de diciembre a las 22:09
el motor de producción tropezó con el fallo conocido de los contextos largos (unos valores
se vuelven «no número» y el motor tira su estado; le había pasado seis veces bajo un motor
anterior y lo vigilaba). Esta vez el motor cayó y fue reiniciado (el log no deja escrito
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
En vez de plegarme automáticamente, monté **las dos variantes en paralelo** —la de adoptar
el knob oficial y la de mantener el nuestro— y medí paridad en ambas. Elegí mantener el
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
prueba final la puso el uso real: un día entero de trabajo sobre una sesión viva que llegó a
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
una sorpresa: los dos defectos del servidor que arrastraba desde v0.2.33 los había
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
portan; si upstream los absorbe en la siguiente versión, los traigo gratis. Con esto sigue la
crónica; el método es el mismo desde octubre.

### 19 y 20 de diciembre: la versión del día, la ventana elástica y la prueba de los 236.000

El viernes 19 salió **v0.2.35** (595 commits sobre la base que tenía) y por primera vez no
esperé: la sonda en seco no encontró ningún parche nuestro absorbido y anunciaba los cuatro
conflictos de siempre, así que la serie se re-plantó el mismo día. Gates completos verdes —la
suite del servidor, **3.177 comprobaciones, cero defectos**— y el motor `0.1.85.1` instalado.
El A/B de adopción contra `0.1.84.1` no mostró regresión; quedó una duda (un posible −10 %
en relecturas cortas) y el usuario la cerró con un criterio que ya es costumbre de esta caja:
**no gastar más mediciones en una diferencia que no pasa del ruido entre ejecuciones.** También
se revisaron los PRs abiertos del fork amigo que nos dio las guardas: `v0.2.35` no los
absorbió, siguen en lista de espera, no los porto.

Esa misma semana cerró el experimento de reciclaje de expertos con un veredicto honesto: la
política de recencia **no** ganaba nada (el perfil de expertos ya decide por frecuencia, y
esa es la política). De diez brazos de prueba quedó una sola cosa: un interruptor de
calentamiento de la cache (`STRATA_ADAPT_MID`), que subió los aciertos en los arranques
difíciles sin mover la velocidad. Se quedó con eso y se dejó lo demás.

Y apareció algo nuevo en esta historia: una receta **venida de fuera**. Leyendo **PolyStrata**
([simplexai-labs/PolyStrata](https://github.com/simplexai-labs/PolyStrata))
—otro proyecto, independiente, construido sobre el motor de Strata— probé su combinación de
especulación y memoria (lo que aquí se convirtió en el brazo `spec5kv16`): primero en su
campo, luego con mis bancos. No cambió la cifra media; mejoró la cola (nadie se cae de
velocidad), que es donde se nota en el uso.

El 20 se encendió la última pieza del tramo: la **ventana K/V elástica** en todos los brazos
del modelo principal (la memoria de conversación crece a demanda cediendo huecos de la cache
de expertos, en lugar de reservarse de golpe) y, con eso, el techo de contexto subido a
**236.000**. La caja publicó entonces su primera **medida observacional**: no un banco en
frío, sino el registro completo de una jornada de uso real con una conversación viva de
casi 228.000 tokens —262 generaciones, **ninguna por debajo de 45 tokens/s en el corte por
segmentos del pase de 26 días; en esta noche, 1 de 262 (0,38 %)**, y el coste de
empezar de cero resultó ser una fórmula simple: unos **3.300 tokens por segundo**, medida a
169.000 y a 222.000, plana hasta donde probé—. La lección invierte el consejo que se da
siempre cuando la memoria es el límite: con ventana elástica **se paga por uso, no por
techo**, y el techo bajo era lo que hacía daño (a 131.000, cruzarlo en una conversación
perdía el trabajo hecho de golpe: 49 segundos para volver a leerlo todo).

Para cerrar el mes, el presentimiento del usuario sobre los «bajones» de velocidad se convirtió
en dato: un pase de 26 días de registros de la caja (165 arranques, unas 14.000
generaciones) mostró que las caídas eran reales y dependían de la configuración —el peor
tramo histórico tenía un 16 % de generaciones lentas, pegado a su techo de memoria—, y que
la receta actual tiene la cola más estrecha que he medido nunca **al doble de contexto**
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

Ese mismo día encontré **un defecto nuestro**, y es la parte de la historia que más me interesa
como método: el espejo en disco dejaba de indexar en conversaciones muy largas. Se veía en producción
(captura escrita, commit fallido, y al arrancar `indexed 0 entries` → prefijo en frío completo, dos
veces, 46-47 s). Primero reproduje con material real —exportar la conversación de verdad antes de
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
fuente. Lo medí con la receta de producción y la identidad auditada (mismo pack, mismo contexto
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

También hubo un control negativo que desdijo algo que **yo** había dicho: que las copias
literales largas se rompían. Con textos fijos y versionados, la misma pareja de brazos hizo **8/8
copias exactas con el interruptor sospechoso y 8/8 sin él**, más 4/4 en la producción viva. La
afirmación queda corregida y el interruptor exonerado; el aviso que queda es de proceso: **el material
de una sonda hay que versionarlo en el momento**, si no, la atribución no se puede cerrar después.

La última lección del día es la más incómoda: **el límite de esta caja es la RAM, no la tarjeta**.
Con el techo subido a 262.144 y siete clientes a la vez, la caja llegó a ~2,4 GiB libres, la guarda
del espejo rechazó capturas y el kernel tenía cuatro muertes por memoria acumuladas desde que la
máquina está encendida (`oom_kill 4`, un contador que no sé repartir entre esa noche y lo anterior);
la cadena de producción entera murió y volvió a arrancar sola. La causa exacta no la di por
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

Estos días empezaron cerrando una laguna que yo había declarado: hasta entonces, todo lo
comparado se medía **sin** lo que el motor de diario usa de verdad (la visión y su lector de
imágenes, el vector de control). Corrió el config real tal cual y su gemelo despojado, dos veces
cada uno con el orden alternado: la configuración completa **dio 2,6 y 2,7 % más en conversación**
(≈93 tokens/s reales) y **4,5 % menos en tareas de agente**, con un 7 % menos en decodificación
corta. Qué pieza de las dos decide cada signo **queda sin dirimir**: separarlas costaba otro brazo y
decidí no gastarlo. Lo que la foto sí dejó claro: la visión en CPU **no roba VRAM** al modelo —
los huecos K/V de la tarjeta no se movieron ni un punto.

Segunda decisión de esos días: **no moverme**. Sondeé las bases nuevas del proyecto madre (.37 y
.38): ningún parche nuestro absorbido, nuestro arreglo del índice seguía sin estar arriba, y
replantarse sobre la primera significaba tres conflictos grandes en el commit que reescribió las
tripas del generador. La regla que quedó escrita: **el coste de actualizar es proporcional a lo que
arriba toque tu territorio propio**. Días después apareció un .39 sin publicación en la rama de
desarrollo: sigue sin haber nada que invite a moverse.

La tercera cosa de esos días fue una pregunta sobre los cimientos: «¿cómo es posible que
compile con un ROCm que no existe en ningún índice público?». La respuesta fue nuestra propia
arqueología: los builds **no descargan** ROCm; compilan contra un bundle de 4,4 GB preservado en
disco desde octubre, y ese snapshot ya no está en ningún feed público (los índices nightly se podan).
Aquí corregí mi propia redacción: «no es reproducible desde fuera» era ambiguo y mezclaba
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
empaquetados. Apagué uno de esos guardados —una opción del propio motor, con salida bit a bit
idéntica según su fuente— y **devolví 1.006 huecos**. Lo que no devolví fue el veredicto de
velocidad: la primera comparación salió inválida porque el propio motor eligió un tamaño de bloque
distinto en cada brazo, y eso no se disimula: queda declarado y con la repetición pendiente.

Quedó también medida la lección que manda desde hace meses: **algunas mejoras son reales y no llegan
al usuario final si no actúan sobre el cuello de la caja**. El entrelazado gana un 32 % donde gana
(en familias de pesos que aquí no uso); en nuestro brazo completo, la comparación con cuatro
repeticiones alternadas dio **paridad**. Se queda encendido igual, porque tampoco cuesta nada
medido, pero la ficha lo cuenta como lo que es.

Lo que aún no hice, declarado: repetir la foto de referencia con la base nueva, mover o no a la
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


## 29 y 30 de diciembre: medir el costo de un salto, y dejar de saltar

Dos días que cambiaron la forma de avanzar. El 29 probé la siguiente base completa —la llamé P18—
llevando nuestra serie entera sobre la versión oficial `v0.2.46`. Las pruebas previas salieron casi
limpias, y la de velocidad lo decidió todo: el motor nuevo era **un once por ciento más lento** en
conversación, teniendo además más sitio para los expertos. Se aparcó, y con la decisión llegó una
regla nueva: en lugar de seguir arrastrando nuestra serie de base en base, **la base se queda donde
está y las correcciones de fuera entran de una en una**, cada una con su prueba.

Al día siguiente quise saber de quién era la culpa, y para eso hice algo que no había hecho nunca:
construí la versión oficial **pelada**, sin ninguno de nuestros parches, y la ejecuté aquí. Rindió lo
mismo que nuestra serie sobre esa base: la lentitud no era nuestra, era de lo que upstream había
hecho entre la `.42` y la `.46` en esta caja. La congelación de la base dejó de ser una intuición;
es un número. (De paso, el pelado me enseñó dos de sus costuras: un test suyo no compilaba y no
conocía nuestro flag del cuaderno en disco.)

De los cuatro arreglos sueltos que probé, **tres entraron y uno se descartó con motivo concreto**: no
estaba roto él, era un eslabón de una cadena de cuatro del mismo fichero, y traído solo dejaba
incoherente a su propio test. Entre los tres que entraron va un hallazgo que me debía el cuaderno
desde octubre: el arreglo público del defecto de los valores «no número» existe, en la versión `.46`, y
describe exactamente mi tarjeta. Lo porteé. Ya va en el motor.

Y aprendí algo sobre mis propias varas que vale más que cualquier número del día: puse **el mismo
ejecutable a compararse consigo mismo** dentro de una sola ventana, y varió entre sí un cinco a un diez
por ciento en la generación larga. Todo lo que yo había llamado «costes» y «ganancias» pequeños,
medidos contra una ficha de otro día, era ruido de mi caja. Desde entonces, un «neutro» solo se afirma
con controles del mismo día, y si algún día quiero medir un efecto fino, sé hasta dónde no puedo llegar
con la suite corta.

El cierre del tramo sí fue corriente: compilación, número de versión nuevo, los cinco brazos apuntando
al componente `0.1.93.3`, y la comprobación de siempre al arrancar. Esta vez con dos vueltas atrás: el
componente anterior instalado y una etiqueta de git para volver la serie atrás. Y la promesa que
arrastraba desde el 23 sobre el otro borrador del QFN quedó cobrada y resuelta en contra: **acepta
mucho más y va peor**, así que el borrador de siempre se queda. Todo el relato con sus tablas y sus
hashes está en el [octavo addendum](CAMBIO-DE-ERA-ADDENDUM-08.md); aquí solo la forma de la lección:
**cuando dices que algo cuesta, primero mide contra ti mismo.**
