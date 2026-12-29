# Reseña 7 — sobre `COMO-LEER-UNA-TABLA.md`

> Índice de las once reseñas: [OBSERVACIONES-EXTERNAS.md](OBSERVACIONES-EXTERNAS.md).
> Anterior: [Reseña 6 — sobre `GLOSARIO.md`](RESENA-06-GLOSARIO.md) · > Siguiente: [Reseña 8 — sobre `HARDWARE.md`](RESENA-08-HARDWARE.md)

# Reseña 7 — sobre `COMO-LEER-UNA-TABLA.md`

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
