# Arquitectura de la caja: qué encaja con qué y dónde toca cada mejora

Este documento es el mapa. Si buscas una cifra, no estás en el sitio correcto: está en
[la portada de resultados](RESULTADOS.md). Aquí solo explico **por dónde pasa el trabajo** y qué pieza
propia o ajena actúa en cada tramo. Lo dibujé así por lo mismo que digo bajo el diagrama: para
no confundir una mejora con otra.

Los diagramas están en mermaid porque son texto: se pueden releer en el fuente y auditar con
un `grep`. Cada uno lleva su pie diciendo lo que **no** muestra.

## Por dónde pasa un token

```mermaid
graph TD
  A["cliente: editor, agente, chat"] --> B["motor: versión propia, base oficial + nuestra serie"]
  B --> C["cabezal borrador: MTP o DFlash2"]
  C --> D["verificación en el modelo grande: IQ3_S o Qwen4"]
  D --> E["ruteo de expertos MoE"]
  E --> F["caché de expertos en RAM y VRAM"]
  B --> G["memoria de clave y valor: ventana elástica con techo alto"]
  G --> H["guarda de RAM: suelo de RAM libre"]
  G --> I["espejo en disco: kv-disk por brazo"]
  I --> J["journal KV: añadir el trozo nuevo"]
  I --> K["escritor asíncrono"]
  J --> L["índice del espejo: arreglado por nosotros"]
  L --> M["relectura tras reinicio sin volver a calcular"]
```

Qué toca cada mejora publicada, para no confundirlas:

| tramo | pieza | de quién es | dónde está su medida |
|---|---|---|---|
| cabezal y especulación | `--spec`, MTP, DFlash2 w4 | ajena, con receta de un tercero | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A12 |
| ruteo de expertos | `STRATA_ROUTE_TAIL_SKIP=7` | **knob del propio motor**; la pista y el valor, de un fork externo | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A14 |
| memoria K/V | ventana elástica y techo alto | interruptores del motor; la decisión y la medida, nuestras | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A13 |
| espejo en disco | **journal KV** (F1–F6) | **nuestra**, de diseño a gates | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A11 |
| espejo en disco | escritor asíncrono | idea de un fork (CacheKV); el porteo y el ajuste, nuestros | [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md) |
| índice del espejo | arreglo del defecto de indexación | **nuestra** | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A15 |
| kernels | IL-mmvq en su variante mmB | portación nuestra, elegida sobre la de upstream con paridad medida | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A10 |

**Qué no muestra el diagrama:** cuánta memoria usa cada tramo y cuál es el cuello de botella
real. En esta caja el límite medido es la RAM del sistema, no la VRAM; la tarjeta aguanta la
configuración y la RAM es la que pone el techo
([HARDWARE.md](HARDWARE.md)).

## Lo nuestro: por qué el journal KV es un subsistema y no un apaño

(Todo lo del journal KV, en un sitio: [JOURNAL-KV.md](JOURNAL-KV.md).)

Antes, cada turno de una conversación larga reescribía la caché entera en disco
(alrededor de 1,9 GB en sesiones de más de 100.000 tokens). Ahora se añade el trozo nuevo
como segmento y se reescribe el índice. La parte importante no es el append: es el **camino
de rechazo**, que es lo que hace que se pueda confiar en el fichero.

```mermaid
graph TD
  A["fin de turno"] --> B{"cabe el delta dentro del presupuesto?"}
  B -- "si" --> C["escribir segmento aparte"]
  C --> D["renombrar cada segmento a su sitio y fsync del directorio"]
  D --> E["reescribir el índice por una copia versionada y renombre"]
  E --> F["commit: la entrada queda visible"]
  B -- "no" --> G["avisar y escribir la entrada entera"]
  G --> H["la cadena queda compactada en una entrada única"]
  F --> I{"al arrancar: firma, compatibilidad y suma de comprobación correctas?"}
  E -- "corte a mitad" --> I
  I -- "no" --> J["rechazar la entrada y limpiar restos"]
  J --> K["prefill en frío: se paga, no se corrompe"]
  I -- "si" --> L["restaurar por segmentos"]
```

Qué hay implementado, leído de los diffs publicados
([patches/era-actual/journal-kv-0234/](patches/era-actual/)):

- escritura temporal con **renombre atómico y `fsync` del directorio**, e índice versionado con
  su propia firma (`STKVIX1`, `STKVIX2`): el plan del diseño y su fase F3 lo describen, y en
  la fase F1 el lector valida la firma de la cabecera y su suma de comprobación antes de fiarse
  del fichero;
