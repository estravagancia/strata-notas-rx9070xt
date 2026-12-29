# La crónica, del 20 de octubre al 16 de noviembre

Los capítulos de la primera época: montar el banco en frío, las primeras ganancias medidas, el
arreglo que hizo sobrevivir a una conversación de apagar el PC, y los negativos del 15 y 16 de
noviembre. La portada con el punto de partida y el método está en [HISTORIA.md](HISTORIA.md).

> Índice de la serie: [HISTORIA.md](HISTORIA.md).
> Anterior: [la portada de la crónica](HISTORIA.md) · Siguiente: [La crónica, del 17 de noviembre al 28 de diciembre](HISTORIA-CRONOLOGIA-DIC.md)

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

Antes de seguir avanzando, me cubrí las espaldas: un archivo de respaldo de recuperación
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
Cuatro pruebas independientes, las cuatro por encima del umbral que me fijé:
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
guarda esa memoria en el disco. Yo lo apliqué sobre la versión oficial y lo compilé
(seis minutos). Medido con un reinicio de verdad:
**la relectura de una conversación de 29.000 tokens pasa de 8,7 segundos a 0,6
(−92,7 %)**; en la sesión real más larga que tenía abierta, restaurar 41.600 tokens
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
aún mayor del que había anotado. Aquella primera marca (64.000 tokens en tres décimas)
se quedó corta: en otro reinicio, **77.944 tokens se recuperaron del disco en 0,66
segundos**, y la primera pregunta tardó **un segundo en vez de unos dieciocho**. La mayor recuperación que he llegado a ver en
los registros es de **81.166 tokens en 629 milisegundos**. (Estos récords salen de los
registros del motor en uso real; esos registros no viajan publicados en este repo.) Y se vio
el límite honesto del sistema: el espacio que el programa se asigna a sí mismo para esto
(12 gigabytes, por defecto) se llena con ocho o diez conversaciones así de grandes, y entonces
empieza a desalojar las más antiguas —sin romperse nada, y con una opción para ampliarlo si
algún día hiciera falta.

### 14 de noviembre · La factura del seguro: cuánto cuesta de verdad guardar la conversación
*banco en frío, pareja controlada*

El arreglo del 12 tenía que tener un precio, y hasta ahora solo sabía que no se veía en el
bench normal. Lo medí con la pareja que faltaba: la configuración de producción, una copia
llevando la conversación también en disco y otra sin él, las dos con la misma condición de
arranque. El precio salió pequeño y, sobre todo, **conocido**: alrededor de un 1 % al escribir
conversación (entre cifras que se solapan con el ruido de fondo) y entre 1,4 % y 2,9 % en
tareas de mucho ida y vuelta. El coste se ve en el registro: unos 80 apuntes breves, de una
diezava de segundo cada uno, al cerrar cada respuesta. Decisión: **se paga**. Lo que ese
seguro cubre —encender el equipo y volver a donde estabas— es justo lo que un banco de
pruebas que nunca se apaga a mitad no puede ver. Tabla completa en
[RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md).

### 15 de noviembre · La actualización nueva, probada… y rechazada
*gate fijado antes de medir*

Salió un motor oficial nuevo (el 0.1.60 de la v0.2.14). Lo instalé y lo probé contra
nuestra línea base con una regla escrita **antes** de medir: qué pérdidas son aceptables y
cuáles no. El motor nuevo aceptaba algo más de borradores, pero era **más lento justo donde
más importa**: un 5 % más lento en las tareas de mucho ida y vuelta y cerca de un 9 % más
lento descifrando textos de 32.000 tokens — esta última señal se repitió en las dos
ejecuciones, que es la firma de algo real y no del azar. La regla lo rechazó: instalado, pero
sin ponerlo en marcha; la producción se quedó en el 0.1.57.90 de siempre. Esa misma noche
probé también a mover la sensibilidad con la que el borrador se acepta (más laxa y más
estricta); las dos variantes fueron peores que el valor de siempre. De aquella noche quedó
otra regla más mundana y muy útil: una de las primeras parejas de medidas quedó inservible
porque la ventana de producción estaba ocupando memoria — **hay que cerrarla antes de cada
prueba de banco**. Muestras: [benches/0.1.57.x/muestras/](benches/0.1.57.x/muestras/).

### 16 de noviembre · Un diccionario nuevo para los borradores, y una palanca que no movió nada

El drafter elige las palabras candidatas de su continuación según un vocabulario; sustituí el suyo
por uno nuestro generado con español actual (47.047 palabras, ver [data/README.md](data/README.md)).
Aceptó 1,7 puntos más de borradores, pero la conversación bajó un 1,7 % y las tareas de agente
bajaron más. Y aquí viene la parte honesta: ese día todos los ensayos compartían el diccionario
nuevo y la comparación es contra una ejecución de otro día — **no sé separar cuánto es del
diccionario y cuánto es del día**. Lo declaré así, y lo adopté igual: los borradores de
palabras en tu idioma son el camino a seguir. La otra palanca del día (que el borrador se
auto-ajuste durante el uso) se probó dos veces independientes y dio resultados con signos
contradictorios: ruido. Cerrada. Y la memoria volvió a jugar una pasada: una de las parejas
bajó solo su tamaño de lectura por falta de memoria libre, pese a la ventana cerrada; la
repetí con la máquina más limpia y esa sí fue válida. Las muestras publicadas son las de la
repetición limpia.

