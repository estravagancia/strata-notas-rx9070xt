# El journal KV: todo lo de este subsistema en un sitio

Esta página es un **mapa**: reúne dónde está documentado y medido el journal KV de K/V, el espejo
incremental de la caché de conversación, y cuenta **cómo nació**. Las cifras de medida viven en sus
tarjetas (cada número tiene su ficha en su documento y aquí solo se enlazan); las excepciones son
citas verbatim de la sesión y la memoria de la época, con su fecha y su fuente, que son el
material de la crónica.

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

## Historia: cómo nació (noche del 17 al 18-12-2026)

La crónica sale de la sesión de opencode donde ocurrió
(`ses_d7a2b3521ffeui52zynkHTqSuw`, título «lee memoria», en `~/Strata-upstream`, del 17-12 21:07
al 18-12 14:47) y de la memoria de ese proyecto (`decisiones.md` ADR-U11 y
`archive/fase-journal-kv.md` de `~/Strata-upstream/.opencode/`). Las fechas y horas son las de
esa sesión; las citas van verbatim.

### El disparador: lentitud sin pausa, vista en uso real

La noche del 17-12 el usuario llevaba una sesión larga de trabajo (cerca de 100.000 tokens) sobre
la producción de la caja y volvió a ver caídas de velocidad. Las «ideas normales» (memoria,
swap) ya se habían agotado, así que preguntó, a las 23:17:

> «si esto fuese un momento de ideas locas... ¿qué se te ocurre a ti para poder llegar a
> solucionar esto? vale cualquier idea (las normales ya las sabemos)»

La asistente respondió con una lista numerada de ideas, todas etiquetadas como no verificadas. La
**idea 3** era el germen de esto:

> «**Journal KV incremental en disco** — hoy cada captura transfiere ~1,4 GB completos por
> generación (los `transfer_bytes` del log). Un formato append-only de bloques nuevos solo
> reduciría writer/`waited`/parked dos órdenes de magnitud. Es un feature nuestro
> (conversation_disk.hpp), lo podemos diseñar nosotros mismos.»

El usuario puso el filtro que después rigió todo el proyecto — «me gustan todas excepto las que
interfieren con la calidad» (23:21) — y dio luz verde: «empezamos!!!» (23:22).

### Primero las «normales», y el muro que dejaron ver

Antes del journal se atacaron las ideas baratas de la lista: zram (swap comprimido) y un shim de
`mlockall` (bloquear las páginas del engine para que el driver no las mueva). Funcionaron a
medias: las pausas del driver bajaron de 11 al día a 2, pero **el muro seguía** — a ~106.000
tokens quedaba ~1 GB de RAM libre y las caídas aparecían *sin* pausa. Ahí la lectura del registro
dio la pista dura (23:58, cita de la asistente):

> «cada turno a ~113k dispara una **reescritura completa del snapshot en disco** — `queued 113802
> tokens; capture_ms=330 transfer_bytes=1.85 GB` (...) O sea: para persistir ~700 tokens nuevos,
> el subsistema copia y reescribe **1.85 GB enteros cada turno**»

Ese tráfico se solapaba con el streaming de KV por PCIe (24–28 GB leídos por petición) y con el
swap de expertos: contendían por el mismo bus. La idea 3 dejaba de ser una ocurrencia y pasaba a
ser «el candidato a culpable principal de la lentitud sin pausas».

### El nacimiento (18-12, 00:01–00:22)

A las 00:01 el usuario respondió «si por favor, seguimos innovando :)». En menos de tres minutos
la asistente lanzó un subagente de solo lectura — sesión `ses_d7989c16dffe…`, «Map KV session
file layout», 00:03 — con el encargo de mapear el formato del fichero de sesión del disk cache
para poder diseñar el append. Con esa base:

- 00:21, el usuario: «crea una rama nueva si lo ves necesario» → rama
  `local/journal-kv-0233` (base sobre el motor `.33`).
