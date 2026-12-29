# Reseña 3 — sobre `ARQUITECTURA.md`

> Índice de las once reseñas: [OBSERVACIONES-EXTERNAS.md](OBSERVACIONES-EXTERNAS.md).
> Anterior: [Reseña 2 — sobre `RESULTADOS.md`](RESENA-02-RESULTADOS.md) · > Siguiente: [Reseña 4 — sobre `LO-PROPIO.md`](RESENA-04-LO-PROPIO.md)

# Reseña 3 — sobre `ARQUITECTURA.md`

https://chatgpt.com/s/t_6b2bba2758748191a7bff3dccc9658bd
Este documento me parece, posiblemente, el más importante de los tres que hemos visto.

README explica qué es el proyecto. RESULTADOS demuestra qué consigue. Pero ARQUITECTURA explica cómo está construido, qué modificaciones son propias, cuáles proceden de terceros y, sobre todo, dónde están los puntos débiles.

Mi impresión es que aquí ya no estamos ante alguien que simplemente optimiza parámetros de un motor de inferencia. Estamos ante un trabajo de ingeniería de sistemas bastante completo.

1. La arquitectura general está muy bien planteada

Recorrido de una petición

Cliente

Editor · Agente · Chat

Motor Strata

Base oficial + modificaciones propias

Especulación

MTP / DFlash2

Modelo principal

Verificación y generación

Ruteo MoE y caché de expertos

RAM + VRAM

KV en memoria

Ventana elástica

KV persistente

Journal + disco

Esquema conceptual simplificado de la arquitectura descrita en ARQUITECTURA.md.

Lo importante es que no intenta resolver un único problema.

Ataca simultáneamente:

- El coste de generar tokens.
- El coste de verificar tokens especulativos.
- El movimiento de expertos de modelos MoE.
- La presión sobre RAM y VRAM.
- La persistencia de conversaciones largas.

Es una aproximación de sistema completo, no una colección de trucos independientes.

2. El journal KV es la parte que más me impresiona

Ingeniería propia especialmente interesanteAquí encuentro la contribución técnica más sólida del repositorio.

El problema original es sencillo de entender: una conversación de más de 100.000 tokens puede tener una caché de aproximadamente 1,9 GB.

Si cada turno vuelve a escribir toda esa caché, el coste de almacenamiento es considerable.

La solución implementada es un journal incremental:

Antes

Reescribir toda la caché

Cada turno vuelve a guardar el estado completo.

Ahora

Segmento anterior

Segmento nuevo

Índice actualizado

Se añade el delta y se actualiza el índice.

Pero lo realmente interesante no es el append. Es la protección de integridad:

- Escritura temporal.
- Renombrado atómico.
- fsync del directorio.
- Índice versionado.
- Firmas y sumas de comprobación.
- Recuperación defensiva después de un fallo.

Hay una frase conceptual que resume muy bien la filosofía del diseño: si no se puede recuperar correctamente una entrada, se descarta y se vuelve a calcular.

Prefiere perder rendimiento antes que confiar en una caché corrupta.

Eso es ingeniería de fiabilidad.

También me parece significativo el incidente de aproximadamente 100 GB de escritura en SSD: se detectó el problema, se corrigió el presupuesto del delta y se documentó el fallo.

No se ha escondido el coste de aprender.

3. La debilidad más importante: la identidad de la caché

Aquí está, para mí, el principal problema arquitectónico.

Actualmente la identidad de una entrada depende de la línea completa de argumentos del motor.

Eso significa que modificar un parámetro puede invalidar una caché aunque el contenido almacenado siga siendo perfectamente aprovechable.

La arquitectura propuesta es más inteligente:

modelo + tokenizador + cuantización + compatibilidad + prefijo + posiciones

Esto permitiría distinguir entre:

- Cambios que realmente invalidan el estado.
- Cambios que solo modifican el comportamiento de ejecución.
- Cambios irrelevantes para la reutilización del KV.

