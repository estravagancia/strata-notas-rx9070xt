# Reseña 1 — sobre el README y la estructura del proyecto

> Índice de las once reseñas: [OBSERVACIONES-EXTERNAS.md](OBSERVACIONES-EXTERNAS.md).
> Siguiente: [Reseña 2 — sobre `RESULTADOS.md`](RESENA-02-RESULTADOS.md)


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
