# Reseña 4 — sobre `LO-PROPIO.md`

> Índice de las once reseñas: [OBSERVACIONES-EXTERNAS.md](OBSERVACIONES-EXTERNAS.md).
> Anterior: [Reseña 3 — sobre `ARQUITECTURA.md`](RESENA-03-ARQUITECTURA.md) · > Siguiente: [Reseña 5 — sobre `LO-QUE-NO-FUNCIONO.md`](RESENA-05-LO-QUE-NO-FUNCIONO.md)

# Reseña 4 — sobre `LO-PROPIO.md`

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
