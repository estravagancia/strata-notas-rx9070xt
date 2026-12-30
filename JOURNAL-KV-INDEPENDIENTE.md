# Journal KV fuera de Strata: característica por desarrollar

**Fue propuesta (23-12); hoy es librería publicada y ejercicio andado (26–27-12).** La dirección
aceptada (23-12, puntos sobre el journal) se ejercitó de verdad: el journal se extrajo a una librería propia y
publicada —[github.com/estravagancia/kv-journal](https://github.com/estravagancia/kv-journal),
de la misma cuenta que este repo; tags `v0.1.0`→`v0.3.0`, 18/18 pruebas en CPU— y un ejercicio
de integración la consumió desde un Strata limpio con **9 fases en verde y cero acoplamientos de
API**. Lo que sigue **sin hacer**: el pase a la producción de este motor (decisión del usuario:
cerrado temporalmente, ADR-U16) y el andamiaje de escala para ese uso. La crónica con todas las
medidas está en «La extracción pública» de [JOURNAL-KV.md](JOURNAL-KV.md). Lo que sigue en esta
página conserva su valor de ficha para un porteo a **otro** motor: qué habría que tener antes,
qué contrato tiene el componente y qué pasos y criterios seguiría quien lo porte, para que los
pueda leer y ejecutar una persona o una IA sin adivinar; cada punto lleva ahora lo que la
librería ya cerró.

> [!NOTE]
> «Usarlo fuera de Strata» significa **reutilizar el mecanismo** (journal incremental, cadena de
> segmentos, commit atómico, índice versionado, recuperación *fail-closed*, compactación) con un
> adaptador por motor. **No** significa que un fichero de sesión escrito por Strata se pueda
> restaurar tal cual en otro motor: el payload K/V es la representación interna de cada uno y la
> cabecera está ligada a su identidad. La base de lo construido está en
> [JOURNAL-KV-BASE.md](JOURNAL-KV-BASE.md).

> [!IMPORTANT]
> **Estado a 28-12-2026.** La extracción pública (`github.com/estravagancia/kv-journal`, de la
> misma cuenta que este repo) **ya no es un seed anclado**: es una librería publicada con tags
> `v0.1.0`→`v0.3.0` (26 y 27-12, serie actual `v0.3.x`), partida de la rama `local/kvjournal-0236`
> (`a3f930bf8`), con API propia, 18/18 pruebas en CPU (incluida inyección de fallos), documentación
> de posicionamiento y comparación, y medidas con su crudo. El ejercicio de integración sobre Strata
> limpio (26–27-12, sobre `v0.2.36` y `v0.2.44`) quedó **cerrado en verde**: cero acoplamientos de
> API, A/B a 120.031 tokens con primer token **34,9 s → 7,8 s**, restauración entre procesos de
> 79.388 tokens en 0,1 ms (carga `86526 = 79388 reused + 7138 read in 5131 ms`, ~21 s ahorrados)
> y cierre controlado con 79.818 tokens aparcados en 13,0 s y restaurados en 0,0 ms. La cota de
> tamaño resultó ser un rango (25,7–33,8 KB/token con la cuantización K/V de esta caja) y la cota
> de escala, **la RAM de la caja, no la librería** (dos sondas, 27-12: rechazado sin crash con
> presupuesto 2048 MiB; con 4096 MiB se escribe `parked 120031 tokens` y el watchdog aborta a
> ~60,5/62 GiB). Una sesión real de 171.301 tokens no llegó a aparcar y tropezó con el issue
> propio del motor (#481), sin intervención del journal. El objetivo B (independencia de
> `strata::core`) quedó resuelto: tipos renombrados a `kv_journal::{core,kernels,artifact}` y
> lectura cruzada entre versiones en verde.
> La decisión del usuario del 27-12 sigue igual: **como entrada a la producción de este motor,
> cerrado temporalmente** — la estabilidad no viaja con el código extraído; lo que falta es escala
> y andamiaje, no código. **ADR-U16:** si algún día se asume un P18, primero se corre la sonda de
> fase 7 (diff de tipos frontera + rebuild del adaptador + `kvj_flow_test`) sin tocar producción,
> y se decide el modelo de porte con sus números.

## Prerrequisitos en esta caja (antes de prometer nada)

El journal funciona en este equipo y tiene pruebas. Dentro del árbol del motor siguen en vigor los
avisos de esta lista; la extracción a librería (26–27-12, ver «La extracción pública» de
[JOURNAL-KV.md](JOURNAL-KV.md)) cerró varios puntos **de su lado**, y cada bullet lo dice. Los
cuadrados se refieren al motor de esta caja: lo cerrado fuera no viaja dentro sin el pase que
decide el usuario (ADR-U16).

- [ ] **Pruebas de recuperación propias fuera del árbol del motor**: el inventario actual está en
      [JOURNAL-KV-BASE.md](JOURNAL-KV-BASE.md); un verificador independiente y un corpus de ficheros
      (v1, v2, cadena de N segmentos, compactado, cortado a mitad, con hueco, corrupto) permitirían
      comprobar el formato sin compilar Strata. Cierra cuando el verificador coincide con el lector
      del motor en todo el corpus. **Cerrado en la librería**: 18/18 pruebas CPU sobre su propio
      formato (incluida inyección de fallos y recovery) y autocomprobador externo guionizado
      (`tools/external-check.sh`). Para los ficheros que escribe el motor, sigue abierto.
- [ ] **Política de compactación medida**: hoy decide el tope de diseño (32 segmentos o media base),
      en el motor y en la librería. Lo que aportó la librería fue el **coste** de la cadena
      (+0,33 ms a 32 segmentos, acotado por la guarda); la política de cuándo consolidar sigue
      sin medir.
- [ ] **Aislamiento entre brazos**: la vía de incompatibilidad borra la entrada; dos brazos que
      comparten directorio se purgan entre sí. Cierra separando «no es compatible» de «se va».
      **Cerrado en la librería (`v0.2.0`)**: `name_space` + «no usar ≠ eliminar». En el motor,
      sigue en vigor (cada brazo con su kv-disk).
- [ ] **Reanudar transferencias asíncronas interrumpidas**: hoy se limpian al arrancar. Cierra con
      trabajo de motor. **Cerrado en la librería (F4, con caveat)**: manifiesto durable y
      comprometer-o-descartar al abrir; no reanuda byte a byte un corte a mitad de stage.
- [ ] **Identidad por contenido**: la propuesta de [LO-PROPIO.md](LO-PROPIO.md) y
      [ARQUITECTURA.md](ARQUITECTURA.md); sin ella, una clave de entrada no debería ser la línea de
      argumentos entera. La librería dio el paso intermedio (`v0.2.0`): identidad aportada por el
      consumidor y omitir sin borrar. La identidad **por contenido** sigue abierta en los dos lados.
- [ ] **Un segundo consumidor de prueba**: un consumidor mínimo (aunque sea una herramienta sin
      inferencia) que use el contrato de almacenamiento sin los tipos del motor demuestra que la
      interfaz no queda pegada a Strata. **Cerrado por el ejercicio (26–27-12)**: un adaptador
      fuera del árbol consumió la API pública sin tipos del motor, con cero acoplamientos
      registrados; la librería trae además un test de consumidor (`kv_journal_consumer_test`).
      Como patrón estable dentro del motor, sigue abierto.
- [ ] **Presupuesto y medida de esa separación**: trabajo de motor en `~/Strata-upstream`, con gates
      y medición; este repo no re-mide. El ejercicio ya puso precios a la ruta externa (restauración
      y cotas, en `docs/INTEGRATION-EXERCISE.md`); lo que falta es el presupuesto del pase a
      producción (P18).

Mientras los puntos del motor sigan abiertos, la casilla «desacoplarlo del motor» de
[JOURNAL-KV.md](JOURNAL-KV.md) sigue sin marcar para la producción de esta caja (decisión
ADR-U16). La vía como librería para **otros** consumidores ya no es una dirección: es un repo
publicado con pruebas y medidas.

## Contrato mínimo del componente

Separación en dos piezas: **componente de almacenamiento** (genérico, sin GPU ni tipos del motor) y
**adaptador del motor** (captura y restaura el K/V de su runtime).

Datos que el componente manipula:

- una **entrada**: identidad de la configuración, prefijo de tokens e imágenes, checkpoints y una
  cadena de segmentos por etapa;
- un **blob de sesión**: cabecera con identidad y versión, payload con geometría/rango/estado/capas
  K/V y hash de corrupción (ver [JOURNAL-KV-BASE.md](JOURNAL-KV-BASE.md));
- un **índice**: nombre de índice versionado, cadena `(row_base, cells, bytes)` por etapa, serie,
  contador de uso y checkpoints, con checksum.

Operaciones que el contrato tendría que ofrecer:

| operación | qué hace | qué garantiza |
|---|---|---|
| `open/recover` | abre el directorio y limpia restos del índice y segmentos no listados | ante cualquier incoherencia descarta la entrada entera; dueño y permisos comprobados; un solo proceso por bloqueo |
| `buscar_extensible` | dada una conversación nueva, devuelve la entrada que puede crecer | solo prefijo estricto, misma identidad de vector e imágenes, checkpoints cubiertos y presupuesto disponible |
| `estimar_delta` | mide el tamaño que ocupará el delta antes de capturarlo | se llama antes de capturar; si no cabe, no se captura |
| `commit_delta` | publica los segmentos delta y reescribe el índice | visibilidad atómica: o cadena nueva completa o cadena anterior intacta; base nunca reescrita |
| `escribir_completo` | escribe una entrada nueva e invalida las cubiertas | camino de respaldo cuando no hay prefijo o no cabe un delta |
| `restaurar` | compone base y deltas validados en una imagen | valida identidad, geometría, cadena y checksums antes de entregar |
| `compactar` | reescribe una cadena como base nueva | mismo resultado observable que la escritura completa |
| `verificar` | comprueba cabeceras, hashes, índice y cadena sin confiar en memoria | pensado para una herramienta externa y para pruebas |

Invariantes no negociables: prefijo inmutable; identidad comprobada antes de parsear; *fail-closed*
ante cualquier duda; presupuesto y trabajo comprobados antes de capturar; nombres y permisos
privados; la base de una cadena jamás se reescribe en sitio.

Lo que queda del lado del **adaptador del motor**: extraer el K/V por capas y filas/páginas, definir
la página y el bloque del indexer, producir el checkpoint del estado que no se puede recalcular,
calcular la identidad (modelo + ajustes que cambian el significado de las celdas + versión/backend) y
decidir el tamaño del trozo nuevo.

## Mapa de referencia en los parches publicados

Todo lo que siguió la implementación de Strata está en este repo; el árbol del motor es
`~/Strata-upstream`, no se publica entero, y cada fase tiene su diff:

- [patches/era-actual/journal-kv/](patches/era-actual/journal-kv/): diseño, plan y fases F1–F4
  (`conversation_file.cpp/.hpp`, `conversation_snapshot.cpp/.hpp`, `conversation_cache.hpp`,
  `conversation_disk.hpp`, `conversation_disk_index.hpp`, `conversation_disk_async.hpp`,
  `generate.cpp`).
- [patches/era-actual/journal-kv-0234/](patches/era-actual/journal-kv-0234/): la cadena completa
  re-plantada sobre v0.2.34 (diseño, plan, F1–F4) y su parche 0007, la fase F6 (plan en dos
  pasadas). El arreglo del índice del espejo (A15) **no** está en estos parches: lo contienen las
  series acumuladas [series-engine-v0.2.36.patch](patches/era-actual/series-engine-v0.2.36.patch),
  [series-engine-v0.2.41.patch](patches/era-actual/series-engine-v0.2.41.patch) y su variante con
  los portes del 30-12 [series-engine-v0.2.41-ports.patch](patches/era-actual/series-engine-v0.2.41-ports.patch)
  (sonda 28-12: el
  comentario `failed here with "disk index exceeded reservation"` aparece en las dos primeras; cuando se
  escribió esta nota, el 23-12, solo estaba en la primera. Re-sondeado el 30-12: la variante
  `-ports`, que es la que está en producción, también lo lleva).
- `generate.cpp` en el árbol del motor: `journal_plan` y `enqueue_disk` muestran el orden
  «estimar → recomprobar → capturar → commit → volver a completo si algo se niega».

Para entender el mecanismo antes de portar, el orden de lectura recomendado es: base de formato
(session file y su lector), `conversation_journal_merge`, `store_journal` y su `recover()`, y al
final `journal_plan` como ejemplo de integración en un motor.

## Pasos para portarlo a otro motor (para una persona o una IA)

Estos pasos son la forma que habría que validar; se validaron sobre un Strata limpio con el
ejercicio de integración (26–27-12, 9 fases en verde). En un motor **distinto** de Strata no se
ha ejecutado ninguno.

1. **Leer las dos páginas**: esta y [JOURNAL-KV-BASE.md](JOURNAL-KV-BASE.md). No dar por hecho que
   las funciones o tipos de Strata existen en el motor destino. No hace falta sacar el código del
   árbol: el journal está publicado como librería con `find_package(kv_journal)` en
   [github.com/estravagancia/kv-journal](https://github.com/estravagancia/kv-journal) — ese puede
   ser el punto de partida.
2. **Abrir una rama en el motor destino** (no en este repo de notas) y anotar el commit de partida.
   Para llama.cpp, el punto de partida es su repositorio oficial
   ([ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp), consultado el 23-12-2026): su guía
   de compilación está en su propio README, y **esta página no afirma nada sobre su formato de
   sesión ni sobre sus funciones de caché**; hay que leerlas en la versión que se compile y anotar
   el commit consultado.
3. **Localizar en el motor destino** dónde se guarda y restaura el estado de una conversación
   (caché K/V por capas y posiciones, estado recurrente, tokens e imágenes) y si puede leerse solo
   la cola nueva sin copiar todo el snapshot. Sin eso, el journal no tiene de dónde capturar un
   delta.
4. **Definir la identidad**: ficheros del modelo, cuantización, ajustes que cambian el significado
   de las celdas, versión y backend. Separar desde el principio «no compatible» (no reutilizar) de
   «se va» (borrar por presupuesto o porque otra entrada la cubre).
5. **Mapear el K/V a filas/páginas**: una fila lógica por token (o la unidad que use el destino),
   página y bloque de indexer explícitos, y la fórmula de solape de la página parcial igual que en
   la base. Si el motor no puede exponer filas, el primer paso es conseguirlo antes de seguir.
6. **Implementar el blob de sesión**: cabecera con magic/versión/identidad, payload por capas con
   longitudes, hash de payload y de cabecera, trailer de fin; escritura temporal con `fsync` y
   `rename` atómico. El formato de Strata es una plantilla, no un formato compartido: si se adopta,
   o se respeta su magic/versión y sus validaciones, o se define uno propio con la misma disciplina.
7. **Implementar el índice y la recuperación**: versión en el magic, cadena contigua con
   `(row_base, cells, bytes)`, checksum, comprobación de dueño/permisos y bloqueo del directorio;
   al arrancar, descartar la entrada entera ante hueco o tamaño que no cuadre y borrar los restos
   no listados.
8. **Cablear el camino de commit** con el orden de F6: buscar extensible, estimar, recomprobar el
   presupuesto con los bytes estimados, capturar, escribir a staging, renombrar segmentos,
   reescribir el índice, y caer a la escritura completa ante cualquier negativa. Nada de capturar
   antes de saber que cabe.
9. **Escribir las pruebas antes de medir**: ver la lista de aceptación de abajo. Solo cuando pasen
   tiene sentido medir velocidad o tamaño en el motor destino.

Reglas para una IA que lea esta página: los hechos del motor destino se comprueban en su código o
su documentación con fecha y versión; lo que no esté comprobado se marca como inferencia `[I]`; no
se copian afirmaciones de Strata como si fueran del motor destino; y ningún paso se da por hecho
sin la prueba que lo cubre.

## Criterios de aceptación (cuándo se puede decir «usa el journal»)

- [ ] Propiedad **completo == base + delta** byte a byte en las combinaciones de precisión y modo K/V
      que se vayan a usar.
- [ ] Editar, rebobinar o cambiar imágenes **no** produce delta falso: cae a escritura completa.
- [ ] Corte simulado a mitad de un commit (tras renombrar un segmento y antes del índice) deja la
      cadena anterior íntegra y recuperable.
- [ ] Hueco, duplicado o tamaño incoherente en una cadena descarta la entrada entera, no la mezcla.
- [ ] Tope de segmentos y presupuesto comprobados **antes** de capturar (el caso F6: con los bytes
      reales, no con cero).
- [ ] Restaurar tras reinicio reproduce el estado y la continuación de la conversación; si el motor
      no garantiza determinismo, se declara qué se compara.
- [ ] Un segundo proceso sobre el mismo directorio es rechazado por el bloqueo.
- [ ] Coste de escritura y tiempo de restauración medidos en el motor y la máquina destino, con
      condiciones dichas.

Que estas pruebas pasen no demuestra que el journal sea más rápido: eso exige su propia comparación
pareada en el motor destino. Aquí no hay ninguna hecha.

## Límites, riesgos y lo que no se afirma

- **No es interoperabilidad de K/V entre motores.** El payload es la geometría y el formato del
  motor que lo escribió. Portar el journal es portar el mecanismo, no los ficheros.
- **Licencia**: los parches del journal en el motor son nuestros pero siguen la licencia de Strata
  (MIT) y no llevan licencia propia declarada ([CREDITOS.md](CREDITOS.md)). La librería publicada
  sí declara las suyas: MIT-0 para lo original del proyecto y la MIT de Strata para lo extraído
  (su `LICENSE` y `LICENSES/`, con un `NOTICE.md` que enlaza esta cuenta de créditos). Antes de
  llevarlo a otro proyecto, revisar la compatibilidad con su licencia.
- **Seguridad**: los hashes son de corrupción accidental, no criptográficos; los ficheros son
  privados del usuario y pueden contener información de la conversación en las celdas K/V. No se
  comparten ni se exponen.
- **Alcance**: n=1, Linux y ROCm en esta caja; nada de esto está verificado en otro hardware, otro
  backend ni otro motor. La ganancia de velocidad del journal frente a no tenerlo sigue sin medida.
