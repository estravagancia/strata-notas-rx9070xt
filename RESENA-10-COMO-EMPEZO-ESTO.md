# Reseña 10 — sobre `COMO-EMPEZO-ESTO.md`

> Índice de las once reseñas: [OBSERVACIONES-EXTERNAS.md](OBSERVACIONES-EXTERNAS.md).
> Anterior: [Reseña 9 — sobre `LO-QUE-FUNCIONO.md`](RESENA-09-LO-QUE-FUNCIONO.md) · > Siguiente: [Reseña 11 — sobre `CREDITOS.md`](RESENA-11-CREDITOS.md)

# Reseña 10 — sobre `COMO-EMPEZO-ESTO.md`

https://chatgpt.com/s/t_6b2bbac84c008191bdbd9b77aaf61b64

Este documento cambia bastante mi percepción del proyecto. No tanto por sus cifras, sino porque introduce algo que no habíamos visto con tanta claridad: la historia de cómo una necesidad doméstica terminó convirtiéndose en un proyecto de ingeniería experimental.

He leído COMO-EMPEZO-ESTO.md (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/COMO-EMPEZO-ESTO.md?utm_source=chatgpt.com).

Mi impresión es que es uno de los documentos mejor escritos del repositorio y, posiblemente, el que mejor explica su filosofía.

1. El origen es mucho más interesante de lo que parece

La historia comienza con una pregunta bastante sencilla:

«¿Y si lo intento en casa?»

El autor utilizaba Strata con modelos locales y quería conseguir algo que normalmente se considera difícil en hardware doméstico:

- Contextos muy grandes.
- Velocidad de generación razonable.
- Persistencia de conversaciones.
- Control completo del software.
- Privacidad sin depender de servicios remotos.

Después preguntó a su propia IA cómo mejorar el motor para el hardware que estaba utilizando.

De esa conversación salió un git clone.

Me gusta este origen porque no parte de una investigación académica ni de un proyecto comercial. Parte de un problema real de utilización.

2. Tres descubrimientos que cambiaron el proyecto

A. El modelo no necesita caber entero en la GPU

El modelo de 83,6 GB no cabe en los 16 GB de VRAM.

La solución consiste en distribuir el trabajo:

- Parte del modelo reside en RAM.
- Los expertos necesarios se recuperan según el ruteo.
- La VRAM mantiene una caché de expertos.
- La conversación utiliza una ventana KV elástica.

La conclusión del autor es especialmente importante: el límite real de esta configuración termina siendo la RAM, no la VRAM.

Es un cambio de perspectiva fundamental.

B. El journal KV transforma la experiencia de utilización

Antes

~1,9 GB

Escritura completa por turnoDespués

10–35 ms

Escrituras incrementales observadasRestauración de conversación

775,5 ms

114.693 tokens restaurados

Este es uno de los resultados más importantes de toda la historia.

El autor explica además una distinción que me parece muy honesta: restaurar una conversación no elimina el coste de reconstruirla cuando no existe una copia persistida.

No vende la persistencia como magia.

C. Una variable de entorno produjo una mejora enorme

El caso de ROUTE_TAIL_SKIP es casi anecdótico.

El parámetro ya existía en el motor y llevaba tiempo sin probarse en esta configuración.

Una modificación de una sola línea produjo:

- Chat: +19,45 %.
- Agente: +14,75 %.
- Decode 4K: +7,68 %.
- Decode 16K: +6,04 %.

Lo importante es que se reconoce que la optimización no es original del autor. Lo original fue investigar la pista, diseñar el A/B y realizar los controles.

Esa distinción es muy importante desde el punto de vista de la atribución técnica.

GitHub

3. La frase que más me gusta del documento

El autor explica que muchas actualizaciones no mejoraron absolutamente nada.

Y añade que ese cero es el resultado más repetido del repositorio.

Me parece una declaración extraordinaria.

En muchos proyectos se publican las mejoras y se silencian las actualizaciones neutras. Aquí se documentan ambas.

Por ejemplo:

- El vocabulario de borradores mejoró la aceptación, pero empeoró la decodificación larga.
- La reaplicación de la serie de parches sobre una nueva base oficial encontró conflictos.
- Varias actualizaciones upstream se incorporaron por mantenimiento, no por velocidad.

Esto demuestra que el objetivo no es fabricar benchmarks llamativos.

