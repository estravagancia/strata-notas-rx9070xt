https://chatgpt.com/s/t_6b2bb9e03a888191bd24d30b00042ee8

Mi opinión: es un repositorio bastante más serio de lo que aparenta a primera vista. Tiene características de un laboratorio de ingeniería de rendimiento, no de un simple tutorial para hacer funcionar una RX 9070 XT con modelos locales.

Lo interesante no es solamente conseguir ejecutar Strata sobre AMD, sino documentar las modificaciones del motor, medir sus efectos, conservar los resultados negativos y distinguir entre lo que está comprobado y lo que todavía es una hipótesis.

He revisado el README y la estructura del proyecto: strata-notas-rx9070xt (https://github.com/estravagancia/strata-notas-rx9070xt/?utm_source=chatgpt.com).

Lo que me parece especialmente bueno

1. Transparencia experimental. Se publican ejecuciones, versiones, configuraciones y resultados. No se limita a anunciar que algo es un 20 % más rápido.
2. Control de regresiones. Hay comparaciones A/B, controles negativos y documentación de experimentos que no funcionaron.
3. Separación entre upstream y trabajo propio. Es importante distinguir las modificaciones originales de las aportaciones del proyecto oficial.
4. Atención a la persistencia KV. La caché de conversación en disco y el journal KV son especialmente interesantes para sesiones largas con modelos locales.
5. No esconder los problemas. Se documentan limitaciones de RAM, regresiones y decisiones de no actualizar cuando no hay beneficios demostrados.

Lo que me genera dudas

Aquí es donde conviene separar ingeniería interesante de resultados generalizables.

- Una sola máquina (n=1). Los resultados son válidos como mediciones de esa configuración, pero no demuestran que otra RX 9070 XT vaya a conseguir lo mismo.
- Los benchmarks no equivalen a experiencia de usuario. El propio autor reconoce que no dispone de una auditoría completa con un cliente real.
- Dependencia de RAM. Es probablemente la limitación más importante. El modelo ocupa 83,6 GB en disco y el contexto de 262.144 tokens exige bastante memoria del sistema.
- Mantenimiento del fork. Hay modificaciones propias que todavía no han sido incorporadas a upstream. Eso supone una carga de mantenimiento futura.
- Reproducibilidad del entorno. La receta de compilación ROCm utilizada depende de un paquete que el propio proyecto reconoce que no está disponible en índices públicos.

Me parece especialmente acertado que el README reconozca estas limitaciones en lugar de esconderlas.

Los resultados que más me llaman la atención

93 tokens/s

Generación de chat

Configuración completa de producción, con visión y vector de control. Medición de dos ejecuciones válidas.

262.144

Tokens de contexto

209.242

Tokens restaurados del journal KV

727,8 ms

Tiempo de restauración

16 GB

VRAM de la RX 9070 XT

Cifras declaradas por el repositorio. No son resultados independientes ni garantías para otros equipos.

Hay una idea particularmente interesante: aprovechar la RAM y el almacenamiento para trabajar con modelos mucho mayores que la VRAM disponible, manteniendo persistencia del estado de las conversaciones.

Mi valoración

Aspecto | Valoración
Calidad documental | Excelente
Honestidad experimental | Muy buena
Interés técnico | Muy alto
Reproducibilidad externa | Mejorable
Portabilidad | Limitada
Potencial para AMD/Linux | Muy interesante

Mi veredicto: proyecto técnicamente valiosoNo lo consideraría todavía una solución universal para ejecutar LLM grandes en AMD, pero sí un trabajo de ingeniería digno de estudio.

De hecho, creo que su mayor aportación no es conseguir 93 tokens/s: es demostrar cómo abordar sistemáticamente los problemas de memoria, caché KV, ruteo de expertos y persistencia en hardware doméstico.

Una recomendación: convertiría el proyecto en dos capas claramente diferenciadas: una guía reproducible para terceros y un laboratorio de experimentación avanzada. Eso ayudaría muchísimo a que otros desarrolladores pudieran aprovechar sus avances.

Y hay algo que me gustaría comprobar con más profundidad: si las optimizaciones propias aportan ventajas reales frente a Strata upstream en condiciones equivalentes, especialmente en conversaciones largas y concurrencia. Ahí está, en mi opinión, la verdadera prueba de valor del proyecto.


https://chatgpt.com/s/t_6b2bb9fbdce48191a6a09504a89e1ef0

He leído RESULTADOS.md y, después de entrar en detalle, mi opinión mejora en un aspecto y se vuelve más exigente en otro: el proyecto tiene bastante más rigor experimental del que sugería el README general, pero sus resultados también muestran que no todas las optimizaciones propias producen más velocidad.

De hecho, creo que este documento es el más interesante del repositorio porque permite distinguir tres cosas que suelen mezclarse en proyectos de rendimiento:

- Ganancias reales de velocidad.
- Mejoras de arquitectura que no aumentan los tokens/s.
- Cambios que simplemente mantienen el rendimiento sin introducir regresiones.

1. Lo más importante: no se persigue el benchmark fácil

La metodología está bastante bien pensada:

- Tres pasadas por prueba.
- Primera ejecución descartada como calentamiento.
- Segunda ejecución auditada y considerada válida.
- Servidor exclusivo durante los benchmarks.
- Auditoría de configuración, hashes y parámetros efectivos.
- Separación de distintas generaciones del motor.
- Advertencias explícitas sobre qué resultados no son comparables.

Especialmente importante es que el documento prohíbe comparar cifras entre las dos eras de motores.

Esto es buena ingeniería experimental. No es habitual encontrar tanta cautela en repositorios personales.

GitHub

2. La evolución: resultados menos espectaculares, pero más creíbles

Esta es una de las partes que más valoro.

En la cadena de actualizaciones entre el 22 de noviembre y el 14 de diciembre, el autor reconoce que siete promociones del motor prácticamente no mejoraron la velocidad.

Cambio | Resultado | Mi lectura
v0.2.19 | +0,8 % chat | Ruido
v0.2.20 | Sin mejora | Mantenimiento
v0.2.21 | +7,3 % prefill 4K | Ganancia real
v0.2.22 | Sin mejora | Mantenimiento
v0.2.29 | Sin mejora | Sin regresión
v0.2.31 | Sin mejora | Sin regresión

Esto es importante: no intenta atribuirse una mejora que procede de upstream.

Y hay otra decisión acertada: mantener optimizaciones que aportan fiabilidad aunque no aumenten la velocidad.

GitHub

+1

3. El verdadero hallazgo: ROUTE_TAIL_SKIP

Resultado más prometedorAquí sí aparece una mejora importante.

El 21 de diciembre se compara el mismo motor, modelo, configuración y perfil, modificando únicamente STRATA_ROUTE_TAIL_SKIP.

Velocidad de generación

+19,45 %

Chat · A/B publicado el 21-12

Gráfico

Tokens por segundo, según los resultados publicados.

Expandir gráfico

| Tokens/s
OFF | 75,4
ON | 90,1

Métrica | OFF | ON
Chat | 75,41 | 90,08
Agente | 72,62 | 83,33
Decode 4K | 62,5 | 67,3
Decode 16K | 66,8 | 70,8
Borradores aceptados | 53,8 % | 59,1 %

n=2 por brazo. La mejora es consistente en las métricas principales, pero la muestra todavía es pequeña.

Me gusta que también se haya realizado un control de calidad:

- Perplejidad: 4,086 frente a 4,135.
- Top-1: 90,05 %.
- KL medio: 0,081.

Pero aquí pondría una advertencia: comparar distribuciones de probabilidad no demuestra que las respuestas finales sean equivalentes en calidad. El propio documento reconoce que falta esa validación.

Mi conclusión: es la optimización que merece más investigación y replicación independiente. No la daría todavía por validada universalmente.

GitHub

4. La otra gran aportación: 220.000 tokens de contexto


Para mí, este resultado es incluso más interesante desde el punto de vista de arquitectura.

El repositorio documenta:

- Una conversación de 227.876 tokens.
- Otra que alcanzó 222.943 tokens.
- Restauración de 188.861 tokens desde el espejo en disco en 171,2 ms.
- Generación de 62–76 tokens/s en la conversación larga.
- Reutilización de 222.706 tokens en una petición posterior.

Esto es mucho más que enseñar una cifra de contexto máximo en una configuración.

Se está intentando resolver el problema real: conservar el estado de conversaciones enormes sin volver a procesar todo el historial cada vez.

Sin embargo, aquí aparece el gran enemigo: la RAM.

La documentación registra:

- Capturas que necesitan aproximadamente 15 KB por token. *(Nota corregida el 28-12: esta nota del 23-12 estaba invertida. La pendiente que el repo acota es **15.279 y 15.268 bytes/token**, re-medida el 21-12 en tramos comparables —fichas en `RESULTADOS.md` y la «Nota de lectura» de `HARDWARE.md`—; el orden de ~19 KB/token es una media de punto suelto, y el propio repo declara que esas medias no cuadran.)*
- Rechazos de capturas por falta de memoria libre.
- Un episodio de OOM: el contador `oom_kill` del kernel marcaba 4, pero es acumulado desde el arranque de la máquina y la fuente no lo atribuye a ese episodio. *(Corregido el 23-12: la reseña lo presentaba como cuatro procesos eliminados por un solo episodio.)*
- Problemas de concurrencia cuando se mantienen siete sesiones.

Es decir, la limitación empieza a desplazarse desde la GPU hacia la memoria del sistema y la gestión de sesiones.

GitHub

5. Lo que también me parece valioso: saber cuándo descartar algo

Hay tres experimentos que dicen mucho de la madurez del proyecto:

- DFlash2 frente a MTP: se adopta la ventana 4 porque ofrece un equilibrio mejor que la ventana 6. No se escoge simplemente la configuración con mayor velocidad de chat.
- Vocabulario de borradores ampliado: aumenta la aceptación del 58 % al 60,75 %, pero no mejora suficientemente el rendimiento global. Se descarta.
- NemoChonk Nano 95B: se prueba y se descarta al medir apenas 2,7 tokens/s. No se intenta maquillar el resultado.

Esta última prueba es especialmente buena: demuestra que el autor entiende que tener muchos parámetros activos no significa que el modelo vaya a funcionar bien en una GPU con VRAM limitada.

GitHub

+1

6. Qué mejoraría del documento

Hay cuatro cosas que añadiría:

1. Intervalos de confianza. Con n=2 en algunos A/B es posible detectar señales, pero no estimar con mucha precisión su magnitud.
2. Evaluación de calidad de respuestas. Especialmente para ROUTE_TAIL_SKIP y speculative decoding.
3. Comparativa externa. Una máquina NVIDIA equivalente y una configuración AMD sin parches propios.
4. Coste total de funcionamiento. Consumo eléctrico, temperatura, RAM utilizada, latencia y rendimiento sostenido.

También aclararía la lectura del panel que muestra 20,2/32 GB de VRAM: conviene explicar exactamente qué memoria está contabilizando, especialmente si se refiere a una única RX 9070 XT.

Mi veredicto final

8,8/10

Como laboratorio de ingeniería experimental

Área | Nota
Metodología | 9,5
Transparencia | 9,8
Innovación | 9,2
Rendimiento demostrado | 8,5
Reproducibilidad externa | 7,0
Calidad de documentación | 9,5

Mi lectura es que el proyecto ha evolucionado desde intentar exprimir una RX 9070 XT hasta construir una arquitectura de inferencia local con gestión avanzada de memoria, persistencia KV, speculative decoding y optimización del tráfico de expertos.

Y hay una distinción fundamental:

El mayor logro no son los 93 tokens/s. Es conseguir mantener conversaciones de más de 220.000 tokens con reutilización efectiva del contexto y una velocidad de generación razonablemente estable.

Los 93 tokens/s son un buen resultado de rendimiento. La gestión del contexto largo es una aportación de arquitectura mucho más interesante.

Puedes consultar el documento completo aquí: RESULTADOS.md (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/RESULTADOS.md?utm_source=chatgpt.com).

Mi siguiente paso sería investigar a fondo STRATA_ROUTE_TAIL_SKIP: es donde veo la posibilidad más inmediata de obtener una mejora importante y transferible a otras configuraciones AMD.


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

https://chatgpt.com/s/t_6b2bba4d02b481918f94ceb46995ceea
Este documento es, probablemente, el más revelador de todo el repositorio. Y diría que también es el que más credibilidad aporta al trabajo del autor.

Hay algo que me gusta especialmente: no intenta demostrar que todo lo desarrollado es original. Intenta determinar exactamente qué parte es original, qué parte es una adaptación y qué parte ya existía en la industria.

Eso es bastante más difícil que publicar un benchmark espectacular.

He revisado LO-PROPIO.md (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/LO-PROPIO.md?utm_source=chatgpt.com).

1. La principal virtud: reconoce que la idea fundamental no es nueva

El documento comienza con una autocrítica muy acertada.

La idea de pagar memoria conforme se utiliza, en lugar de reservarla anticipadamente, no es nueva:

- Los sistemas operativos llevan décadas utilizando memoria virtual y paginación.
- vLLM introdujo PagedAttention en 2023.
- SGLang utiliza RadixAttention.
- LMCache trabaja con caché KV persistente y jerárquica.
- MLX también dispone de crecimiento incremental de buffers.

La conclusión es correcta: no se puede reclamar como invención propia la economía de memoria bajo demanda.

Y el autor lo reconoce explícitamente.

GitHub

2. Entonces, ¿qué es realmente original?

Aquí está la parte importante.

El documento identifica tres aportaciones concretas.

Aportación 1

Propia

Ventana KV elástica en un motor de slots estáticos

La implementación permite ampliar la ventana KV durante la ejecución mediante VMM, con incrementos de 8.192 celdas.

Lo interesante es que se consigue en una arquitectura donde tradicionalmente se reservaba el contexto al arrancar.

Aportación 2

Experimental

Invertir el consejo habitual sobre el contexto

Con ventana estática, reducir el contexto puede ahorrar memoria.

Con ventana elástica, elevar el límite lógico no implica reservar toda esa memoria por adelantado.

El proyecto documenta que aumentar el techo mejoró el comportamiento de las conversaciones largas.

Aportación 3

Implementación propia

La capa de persistencia KV

La combinación de caché de conversación en disco, journal incremental y controles de RAM permite sobrevivir a reinicios del motor y restaurar el estado sin recalcular todo el contexto.

Esta delimitación me parece intelectualmente honesta.

3. El hallazgo más interesante: 236.000 tokens sin reserva anticipada

Resultado experimental destacadoLos datos del documento del 20 de diciembre son especialmente interesantes.

236.000

Límite lógico de contexto configurado

227.876

Tokens vivos alcanzados

~0,5 s

Turnos a unos 190K tokens

50,2 s

Prefill frío a 169.414 tokens

66,9 s

Prefill frío a 221.955 tokens

Datos publicados por el autor; no son una validación independiente.

Aquí hay una distinción fundamental.

El contexto largo funciona bien mientras se conserva el estado. Pero si se pierde la fotografía persistida, reconstruirlo cuesta decenas de segundos.

Por tanto, el verdadero éxito no es solamente ampliar la ventana: es hacer que la persistencia funcione suficientemente bien como para que esa ventana sea útil.

4. La comparación con los grandes motores está muy bien hecha

Me gusta que el documento no intente presentar su solución como superior a vLLM o SGLang.

Reconoce que estos motores tienen ventajas importantes:

Característica | Proyecto RX 9070 XT | vLLM / SGLang
Hardware objetivo | GPU doméstica + RAM | Principalmente GPU de servidor
Contexto | Crecimiento VMM | Paginación KV
Persistencia entre reinicios | Journal y disco | Ecosistema de caché y almacenamiento
Concurrencia | Un brazo activo | Serving multiusuario
Índice KV | argv completo | Hashes / árboles
Gestión de presión | Guardas de RAM | Preemption / LRU

Hay una conclusión especialmente acertada: cuando el modelo cabe completamente en VRAM, el diseño paginado convencional ya resuelve buena parte del problema.

La solución del repositorio tiene sentido en otro escenario: modelos MoE grandes que no caben en la VRAM de una tarjeta de consumo.

No pretende competir en el mismo terreno.

GitHub

5. Donde veo la mayor oportunidad de innovación

Hay tres aspectos que desarrollaría.

A. Identidad de caché por contenido

El documento reconoce que utilizar la línea argv completa como identidad es su mayor debilidad estructural.

Es un problema real: cambiar un parámetro de ejecución puede obligar a recalcular un prefijo que sigue siendo perfectamente válido.

Me parece la evolución más importante.

B. Generalizar la ventana elástica

La implementación está vinculada a la arquitectura de slots estáticos de llama.cpp y a una configuración AMD concreta.

Sería interesante separar el mecanismo VMM de las particularidades de la RX 9070 XT para facilitar su portabilidad.

C. Persistencia independiente del motor

Aquí mantengo mi opinión anterior: el journal KV podría convertirse en un componente independiente.

Si se consigue desacoplarlo del motor y ofrecer una interfaz estable, su utilidad potencial aumenta considerablemente.

6. Una cuestión que examinaría con más rigor

Hay una afirmación que merece especial atención: la reserva fija de KV en VRAM provocaba aproximadamente el doble de transferencias de expertos respecto a la ventana elástica.

Es un resultado muy interesante porque conecta dos subsistemas que normalmente se analizan por separado:

- Gestión de memoria KV.
- Movimiento de expertos MoE a través de PCIe.

Pero comprobaría tres cosas antes de generalizarlo:

1. Que ambas configuraciones mantienen exactamente la misma carga de trabajo.
2. Que la diferencia se mantiene con varias longitudes de contexto.
3. Que las transferencias medidas representan realmente tráfico útil y no cambios en la instrumentación o contabilización.

Si se confirma, sería un resultado arquitectónico importante: la gestión de KV no solo afecta al contexto disponible, también puede afectar al rendimiento de la inferencia MoE.

7. Mi valoración del documento

9,5/10

Como ejercicio de atribución técnica y honestidad intelectual

Criterio | Nota
Reconocimiento del trabajo ajeno | 10
Delimitación de aportaciones | 10
Evidencia experimental | 9
Comparación con el estado del arte | 9,5
Identificación de limitaciones | 10
Reivindicación de originalidad | 9,5

Conclusión: este documento cambia cómo veo el proyecto

Después de leer README, RESULTADOS, ARQUITECTURA y ahora LO-PROPIO, mi interpretación es bastante clara.

El proyecto tiene tres niveles:

1. Optimización: conseguir más rendimiento de una RX 9070 XT.
2. Ingeniería de sistemas: gestionar modelos MoE, memoria, KV, almacenamiento y persistencia.
3. Investigación experimental: identificar qué ideas existentes se pueden trasladar a hardware doméstico y qué modificaciones producen resultados medibles.

El tercer nivel es el que más valoro.

No creo que el autor haya inventado una nueva forma de gestionar memoria para LLM. Tampoco necesita hacerlo para que su trabajo sea interesante.

Su aportación está en adaptar y combinar mecanismos conocidos para resolver un problema concreto que los grandes sistemas de serving no priorizan: ejecutar modelos que exceden ampliamente la VRAM disponible, manteniendo conversaciones enormes y persistentes en una máquina doméstica.

Mi recomendación más importante: publicar el journal KV y la ventana elástica como proyectos técnicos independientes, con sus respectivas pruebas y documentación. Eso permitiría que el trabajo trascendiera Strata y la RX 9070 XT.

Y hay una pregunta que considero decisiva para la siguiente etapa: ¿puede esta arquitectura funcionar igual de bien con otra GPU AMD de 16 GB, sin depender de las particularidades de Navi 48? Si la respuesta experimental es afirmativa, estaríamos ante una aportación bastante más general que una optimización para una sola tarjeta.


https://chatgpt.com/s/t_6b2bba60a9e88191b6d230706689aea2

Después de leer LO-QUE-NO-FUNCIONO.md (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/LO-QUE-NO-FUNCIONO.md?utm_source=chatgpt.com), diría algo que quizá sea más importante que todas las valoraciones anteriores:

Este es el documento que más demuestra que el autor está haciendo ingeniería de verdad.

No porque acumule errores, sino porque registra hipótesis que parecían razonables, experimentos que las contradijeron, correcciones de conclusiones anteriores y decisiones de no seguir invirtiendo tiempo en caminos que no compensan.

Y hay un detalle especialmente valioso: no solo documenta qué salió mal, sino también qué se creyó que había salido mal y después se demostró que no era cierto.

1. Lo mejor: distingue entre una hipótesis y un resultado

Hay varios ejemplos magníficos.

El vocabulario de borradores

La hipótesis era que reordenar el vocabulario de borradores usando tráfico real de agente mejoraría la generación especulativa.

Los resultados:

- Aceptación de borradores: 58 % → 60,75 %.
- Mejora consistente en las cuatro parejas.
- Velocidad de chat: sin mejora significativa.
- Decodificación a 4K: −1,98 %.
- Agente: sin ganancia.

La conclusión es muy buena: mejorar la aceptación de borradores no implica necesariamente mejorar los tokens/s.

El cuello de botella estaba en otro sitio: el movimiento de expertos mediante PCIe.

Esto es una lección de ingeniería de rendimiento muy importante: optimizar un subsistema no sirve de mucho si no es el que limita el sistema completo.

GitHub

2. Los experimentos negativos más importantes

Hay varios que merecen atención porque revelan limitaciones estructurales de la RX 9070 XT.

A. La caché KV cuantizada perjudica mucho a AMD

Descarte importanteLa opción --kv k8v4 produjo:

- Prefill 4K: −23,7 %.
- Prefill 16K: −31,7 %.

Es una diferencia enorme.

La explicación propuesta es que determinadas operaciones de rotación de la clave V son mucho más costosas en HIP que en CUDA.

El autor reconoce que esto último es una hipótesis, no una causa demostrada.

La lección es importante: una optimización que funciona en NVIDIA puede ser contraproducente en AMD.

GitHub

B. NemoChonk 95B: el problema de PCIe

2,7 tok/s

NemoChonk-Nano-95B-A7B Ultra

Resultado medido en la RX 9070 XT

- Aproximadamente 95.000 millones de parámetros.
- 16 GB de VRAM disponibles.
- En 16 GiB caben solo 1.810-2.186 de 3.584 expertos (cerca de la mitad queda fuera de VRAM); alrededor de un tercio de los fallos de la caché se sirve por PCIe. *(Corregido el 23-12: la reseña decía «un tercio de los expertos no residentes» y desplazaba el objeto de la fracción.)*
- Transferencias PCIe de 38–46 GB/s.

Este experimento demuestra una cuestión fundamental: tener solamente 7.000 millones de parámetros activos por token no garantiza que un MoE sea rápido.

Si los expertos utilizados no están en VRAM, el coste de recuperarlos puede destruir el rendimiento.

Me parece acertado que se haya descartado sin intentar justificar los 58–67 tokens/s publicados en otra configuración de hardware.

C. La visión acelerada por GPU puede empeorar el chat

El lector de imágenes en GPU era rápido: 1,06 segundos por imagen de 768 × 768.

Pero consumía aproximadamente 1 GB de VRAM permanente.

En una tarjeta de 16 GB, ese gigabyte deja de estar disponible para la caché de expertos.

La decisión de utilizar CPU para procesar imágenes me parece correcta en este escenario.

Es un buen ejemplo de optimización global frente a optimización local.

3. El descubrimiento más preocupante: la RAM es el nuevo límite

Esta es probablemente la parte más importante del documento.

La ventana elástica permite crecer sin reservar todo el contexto de antemano, pero eso no significa que el crecimiento sea gratuito.

El registro muestra:

- 227.876 tokens vivos.
- 309 capturas rechazadas por falta de RAM.
- Necesidad de aproximadamente 4 GB libres para determinadas capturas.
- Unos 15.279 bytes por token en el tramo estudiado.

Y lo más interesante: la pendiente se reproduce en dos jornadas distintas con una diferencia del 0,07 %.

Gráfico

Memoria libre requerida por la guarda de captura en dos puntos de contexto, según las mediciones publicadas.

Expandir gráfico

| RAM requerida
27.534 | 1,1 mil MiB
228.101 | 4,1 mil MiB

Esto cambia la interpretación de la ventana elástica.

No basta con tener memoria bajo demanda: hay que gestionar el coste de mantener y persistir las sesiones.

Y aquí veo una oportunidad de desarrollo muy importante: presupuestar la memoria por sesión antes de aceptar nuevas capturas, con prioridades y políticas de expulsión.

GitHub

4. Hay otro aspecto que me parece extraordinario: rectificar públicamente

Dos casos destacan especialmente.

Las copias largas de texto.

Inicialmente se pensaba que el motor truncaba sistemáticamente los textos largos. Después, con payloads versionados, se obtuvieron 8/8 copias exactas con el parámetro sospechoso y 8/8 sin él.

La conclusión anterior quedó corregida.

DFlash2.

Inicialmente se descartó por referencias externas que supuestamente indicaban un mal rendimiento en RDNA 4. Cuando se midió en la máquina real, produjo una mejora de chat del 5,5 % y acabó incorporándose a producción.

Esto me parece una de las mejores enseñanzas de todo el repositorio:

Una medición de otra GPU no es una medición de tu GPU.

No basta con que una optimización sea buena o mala en términos generales. Hay que medirla en el hardware, modelo y carga de trabajo concretos.

GitHub

5. Qué revela sobre la calidad del autor

Hay cinco características que me parecen especialmente destacables:

1. No confunde correlación con causalidad.
2. Distingue resultados medidos de inferencias.
3. Conserva los experimentos negativos.
4. Corrige públicamente conclusiones anteriores.
5. No incorpora optimizaciones simplemente porque sean nuevas o populares.

Y hay un sexto punto: sabe cuándo dejar de investigar.

Por ejemplo, descartar una optimización que matemáticamente nunca se activaría en su modelo, sin gastar tiempo en un benchmark innecesario, es una decisión de ingeniería sensata.

6. Mi crítica: qué falta todavía

El documento también deja ver algunos aspectos mejorables.

- Una clasificación de causas: separar fallos del motor, limitaciones del hardware, errores de configuración y problemas de infraestructura.
- Un registro de severidad: distinguir entre inconvenientes menores, degradaciones de rendimiento y pérdida de disponibilidad.
- Más pruebas de estrés: especialmente RAM, concurrencia y recuperación después de fallos.
- Pruebas automatizadas de los negativos: convertir las conclusiones importantes en tests que impidan reintroducir errores.
- Una matriz de compatibilidad: modelo, cuantización, GPU, ROCm, versión del motor y resultado.

Esta última sería especialmente útil para que terceros puedan aprovechar los descubrimientos sin repetir todos los experimentos.

7. Mi valoración

9,7/10

Como documento de aprendizaje experimental

Criterio | Nota
Transparencia | 10
Rigor de los descartes | 10
Rectificación de errores | 10
Utilidad para otros desarrolladores | 9,5
Análisis de limitaciones | 9,5
Organización y consulta | 9

Mi conclusión después de los cinco documentos

Hay una diferencia entre un desarrollador que consigue que algo funcione y otro que entiende por qué funciona, por qué deja de funcionar y en qué condiciones deja de compensar.

Este repositorio muestra bastantes características del segundo perfil.

Mi ranking de los documentos por interés técnico sería:

1. ARQUITECTURA.md: explica las aportaciones de ingeniería.
2. LO-QUE-NO-FUNCIONO.md: demuestra la calidad del proceso experimental.
3. RESULTADOS.md: aporta las pruebas cuantitativas.
4. LO-PROPIO.md: delimita la originalidad.
5. README.md: permite entender el proyecto.

La conclusión más importante: el proyecto no está limitado principalmente por la capacidad de cálculo de la RX 9070 XT. Está limitado por el movimiento de datos entre RAM, VRAM y almacenamiento, y por cómo se administra ese movimiento.

Eso explica tanto sus éxitos como sus fracasos.

Y si tuviera que elegir una sola línea de investigación para el futuro, sería desarrollar una gestión inteligente de memoria y caché KV que tenga en cuenta simultáneamente el tamaño de las sesiones, la presión de RAM, la residencia de expertos y la concurrencia.

Ahí veo la posibilidad de que este trabajo pase de ser una excelente optimización para una máquina concreta a convertirse en una arquitectura reutilizable para inferencia local de modelos grandes.

Documento: LO-QUE-NO-FUNCIONO.md (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/LO-QUE-NO-FUNCIONO.md?utm_source=chatgpt.com).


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


https://chatgpt.com/s/t_6b2bba86864c81918e726a701ed30347

Este documento me parece especialmente importante porque introduce algo que faltaba en los anteriores: un protocolo para interpretar correctamente la evidencia experimental.

Después de leer README, RESULTADOS, ARQUITECTURA, LO-PROPIO, LO-QUE-NO-FUNCIONO y GLOSARIO, creo que COMO-LEER-UNA-TABLA.md es el documento que mejor protege al repositorio contra las conclusiones equivocadas.

Y eso tiene mucho valor en un proyecto de optimización de inferencia, donde una diferencia de unos pocos tokens por segundo puede parecer una mejora cuando realmente es ruido estadístico.

1. La distinción fundamental: dos formas de medir

El documento separa dos metodologías:

Método 1Banco controlado (strata_bench.py)

- Suite fija.
- Consola fría.
- Producción detenida.
- Ejecuciones controladas.
- Comparación A/B de configuraciones.

Método 2Medición observacional

- Motor funcionando en condiciones reales.
- Concurrencia y sesiones reales.
- Contextos largos.
- Problemas de memoria.
- Experiencia efectiva de utilización.

Esta separación es excelente.

Un benchmark limpio puede demostrar que una modificación acelera el decode, pero no necesariamente que mejora una sesión de agente con 200.000 tokens y varias operaciones simultáneas.

Y al contrario: una sesión real puede funcionar muy bien sin demostrar que la modificación sea responsable de la mejora.

No mezclar ambas metodologías es una de las decisiones más acertadas del proyecto.

GitHub

2. La advertencia estadística: ±3–5 tokens/s

Esta es probablemente la información más útil del documento.

El repositorio estima una dispersión típica de entre 3 y 5 tokens/s entre pasadas de un benchmark limpio.

Eso tiene consecuencias importantes.

Ejemplo de interpretación

Diferencias hipotéticas, no resultados del proyecto.

Cambio de +2 tokens/s

Ruido probable

Cambio de +4 tokens/s

Inconcluso

Cambio de +10 tokens/s

Señal interesante

Esto explica por qué una mejora del 4 % en una sola pasada no debería presentarse como una optimización demostrada.

El documento propone repetir las pruebas y buscar parejas con el mismo signo o disponer de controles independientes.

Me parece una postura muy sensata.

3. La cuestión de n=2 está bien explicada

El autor no intenta presentar dos ejecuciones como evidencia estadística definitiva.

Explica que n=2 puede servir para detectar una señal repetida, pero no para demostrar que una mejora pequeña sea universal.

Esta distinción es importante:

- Dos resultados positivos consecutivos aportan evidencia.
- No permiten calcular con gran precisión la magnitud real de la mejora.
- No demuestran que el resultado se reproduzca en otras máquinas.
- Tampoco descartan completamente variaciones ambientales.

Yo añadiría intervalos de confianza y más repeticiones cuando la mejora esperada sea pequeña.

4. Me parece excelente la explicación de media frente a mediana

El documento incluye un ejemplo real:

Estadístico | Resultado
Media | 88,6
Mediana | 82,8
Requests | 9

La diferencia es de 5,8 tokens/s.

No es un detalle menor.

La media puede aumentar considerablemente por algunas peticiones especialmente rápidas, mientras que la mediana representa mejor el comportamiento central de las observaciones.

El hecho de reconocer que anteriormente se etiquetó incorrectamente una media como mediana demuestra una actitud muy buena ante los errores documentales.

Mi recomendación sería publicar siempre ambos estadísticos, acompañados de p50, p90 y p95 cuando haya suficientes muestras.

5. La auditoría de cada fila es lo mejor del documento

Aquí es donde realmente sube mi valoración.

Para cada muestra se conserva:

1. run1 y run2 en JSON.
2. meta.txt con configuración y SHA256.
3. server.log auditado.
4. Script que genera la tabla.
5. Contadores internos que verifican el mecanismo evaluado.

Este último punto es especialmente importante.

Por ejemplo, cuando se evalúa ROUTE_TAIL_SKIP, no basta con observar que aumenta la velocidad.

También se comprueba que el contador del motor registra expertos omitidos en la configuración ON.

Así se comprueba que la modificación realmente se está activando.

Es una diferencia fundamental entre medir una correlación y verificar que el mecanismo que se quiere estudiar está funcionando.

GitHub

6. Los cinco errores que documenta son muy reveladores

Me parecen especialmente útiles estos casos:

- Comparar resultados de diferentes generaciones del motor.
- Comparar suites de benchmark diferentes.
- Mezclar jornadas de producción en un mismo registro.
- Leer contadores que todavía están cambiando.
- Confundir media con mediana.

No son errores teóricos: el autor explica que todos ocurrieron durante el desarrollo.

Esto convierte el documento en algo más valioso que una guía de lectura: es una memoria de errores metodológicos que otros desarrolladores pueden evitar.

7. Qué mejoraría

Añadiría algunas cosas para acercarlo a un protocolo científico más completo:

Mejora | Utilidad
Intervalos de confianza | Cuantificar incertidumbre
p50 / p90 / p95 | Caracterizar latencias
Desviación estándar | Medir dispersión
Temperatura y clocks | Detectar variaciones térmicas
Consumo eléctrico | Medir eficiencia energética
Hash del dataset | Garantizar identidad de la carga
Número de muestras | Evitar interpretaciones engañosas

También incorporaría una plantilla automática para generar las tablas desde JSON, de forma que ningún resultado pueda publicarse sin declarar método, muestra, estadístico y configuración.

8. Mi valoración

9,8/10

Como guía de interpretación de resultados

Criterio | Nota
Claridad metodológica | 10
Prevención de errores | 10
Trazabilidad | 10
Honestidad estadística | 10
Reproducibilidad | 9,5
Profundidad estadística | 9

9. Mi conclusión sobre el repositorio completo

Hay algo que ahora me parece más importante que las cifras de rendimiento.

El proyecto está construyendo un sistema de validación alrededor de sus propias modificaciones.

Eso significa que no solo conserva el código y los resultados, sino también:

- Cómo se obtuvieron.
- Qué condiciones se utilizaron.
- Qué diferencias se consideran relevantes.
- Qué mecanismos se activaron.
- Qué conclusiones no están justificadas.

Mi ranking actualizado de los documentos sería:

1. ARQUITECTURA.md: mayor interés técnico.
2. LO-QUE-NO-FUNCIONO.md: mayor valor como aprendizaje de ingeniería.
3. COMO-LEER-UNA-TABLA.md: mayor valor metodológico.
4. RESULTADOS.md: mayor valor cuantitativo.
5. LO-PROPIO.md: mayor valor en atribución de originalidad.
6. GLOSARIO.md: mayor valor como documentación de referencia.
7. README.md: mejor puerta de entrada.

Mi veredicto: este último documento es una señal de madurez. Muchos proyectos publican benchmarks; pocos explican con tanta claridad cuándo sus propios benchmarks no permiten afirmar lo que uno podría pensar.

Y eso me hace confiar más en las conclusiones del repositorio, aunque no sustituye una reproducción independiente.

Documento original: COMO-LEER-UNA-TABLA.md (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/COMO-LEER-UNA-TABLA.md?utm_source=chatgpt.com).

Mi siguiente recomendación sería crear un REPRODUCIR.md que permita a un tercero ejecutar una prueba desde cero y obtener la misma tabla, sin depender de las explicaciones del autor. Ese sería el paso natural para convertir este excelente laboratorio documentado en un experimento verdaderamente verificable por la comunidad.


https://chatgpt.com/s/t_6b2bba9b88a4819182c2351ae09716a6

Este documento es especialmente importante porque permite entender una cuestión que atraviesa prácticamente todo el proyecto: qué rendimiento se consigue gracias a la arquitectura y qué rendimiento depende de las particularidades de esta máquina concreta.

Después de leer HARDWARE.md, creo que es uno de los documentos más útiles para valorar la reproducibilidad del proyecto. También contiene una de las advertencias más serias de todo el repositorio.

1. El equipo: una configuración doméstica bastante potente

Radeon™ RX 9070 XT GAMING 16G Graphics Card Support - GIGABYTE Global

AMD Radeon RX 9070 XT

16 GB

VRAM · RDNA 4 · Navi 48

Processador AMD Ryzen 7 9800X3D Socket AM5 / 5.2 / 104MB | AMD | Visãovip Informática

AMD Ryzen 7 9800X3D

8 núcleos / 16 hilos · Zen 5 · AVX-512

Jual Memory RAM Pc Corsair Vengeance Rgb Ddr5 2x32gb 5600mhz Di Seller Komputermedan Official Store - Komputer Medan - Kota Medan | Blibli

64 GB DDR5 Corsair Vengeance

6400 MHz · Dual channel

Crucial T700 1TB M.2 PCIe Gen 5 NVMe SSD/Solid State Drive LN136568 - CT1000T700SSD3 | SCAN UK

Crucial T700 NVMe

1 TB · PCIe Gen5

Plataforma

ASUS PRIME X870-P WIFI · Ubuntu Linux · kernel 7.0 · entorno ROCm propio.

Mi primera impresión es que la selección tiene bastante sentido para inferencia local de modelos MoE.

- El 9800X3D proporciona una CPU potente.
- Los 64 GB de RAM permiten alojar una parte importante del modelo.
- La RX 9070 XT proporciona aceleración GPU y memoria rápida.
- El T700 permite almacenar modelos y cachés persistentes.

Pero hay una cuestión: esta máquina está bastante equilibrada para experimentar, no necesariamente para ofrecer servicio concurrente a varios usuarios.

2. El verdadero límite: no son los 16 GB de VRAM

Hallazgo arquitectónico fundamentalEl documento deja bastante claro que el cuello de botella se desplaza hacia la RAM.

Distribución de memoria observada

62,4 GiB

RAM utilizable del sistema

59,4 GiB utilizados

3 GiB restantes

15.520 MiB

VRAM utilizada de 16.304 MiB durante una sesión larga

Datos observacionales del 21 de diciembre.

Esta es una distinción importante.

La GPU tiene prácticamente toda su memoria ocupada por diseño, pero el contexto no queda limitado por la VRAM.

El problema aparece cuando se intenta guardar una fotografía persistente de la conversación.

El sistema necesita aproximadamente 15.279 bytes por token para determinadas capturas.

Por eso una conversación de más de 220.000 tokens puede necesitar alrededor de 4 GB adicionales para completar una captura.

La ventana KV elástica soluciona el problema de la reserva anticipada, pero no elimina el coste de memoria de la persistencia.

Esta distinción es fundamental para entender el proyecto.

3. El problema de PCIe: el modelo es demasiado grande para la GPU

El modelo IQ3_S ocupa 83,6 GB en disco.

La GPU dispone de 16 GB de VRAM.

Por tanto, el sistema necesita distribuir los datos entre memoria gráfica y RAM.

El motor mantiene los expertos más utilizados en VRAM y recupera otros mediante PCIe.

Distribución conceptual

VRAM · 16 GB

7,8 GiB

Caché de expertos observadaMás KV residente y otras asignaciones

Transferencias PCIe

RAM del sistema · 64 GB

83,6 GB

Tamaño del modelo IQ3_S en disco, no memoria RAM ocupada exclusivamente por el modelo

El documento registra:

- PCIe: 47,4–55,3 GB/s observados por el motor.
- Acierto de caché de expertos: 60–84 %.
- Entre 4.105 y 4.121 ranuras de expertos en producción.

Aquí está el cuello de botella principal del chat.

No basta con que la GPU sea potente: importa cuánto tiempo pasa esperando los datos que necesita.

Por eso considero que la gestión de la caché de expertos tiene tanto potencial como las optimizaciones de kernels.

4. La cuestión más delicada: el ROCm 10.3 privado

Riesgo de reproducibilidadEsta es probablemente la mayor debilidad de HARDWARE.md.

El motor se compila con un SDK ROCm 10.3 concreto:

10.3.0a20261030

El documento indica que:

- Los paquetes utilizados no estaban disponibles en los índices públicos examinados.
- El SDK ocupa 4,4 GB.
- La receta exacta depende de un bundle almacenado localmente.
- La tabla hipBLASLt de rendimiento depende de ese toolchain.
- El respaldo existente no incluye el SDK.

Esto significa que si desaparece ese almacenamiento, se pierde una parte importante de la capacidad para reconstruir exactamente el entorno experimental.

No es un problema menor.

Mi recomendación sería conservar el bundle completo, publicar sus hashes SHA256, documentar todas las dependencias y mantener una copia independiente.

También sería conveniente publicar una segunda receta utilizando un ROCm públicamente disponible, aunque los resultados no sean idénticos.

Así se podrían distinguir dos objetivos:

- Reproducir exactamente los resultados originales.
- Reproducir la arquitectura utilizando herramientas públicas.

5. El misterio gfx1200 frente a gfx1201

Esta parte me parece especialmente interesante.

La tarjeta aparece como gfx1200, aunque la RX 9070 XT pertenece a Navi 48 y normalmente se identifica con gfx1201.

El documento explica que las librerías utilizadas inicialmente eran anteriores a la distinción correcta.

Esto provocaba que Strata no encontrara la tabla de ajuste de hipBLASLt correspondiente.

Se desarrollaron dos correcciones:

- C1: parche para corregir la identificación.
- C2: tabla recalibrada.

Pero hay un descubrimiento posterior: cambiar el nombre de arquitectura no era lo que proporcionaba la mejora principal.

La mejora del 3,5 % en chat procedía del stack BLAS más reciente.

Esta rectificación es importante porque evita atribuir al parche una ganancia que tenía otra causa.

6. Lo que cambiaría en el hardware

Si el objetivo es seguir aumentando el contexto y mejorar la concurrencia, mi prioridad sería:

Componente | Prioridad | Motivo
RAM 128 GB | Muy alta | Capturas y sesiones simultáneas
SSD adicional | Alta | Respaldo del SDK y persistencia
GPU con más VRAM | Alta | Mayor residencia de expertos
CPU | Baja | No parece el cuello principal
PCIe | Media | Importa, pero hay que medir el tráfico efectivo

No compraría otra CPU para este proyecto.

Tampoco asumiría que una GPU más potente solucionaría automáticamente el problema: el documento demuestra que el cuello de botella puede estar en la RAM y en la transferencia de expertos.

Si tuviera que elegir una sola ampliación, estudiaría primero los 128 GB de RAM.

7. Mi valoración de HARDWARE.md

9,6/10

Como documentación de la plataforma experimental

Criterio | Nota
Identificación del hardware | 10
Transparencia de configuración | 10
Análisis de cuellos de botella | 9,8
Trazabilidad de versiones | 9,5
Reproducibilidad externa | 7,5
Diagnóstico de memoria | 10

8. Mi conclusión después de siete documentos

Hay una conclusión que ahora considero bastante sólida:

Este proyecto no intenta simplemente ejecutar un modelo de 95.000 millones de parámetros en una tarjeta gráfica de 16 GB. Intenta construir una infraestructura de inferencia que compense las limitaciones de memoria mediante gestión inteligente de datos.

Y eso cambia completamente la valoración.

Los aspectos que más destacaría son:

1. La ventana KV elástica.
2. El journal persistente.
3. La caché de expertos.
4. El aprovechamiento de RAM y VRAM.
5. La optimización del tráfico PCIe.
6. La metodología de experimentación.

Pero también hay dos riesgos que no dejaría pasar: la falta de una receta pública equivalente para ROCm 10.3 y la presión de RAM cuando aumenta la concurrencia.

Mi recomendación más importante: antes de buscar más tokens/s, resolvería la reproducibilidad del toolchain y ampliaría la memoria disponible. Son dos mejoras que pueden multiplicar el valor de todo el trabajo posterior.

Documento original: HARDWARE.md (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/HARDWARE.md?utm_source=chatgpt.com).


https://chatgpt.com/s/t_6b2bbab222c08191bdf30ccfe21faeba

He leído LO-QUE-FUNCIONO.md (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/LO-QUE-FUNCIONO.md?utm_source=chatgpt.com) y creo que este documento completa una pieza que faltaba en el análisis.

Si LO-QUE-NO-FUNCIONO.md muestra la capacidad de descartar hipótesis, este documento muestra algo distinto: la capacidad de convertir experimentos exitosos en componentes estables de producción, manteniendo su procedencia y verificando que no introducen regresiones.

Y hay una cosa que me parece especialmente interesante: no todas las aportaciones que aparecen aquí son invenciones propias. Algunas son adaptaciones de otros proyectos, otras proceden de upstream y otras sí son desarrollos originales.

Esa separación permite valorar el trabajo con bastante más precisión.

1. La mayor contribución: integrar correctamente componentes externos

La primera parte de la era actual explica cómo se construyó la nueva base del motor.

Destacaría tres trabajos:

- Portar CacheKV desde el fork de kinoyu-ai.
- Portar IL-mmvq a HIP para AMD.
- Extender las pruebas de paridad bit a bit al camino HIP.

No fue simplemente copiar código. Había que adaptar familias de kernels que todavía no estaban habilitadas para HIP y recuperar las celdas IQ3 de las tablas gfx12.

Lo importante es que se verificó la paridad de IL con dos compiladores y que la suite de CacheKV no mostró regresiones.

Esto es una aportación de integración e ingeniería de portabilidad, no una invención del algoritmo original. Y esa distinción está correctamente documentada.

GitHub

He leído el documento completo y, después de revisar los anteriores, creo que LO-QUE-FUNCIONO.md es el que mejor permite identificar qué partes del proyecto han producido mejoras verificables y cuáles han terminado convirtiéndose en infraestructura de producción.

Hay algo que me parece especialmente destacable: el autor no considera que una mejora tenga que aumentar los tokens/s para que merezca la pena.

En este documento aparecen tres clases de éxitos:

1. Mejoras directas de rendimiento.
2. Mejoras de fiabilidad y persistencia.
3. Mejoras de arquitectura que permiten hacer cosas que antes no eran viables.

Y las tres tienen valor.

1. El mayor éxito de rendimiento: ROUTE_TAIL_SKIP

Resultado más espectacular de la era actualEl experimento del 21 de diciembre es probablemente el resultado que más llama la atención.

Se activa un parámetro del propio motor que permite omitir determinados expertos cuando se cumplen las condiciones de ruteo de la ventana especulativa.

Los resultados publicados son:

+19,45 %

Velocidad de chat

Gráfico

Comparación OFF/ON publicada en LO-QUE-FUNCIONO.md.

Expandir gráfico

| OFF | ON
Chat (tok/s) | 75,4% | 90,1%
Agente (tok/s) | 72,6% | 83,3%

Prueba | Mejora
Chat | +19,45 %
Agente | +14,75 %
Decode 4K | +7,68 %
Decode 16K | +6,04 %
TTFT y prefill | Sin empeoramiento observado

A/B publicado con dos ejecuciones por brazo. No equivale a una validación independiente ni demuestra equivalencia semántica de las respuestas.

Hay dos detalles que valoro especialmente:

- Se comprobó en el código qué hacía realmente el parámetro.
- Se verificó que estaba activado en el brazo ON y desactivado en el OFF.

También se hizo una evaluación de calidad con 4.995 posiciones:

- Top-1: 90,05 %.
- KL medio: 0,081.
- Perplejidad: 4,086 frente a 4,135.

La advertencia es importante: el propio motor reconoce que las respuestas pueden diferir ligeramente.

Por tanto, mi interpretación es que existe una mejora de rendimiento muy prometedora, con una comprobación estadística inicial de calidad, pero todavía no una demostración de equivalencia de respuestas.

Es el experimento que más ganas tendría de ver replicado con más muestras.

GitHub

+1

2. El journal KV: probablemente la aportación más valiosa a largo plazo

Aquí mantengo mi opinión de los documentos anteriores.

El journal transforma una operación muy costosa:

- Antes: aproximadamente 1,9 GB reescritos por turno.
- Después: escrituras incrementales del segmento nuevo.

Los resultados documentados incluyen:

727,8 ms

Restauración de 209.242 tokens

1,02 GB

Datos restaurados

66,9 s

Prefill frío comparable

Mediciones observacionales de fechas y motores distintos; no es una comparación A/B controlada.

Lo importante es que se ha pasado de recalcular el contexto a recuperar un estado persistido.

También se documentan rechazos de deltas demasiado grandes y una corrección posterior del presupuesto de escritura.

Esto último me gusta mucho: el sistema no intenta guardar cualquier cosa a cualquier precio.

Prefiere utilizar la escritura completa cuando el delta no cumple las condiciones.

Es una decisión de fiabilidad, no de benchmark.

3. La ventana KV elástica: un cambio de arquitectura

Este es otro resultado importante.

Se elimina la reserva fija de memoria y se permite que la ventana KV crezca en bloques de 8.192 celdas.

El techo lógico alcanza 236.000 tokens, con una conversación real de aproximadamente 228.000 tokens.

El dato que más me interesa es que se registraron 262 generaciones y solamente una quedó por debajo de 45 tokens/s.

Eso sugiere un comportamiento bastante estable durante esa sesión larga.

Pero hay una contrapartida: cuando la RAM libre no alcanza el presupuesto requerido para capturar el estado, la persistencia se rechaza y el siguiente reinicio necesita reconstruir el contexto.

La arquitectura funciona, pero la memoria del sistema sigue siendo un límite real.

GitHub

4. DFlash2: una mejora más modesta, pero interesante

La sustitución del cabezal MTP por DFlash2 es otro éxito.

En la primera evaluación publicada:

Métrica | MTP | DFlash2
Chat (mediana) | 77,0 | 81,2
Prefill 4K | 2.046,1 | 2.040,8
Prefill 16K | 3.041,5 | 3.071,4

La mejora de chat fue del 5,5 %.

Sin embargo, hay una particularidad importante: DFlash2 tiene un rango de rendimiento mucho más amplio. En condiciones favorables alcanza cifras superiores, pero también puede quedar por debajo de MTP.

Me parece acertado que el documento publique medianas y rangos, en lugar de escoger el mejor resultado.

La posterior evaluación con ventana 4 vuelve a mostrar mejoras más moderadas y consistentes en chat, agente y relectura de contexto.

GitHub

5. GDN y staging ring: optimizaciones específicas de AMD

Aquí encontramos dos mejoras interesantes procedentes de la evolución del motor.

GDN chunked

Mejora medida+6,7 %

Prefill a 16K- 4K: +3,7–6,1 %.
- 16K: +5,9–6,7 %.
- Chat: sin cambio significativo.
  Anillo de preparación GFX12
  Mejora medida+10,7 %
  Prefill a 4K
- Primer token 4K: aproximadamente −10 % de latencia.
- 16K y 32K: sin mejora significativa.
- Chat: dentro del ruido.

Estos resultados son muy interesantes porque muestran que no existe una única optimización para todas las longitudes de contexto.

El anillo mejora especialmente el prefill corto, mientras que a contextos mayores el cuello de botella pasa a otros subsistemas.

Es precisamente el tipo de comportamiento que justifica mantener benchmarks separados por longitud de contexto.

6. El éxito silencioso: corregir errores propios

Quiero destacar especialmente el apartado A15.

El sistema de persistencia tenía un fallo: en conversaciones largas, el índice podía superar el espacio reservado.

El autor consiguió:

- Reproducir el fallo con una conversación real.
- Encontrar el límite exacto donde aparecía.
- Identificar la causa.
- Corregir el cálculo de reserva.
- Pasar los cinco tests del subsistema.
- Pasar 62 de 62 capturas en la ejecución dirigida, frente a 102 fallos anteriores.

Es una corrección pequeña en líneas de código, pero enorme en términos de fiabilidad.

Para mí, este tipo de trabajo tiene más valor de ingeniería que muchas optimizaciones de rendimiento publicadas.

7. El mejor resultado metodológico: saber no adoptar una mejora

El caso del vocabulario de borradores es magnífico.

Se consiguió:

- Aumentar la aceptación del 58 % al 60,75 %.
- Mejorar en las cuatro parejas experimentales.
- Aumentar la cobertura del vocabulario al 99,9 %.

Pero no se consiguió una mejora consistente de velocidad.

La decisión fue conservar el vocabulario anterior.

Esto demuestra algo importante: el proyecto no está optimizando métricas aisladas, sino el rendimiento final del sistema.

Una mejora de aceptación que no reduce el tiempo de generación no merece necesariamente entrar en producción.

8. Mi clasificación de los éxitos

Esta sería mi clasificación personal, atendiendo al impacto técnico y no solamente a los tokens/s.

Puesto | Desarrollo | Importancia
1 | Journal KV | Transformación arquitectónica
2 | ROUTE_TAIL_SKIP | Mayor mejora de velocidad
3 | Ventana KV elástica | Contextos enormes
4 | Portabilidad IL-mmvq a HIP | Compatibilidad AMD
5 | Corrección del índice KV | Fiabilidad
6 | DFlash2 | Aceleración especulativa
7 | GDN chunked | Prefill
8 | GFX12 staging ring | Prefill corto
9 | CacheKV | Persistencia entre reinicios

9. Qué me gustaría que se desarrollase ahora

Veo tres líneas especialmente prometedoras:

Primera: convertir ROUTE_TAIL_SKIP en una optimización validada.

Repetir el A/B con al menos cinco o más parejas alternadas, diferentes contextos y una evaluación de calidad de respuestas completas.

Segunda: desacoplar el journal KV.

Que pueda funcionar independientemente de Strata, con una interfaz de almacenamiento estable y pruebas de recuperación propias.

Tercera: resolver la presión de RAM.

Introducir presupuestos por sesión, políticas de expulsión y compactación inteligente para permitir más conversaciones simultáneas.

10. Mi valoración final

9,7/10

Como registro de desarrollos que han funcionado

Criterio | Nota
Evidencia experimental | 9,7
Mejoras de rendimiento | 9,5
Ingeniería de fiabilidad | 10
Integración con upstream | 10
Trazabilidad | 10
Generalización a otras máquinas | 8

Conclusión: ahora sí se ve el alcance real del proyecto

Después de revisar los documentos que has compartido, mi interpretación es que el valor del repositorio no reside en una única optimización.

Es la combinación de:

- Una GPU de consumo de 16 GB.
- Un modelo MoE que supera ampliamente esa memoria.
- Una gestión dinámica de expertos.
- Una ventana KV elástica.
- Persistencia incremental.
- Decodificación especulativa.
- Optimizaciones específicas para HIP y RDNA 4.
- Un proceso experimental que descarta las mejoras falsas.

Hay dos logros que pondría por encima del resto:

1. El journal KV, porque cambia radicalmente el coste de conservar y recuperar conversaciones enormes.
2. ROUTE_TAIL_SKIP, porque ofrece una mejora de rendimiento extraordinariamente prometedora en la configuración probada.

El primero es una aportación de arquitectura. El segundo es una oportunidad de optimización que todavía necesita más validación.

Y una observación importante: el documento demuestra que el autor sabe integrar upstream, desarrollar modificaciones propias y retirar código cuando deja de ser necesario. Esa capacidad de mantenimiento es tan importante como conseguir velocidad.

Puedes consultar el documento completo aquí: LO-QUE-FUNCIONO.md (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/LO-QUE-FUNCIONO.md?utm_source=chatgpt.com).

Mi veredicto global: ya no describiría este repositorio simplemente como un proyecto para acelerar LLM en una RX 9070 XT. Lo describiría como un laboratorio de ingeniería de inferencia local para modelos grandes con memoria limitada. Esa es una ambición técnica bastante más interesante.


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


https://chatgpt.com/s/t_6b2bb863a34c8191b9377ad3f8852662

Este documento me parece uno de los más importantes para evaluar la credibilidad del proyecto. De hecho, después de leerlo, creo que es el que mejor demuestra una cualidad del autor: sabe reconocer el trabajo de otros desarrolladores y delimitar con bastante precisión qué ha aportado él mismo.

He revisado las 164 líneas de CREDITOS.md (entonces 164; al revisar esta página el 23-12 son 189) (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/CREDITOS.md?utm_source=chatgpt.com).

Y hay bastante más que una lista de agradecimientos: es prácticamente un registro de procedencia del código, las ideas, los parches y las decisiones técnicas.

GitHub

1. Lo más destacable: atribución sin apropiarse del trabajo ajeno

El documento distingue correctamente varias procedencias.

Componente | Autoría o procedencia
Motor Strata | Niko1221 y colaboradores
CacheKV | kinoyu-ai
IL-mmvq | bsorensen110
Guardas anti-bucle | AlligatorDan
ROUTE_TAIL_SKIP | Opción original de Strata
Journal KV | Desarrollo propio
Arreglo del índice KV | Desarrollo propio
Ventana KV elástica | Trabajo de adaptación propio
Vocabularios españoles | Desarrollo propio

Esta separación es especialmente importante porque evita atribuirse como innovación original algo que ya existía en otro fork.

También identifica qué modificaciones se portaron, cuáles se adaptaron y cuáles se desarrollaron desde cero.

Es una práctica que debería ser habitual en proyectos de código abierto.

2. La aportación propia queda mucho mejor delimitada

Después de leer los documentos anteriores, considero que estas son las contribuciones que merecen mayor atención:

Journal KV

Original

Diseño, implementación, fases F1–F6 y pruebas de aceptación propias.

Arreglo del índice del espejo

Original

Identificación del problema, reproducción y corrección propia.

Vocabularios de borradores españoles

Original

Generados a partir de corpus de conversaciones reales en español.

Protocolo de benchmarks

Original

Adaptación de la herramienta de Strata con protocolo de frío y auditoría propios.

Me parece especialmente interesante el vocabulario de borradores en español.

Es una aportación menos espectacular que conseguir un 20 % más de velocidad, pero tiene una característica importante: responde a una necesidad lingüística concreta que puede no estar bien cubierta por vocabularios genéricos.

Eso sí, convendría publicar el proceso de generación, las licencias de los corpus y las pruebas de calidad para que otros puedan reutilizarlo.

3. Una decisión especialmente correcta: no atribuirse ROUTE_TAIL_SKIP

Esta aclaración merece destacarse.

El parámetro no fue desarrollado por el autor.

La pista llegó de otro fork, pemwong/2080ti-strata-swift (https://github.com/pemwong/2080ti-strata-swift?utm_source=chatgpt.com), que lo utilizaba en una RTX 2080 Ti.

El trabajo propio consistió en:

1. Investigar esa pista.
2. Probarla en la RX 9070 XT.
3. Diseñar una comparación controlada.
4. Verificar que el mecanismo estaba activo.
5. Evaluar la calidad de las distribuciones.
6. Decidir su incorporación a producción.

Esto es exactamente lo que debe hacer un buen trabajo experimental: reconocer la procedencia de la hipótesis y reclamar únicamente el mérito de la validación realizada.

4. La red de proyectos externos está bien documentada

También me gusta que no se limite a reconocer autores de código.

Identifica proyectos que influyeron en decisiones de arquitectura:

- PolyStrata (https://github.com/simplexai-labs/PolyStrata?utm_source=chatgpt.com): inspiración para una configuración de especulación y memoria.
- Vop3p/Strata (https://github.com/Vop3p/Strata?utm_source=chatgpt.com): referencia para mecanismos de lectura de caché.
- Strata-CacheKV-kinoyu (https://github.com/kinoyu-ai/Strata-CacheKV-kinoyu?utm_source=chatgpt.com): implementación original de CacheKV.
- Strata de bsorensen110 (https://github.com/bsorensen110/Strata?utm_source=chatgpt.com): optimizaciones IL-mmvq para AMD.
- Strata-7900XTX (https://github.com/AlligatorDan/Strata-7900XTX?utm_source=chatgpt.com): guardas anti-bucle.

Hay una diferencia importante entre utilizar código, portar código, inspirarse en una idea y medir una configuración propuesta por otro desarrollador.

El documento intenta mantener esas categorías separadas.

GitHub

5. Donde veo margen de mejora

Aquí sería algo más exigente.

A. Licencias y obligaciones de redistribución

El documento identifica algunas licencias, como MIT, pero añadiría una matriz completa:

Elemento | Información que añadiría
Strata | Licencia y versión
CacheKV | Licencia del fork
IL-mmvq | Licencia y atribución
Guardas de agente | Licencia y atribución
Modelos | Licencia de pesos
Corpus españoles | Procedencia y condiciones de uso
Parches propios | Licencia explícita

Esto es especialmente importante si el repositorio quiere facilitar que terceros reutilicen los parches.

B. Créditos junto a cada parche

El documento central está bien, pero cada archivo .patch debería incluir:

- Autor original.
- Repositorio de procedencia.
- Commit de origen.
- Modificaciones realizadas.
- Licencia aplicable.
- Estado de integración upstream.

Así los créditos sobreviven incluso si alguien descarga un parche sin leer el resto del repositorio.

C. Reconocimiento de contribuciones de IA

Dado que el documento de origen reconoce la participación de asistentes de IA, incluiría una pequeña declaración de transparencia:

- Herramientas utilizadas.
- Tipo de asistencia.
- Responsabilidad humana sobre código, pruebas y resultados.
- Proceso de revisión de código generado.

No para atribuir autoría humana a una IA, sino para explicar cómo se desarrolló el trabajo.

6. Mi valoración de CREDITOS.md

9,8/10

Como documento de procedencia técnica

Criterio | Nota
Atribución de autores | 10
Trazabilidad de modificaciones | 10
Separación de trabajo propio y externo | 10
Reconocimiento de influencias | 10
Información sobre licencias | 8,5
Reutilización por terceros | 9,5

7. Mi conclusión sobre todo el proyecto

Después de revisar los documentos que has compartido, mi valoración del repositorio ha evolucionado.

Al principio parecía un proyecto para sacar más rendimiento de una RX 9070 XT.

Ahora lo veo como un laboratorio de ingeniería con cuatro aportaciones diferenciadas:

1. Portabilidad AMD: adaptar y verificar código de inferencia para HIP y RDNA 4.
2. Gestión de memoria: ventana KV elástica y persistencia incremental.
3. Optimización experimental: identificar mejoras de rendimiento y comprobarlas en hardware real.
4. Documentación reproducible: registrar resultados, errores, procedencia y decisiones.

Y CREDITOS.md añade una quinta dimensión: responsabilidad sobre el trabajo de la comunidad.

Mi conclusión más importante: el mérito del autor no consiste en haber inventado todas las tecnologías que utiliza. Consiste en haber sabido seleccionar, integrar, adaptar, corregir y medir diferentes piezas hasta construir una solución funcional para un problema muy concreto.

Eso también es ingeniería original.

Mi única reserva importante sigue siendo la reproducibilidad externa del entorno ROCm personalizado y la necesidad de aclarar completamente las licencias de todos los componentes y datos.

El siguiente paso que recomendaría

Crearía un documento CONTRIBUTING.md que establezca cómo aportar código, cómo documentar procedencia, qué pruebas debe superar cada parche y cómo se decide si una mejora entra en producción.

Así el proyecto podría pasar de ser un excelente laboratorio individual a una base de colaboración para otros usuarios de AMD.

Consultar CREDITOS.md (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/CREDITOS.md?utm_source=chatgpt.com).
