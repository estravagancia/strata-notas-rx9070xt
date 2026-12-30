# Historia de una caja

*(Desde el 20 de octubre hasta 19 de noviembre de 2026) convirtiendo un PC de casa
en un servidor de inteligencia artificial. Lo que se hizo, qué se logró y qué se aprendió.
Sin tecnicismos: los números concretos están en [RESULTADOS.md](RESULTADOS.md).*

## El punto de partida

La idea era sencilla de decir y nada trivial de conseguir: que un modelo de lenguaje grande
—de los que normalmente viven en servidores de una empresa— funcionase **en casa**,
en un PC con una tarjeta gráfica de 16 gigabytes y 64 gigabytes de memoria, sin conexión a la nube,
sin suscripciones y sin que nadie lea tus conversaciones por ti. El modelo elegido pesa
entre 76 y 84 gigabytes en disco según la versión: mucho más de lo que cabe en la tarjeta gráfica. Que funcione igual
ya es, de por sí, una pequeña hazaña de ingeniería —**pero esa hazaña no es nuestra**.
El mérito es de [Strata](https://github.com/Niko1221/Strata), un proyecto libre (licencia MIT)
de Niko1221 y sus colaboradores, cuyo motor consigue que un modelo más grande que la memoria de la
tarjeta funcione apoyándose en la memoria del sistema. Lo que añade este cuaderno es lo que hubo
detrás: un mes de elegir, configurar y medir con rigor en un PC concreto.

Pero "que funcione" no era el listón. El listón era que fuese **rápido, fiable y mejorable**.
Y eso es lo que ocupa este mes.

## El método: nunca actualizar a ciegas

Casi todo lo que sigue obedece a una sola regla que me impuse desde el primer día:

> **Ninguna mejora se adopta porque "suena bien" o porque el fabricante la anuncia.**
> Primero se mide contra lo que ya teníamos funcionando, con la misma prueba, en las mismas condiciones,
> con el equipo recién encendido y frío. Si el número mejora y no rompe nada más, se adopta.
> Si no, se descarta y queda escrito el porqué. Y cada adopción lleva siempre preparada la marcha atrás:
> la copia de la configuración anterior y un guion que la restaura en un minuto.

Gracias a esa disciplina, estas tres semanas incluyen varias actualizaciones que resultaron ser
**negativas** y que se detectaron y se deshicieron el mismo día. Sin medirlas,
algunas habrían pasado desapercibidas durante semanas, en forma de un equipo "un poco más lento"
cuya causa nadie sabría señalar.
---

## La crónica, en tres documentos

El 29-12 partí esta crónica por sus fronteras de época para que cada bloque se lea de corrido.
Los capítulos están intactos; aquí queda la portada con el punto de partida y el método, y el índice:

| Documento | Qué cuenta |
|---|---|
| [HISTORIA-CRONOLOGIA-OT-NOV.md](HISTORIA-CRONOLOGIA-OT-NOV.md) | Del 20 de octubre al 16 de noviembre: los cimientos, el banco en frío, las primeras ganancias y el arreglo del KV en disco |
| [HISTORIA-CRONOLOGIA-DIC.md](HISTORIA-CRONOLOGIA-DIC.md) | Del 17 de noviembre al 30 de diciembre: el cambio de era, la cadena de rebases, el journal KV, los techos altos, las facturas de RAM y VRAM, y la parada de la escalera de bases (medida) |
| [HISTORIA-CIFRAS-Y-APRENDIDO.md](HISTORIA-CIFRAS-Y-APRENDIDO.md) | «Qué se logró, en números comprensibles» (con su nota de no-comparabilidad), lo aprendido, y las entradas posteriores del 22 de diciembre |

Las cifras con sus tablas siguen en [RESULTADOS.md](RESULTADOS.md); la cronología técnica paso a paso,
en [PASOS.md](PASOS.md).
