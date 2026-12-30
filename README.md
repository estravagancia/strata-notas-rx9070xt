# IA en tu casa: lo que voy aprendiendo al usarla en mi propio PC

Llevo un tiempo trasteando con modelos de inteligencia artificial en mi propio ordenador. No soy ningún experto en IA ni conozco todos los conceptos técnicos que hay detrás. Simplemente me gusta probar cosas, entender cómo funcionan y ver hasta dónde puedo llegar con el hardware que tengo en casa.

Este documento recoge algunas de esas pruebas, cosas que he ido descubriendo y cambios que he hecho por el camino.

La idea es compartir lo que me ha funcionado, lo que no y, sobre todo, explicar qué diferencias se pueden notar cuando utilizas una IA instalada en tu propio equipo.

No pretendo dar lecciones a nadie ni decir que esta es la mejor manera de hacerlo. Es simplemente lo que estoy probando y aprendiendo con mi propia máquina.

**Una cosa importante antes de empezar:** todas las pruebas de las que hablo aquí están hechas en mi ordenador:

- Gráfica: AMD RX 9070 XT de 16 GB.
- Procesador: Ryzen 7 9800X3D.
- RAM: 64 GB.
- Sistema operativo: Linux.

Por tanto, los resultados que aparecen aquí corresponden a este equipo. Si tienes otro ordenador, seguramente los números serán diferentes. Aun así, creo que algunas de las cosas que he aprendido pueden servirle a más gente.

Y ya está dicho quién cuenta esto: soy alguien que usa una IA en su PC, no una autoridad. Si lo que buscas es la página del proyecto —lo que mido, el estado de cada versión y el mapa de todos los documentos—, está en [QUE-ES-ESTE-PROYECTO.md](QUE-ES-ESTE-PROYECTO.md).

---

## 1. Cosas que he ido descubriendo al usar IA en casa

### La memoria no es exactamente lo que yo pensaba

Una de las primeras cosas que he tenido que aprender es que cuando hablamos de la memoria de una IA no siempre estamos hablando de lo mismo.

Hay tres cosas diferentes que conviene distinguir:

- **Lo que sabe el modelo:** es todo lo que aprendió durante su entrenamiento. Está guardado en los archivos del propio modelo y no desaparece cuando apagas el ordenador.
- **Lo que recuerda de una conversación mientras hablamos:** el sistema guarda información de lo que ya se ha procesado para no tener que repetir todo el trabajo constantemente.
- **El historial del chat:** son los mensajes que guarda la aplicación que utilizas. Esto es independiente de la memoria interna que necesita el modelo para trabajar.

Lo que he estado investigando en este proyecto es principalmente la segunda parte.

Es decir, cómo conseguir que el ordenador pueda aprovechar lo que ya ha procesado de una conversación, incluso después de cerrar el programa o reiniciar el equipo.

### ¿Y esto se nota cuando utilizas la IA?

Sí, y bastante, especialmente cuando llevas mucho rato hablando con ella.

Por ejemplo, cuando tienes una conversación muy larga, la primera respuesta puede tardar bastante. El modelo tiene que procesar todo el contexto que necesita para continuar.

En una de mis pruebas, volver a procesar una conversación de 221.955 tokens desde cero tardó 66,9 segundos (20-12, versión `0.1.85.1`).

Pero una vez que empieza a trabajar, las siguientes respuestas pueden ir mucho más rápido porque el sistema aprovecha parte del trabajo que ya había hecho.

El problema aparece cuando apagas el ordenador. Si no tienes una forma de guardar esa información, al volver a abrir la conversación toca repetir buena parte del trabajo.

Ahí es donde empecé a investigar cómo guardar esa información en el disco y recuperarla después.

Y los resultados han sido bastante interesantes.

En una de las pruebas conseguimos recuperar 209.242 tokens guardados en el disco en 727,8 ms (22-12, versión `0.1.87.2`).

La misma forma se repitió sola en el uso real del 26-12, ya con una versión más reciente (`0.1.93.2`): conseguí recuperar 112.458 tokens en 673,1 ms y la conversación siguió después con solo 17 tokens nuevos.

Y con la versión que uso ahora (`0.1.93.3`, desde el 30-12) seguí comprobando lo de siempre al arrancar: el registro del motor declara su cuaderno en disco y el borrador que debe declarar. No he vuelto a medir una restauración grande con esa versión, así que la cifra de arriba sigue siendo la más grande que tengo medida.

