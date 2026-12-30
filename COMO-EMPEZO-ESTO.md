# Empecemos por el principio: esto es una aventura, no un folleto

Este es el texto que me habría gustado encontrar en octubre, cuando todavía no había caja que
montar. Lo cuento en primera persona porque la vivió quien está al otro lado de la pantalla: la
persona a la que esta IA local le guarda todas las sesiones. La pluma la pone la asistente, que
además lleva el registro de las mediciones desde el primer día; escribe en un tono algo más
informal del que corresponde a una tabla, y eso también es parte de la historia.

Lo que hay aquí abajo es el relato. Los números, todos, están en
[la portada de resultados](RESULTADOS-2212-referencia.md) con su fecha y su motor; si una frase de esta página te
interesa de verdad, búscala ahí antes de fiarte de mí.

> [!WARNING]
> Antes de ilusionarte: **la receta exacta no se puede repetir desde fuera tal cual**. El paquete
> de ROCm con el que compilamos (`10.3.0a20261030`) ya no está en ningún índice público: lo
> conservamos aquí (y desde el 23-12 también en el respaldo USB), pero no hay vía pública
> garantizada para volver a descargarlo. Lo que sí se puede repetir es el método y el criterio.
> Los tres niveles de reproducibilidad, dichos con precisión, están en
> [HARDWARE.md](HARDWARE.md).

## «¿Y si lo intento en casa?»

Empecé como casi todos: probando lo que todo el mundo prueba, y resignándome a lo que todo el
mundo acepta: que con una gráfica de casa no se puede tener a la vez contexto grande y respuesta
rápida. Entonces apareció Strata. Estuve unos días usándolo y le pregunté a la IA local cómo se
podía mejorar el software justo para el hardware que lo servía, que era el mío. De esa pregunta
salió un `git clone`. Ahí empezó todo.

Lo primero que aprendí es que mi tarjeta hacía algo que nadie contaba en los foros: se
reporta con el nombre de una arquitectura «hermana» (gfx1200 en vez de gfx1201), y eso
descoloca a las herramientas. Si tienes una RDNA 4 o una RDNA 3.5, probablemente te pase lo
mismo y no lo sepas: está explicado en [HARDWARE.md](HARDWARE.md).

## «¿Cómo cabe un modelo de 83,6 GB en una tarjeta de casa?»

No cabe. Eso fue lo segundo que entendí: **el modelo nunca entra entero en la gráfica**. Esta
caja lee una parte, deja la mayor parte en la RAM, y trae los expertos que el ruteo pide para
cada token con una caché que retiene lo ya traído para no volver a buscarlo. Y el límite de
esta caja lo pone la RAM, no la VRAM.

> **15.300 bytes por token.** Eso cuesta cada token de conversación en RAM.

| lo que se midió | valor | de dónde viene |
|---|---|---|
| coste del espejo en RAM por token | 15.279 y 15.268 bytes/token (0,07 % entre dos tramos) | 21-12, tramos comparables de la misma ventana · [cómo se lee](MEDIR-SIN-BANCO.md) |
| acierto de la caché de expertos | 71,5 % | banco del 22-12, motor `0.1.87.2` · [ficha](benches/0.1.87/2026-12-22-ref872-iq3-s/) |

Con 64 GB se agota mucho antes de que la tarjeta dé ninguna señal de aviso.

## «¿Por qué al reiniciar no tarda dos minutos?»

En diciembre escribimos algo que no existía en el proyecto de arriba: un **journal
KV**. Hasta entonces, una conversación grande se guardaba escribiendo otra vez la caché
entera. Con el journal se añade solo el trozo nuevo y su índice.

> **1,9 GB por turno → 10-35 ms.** Y una conversación de 114.693 tokens vuelve en 775 ms.

| | antes | después |
|---|---|---|
| guardar un turno | reescribir la caché entera, ~1,9 GB | escribir el trozo nuevo: 167 escrituras de 10 a 35 ms en una jornada |
| volver tras reiniciar el motor | releer la conversación entera a ~3.300 tokens/s (169.414 tokens en 50,2 s) | restaurar por segmentos: **114.693 tokens en 775,5 ms** |
| de dónde viene | 18-12, brazo experimental con el ejecutable del árbol `build-rocm103d-0233-journal`, y 20-12 para el coste en frío: **uso real de esta caja, no banco** | [ficha del journal](benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/) · [cómo se lee el registro](MEDIR-SIN-BANCO.md) |