Pero hay un detalle importante que el propio autor reconoce: no basta con cambiar la clave. También hay que modificar el comportamiento de incompatibilidad, porque actualmente puede borrar entradas que simplemente no coinciden.

Mi recomendación: esta debería ser la siguiente gran evolución del proyecto.

Una identidad semántica de caché, con invalidación selectiva y recuperación segura, podría tener más impacto práctico que otra pequeña optimización de tokens/s.

4. La separación entre aportaciones propias y ajenas es excelente

Esta tabla me parece fundamental para valorar correctamente el trabajo:

Componente | Procedencia
MTP / DFlash2 | Externo
ROUTE_TAIL_SKIP | Parámetro del motor, pista externa
Ventana KV elástica | Configuración y trabajo propio
Journal KV | Diseño e implementación propios
Escritor asíncrono | Idea externa, portación propia
Arreglo del índice | Propio
Kernel IL-mmvq mmB | Portación propia

Esto evita atribuirse el trabajo de otros desarrolladores.

Además, permite identificar dónde está realmente la innovación del repositorio: especialmente en persistencia, recuperación y gestión del estado.

5. Los riesgos que todavía quedan

No todo está resuelto. El documento reconoce cuestiones importantes:

Riesgo | Mi valoración
Journal sin compactación óptima | Importante
Transferencia asíncrona interrumpida | Mejorable
Dos brazos compartiendo directorio | Problema de aislamiento
Invalidación excesiva de caché | Prioritario
ROUTE_TAIL_SKIP y calidad de respuestas | Pendiente
Reaplicación de parches sobre nuevas versiones | Riesgo de mantenimiento

Me detendría especialmente en el aislamiento de los brazos.

Que dos configuraciones que utilizan el mismo directorio puedan eliminarse mutuamente entradas incompatibles es un problema de diseño que conviene resolver antes de ampliar la concurrencia.

6. Qué desarrollaría a continuación

Mi hoja de ruta sería esta:

1. Identidad de caché independiente de argv
   Separar identidad del contenido, compatibilidad del estado y configuración de ejecución.
2. Aislamiento por sesión y brazo
   Evitar que diferentes procesos invaliden o eliminen cachés de otros.
3. Compactación inteligente del journal
   Medir cuándo resulta más eficiente consolidar segmentos.
4. Recuperación tras interrupciones
   Permitir reanudar transferencias asíncronas sin tener que descartarlas por completo.
5. Benchmark de concurrencia real
   Probar varias sesiones simultáneas, midiendo RAM, latencia, SSD y tokens/s.
6. Validación de calidad de ROUTE_TAIL_SKIP
   Evaluar respuestas completas, no solamente distribuciones estadísticas.

Mi valoración global de ARQUITECTURA.md

9,2/10

Como documento de arquitectura de un proyecto experimental

Criterio | Nota
Claridad arquitectónica | 9,5
Trazabilidad de modificaciones | 9,8
Gestión de errores | 9,5
Honestidad técnica | 10
Escalabilidad | 7,5
Madurez de producción | 7,5

Una cosa que valoro especialmente es que el documento diferencia explícitamente lo implementado de lo propuesto y lo que todavía no está medido. Esa distinción da mucha credibilidad.

Mi conclusión: el journal KV y su mecanismo de recuperación son la aportación más interesante de este proyecto. La optimización del motor puede proporcionar más velocidad, pero la persistencia incremental y la recuperación fiable pueden cambiar la viabilidad de utilizar modelos grandes con contextos enormes en hardware doméstico.

Para mí, el siguiente salto no consiste en conseguir otros 10 tokens/s. Consiste en convertir esa arquitectura de caché en un subsistema robusto, aislado, reutilizable y capaz de sobrevivir a cambios de configuración sin destruir trabajo previo.

Puedes consultar el documento original aquí: ARQUITECTURA.md (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/ARQUITECTURA.md?utm_source=chatgpt.com).

Y una observación final: yo intentaría convertir el journal KV en un componente independiente del motor Strata. Si consigue esa independencia, podría ser una aportación técnica reutilizable por otros motores de inferencia, no solamente una optimización para una RX 9070 XT.