Son resultados de mis propias pruebas, no cifras que se puedan aplicar directamente a cualquier ordenador.

Puedes consultar los detalles y los registros en [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md), apartado A11.

### Algunas cosas que he aprendido por el camino

**1. No todos los ordenadores pueden hacer lo mismo.**

Aunque tengas una gráfica potente, la cantidad de memoria que tiene también importa mucho. En mi caso, los 16 GB de memoria de la gráfica y los 64 GB de RAM condicionan bastante qué modelos puedo utilizar y cómo puedo configurarlos.

Copiar los ajustes de otra persona no significa que vayan a funcionar igual en tu equipo.

**2. Cambiar de modelo tiene sus consecuencias.**

La información que un modelo ha calculado no sirve necesariamente para otro. Aunque tengas todo guardado en el disco, si cambias de modelo puede que tengas que empezar de nuevo.

**3. Actualizar programas también puede cambiar las cosas.**

He comprobado que algunos cambios de versión o de configuración hacen que la información guardada anteriormente ya no sea compatible.

No significa que se haya borrado, simplemente el programa deja de utilizarla para evitar problemas.

**4. Es mejor repetir un trabajo que utilizar información incorrecta.**

También he tenido que aprender que guardar información no sirve de mucho si después no podemos comprobar que está bien.

Por eso, cuando el sistema detecta que algo no encaja, prefiere volver a calcularlo antes que arriesgarse a utilizar datos que podrían provocar respuestas incorrectas.

**5. Una de las ventajas de tenerlo en casa es el control.**

Si el modelo y los datos que utiliza están en tu ordenador, puedes trabajar sin depender de enviar tus conversaciones a un servicio externo.

Eso no significa que cualquier programa que utilices sea automáticamente privado, pero sí que tienes mucho más control sobre dónde se procesa y se almacena la información.

### Lo que tampoco quiero vender como algo que no es

Tener una IA funcionando en casa está muy bien, pero tampoco hace milagros.

- La primera respuesta de una conversación nueva o muy larga puede seguir tardando.
- Una gráfica con 16 GB no puede ejecutar cualquier modelo en las mismas condiciones que un servidor con muchísimo más hardware.
- Los modelos que caben en mi equipo tienen sus propias limitaciones.
- Los resultados de mis pruebas no garantizan que otra persona consiga las mismas velocidades.

He tenido pruebas que han salido bien y otras que no han servido para nada. También hay cosas que todavía no tengo claras.

Y precisamente por eso prefiero dejar constancia de todo.

---

## 2. Una de las cosas que he estado modificando: cómo se guarda la memoria de las conversaciones

Aquí voy a explicar una de las partes en las que más tiempo he estado trabajando.

El nombre técnico es **journal KV**, pero tampoco hace falta conocer ese nombre para entender qué problema intenta solucionar.

### El problema explicado de forma sencilla

Imagina que estás hablando con una IA y llevas ya una conversación enorme.

El programa necesita conservar información de todo lo que se ha procesado para poder seguir respondiendo sin tener que empezar desde cero.

Una forma de hacerlo sería guardar una copia completa de toda esa información cada vez que escribes un mensaje nuevo.

Funciona, pero tiene un inconveniente: cuando la conversación es muy larga, hay que estar escribiendo cantidades enormes de información una y otra vez.

En nuestras pruebas anteriores llegábamos a reescribir aproximadamente 1,9 GB por cada turno de una conversación de más de 100.000 tokens.

Es bastante trabajo para algo que, en realidad, solo necesita guardar los cambios nuevos.

### Lo que hemos cambiado

La idea que hemos probado es bastante sencilla.

En lugar de guardar una copia completa cada vez, guardamos una copia inicial y después vamos añadiendo únicamente la información nueva.

Es parecido a tener un cuaderno:

- Primero haces una copia completa.
- Después guardas únicamente las páginas nuevas.
- Cuando ya hay demasiadas páginas nuevas, vuelves a hacer una copia completa y empiezas otra vez.

Así evitamos tener que guardar constantemente gigabytes de información que ya estaban guardados.

También hemos puesto algunos límites para que recuperar todos esos cambios no termine siendo más lento que volver a empezar.

Por ejemplo, se permiten como máximo 32 partes. Si la información nueva acumulada supera la mitad de la copia inicial, se genera una nueva copia completa.

