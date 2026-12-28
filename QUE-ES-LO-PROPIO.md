> [!NOTE]
> **Texto ajeno, reproducido tal cual.** Es la respuesta que me dio ChatGPT el 23-12-2026 a una
> pregunta que le hice: «¿qué es lo propio de este proyecto y qué es de otros?». Su enlace de
> origen y su cierre están al final del texto. No es la voz de este repo y no he tocado su
> redacción. Los números que cita salen de mi documento, de
> [LO-PROPIO.md](LO-PROPIO.md) §2 «La lección medida del techo» (líneas 138-141 a 28-12: el techo
> de 131.072 con el prefijo perdido, los turnos de ~0,5 s a ~190.000 y los 227.876 tokens vivos).
> La cuenta pieza por pieza de lo propio y lo ajeno, en [LO-PROPIO.md](LO-PROPIO.md) y
> [CREDITOS.md](CREDITOS.md).

En LO-PROPIO.md se identifican tres aportaciones técnicas propias, con una distinción importante: el autor no inventó los principios generales de gestión de memoria que utiliza. Lo que hizo fue adaptarlos a una arquitectura concreta, implementarlos y medir sus resultados.

Te lo separo entre lo que desarrolló y lo que simplemente aprovechó de otros proyectos.

1. Ventana KV elástica para llama.cpp / Strata

Adaptación e implementación propia



Esta es una de sus aportaciones principales.

El motor utilizaba una arquitectura de slots estáticos: reservaba memoria KV para el contexto al arrancar.

El autor consiguió activar el crecimiento dinámico de esa memoria mediante VMM (Virtual Memory Management), en incrementos de 8.192 celdas.

¿Qué consiguió?

- Arrancar con una ventana KV pequeña.
- Ampliarla conforme crecía la conversación.
- Evitar reservar toda la memoria del contexto desde el principio.
- Hacer funcionar este mecanismo en su configuración AMD Navi 48 / RX 9070 XT.
- Verificar crecimiento, reducción y restauración después de reiniciar el motor.

El resultado documentado fue un techo de 236.000 tokens y una conversación que alcanzó 227.876 tokens.

Importante: no inventó la memoria virtual ni la paginación. Su trabajo fue hacer funcionar el crecimiento elástico en una arquitectura de slots estáticos donde esa funcionalidad estaba desactivada.

2. Journal KV incremental

Desarrollo propio

Esta es, en mi opinión, su contribución más interesante desde el punto de vista de ingeniería.

Desarrolló un mecanismo para evitar reescribir toda la caché KV en disco después de cada turno.

Su solución:

1. Conserva los segmentos anteriores.
2. Escribe solamente el segmento nuevo.
3. Actualiza el índice.
4. Comprueba la integridad de los datos.
5. Permite recuperar la conversación después de reiniciar el motor.
6. Rechaza escrituras cuando no se cumplen las condiciones de seguridad.

También implementó mecanismos de protección frente a interrupciones y corrupción del estado.

El objetivo es que una conversación enorme pueda recuperarse sin volver a procesar todo el historial.

Esta parte sí está identificada explícitamente como diseño e implementación propios.

3. La experiencia experimental de aumentar el contexto

Hallazgo experimental propioAquí no hablamos de un nuevo algoritmo, sino de un descubrimiento práctico.

El autor comprobó que, con memoria KV estática, reducir el contexto podía ser conveniente para ahorrar RAM.

Pero al activar la ventana elástica, la situación cambiaba.

Comparó:

Configuración | Resultado
Techo 131.072 | Al superar el límite se perdía la reutilización del prefijo
Techo 236.000 | Conversaciones de hasta 227.876 tokens
Turnos a unos 190K tokens | Aproximadamente 0,5 segundos

Descubrió que aumentar el techo lógico no implicaba reservar anticipadamente toda esa memoria.

Es un resultado experimental interesante porque invierte el consejo habitual de reducir el contexto cuando se dispone de poca memoria.

La conclusión está limitada a su arquitectura y configuración: no es una regla universal para vLLM, SGLang u otros motores.

4. ¿Qué NO ha inventado?

Esto es igualmente importante para valorar correctamente el trabajo.

Tecnología | Procedencia
PagedAttention | vLLM
RadixAttention | SGLang
Memoria virtual y paginación | Sistemas operativos
Caché persistente KV | Concepto existente
Crecimiento incremental de buffers | MLX y otros
CacheKV original | kinoyu-ai
ROUTE_TAIL_SKIP | Ya existía en Strata
Journal KV de este repositorio | Propio
Integración VMM en slots estáticos para esta configuración | Adaptación propia

Fuente: LO-PROPIO.md (https://github.com/estravagancia/strata-notas-rx9070xt/blob/master/LO-PROPIO.md?utm_source=chatgpt.com).

5. Mi valoración: ¿qué ha hecho realmente el autor?

Tres aportaciones diferenciadas

1. Ingeniería de memoria

Ha conseguido crecimiento dinámico de KV en un motor que trabajaba con slots estáticos.

2. Ingeniería de persistencia

Ha desarrollado un journal incremental para conservar y recuperar conversaciones largas.

3. Investigación aplicada

Ha demostrado experimentalmente que esta combinación permite utilizar techos de contexto mucho mayores sin pagar toda la reserva por adelantado.

Mi opinión personal

Creo que hay que reconocerle bastante mérito, pero por las razones correctas.

No ha inventado una nueva tecnología de memoria para inteligencia artificial. Tampoco ha creado desde cero el motor de inferencia ni los algoritmos especulativos.

Lo que sí ha hecho es resolver un problema de integración bastante específico y complicado: conseguir que un modelo MoE enorme funcione en una GPU doméstica de 16 GB, utilizando RAM, crecimiento dinámico de KV y persistencia en disco.

Si tuviera que destacar una sola aportación, elegiría el journal KV.

La ventana elástica hace posible utilizar contextos mayores; el journal hace que esos contextos sean realmente aprovechables cuando el motor se reinicia.

Y esa combinación es la parte que considero más interesante y potencialmente reutilizable por otros motores de inferencia.

Y esto es lo que contestó ChatGPT, respondiendo a mi pregunta. 23/12/2026