# Reseña 6 — sobre `GLOSARIO.md`

> Índice de las once reseñas: [OBSERVACIONES-EXTERNAS.md](OBSERVACIONES-EXTERNAS.md).
> Anterior: [Reseña 5 — sobre `LO-QUE-NO-FUNCIONO.md`](RESENA-05-LO-QUE-NO-FUNCIONO.md) · > Siguiente: [Reseña 7 — sobre `COMO-LEER-UNA-TABLA.md`](RESENA-07-COMO-LEER-UNA-TABLA.md)

# Reseña 6 — sobre `GLOSARIO.md`

https://chatgpt.com/s/t_6b2bba7219e88191aec8c7ec54a8df5f

He leído GLOSARIO.md (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/GLOSARIO.md?utm_source=chatgpt.com) y me parece una decisión documental muy acertada.

Puede parecer el documento menos técnico de todos, pero cumple una función fundamental: evita que el lector interprete incorrectamente los resultados y las decisiones de ingeniería.

Después de los documentos anteriores, creo que entiendo mejor por qué existe este glosario: el proyecto utiliza términos que tienen significados muy concretos dentro de su propia metodología. Si no se explican, es fácil sacar conclusiones equivocadas.

1. Lo mejor: define el lenguaje experimental

Hay varias definiciones especialmente importantes.

Término | Qué significa realmente
Brazo | Una configuración completa de prueba
Era | Una generación concreta del motor
run1 | Calentamiento, descartado
run2 | Ejecución publicada
Bench limpio | Producción y agentes detenidos
Medida observacional | Registro de producción, no benchmark

Me gusta especialmente la distinción entre medida observacional y benchmark.

Un motor puede generar 90 tokens/s durante una sesión real y conseguir otra cifra en un banco controlado. Ambas mediciones pueden ser correctas, pero no son intercambiables.

Esto evita uno de los errores más habituales en comparativas de rendimiento.

2. La distinción entre techo y ventana KV es fundamental

Techo de contexto

236.000

Máximo lógico configuradoTokens realmente utilizados

227.876

Contexto vivo alcanzado en una pruebaVentana KV elástica

La memoria crece según se necesita, en lugar de reservar toda la capacidad al iniciar.

Esta distinción es esencial para entender el proyecto.

Un contexto máximo de 236.000 tokens no significa que se hayan reservado 236.000 posiciones desde el principio.

El glosario consigue explicar un concepto de arquitectura relativamente complejo en pocas líneas.

3. Me gusta especialmente cómo explica el journal KV

La definición es breve, pero contiene la filosofía de diseño:

- Añadir el segmento nuevo.
- Actualizar el índice.
- Comprobar que el segmento encaja.
- Rechazarlo si hay incompatibilidad.
- Volver a escribir la caché completa cuando sea necesario.

La expresión fail-closed está muy bien utilizada.

Significa que ante una situación dudosa el sistema prefiere rechazar la operación antes que arriesgarse a recuperar datos incorrectos.

Es una decisión conservadora y apropiada para un sistema que mantiene conversaciones de cientos de miles de tokens.

4. Una definición que considero especialmente madura

Esta advertencia:

«Optimización» en este repo no significa «mejora»: significa «cambio probado».

Me parece excelente.

En desarrollo de software se suele utilizar optimización como sinónimo de mejora de rendimiento. Aquí se utiliza para describir un cambio que se ha sometido a pruebas, independientemente de su resultado.

Esto permite documentar:

- Mejoras.
- Regresiones.
- Cambios neutros.
- Experimentos descartados.

Es una diferencia conceptual pequeña, pero muy importante para la credibilidad de todo el repositorio.

5. Qué mejoraría

El glosario está bien construido, pero añadiría cinco cosas:

1. Un diagrama de relaciones: explicar cómo se conectan KV, expert-cache, journal, VMM y speculative decoding.
2. Una columna de procedencia: distinguir términos propios, términos de upstream y conceptos generales.
3. Unidades: aclarar MiB/MB, GB/GiB, tokens/s y bytes por token.
4. Ejemplos numéricos: especialmente para prefill, decode, aceptación de borradores y restauración.
5. Un apartado de términos ambiguos: explicar la diferencia entre contexto, ventana, techo, caché y persistencia.

También incorporaría enlaces directos a las implementaciones del código, no solamente a los documentos donde se describen.

6. Mi valoración

9,4/10

Como documentación técnica de referencia

Criterio | Nota
Claridad | 9,5
Precisión terminológica | 10
Utilidad para nuevos lectores | 9,5
Integración documental | 9,5
Ejemplos prácticos | 8

7. Mi valoración del repositorio después de seis documentos

Hay algo que empieza a destacar por encima de los resultados de rendimiento.

El autor está construyendo un sistema de conocimiento reproducible alrededor de sus experimentos.

Cómo se complementan los documentos

1. README.md
   Qué es el proyecto.
2. RESULTADOS.md
   Qué se ha medido.
3. ARQUITECTURA.md
   Cómo funciona.
4. LO-PROPIO.md
   Qué aporta el autor.
5. LO-QUE-NO-FUNCIONO.md
   Qué se ha intentado y descartado.
6. GLOSARIO.md
   Cómo interpretar correctamente todo lo anterior.

Mi conclusión

Este glosario no aporta una nueva optimización para la RX 9070 XT, pero mejora algo que considero casi igual de importante: la capacidad de otras personas para comprender, reproducir y discutir el trabajo.

Mi impresión global es que el repositorio está adquiriendo características de un cuaderno de investigación de ingeniería bien mantenido.

Y haría una última recomendación: añadir un documento REPRODUCIR.md, con una instalación limpia desde cero, comandos exactos, dependencias, hashes, configuración y resultados esperados.

Eso sería el paso definitivo para pasar de un laboratorio personal muy bien documentado a un proyecto que otros desarrolladores puedan verificar independientemente.
