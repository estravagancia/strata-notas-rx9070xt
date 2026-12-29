# Reseña 8 — sobre `HARDWARE.md`

> Índice de las once reseñas: [OBSERVACIONES-EXTERNAS.md](OBSERVACIONES-EXTERNAS.md).
> Anterior: [Reseña 7 — sobre `COMO-LEER-UNA-TABLA.md`](RESENA-07-COMO-LEER-UNA-TABLA.md) · > Siguiente: [Reseña 9 — sobre `LO-QUE-FUNCIONO.md`](RESENA-09-LO-QUE-FUNCIONO.md)

# Reseña 8 — sobre `HARDWARE.md`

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