- 00:22, el usuario: «crea un plan de desarrollo» → `JOURNAL-KV-DESIGN.md` (formato v2
  *fail-closed*: session file v2 con `row_base`, segmentos `stage-k-segN.bin`, índice `STKVIX2`,
  append atómico con recovery, compactación, restore superpuesto) y `JOURNAL-KV-PLAN.md` (5
  fases, cada una commitea verde). Ambos documentos se publicaron en este repo como los dos
  primeros parches de [patches/era-actual/journal-kv/](patches/era-actual/journal-kv/).

### Una noche de commits (F1–F6), y un defecto encontrado en vivo

Del registro de la época (`archive/fase-journal-kv.md`): F1 `389f62dda` (session file v2, v1
intacto), F2 `887a3e1a8` (captura del delta), F3 `608775f5f` (disk cache segmentado con índice v2
y recovery fail-closed), F4 `912621910` (restore multi-segmento y activación por
`STRATA_JOURNAL_KV=1`). Cada fase pasó sus gates (cpu-check 230–231/231 y gate HIP).

La fase 5 no se llegó a cerrar en el banco: **el defecto apareció en producción esa misma
tarde**. La regla de presupuesto se comprobaba con los bytes mal contados, así que cada turno se
aprobaba, se escribía el delta entero a staging y se rechazaba después: la cadena quedó
**congelada** (176 rechazos «cannot be extended», la entrada fija en 77.515 tokens, ~194
escrituras condenadas) sin caer nunca al write completo. El arreglo (plan en dos pasadas:
estimar, re-comprobar, capturar) fue F6, `c4281bb01`. El stamp `0.1.83.2` se commiteó a
`f05e4cb8f`.

### A producción esa misma noche

La instalación se hizo con un vigilante autocontenido (parar la producción corta la comunicación
con el LLM local, así que el usuario no podía avisar): al parar él el brazo, el script hizo el
`add-build` solo. Los seis brazos quedaron alineados con `STRATA_JOURNAL_KV=1`. Las reacciones
del usuario en la sesión, al día siguiente, son parte del material:

> 08:57 — «y apenas ha habido bajada de velocidad»
> 09:21 — «Por lo que me parece está funcionando mejor de lo esperado.»
> 09:45 — «Las ideas locas funcionan»
> 12:33 — «123.342tk en el reinicio. Me parece increible el poder usar un contexto adecuado a mi
> uso y que vaya relativamente fluido :)»

### Lo que vino después (con sus fichas)

- El A/B off/on del 18-12 y la evidencia en vivo: [benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/](benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/); la era se re-plantó sobre `.34` (P14).
- El defecto del índice, reproducido con material real y arreglado (102 fallos → 0): [A15](LO-QUE-FUNCIONO.md).
- La restauración más grande medida hasta hoy, en uso real: [A11](LO-QUE-FUNCIONO.md).
- Hoy el journal vive en el motor de producción (`0.1.87.2`), junto al escritor asíncrono y las
  guardas: [ARQUITECTURA.md](ARQUITECTURA.md).

### Procedencia, dicha con precisión

«Nuestro de principio a fin» es cierto **frente a forks externos** (no viene de CacheKV ni de
ningún otro repo), pero la genealogía exacta es esta:

| Eslabón | De quién es |
|---|---|
| El disparador (lentitud vista en uso real + pedir «ideas locas») | del usuario |
| El filtro de calidad («excepto las que interfieren con la calidad») | del usuario |
| El diagnóstico del 1,85 GB/turno leído del registro | de la asistente (con datos del log de la caja) |
| La propuesta del journal (idea 3 de la lista) | de la asistente |
| El diseño, el código y los gates (F1–F6) | de la asistente, ejecutando decisiones del usuario |
| Las pruebas en vivo y la promoción a los seis brazos | del usuario (paraba producción, alineaba, judgeaba) |

Y una honestidad más: el journal **no** fue la bala de plata contra la lentitud — las pausas las
curó el shim de mlock, y el journal eliminó la ráfaga de 1,85 GB por turno. Que las caídas
residuales cayeran después es una inferencia del usuario a partir de su uso ([I]); la comparación
formal (banco) sigue abierta — véase «Lo que queda abierto» abajo.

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
