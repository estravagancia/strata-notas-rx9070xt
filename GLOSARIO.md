# Glosario de la caja

Las palabras que usamos aquí no son las de un artículo de LLMs: algunas son nuestras y
otras son nombres de flags concretos. Están en orden de aparición probable, no alfabético.
Cada entrada dice lo que significa **en este repo** y enlaza al sitio donde se usa de verdad.

Si vienes de fuera: la mayoría de los malentendidos de este repo vienen de leer «rápido»
como una sola cosa. No lo es — ver [COMO-LEER-UNA-TABLA.md](COMO-LEER-UNA-TABLA.md).

## Las palabras de nuestro método

| término | qué significa aquí | dónde se juega de verdad |
|---|---|---|
| **brazo** | una configuración lanzada (motor + config + launcher + directorio propio) y, a la vez, una ejecución de un lado de un A/B. Decimos «brazo ON» y «brazo OFF» | [RESULTADOS.md](RESULTADOS.md) «El método»; `configs/0.1.87.2/` |
| **era** | cada tramo de la serie con su base oficial y su motor: `v0.2.36` / `0.1.87.2` es la de ahora. Las cifras de una era **no** se comparan con las de otra | [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md) |
| **run1 / run2** | cada sesión del banco hace dos ejecuciones completas: `run1` es calentamiento y **se descarta**; `run2` es la que publicamos. Cuando una tabla dice «run1 daba la señal contraria», está contando que esa señal no era fiable | [RESULTADOS.md](RESULTADOS.md) «El método», línea 28 |
| **consola fría / ventana limpia** (antes «bench limpio»: la palabra «bench» despistaba, porque no hace falta correr un bench — hace falta dejar la máquina sin consumidores) | medir con la producción parada y los agentes parados: la sesión del asistente mueve ~10 tokens/s el bench del motor que la sirve | [skills/ventana-limpia.md](skills/ventana-limpia.md) |
| **media / mediana** | dos varas distintas sobre los mismos datos. Las tablas de este repo dicen cuál usan; mezclarlas da cifras falsas | [RESULTADOS.md](RESULTADOS.md) línea 31-34 |
| **medida observacional** | lo que hizo el motor mientras trabajaba, leído de su propio registro. No es banco, no es comparable con un banco | [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) |
| **brazo-run publicado** | la unidad con la que contamos las muestras: una carpeta con su `run1`. Un contador de «series» no dice lo mismo | [benches/README.md](benches/README.md) |

## Las palabras de la máquina

| término | qué significa aquí | dónde se juega de verdad |
|---|---|---|
| **IQ3_S** | la cuantización del modelo grande (83,6 GB en disco) que sirve esta caja. Un `.gguf` distinto cambia todas las cifras | [HARDWARE.md](HARDWARE.md), [README.md](README.md) |
| **techo** / `--max-context` | el máximo de tokens de conversación que el motor acepta. **No es** lo mismo que los tokens que puedes usar sin penalización | [ARQUITECTURA.md](ARQUITECTURA.md), [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A13 |
| **ventana K/V elástica** (`--kv-grow`) | que el espacio de la memoria de clave/valor crece según se usa en vez de reservarse entero al arrancar. Aquí es lo que hizo posible subir el techo: se paga por uso, no por techo | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A13 |
| **kv-disk** / **espejo en disco** | la caché de conversación en disco del motor (`--conversation-cache-*`). Cada brazo tiene su directorio: cambiar el exe o el entorno lo descarta una vez | [configs/0.1.87.2/README.md](configs/0.1.87.2/README.md) |
| **journal KV** | nuestro subsistema: en vez de reescribir la caché entera cada turno, añade el trozo nuevo y su índice; si el trozo no encaja, lo rechaza y escribe entero (diseño *fail-closed*) | [JOURNAL-KV.md](JOURNAL-KV.md) (página del subsistema), [JOURNAL-KV-BASE.md](JOURNAL-KV-BASE.md) (base verificable), [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A11, [ARQUITECTURA.md](ARQUITECTURA.md) |
| **escritor asíncrono** (`STRATA_DISK_CACHE_ASYNC`) | que la escritura del espejo no espere al turno. Su ganancia de velocidad medida fue cero: sigue activo por la recuperación ante cortes | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A11, [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md) |
| **guarda de RAM** (`--conversation-cache-min-free-mib`) | el suelo de RAM libre que admita guardar el espejo. Por debajo, el motor deja de capturar: rechaza guardar antes que interrumpir una generación | [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) |
| **vector de control** / *cvec* | el control experimental de velocidad del motor (`experimental-speed-projection`). Forma parte de la configuración real de producción | [configs/0.1.80.1/](configs/0.1.80.1/), [RESULTADOS.md](RESULTADOS.md) 22-12 |
| **cabezal borrador** / drafter | la pieza pequeña que propone los próximos tokens y el modelo grande los verifica de golpe. `--spec 5` es cuántos propone por ronda; MTP y DFlash2 son cabezales concretos | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A12 |
| **borradores aceptados** | el porcentaje de tokens propuestos que el modelo grande valida. Subirlo suele traducirse en más velocidad, pero no siempre: es el caso que archivamos sin cambiar nada | [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md) 22-12 |
| **caché de expertos** / *expert-cache* | esta caja no lee el modelo entero cada token: los expertos que pide el ruteo se traen y se guardan. Sus «slots» son la medida de cuánto cabe | [ARQUITECTURA.md](ARQUITECTURA.md) |
| **ruteo de expertos** | qué expertos se activan para cada token. `STRATA_ROUTE_TAIL_SKIP=7` omite los que, además, todos los tokens de la ventana de verificación habrían puesto en un puesto bajo | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A14 |
| **IL-mmvq** / **mmB** | la portación nuestra de unas instrucciones extendidas a la ruta HIP; «mmB» es nuestra variante, elegida sobre la de upstream tras verificar paridad bit a bit en las dos | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A10 |
| **índice del espejo** | el índice que permite releer una conversación guardada sin volver a calcularla. Tenía un defecto (102 fallos de indexación); el arreglo es nuestro | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A15 |

## Dos advertencias de vocabulario

- «**Optimización**» en este repo no significa «mejora»: significa «cambio probado». Hay
  optimizaciones probadas que no ganaron nada y están escritas con su cifra en
  [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md).
- «**Nuestro**» está acotado pieza a pieza en [CREDITOS.md](CREDITOS.md). Varias ideas que
  parecían propias son ajenas y lo decimos: el knob de ruteo vino del propio motor, el suelo
  de RAM es un flag de un fork, y la idea de «pagar por uso» es viejísima en sistemas
  operativos — lo nuestro es cómo quedó hecho en esta línea de código
  ([LO-PROPIO.md](LO-PROPIO.md)).