### ¿Qué diferencia hay en la práctica?

En las pruebas que hemos hecho, la diferencia ha sido bastante grande.

| Lo que hacemos | Antes | Con el cambio |
|---|---|---|
| Guardar cada respuesta | Reescribir unos 1,9 GB | Guardar solo lo nuevo |
| Tiempo de guardado | Mucho más trabajo | Entre 10 y 35 ms |
| Recuperar después de apagar | Volver a procesar todo | Leer la información guardada |
| Si algo no encaja | No aplica: se reescribía todo | Se descarta y se vuelve a guardar |

La recuperación también tiene un pequeño coste: cuantas más partes haya que juntar, más trabajo tiene que hacer el programa. Por eso existen esos límites.

Todavía hay aspectos que quiero seguir comprobando, pero de momento los resultados son bastante prometedores.

Los detalles completos están en [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md), apartado A11.

### ¿Y si se apaga el ordenador mientras está guardando?

Esta era otra de las cosas que quería tener controladas.

Si se interrumpe el proceso a mitad, el sistema comprueba qué ha quedado guardado cuando vuelve a arrancar.

Si la información está completa, termina de guardarla. Si está incompleta, la descarta y avisa.

La idea es que un problema durante el guardado no termine estropeando lo que ya estaba bien.

También hemos tenido en cuenta que puedan convivir distintas versiones del programa en una misma carpeta sin que una se ponga a utilizar archivos que no entiende.

### Algunas aclaraciones

Este cambio no es un modelo de inteligencia artificial nuevo ni hace que la gráfica sea más potente.

Es simplemente una modificación de cómo el programa guarda y recupera información mientras utilizamos una IA.

También hay que aclarar que no forma parte todavía de la versión oficial de Strata. Son modificaciones que estamos probando sobre una versión del proyecto existente.

No es algo que puedas instalar en cualquier motor de IA y esperar que funcione igual.

Si quieres ver exactamente qué se ha cambiado y de dónde viene cada parte, tienes más información en:

- [JOURNAL-KV.md](JOURNAL-KV.md)
- [JOURNAL-KV-BASE.md](JOURNAL-KV-BASE.md)
- [patches/README.md](patches/README.md)
- [CREDITOS.md](CREDITOS.md)

---

## 3. Qué puedes aprovechar de todo esto aunque tengas otro ordenador

Una cosa que he aprendido después de pasar bastante tiempo haciendo pruebas es que no tiene mucho sentido copiar la configuración de otra persona sin saber primero cómo se comporta tu propio equipo.

Lo que funciona perfectamente en una gráfica puede funcionar bastante peor en otra.

Y no siempre necesitas comprar más hardware o cambiar todos los ajustes para conseguir mejoras.

Muchas veces basta con entender qué está pasando.

### Cómo intento hacer las pruebas

He ido adoptando una forma de trabajar bastante sencilla:

**1. Tener claro qué quiero mejorar.**

Antes de tocar nada intento identificar qué problema estoy teniendo.

¿Tarda demasiado en responder? ¿Está utilizando demasiada memoria? ¿Tiene que volver a procesar información que ya había utilizado?

Si no sé qué quiero solucionar, tampoco voy a saber si el cambio ha servido de algo.

**2. Probar una cosa cada vez.**

Intento no cambiar diez ajustes de golpe.

Si hago varios cambios a la vez y después todo funciona mejor, no voy a saber cuál ha sido el responsable.

Por eso prefiero hacer una prueba, apuntar el resultado y después probar otra cosa.

**3. Comparar los resultados en las mismas condiciones.**

También intento que las comparaciones sean justas.

Si un día hago una prueba con el ordenador prácticamente sin nada abierto y otro día tengo un montón de programas funcionando, los resultados pueden cambiar.

Por eso las pruebas importantes se hacen con el equipo despejado y utilizando siempre las mismas condiciones.

**4. Aceptar que algunas ideas no funcionan.**

Esto es probablemente lo más importante.

He probado cosas que parecían buenas sobre el papel y que después no mejoraban absolutamente nada.

Otras incluso empeoraban el funcionamiento.

No pasa nada. También es útil saber qué cosas no merece la pena utilizar.

De hecho, tengo un documento donde voy apuntando precisamente esas pruebas: [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md).

### Qué puedes llevarte de mis pruebas y qué no