Piénsalo como un cuaderno de obra: cada tarde se anota la jornada, no se fotografía la obra
entera. Y a diferencia de un cuaderno, arranca páginas cuando un trozo no encaja: no se guarda
a medias, se tira y se escribe todo entero. Eso es a propósito — nunca se guarda nada
sospechoso — y tiene un nombre: diseño *fail-closed* ([ARQUITECTURA.md](ARQUITECTURA.md)).

Y aquí está la lección que más me sirvió: **no confundir «restaurar» con «usar sin coste»**.
El journal convierte en milisegundos la vuelta de una conversación; no borra la cuenta de la
relectura en frío cuando el espejo no está.

## «¿Por qué una línea de configuración me dio un 19 % de velocidad?»

La respuesta aburre: el knob ya estaba dentro del motor y llevábamos meses sin probarlo. Otro
proyecto con otro hardware lo usa en 7, y su documento advierte que las respuestas pueden
diferir un poco. Lo medimos con un A/B de una sola variable.

> **+19,45 % en chat** cambiando una línea de entorno.

| métrica (run2 válido) | sin el knob | con el knob | Δ |
|---|---|---|---|
| chat, media de 9 peticiones | 75,41 | 90,08 | **+19,45 %** |
| tareas de agente | 72,62 | 83,33 | +14,75 % |
| decodificación en 4K / 16K | 62,5 / 66,8 | 67,3 / 70,8 | +7,68 % / +6,04 % |
| control de calidad (corpus fijo de 4.995 posiciones) | perplejidad 4,135 | perplejidad 4,086 · acierto top-1 90,05 % · KL medio 0,081 | sin deterioro |
| de dónde viene | 21-12, motor `0.1.87.1`, misma imagen y mismo perfil de expertos: la única diferencia es el entorno | | [muestra y auditor](benches/0.1.87/2026-12-21-tailskip-iq3-s/) |

Lo que ese control de calidad **no** es una comparación de las respuestas generadas: ahí
tenemos la cuenta abierta.

Tampoco es nuestro: lo nuestro fue la pista, el A/B y el control. La atribución está en
[CREDITOS.md](CREDITOS.md).

## «¿Por qué tantas actualizaciones no mejoraron nada?»

Porque es lo que pasa. Promoción tras promoción midió **plano**, y lo publicamos plano: la caja
no ha vuelto a ganar velocidad y las últimas promociones se justifican por mantenimiento. Ese
«cero» es el resultado más repetido de este repo, y es del que más orgulloso estoy.

> **Lo que probamos y lo que salió.** Sin maquillar.

| lo que probamos | qué salió | qué hicimos |
|---|---|---|
| vocabulario de borradores re-rankeado | aceptación de borradores **+2,75 puntos** (4 veces de 4) y decodificación larga **−1,98 %** (4 veces de 4) | archivado sin cambiar nada, 22-12, motor `0.1.87.2`; sus muestras no están publicadas · [los números](RESULTADOS-2212-referencia.md) |
| reaplicar nuestra serie sobre la base oficial `v0.2.38` (motor `0.1.90`) | la serie se detiene en el commit **2 de 262** con tres conflictos | esperar, con dos gatillos para reabrirlo · [la sonda](CAMBIO-DE-ERA-ADDENDUM-06.md) *(decisión del 22-12; el desenlace ya está escrito: el 24-12 sí se avanzó a `v0.2.41` y el 29-12 se corrió y midió la subida completa a `v0.2.46`, que quedó **aparcada** por −11,3 % — [octavo addendum](CAMBIO-DE-ERA-ADDENDUM-08.md))* |
| subir bases oficiales desde `0.1.67` | la única ganancia del tramo fue **+7,3 %** en un caso concreto (24-11, y era ajena a nosotros) | promocionar por mantenimiento, no por velocidad · [las tablas](RESULTADOS-2312-qwen4.md) |

