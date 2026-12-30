# Glosario: las palabras que uso para hablar de mi IA en casa

Cuando empecé a probar esto no entendía ni la mitad de las palabras que leía: unas salían de
la documentación del motor, otras me las he inventado yo para apuntar lo que iba probando.
Aquí dejo lo que significa cada una **cuando hablo de este ordenador**, con el enlace al sitio
donde se ve de verdad. No están en orden alfabético, sino por lo probable que es toparte con
ellas si empiezas a leer el repo.

Si vienes de fuera: casi todos los malentendidos de este repo vienen de leer «rápido» como una
sola cosa. No lo es — ver [COMO-LEER-UNA-TABLA.md](COMO-LEER-UNA-TABLA.md).

## Las palabras de cómo pruebo las cosas

| término | qué significa aquí | dónde se ve de verdad |
|---|---|---|
| **brazo** | así llamo a cada configuración que lanzo a probar (motor + ajustes + lanzador + su carpeta propia); y, por extensión, a cada ejecución de un lado de una comparación. Cuando comparo dos, digo «brazo ON» y «brazo OFF» | [RESULTADOS.md](RESULTADOS.md) («El método»); `configs/0.1.93.3/` |
| **era** | cada tramo de la serie con su versión oficial y su motor: `v0.2.41` + tres portes / `0.1.93.3` es la de ahora, con la base congelada desde el 30-12. Aprendí que las cifras de una era **no** se comparan con las de otra. **Cuidado con la palabra, que aquí tiene dos anchos**: en los índices de [benches/](benches/README.md) «era actual» designa **toda la línea del clon** (y cada tramo va rotulado con su base y sus fechas, que es lo que permite llevar la cuenta); en las cifras, «era» se usa en el sentido estricto: el tramo con una sola base. Si una tabla no dice su base, no se puede comparar | [la portada del cambio de era](CAMBIO-DE-ERA.md) |
| **run1 / run2** | cada sesión de las pruebas se ejecuta dos veces completas: `run1` es calentamiento y **se descarta**; `run2` es la que publico. Cuando una tabla dice «run1 daba la señal contraria», está contando que esa señal no era fiable | [RESULTADOS.md](RESULTADOS.md) («El método») |
| **consola fría / ventana limpia** (antes «bench limpio»: la palabra «bench» despistaba, porque no hace falta correr un bench — hace falta dejar la máquina sin consumidores) | medir con la producción parada y sin otros programas trabajando: la sesión del asistente mueve ~10 tokens/s las pruebas del motor que la sirve | [skills/ventana-limpia.md](skills/ventana-limpia.md) |
| **media / mediana** | dos formas distintas de resumir los mismos datos. En las tablas digo cuál uso; mezclarlas da cifras falsas | [RESULTADOS.md](RESULTADOS.md) («El método») |
| **medida observacional** | lo que hizo el motor mientras trabajaba, leído de su propio registro. No es una prueba de banco y no se compara con una | [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) |
| **brazo-run publicado** | la unidad con la que cuento las muestras: una carpeta de ejecución publicada — desde la era v0.2.32, la que tiene su `run1` (calentamiento) y su `run2`; en las carpetas de layout anterior, la carpeta de muestra con su `results.json`. Un contador de «series» no dice lo mismo | [benches/README.md](benches/README.md) |

## Las palabras de la máquina