- arranque **a la defensiva**: `recover()` descarta entradas con firma, compatibilidad o suma
  mala y limpia los restos del índice;
- el presupuesto del delta se comprueba **con los bytes reales antes de capturar** (la fase F6
  corrigió justo eso, después de que una sesión viva se quedara congelada escribiendo y
  tirando ~100 GB de SSD: cero corrupción, el rechazo aguantó).

Qué **no** está medido, y queda dicho en vez de deducido:

- no hay un A/B de velocidad del journal frente a no tenerlo: su ganancia está documentada como
  coste de escritura y como tiempo de recuperación;
- la política de compactación (cuándo conviene escribir entero a propósito) no está medida, hoy
  la decide un tope de diseño;
- un caso concreto de comportamiento compartido entre brazos: la vía de incompatibilidad
  **borra** la entrada, así que dos brazos que apuntan al mismo directorio se purgan entre sí.
  Coste real: dos ciclos de reinicio de prueba y 1,2 GB huérfanos.

**Qué no muestra el diagrama:** las fases F1–F6 y sus gates. Están en los parches
publicados fase a fase, y esa es la materia prima para auditar el diseño.

## La debilidad estructural que reconozco

La caché en disco se indexa por la línea de argumentos completa del motor. Cambiar un flag
invalida una caché cuyo contenido seguiría siendo perfectamente aprovechable — y no solo deja
de aprovecharla: la vía de incompatibilidad la descarta. Es decir, hoy tengo una caché que
**se destruye** al cambiar una opción que no afectaba al contenido.

Hoy, la identidad de una entrada es, en la práctica:

```text
argv completo del motor  ->  clave de la entrada  ->  si no coincide: descartar
```

Una identidad por contenido sería, en principio:

```text
modelo + tokenizador + cuantización + compatibilidad de ejecución + prefijo + estado de posiciones
```

Pero esto es una **propuesta, no algo que exista aquí**, y no es cambiar la clave y ya:
mientras el camino de incompatibilidad borre entradas, una clave por contenido permitiría
reutilizar y el propio motor la borraría igual. Lo primero sería separar «esta entrada no es
compatible» de «esta entrada se va». La autocrítica completa, con las fuentes de fuera y lo que
otros sí hacen, está en [LO-PROPIO.md](LO-PROPIO.md).

## Los riesgos de lo nuestro, dichos en voz alta

| pieza | riesgo conocido | qué lo cubre hoy |
|---|---|---|
| journal KV | un corte eléctrico en medio de una escritura | renombre atómico + `fsync` + índice versionado + `recover()`; hay pruebas de proceso muerto en el árbol del motor |
| journal KV | que el journal crezca y no se compacte nunca | hoy lo corta el tope de diseño (media base), con aviso legible; no hay política medida |
| journal KV | que una entrada incompatible se quede a medias | diseño *fail-closed*: se rechaza y se escribe entero |
| escritor asíncrono | que el corte llegue con la transferencia a medias | el resto se limpia al arrancar: una transferencia interrumpida no es reanudable |
| arreglo del índice | que el arreglo se applique mal a otra base | la serie se reaplica sobre cada tag con sonda en seco; `v0.2.38` quedó sin avanzar por eso |
| `STRATA_ROUTE_TAIL_SKIP=7` | que cambie las respuestas y no solo la velocidad | control de distribuciones hecho; comparación de respuestas generadas, **pendiente** |

Y una dirección, dicha como propuesta y no como trabajo hecho (23-12, aceptada de una revisión
externa — [OBSERVACIONES-EXTERNAS.md](OBSERVACIONES-EXTERNAS.md)): **desacoplar el journal KV del
motor**. Hoy el journal es nuestro de diseño a gates, pero vive acoplado al árbol del motor; como
componente independiente —interfaz de almacenamiento estable y pruebas de recuperación propias—
podría reutilizarlo otros motores de inferencia, no solo Strata en esta máquina. Sería trabajo de
motor (en `~/Strata-upstream`), no de estas notas: no está medido ni presupuestado, y hasta que se
mida, esto no cuenta como plan. La propuesta, sus prerrequisitos en esta caja y la ficha para
portarlo están en [JOURNAL-KV-INDEPENDIENTE.md](JOURNAL-KV-INDEPENDIENTE.md); la base de lo que
existe, en [JOURNAL-KV-BASE.md](JOURNAL-KV-BASE.md).

Si quieres leer el código: los diffs de nuestra serie están en [patches/era-actual/](patches/era-actual/)
(series acumuladas sobre la base actual y el journal fase a fase) y el árbol de trabajo es
`~/Strata-upstream`, rama `local/up14-rebase-0236`.