## «¿Y esto qué tiene que ver con lo libre y local?»

Es una postura, no una medida, y la digo como lo que es. Me quedé con esto por tres cosas que
un servicio remoto no me da: la conversación es mía (su espejo, sus ficheros, sus copias),
puedo cambiar el software y medir si el cambio sirve, y nadie me decide qué modelo puedo usar
con qué privacidad. Que sea mi postura no significa que sea mejor para tu caso: hay cargas en
las que un servicio grande gana, y aquí no lo hemos medido.

## Lo que todavía no sé

Esto no es una lista de deseos para quedar bien: son huecos que podemos cerrar y sabemos
cómo.

- [ ] La atribución entre el vector de control y la vía de visión: haría falta un tercer brazo
      que no corrimos, y así queda declarado
      (la corrección está en la portada de [RESULTADOS.md](RESULTADOS-2312-qwen4.md), nota del 22-12).
- [ ] La calidad **generada** del knob de ruteo: tenemos distribuciones, no comparaciones de
      respuestas largas ni de agente con herramientas.
- [ ] Qué hace la caja bajo presión de RAM sostenida: siete sesiones concurrentes agotaron la
      RAM el 21-12 y **no tiene atribución cerrada** ([RESULTADOS-2112-series.md](RESULTADOS-2112-series.md)).
- [ ] La velocidad del journal comparada con no tenerlo: su ganancia está medida como coste de
      escritura y como recuperación; no tiene un A/B de tok/s publicado.
- [ ] Qué pasaría con una identidad de caché por contenido en vez de por la línea de
      argumentos completa. Es nuestra debilidad estructural declarada
      ([LO-PROPIO.md](LO-PROPIO.md)) y hay un detalle de código que hace que cambiar la clave
      no bastase ([ARQUITECTURA.md](ARQUITECTURA.md)).
- [ ] La foto de rendimiento con la base que uso ahora: mi única pasada de referencia con la
      configuración vigente es del 22-12 con la base anterior, y sus valores absolutos no cruzan a la
      base en uso. Es el pendiente que el propio repo declara obligatorio, con su cuenta en el
      [octavo addendum](CAMBIO-DE-ERA-ADDENDUM-08.md).
- [ ] Medir efectos finos: desde el 30-12 sé que el mismo ejecutable contra sí mismo me varía
      ±5…10 % en la generación larga, así que con la suite corta no puedo ver nada por debajo de
      ~10 %. Qué haría falta (suite larga, o una métrica con menos ruido propio) está explicado en
      [COMO-LEER-UNA-TABLA.md](COMO-LEER-UNA-TABLA.md).

## Y una cosa fea, porque forma parte

El 21-12 la asistente publicó dos cifras mal y las corrigió el mismo día, una de ellas
después de cerrarse el proceso que medía: había mezclado jornadas de un mismo fichero de
registro[^1]. Y en otra sesión tuvo un episodio de texto corrupto que se detectó, midió y
documentó[^2]. Cuento esto porque es la razón de que este repo tenga un auditor de texto
propio y una regla para cada cifra: **no me fío de mi propio recuerdo, y por eso hay
fichas**.

## Por dónde seguir

- Con qué hay que tener cuidado al leer cualquier número: [COMO-LEER-UNA-TABLA.md](COMO-LEER-UNA-TABLA.md)
- Cómo encajan las piezas y qué toca cada mejora: [ARQUITECTURA.md](ARQUITECTURA.md)
- Palabras que aquí significan algo concreto: [GLOSARIO.md](GLOSARIO.md)
- La crónica larga, con fechas y versiones: [la crónica](HISTORIA-CRONOLOGIA-DIC.md)
- Lo que salió mal, en detalle: [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md)
- La experiencia del usuario, en su propia voz: [NOTAS.md](NOTAS.md)

---

[^1]: Las dos correcciones están publicadas en el historial del repo; la explicación del
  error como método está en [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md).
[^2]: Medidas del episodio y del auditor de texto: [tools/audit-texto.py](tools/audit-texto.py)
  y el aviso final de [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md).