| término | qué significa aquí | dónde se ve de verdad |
|---|---|---|
| **IQ3_S** | la versión recortada del modelo grande que uso en esta caja (83,6 GB en disco). Si cambio el `.gguf`, cambian todas las cifras | [HARDWARE.md](HARDWARE.md), [QUE-ES-ESTE-PROYECTO.md](QUE-ES-ESTE-PROYECTO.md) |
| **techo** / `--max-context` | el máximo de tokens de conversación que el motor acepta. **No es** lo mismo que los tokens que puedo usar sin que empiece a penalizar | [ARQUITECTURA.md](ARQUITECTURA.md), [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A13 |
| **ventana K/V elástica** (`--kv-grow`) | hace que el espacio de la memoria de clave/valor crezca según se usa, en vez de reservarse entero al arrancar. Es lo que me dejó subir el techo: pago por lo que uso, no por el techo | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A13 |
| **kv-disk** / **espejo en disco** | la caché de conversación en disco del motor (`--conversation-cache-*`). Cada brazo tiene su carpeta: si cambio el exe o el entorno, se descarta una vez | [configs/0.1.93.3/README.md](configs/0.1.93.3/README.md) |
| **journal KV** | mi subsistema: en vez de reescribir la caché entera en cada turno, añade el trozo nuevo y su índice; si el trozo no encaja, lo rechaza y escribe entero (diseño *fail-closed*) | [JOURNAL-KV.md](JOURNAL-KV.md) (página del subsistema), [JOURNAL-KV-BASE.md](JOURNAL-KV-BASE.md) (base verificable), [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A11, [ARQUITECTURA.md](ARQUITECTURA.md) |
| **escritor asíncrono** (`STRATA_DISK_CACHE_ASYNC`) | hace que la escritura del espejo no espere al turno. En velocidad no ganó nada (medido: cero); sigue activo porque ayuda a recuperar si hay un corte | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A11, [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md) |
| **guarda de RAM** (`--conversation-cache-min-free-mib`) | el mínimo de RAM libre que pido para guardar el espejo. Por debajo, el motor deja de capturar: prefiere rechazar guardar antes que interrumpir una respuesta | [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) |
| **vector de control** / *cvec* | el control experimental de velocidad del motor (`experimental-speed-projection`). Está dentro de la configuración real que uso a diario | [configs/0.1.93.3/](configs/0.1.93.3/) (la receta vigente; entró en [configs/0.1.80.1/](configs/0.1.80.1/)), [RESULTADOS.md](RESULTADOS.md) 22-12 |
| **cabezal borrador** / drafter | la pieza pequeña que propone los próximos tokens y el modelo grande los verifica de golpe. `--spec 5` es cuántos propone por ronda; MTP y DFlash2 son cabezales concretos | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A12 |
| **borradores aceptados** | el porcentaje de tokens propuestos que el modelo grande valida. Suele traducirse en más velocidad, pero no siempre: es el caso que archivé sin cambiar nada | [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md) 22-12 |
| **caché de expertos** / *expert-cache* | esta caja no lee el modelo entero en cada token: los expertos que pide el ruteo se traen y se guardan. Los «slots» miden cuánto cabe | [ARQUITECTURA.md](ARQUITECTURA.md) |
| **ruteo de expertos** | qué expertos se activan para cada token. `STRATA_ROUTE_TAIL_SKIP=7` omite los que, además, todos los tokens de la ventana de verificación habrían puesto en un puesto bajo | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A14 |
| **IL-mmvq** / **mmB** | mi adaptación a la ruta HIP de unas instrucciones extendidas; «mmB» es mi variante, elegida sobre la del proyecto original tras comprobar que dan lo mismo bit a bit | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A10 |
| **índice del espejo** | lo que me permite releer una conversación guardada sin volver a calcularla. Tenía un defecto (102 fallos al indexar) y el arreglo es mío | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A15 |

## Dos advertencias de vocabulario

- «**Optimización**» aquí no significa «mejora»: significa «cambio probado». Hay cambios
  probados que no ganaron nada, y están apuntados con su cifra en
  [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md).
- Cuando digo «**nuestro**» lo acoto pieza a pieza en [CREDITOS.md](CREDITOS.md). Varias ideas
  que parecían mías son ajenas y lo digo: el knob de ruteo vino del propio motor, el suelo de
  RAM es un flag de un fork, y la idea de «pagar por uso» es viejísima en sistemas operativos
  — lo mío es cómo quedó hecho en esta línea de código ([LO-PROPIO.md](LO-PROPIO.md)).
