# Reseña 5 — sobre `LO-QUE-NO-FUNCIONO.md`

> Índice de las once reseñas: [OBSERVACIONES-EXTERNAS.md](OBSERVACIONES-EXTERNAS.md).
> Anterior: [Reseña 4 — sobre `LO-PROPIO.md`](RESENA-04-LO-PROPIO.md) · > Siguiente: [Reseña 6 — sobre `GLOSARIO.md`](RESENA-06-GLOSARIO.md)

# Reseña 5 — sobre `LO-QUE-NO-FUNCIONO.md`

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
