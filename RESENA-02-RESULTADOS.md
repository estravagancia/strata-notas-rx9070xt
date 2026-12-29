# Reseña 2 — sobre `RESULTADOS.md`

> Índice de las once reseñas: [OBSERVACIONES-EXTERNAS.md](OBSERVACIONES-EXTERNAS.md).
> Anterior: [Reseña 1 — sobre el README y la estructura del proyecto](RESENA-01-README.md) · > Siguiente: [Reseña 3 — sobre `ARQUITECTURA.md`](RESENA-03-ARQUITECTURA.md)

# Reseña 2 — sobre `RESULTADOS.md`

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
