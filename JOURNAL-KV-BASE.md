# Journal KV: la base verificable de lo que existe

Esta página separa los dos planos que [JOURNAL-KV.md](JOURNAL-KV.md) mezclaba: aquí está **lo que el
journal KV hace hoy**, tal como lo sostienen los parches publicados en este repo y el árbol del motor;
la crónica y la procedencia están en la página de entrada, y la idea de usarlo fuera de Strata (no
construida) en [JOURNAL-KV-INDEPENDIENTE.md](JOURNAL-KV-INDEPENDIENTE.md).

Lo que se afirma aquí se puede re-auditar con los diffs de
[patches/era-actual/journal-kv/](patches/era-actual/journal-kv/) (diseño, plan y fases F1–F4) y
[patches/era-actual/journal-kv-0234/](patches/era-actual/journal-kv-0234/) (la misma cadena
re-plantada sobre v0.2.34, que añade el parche de la fase F6). Ojo a la distinción (añadida el
30-12): esos dos conjuntos son el **origen** del diseño fase a fase; el **portador en producción**
hoy es la serie acumulada sobre v0.2.41 con los tres portes del 30-12
([series-engine-v0.2.41-ports.patch](patches/era-actual/series-engine-v0.2.41-ports.patch), 5.345
líneas; verificada: contiene el arreglo del índice del espejo, 1 coincidencia de su comentario de
referencia). Las generaciones intermedias (`.35`, `.36`, `.41` sin portes) están al lado, en la misma
carpeta, y su mapa, en [patches/README.md](patches/README.md). Los ficheros del motor citados son
del árbol en `~/Strata-upstream`: los `.cpp` bajo `engine/src/core/` y las cabeceras `.hpp` bajo
`engine/include/strata/core/`; el código de cada fase está en su parche.

## Alcance: qué es y qué no es

Es el **formato propio de Strata** para la caché de conversación en disco: un fichero de sesión
v1/v2, una cadena de segmentos por etapa y un índice `STKVIX1`/`STKVIX2`. No es un formato de
intercambio entre motores ni una promesa de portabilidad: el payload de cada capa K/V es la
representación de este motor, y una entrada está ligada a un modelo, una configuración y una versión
del engine. Lo que sí es transportable es el mecanismo; de eso trata la página de la propuesta.

## La entrada en disco

- Un directorio de caché por brazo: `run-<pid>` en la caché desechable, `persistent` en la caché que
  sobrevive al reinicio (`--conversation-cache-persist`). Un `.lock` en la raíz impide dos engines
  sobre el mismo directorio.
- Cada entrada es un directorio con el número de serie: `stage-<k>.bin` es la imagen completa de la
  etapa `k` (base); `stage-<k>-seg<n>.bin`, con `n ≥ 1`, es un delta añadido después. La base
  conserva su nombre `stage-k.bin` también en entradas con cadena v2.
- `index.bin` es el índice de la entrada; `async-pending` es el directorio de staging de la escritura
  asíncrona, y el arranque lo borra (una transferencia interrumpida no es reanudable).
- Permisos y dueño se comprueban en el arranque y en `recover()`: directorios del usuario, sin
  escritura para grupo ni otros; los ficheros de sesión se crean `0600` en Linux.

## Session file v1 y v2

Fuente: `conversation_file.cpp` / `conversation_file.hpp` y la fase F1.

- **Cabecera de 64 bytes**, little-endian: magic de 8 bytes (`STRSESS\x01`), versión `u32`, tamaño de
  cabecera `u32`, huella del modelo `u64`, huella de configuración `u64`, tamaño del payload `u64`,
  dos `u64` reservados (cero) y el hash de los primeros 56 bytes (`session_hash64`, semilla 0). El
  lector rechaza magic, hash, versión fuera de `{1, 2}`, reservados no nulos o tamaño que no cuadre.
- **Payload**: geometría, rango de capas, indicador de vector de control, checkpoint vivo, lista de
  checkpoints y lista de capas K/V. Cada vector y cada recuento es longitud-prefijado y se valida
  contra los bytes que quedan y contra los límites del runtime antes de reservar memoria.
- **Checkpoint**: ids de tokens, imágenes (inicio y hash), vectores de estado (`gdn`, `ple`, `tails`,
  `dead`, `block_pos`) y `used`.
- **Por capa K/V**: 7 `i64` en v1 (`format`, `cells`, `heads`, `head_dim`, `page_size`,
  `pooled_rows`, `idx_dim`), y un octavo `row_base` en v2; después las 5 partes con su longitud
  (`k`, `v`, `k_scale`, `v_scale`, `pooled`).
- **Versión**: un fichero es v2 solo si alguna capa tiene `row_base != 0`; una imagen completa sale
  byte a byte como v1. El lector v2 entiende v1 (`row_base = 0` implícito) y rechaza versiones
  mayores.
- **Cierre**: 16 bytes de trailer con el hash del payload y la marca `STRSEND\x01`; ambos se
  verifican antes de dar el fichero por bueno.
- **Escritura**: fichero temporal al lado del destino, `fsync` del fichero, `rename` atómico y
  `fsync` del directorio; prefiltro de espacio libre en disco antes de escribir.
- **Identidad**: modelo y configuración entran en la cabecera; el lector compara ambos con lo que
  espera el runtime y rechaza el fichero antes de parsear el payload si no coinciden. Esa identidad
  es la que ata una entrada a un engine, un backend y un juego de ajustes; no viaja entre motores.

## Segmentos, cadena y compactación

Fuente: `conversation_disk.hpp`, `conversation_disk_async.hpp`, `conversation_snapshot.cpp`,
`conversation_cache.hpp` y las fases F2–F4, F6.