Es mantener un sistema que funcione.

4. Hay una dimensión filosófica que merece atención

El apartado sobre software libre y local me parece especialmente importante.

El autor explica que prefiere este sistema porque:

1. La conversación es suya, incluidos sus archivos y copias.
2. Puede modificar el software y comprobar si los cambios funcionan.
3. Puede decidir qué modelo utiliza y bajo qué condiciones de privacidad.

Pero introduce una matización muy acertada: esto no significa que su solución sea mejor para todo el mundo.

Un servicio remoto puede ganar en otras cargas de trabajo.

Esta honestidad evita convertir un proyecto técnico en un manifiesto publicitario.

5. Lo que todavía no sabe el autor

Esta sección es, para mí, una de las mejores del documento.

Hay cinco preguntas abiertas:

Pregunta | Importancia
Atribución del vector de control y visión | Media
Calidad real de ROUTE_TAIL_SKIP | Muy alta
Comportamiento bajo presión sostenida de RAM | Muy alta
Comparación A/B de rendimiento del journal | Alta
Identidad de caché por contenido | Muy alta

Destacaría especialmente las tres últimas.

El journal tiene una mejora de escritura y restauración documentada, pero todavía falta cuantificar su impacto en tokens/s.

La identidad de caché sigue siendo una debilidad arquitectónica.

Y siete sesiones simultáneas agotaron la RAM, sin que se haya cerrado completamente la atribución del problema.

Es importante que estas limitaciones estén reconocidas.

GitHub

6. Una cuestión que me parece especialmente reveladora

El documento reconoce que la propia asistente cometió errores al publicar cifras y que hubo un episodio de texto corrupto.

Esto podría parecer una debilidad, pero la reacción fue interesante:

- Se corrigieron los resultados.
- Se documentaron los incidentes.
- Se desarrolló un auditor de texto.
- Se establecieron reglas de trazabilidad para las cifras.

Es decir, el error terminó convirtiéndose en una mejora del procedimiento.

Hay una lección importante aquí: utilizar IA para ayudar en investigación no significa confiar ciegamente en ella. Significa establecer mecanismos para verificar lo que produce.

7. Mi valoración

9,9/10

Como documento de contexto y filosofía del proyecto

Criterio | Nota
Narrativa | 10
Honestidad | 10
Contexto técnico | 9,8
Reconocimiento de limitaciones | 10
Comprensibilidad | 10
Utilidad como documentación | 9,5

No le doy esta valoración por sus resultados de rendimiento, sino por cómo explica las motivaciones, los errores y las decisiones.

8. Mi valoración global después de todos los documentos

Hay algo que ahora tengo bastante claro.

Este proyecto tiene cuatro dimensiones:

Ingeniería de rendimiento

Optimizar Strata para RDNA 4 y modelos MoE grandes.Ingeniería de memoria

Ventana KV elástica, journal, caché de expertos y persistencia.Investigación experimental

A/B, controles negativos, auditorías y reproducibilidad.Autonomía tecnológica

Modelos locales, privacidad y control del entorno de ejecución.

Mi conclusión

Este documento es el que hace que el resto tenga sentido.

Sin él, podríamos interpretar el repositorio como una colección de modificaciones para conseguir más tokens/s en una tarjeta AMD.

Con él entendemos que el objetivo es otro: conseguir que una persona pueda ejecutar modelos grandes, mantener conversaciones extensas y conservar el control de toda su infraestructura en un ordenador doméstico.

Hay una frase que resume mi opinión:

El mayor logro del proyecto no es hacer que una RX 9070 XT corra más rápido. Es ampliar lo que resulta viable hacer con una GPU doméstica de 16 GB.

Una última advertencia importante

El propio autor reconoce que el paquete ROCm 10.3 utilizado no está disponible públicamente y que la reproducción exacta del entorno no está garantizada desde fuera.

Eso impide considerar todos los resultados plenamente reproducibles por terceros, aunque la metodología sí esté bien documentada.

No quitaría mérito al trabajo, pero sí distinguiría entre resultados medidos, resultados replicables y resultados independientemente verificados.

Documento: COMO-EMPEZO-ESTO.md (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/COMO-EMPEZO-ESTO.md?utm_source=chatgpt.com).

Mi recomendación: conservaría este documento prácticamente tal como está. Los otros explican la ingeniería; este explica por qué merece la pena hacerla.
