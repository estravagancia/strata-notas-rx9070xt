# El journal KV: todo lo de este subsistema en un sitio

Esta página es un **mapa**: reúne dónde está documentado y medido el journal KV de K/V, el espejo
incremental de la caché de conversación. **No lleva cifras**: cada número tiene su tarjeta en su
documento y aquí solo se enlazan, así la página no envejece cuando una ficha se corrige.

> [!NOTE]
> Si vienes a por números, ve a sus tarjetas: A11 y A15 en [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md),
> las tablas en [RESULTADOS.md](RESULTADOS.md) y el método para leer el registro en
> [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md).

## Qué es

Un subsistema nuestro: en vez de reescribir la caché entera en disco cada turno, añade el trozo
nuevo como segmento y reescribe su índice; si el trozo no encaja o no verifica, lo rechaza y
escribe la entrada entera — diseño *fail-closed*: ante la duda se paga el coste de escribir entero,
no se corre el riesgo de fiarse de una caché corrupta. Es nuestro de diseño a gates (fases F1–F6);
su atribución está en [CREDITOS.md](CREDITOS.md). La definición de una línea está en
[GLOSARIO.md](GLOSARIO.md) y el diagrama **con su camino de rechazo**, en
[ARQUITECTURA.md](ARQUITECTURA.md).

**Licencia**: los parches del journal son nuestros pero siguen a Strata (MIT); no llevan licencia
propia declarada. Ver la tabla de [CREDITOS.md](CREDITOS.md).

## El mapa: qué vive dónde

| Qué | Dónde |
|---|---|
| Definición en una línea | [GLOSARIO.md](GLOSARIO.md), entrada «journal KV» |
| Arquitectura, diagrama con la rama de rechazo y riesgos conocidos | [ARQUITECTURA.md](ARQUITECTURA.md), «por qué el journal KV es un subsistema y no un apaño» |
| Diseño y plan, en markdown (fases F1–F6) | [patches/era-actual/journal-kv/](patches/era-actual/journal-kv/) — los dos primeros parches |
| Código | [patches/era-actual/journal-kv-0234/](patches/era-actual/journal-kv-0234/) y la serie [series-engine-v0.2.36.patch](patches/era-actual/) |
| A/B off/on y evidencia en vivo del 18-12 | [benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/](benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/) |
| Fichas de medida del mecanismo y del arreglo del índice | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A11 y A15 |
| Cómo leer el journal desde el registro de producción | [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) |
| Cómo se activa (`STRATA_JOURNAL_KV=1`) | [configs/0.1.84.1/README.md](configs/0.1.84.1/README.md) (activado en todos los brazos) y el brazo `journal-test` de [configs/0.1.83.1/README.md](configs/0.1.83.1/README.md) |

## Qué responde, y dónde está la respuesta

| Pregunta | Dónde está su ficha |
|---|---|
| ¿Cuánto cuesta restaurar una conversación en vez de recalcularla? | [A11](LO-QUE-FUNCIONO.md): la restauración más grande medida, con su tarjeta; el contraste con el prefijo en frío, en [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) |
| ¿El journal devuelve velocidad? | El A/B del 18-12 (suite corta, sin regresión): [la serie](benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/) |
| ¿Qué pasa cuando el índice se desborda? | [A15](LO-QUE-FUNCIONO.md): reproducido con material real, causada y arreglada |
| ¿Cuánto costó el fallo del presupuesto del delta? | El episodio del SSD, contado en [ARQUITECTURA.md](ARQUITECTURA.md) (cero corrupción) y en [PASOS.md](PASOS.md) |
| ¿Cuánto cuesta un arranque en frío cuando no hay espejo? | La fórmula del coste en frío de la medida observacional del 20-12 ([RESULTADOS.md](RESULTADOS.md) y [HISTORIA.md](HISTORIA.md)) |

## Lo que queda abierto

- [ ] **A/B de velocidad frente a no tener el journal**: hoy su ganancia está documentada como coste
  de escritura y como tiempo de recuperación, no en tokens/s
  ([ARQUITECTURA.md](ARQUITECTURA.md) y la pregunta abierta de [COMO-EMPEZO-ESTO.md](COMO-EMPEZO-ESTO.md)).
  Para cerrarlo: un banco pareado.
- [ ] **Política de compactación**: hoy la decide un tope de diseño y no está medida
  ([ARQUITECTURA.md](ARQUITECTURA.md)). Para cerrarla: medir cuándo conviene consolidar segmentos.
- [ ] **Aislamiento entre brazos**: la vía de incompatibilidad *borra* la entrada, así que dos brazos
  que apuntan al mismo directorio se purgan entre sí (su coste está contado en
  [ARQUITECTURA.md](ARQUITECTURA.md)). Hoy lo esquiva un kv-disk propio por brazo; para cerrarlo hace
  falta decidir entre directorios por brazo o cambiar el camino del borrado.
- [ ] **Reanudar transferencias asíncronas interrumpidas**: hoy el resto se limpia al arrancar
  ([ARQUITECTURA.md](ARQUITECTURA.md)). Para cerrarlo: trabajo de motor.
- [ ] **Identidad por contenido**: la idea transferible nº 1 ([LO-PROPIO.md](LO-PROPIO.md)); exige
  separar «esta entrada no es compatible» de «esta entrada se va»
  ([ARQUITECTURA.md](ARQUITECTURA.md)).
- [ ] **Desacoplarlo del motor** (dirección del 23-12, en [ARQUITECTURA.md](ARQUITECTURA.md)): una
  interfaz de almacenamiento estable y pruebas de recuperación propias permitirían reutilizarlo en
  otros motores de inferencia. Sería trabajo de motor: sin medir y sin presupuestar.