- **Delta**: un segmento `stage-k-seg<n>.bin` cubre las filas `[row_base, row_base + cells)` que
  añadieron tokens nuevos. `row_base` es frontera de página K/V (`journal_page` = 4, el `page_size`
  real del motor) y el delta puede solaparse con el segmento anterior en menos de una página; el
  lector superpone los segmentos en orden y gana el más reciente.
- **Merge de lectura**: `conversation_journal_merge` compone base y deltas validados en una imagen
  con el payload respaldado por fichero (no se materializa entero en RAM); exige coherencia de
  identidad, geometría y `page_size == idx_block` en el indexer.
- **Cuándo se extiende**: solo si la conversación nueva tiene como prefijo estricto los ids vivos de
  la entrada, comparten vector de control e imágenes del prefijo, todos sus checkpoints siguen
  cubiertos, y caben en el presupuesto: máximo 32 segmentos por etapa y la suma de deltas no pasa de
  media base. Editar, rebobinar o cambiar imágenes cae a la escritura completa de siempre.
- **Plan en dos pasadas (F6)**: primero se estima el tamaño del delta y se re-comprueba el
  presupuesto con esos bytes; solo entonces se captura y se escribe. Si no cabe, se avisa
  (`journal delta of … exceeds the compaction budget; whole write instead`) y se escribe la entrada
  entera, que sustituye y borra la cadena vieja. Al llegar al tope de 32 segmentos se cae al mismo
  camino.
- **Presupuesto**: `store_journal` reserva la estimación exacta (más holgura) y el índice v2 se
  contabiliza en `bytes`; la comprobación de la cadena se repite al commitear con los tamaños ya
  escritos, para que un fallo de presupuesto no deje la cadena congelada.
- **Commit de un delta**: el worker escribe los segmentos en staging; al publicar, cada segmento se
  renombra a su entrada y luego se reescribe el índice. Un corte antes del índice deja segmentos que
  el índice no lista, y `recover()` los borra: la cadena anterior sigue entera. Cualquier fallo a
  mitad restaura la entrada y borra lo escrito.
- **Escritura completa**: `store()` crea un directorio de entrada nuevo, escribe las etapas, indexa y
  luego borra las entradas cubiertas (`superseded`). No reescribe el fichero base de una cadena.

## El índice binario (`STKVIX1` / `STKVIX2`)

Fuente: `conversation_disk_index.hpp` y `conversation_disk.hpp` (`index_bytes`, `recover`).

- Un `index.bin` por entrada, escrito en temporal `.index-XXXXXX` + `rename` + `fsync` del
  directorio; límite de 64 MiB; se lee con comprobación de dueño, tipo y permisos.
- Orden de campos: magic (`STKVIX1` o `STKVIX2`), compatibilidad del modelo/build/configuración,
  serie, `used`, indicador de vector de control, número de etapas, bytes totales, checkpoint vivo,
  recuento y lista de checkpoints; y solo en v2, por cada etapa: número de segmentos y por segmento
  `(row_base, cells, bytes)`.
- Al final, checksum FNV-1a de 64 bits (no es un hash criptográfico).
- `recover()` al arrancar: valida checksum, magic, compatibilidad, geometría y la cadena entera
  (empieza en fila 0, contigua —salvo el solape de menos de una página—, no encoge, tamaños de
  fichero iguales a `bytes`); ante cualquier inconsistencia descarta la entrada entera. Borra restos
  `.index-*` y segmentos no listados por el índice; un `run-*` viejo se elimina al abrir.
- El índice no guarda el payload: la autoridad es el fichero de sesión, que se valida al restaurar.

## Pruebas que cubren esto (inventario)

En el árbol del motor y en los parches publicados:

- `conversation_file_test`: round-trip v1/v2, `row_base`, rechazo de versión y de cabeceras
  incoherentes.
- `conversation_kv_delta_test`: la propiedad `completa == base + delta` byte a byte, estimación de
  tamaño, negativa a producir delta con base fuera del alcance, y costura de página.
- `conversation_journal_test`: forma de entrada v1/v2, extensión y cadena de N segmentos, base que no
  se reescribe, edición/imágenes/vector que no extienden, presupuesto, corte tras renombrar, hueco en
  cadena que descarta, tope de 32 segmentos, F6 (el presupuesto se mide con los bytes reales antes de
  capturar) y merge de base más deltas.
- `conversation_disk_test`, `conversation_disk_async_test`, `conversation_persistent_test`: entrada
  segmentada, commit asíncrono y recuperación tras reinicio.

## Lo que esta base no promete

- **No es portable entre motores ni entre modelos**: la cabecera y el payload están ligados a la
  identidad del motor; cambiar de motor es trabajo de adaptación, no copiar ficheros.
- **Hash no criptográfico**: detecta corrupción accidental; no autentica. Los ficheros son privados
  del usuario y se restauran solo los que escribió este engine.
- **No hay política de compactación medida**: hoy decide el tope de diseño (32 segmentos o media base)
  y no está medido cuándo conviene consolidar antes.
- **Aislamiento entre brazos**: la vía de incompatibilidad **borra** la entrada; dos brazos que
  compartan directorio se purgan entre sí. Es la debilidad estructural descrita en
  [ARQUITECTURA.md](ARQUITECTURA.md).
- **Transferencias asíncronas interrumpidas**: no se reanudan; el resto se limpia al arrancar.
- **Velocidad**: no hay A/B del journal frente a no tenerlo; su ganancia está documentada como coste
  de escritura y tiempo de recuperación ([LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A11 y
  [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md)). Lo que falta por medir está listado en
  [JOURNAL-KV.md](JOURNAL-KV.md).