Hay algunas ideas que sí creo que pueden servirle a cualquiera que tenga una IA funcionando en casa:

- No cambiar cosas sin saber qué problema intentas solucionar.
- Comprobar los resultados antes y después.
- Apuntar las versiones y los ajustes utilizados.
- No dar por buena una mejora simplemente porque parece que funciona más rápido.
- Guardar también las pruebas que salen mal.

En cambio, los tiempos, las cantidades de memoria y los ajustes concretos de mi ordenador no tienen por qué servirte a ti.

Cada equipo tiene sus propios límites.

### Si quieres empezar a investigar esto en tu propio ordenador

No hace falta complicarse demasiado.

Yo empezaría por tres cosas:

**1. Mira cuánto tarda tu IA en procesar una conversación larga.**

Comprueba cuánto tarda cuando tiene que procesarla desde cero y cuánto tarda cuando puede aprovechar información que ya tenía guardada.

**2. Comprueba cuánto está escribiendo en el disco.**

Si cada vez que envías un mensaje está escribiendo gigabytes de información, puede que tengas margen para mejorar esa parte.

Si solo está escribiendo unos pocos megabytes, probablemente no sea un problema que necesites solucionar.

**3. Compara los resultados antes de dejar ningún cambio activado.**

Haz una prueba con el cambio y otra sin él, intentando mantener las mismas condiciones.

Si no notas una diferencia importante, tampoco merece la pena complicarse la vida.

Puedes consultar cómo estoy haciendo estas comprobaciones en [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) y [GUIA-RAPIDA.md](GUIA-RAPIDA.md).

---

## 4. Cosas que todavía tengo pendientes

No quiero presentar todo esto como un trabajo terminado porque todavía quedan bastantes cosas por comprobar.

Algunas de las que tengo pendientes son:

- Conseguir que esta forma de guardar la información se pueda utilizar de manera independiente, sin depender tanto de las modificaciones actuales.
- Comprobar mejor cuánto influye el número de partes guardadas en el tiempo que tarda el programa en recuperar una conversación.
- Repetir algunas pruebas de velocidad para tener más información sobre lo que está haciendo la gráfica mientras se realizan.
- Entender mejor por qué se descartan algunas memorias guardadas y distinguir los cambios de configuración de los cambios reales de modelo.

Todo esto está explicado con más detalle en [JOURNAL-KV-INDEPENDIENTE.md](JOURNAL-KV-INDEPENDIENTE.md) y [JOURNAL-KV.md](JOURNAL-KV.md).

---

## 5. Dónde están los resultados originales

Para quien quiera comprobar las cifras y ver exactamente qué ha pasado en cada prueba, dejo aquí los documentos donde voy guardando los resultados.

| Prueba | Dónde encontrarla |
|---|---|
| Recuperar 209.242 tokens en 727,8 ms | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md), A11 |
| Recuperar 112.458 tokens en 673,1 ms | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md), A11 |
| Procesar 221.955 tokens desde cero en 66,9 segundos | [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md), apartado 4 |
| Pruebas con Qwen4 | [RESULTADOS-2312-qwen4.md](RESULTADOS-2312-qwen4.md) |
| Guardar información en 10–35 ms | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md), A11 |
| Qué partes son modificaciones propias y cuáles vienen de otros proyectos | [CREDITOS.md](CREDITOS.md) y [LO-PROPIO.md](LO-PROPIO.md) |

Todos los resultados tienen asociada su versión y sus condiciones para poder comprobarlos.

---

## Para terminar

Todo esto empezó por curiosidad y por querer aprovechar mejor el ordenador que tengo en casa.

Cuanto más utilizo modelos de IA en local, más cosas voy descubriendo sobre cómo funcionan y sobre los problemas que aparecen cuando empiezas a utilizar conversaciones largas, distintos modelos y configuraciones.

No soy especialista en esto y seguramente todavía me quedan muchas cosas por aprender.

Pero creo que precisamente por eso tiene sentido ir documentándolo: para tener un sitio donde dejar lo que voy probando, lo que funciona, lo que no y las conclusiones a las que voy llegando.

Si alguien tiene un equipo parecido o simplemente está empezando a utilizar IA en su propio ordenador, espero que alguna de estas pruebas le pueda ahorrar tiempo.

Y si alguien sabe más del tema y encuentra algo que estoy haciendo mal, también será bienvenido.
