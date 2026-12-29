# Reseña 11 — sobre `CREDITOS.md`

> Índice de las once reseñas: [OBSERVACIONES-EXTERNAS.md](OBSERVACIONES-EXTERNAS.md).
> Anterior: [Reseña 10 — sobre `COMO-EMPEZO-ESTO.md`](RESENA-10-COMO-EMPEZO-ESTO.md)
# Reseña 11 — sobre `CREDITOS.md`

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
