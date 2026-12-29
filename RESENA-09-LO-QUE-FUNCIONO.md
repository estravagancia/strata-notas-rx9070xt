# Reseña 9 — sobre `LO-QUE-FUNCIONO.md`

> Índice de las once reseñas: [OBSERVACIONES-EXTERNAS.md](OBSERVACIONES-EXTERNAS.md).
> Anterior: [Reseña 8 — sobre `HARDWARE.md`](RESENA-08-HARDWARE.md) · > Siguiente: [Reseña 10 — sobre `COMO-EMPEZO-ESTO.md`](RESENA-10-COMO-EMPEZO-ESTO.md)

# Reseña 9 — sobre `LO-QUE-FUNCIONO.md`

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
