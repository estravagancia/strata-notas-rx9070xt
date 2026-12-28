# Journal KV: su historia, dónde se mide y lo que más es nuestro

Esta página es un **mapa y una crónica**: reúne dónde está documentado y medido el journal KV de
K/V —el espejo incremental de la caché de conversación—, cómo nació, y qué más de este repo es
nuestro de principio a fin (el arreglo del índice y las series acumuladas). Las cifras de medida
viven en sus tarjetas (cada número tiene su ficha en su documento y aquí solo se enlazan); las
excepciones son citas verbatim de la sesión y la memoria de la época, con su fecha y su fuente,
que son el material de la crónica.

> [!NOTE]
> Si vienes a por números, ve a sus tarjetas: A11 y A15 en [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md),
> las tablas en [RESULTADOS.md](RESULTADOS.md) y el método para leer el registro en
> [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md).

Estado: implementado de diseño a gates (F1–F6), nuestro, y **hoy acoplado al motor del árbol**.
Lo que existe y cómo se verifica está en [JOURNAL-KV-BASE.md](JOURNAL-KV-BASE.md); la idea de
usarlo fuera de Strata (propuesta, no construida) en
[JOURNAL-KV-INDEPENDIENTE.md](JOURNAL-KV-INDEPENDIENTE.md).

**Actualización 27-12-2026:** la extracción pública del journal (`kv-journal`) queda **cerrado
temporalmente** como archivo/puerta de entrada (la estabilidad no viaja con el código extraído);
el ejercicio de integración sobre Strata limpio midió 34,9 s → 7,8 s al primer token a 120.031
tokens y un techo ~150k atribuido a la RAM de la caja. Si se asume un P18, se corre antes la sonda
de fase 7 (ADR-U16). Detalle en [JOURNAL-KV-INDEPENDIENTE.md](JOURNAL-KV-INDEPENDIENTE.md).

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
`STRATA_JOURNAL_KV=1`). Cada fase pasó sus gates (cpu-check 230/230 en F1–F2, que sube a 231/231
desde F3 con el test nuevo, y gate HIP).

La fase 5 era la ventana de producción — y en ella, esa misma tarde, apareció **el defecto**. La
regla de presupuesto se comprobaba con los bytes mal contados, así que cada turno se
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
- Hoy el journal vive en el motor de producción (`0.1.93.2`), junto al escritor asíncrono y las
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

## El arreglo del índice: encontrado usándolo nosotros (21-12)

El segundo gran «nuestro» del subsistema nació de un fallo **nuestro** en producción. El 21-12,
con el brazo de la configuración actual (spec5kv16) y la sesión viva a 163-164k tokens, la captura
a disco se escribía y fallaba al commitear (`disk index exceeded reservation`); en los dos
reinicios siguientes el espejo arrancó con `indexed 0 entries` → dos prefills en frío de 46-47 s.
El cable leído en fuente propia lo delató sin ambigüedad: **subsistema 100 % nuestro**, y la causa
era una asimetría entre nuestras dos rutas de escritura — la del journal reservaba el tamaño real
del índice y la de la escritura completa sumaba **1 MiB fijos por etapa**, que a ese tamaño de
entrada reventaba la reserva.

El método fue el de siempre (fuente: el diario de la noche del 21-12 en la memoria de
`~/Strata-upstream` y la ficha [A15](LO-QUE-FUNCIONO.md)):

1. **Exportar la conversación real antes de parar la producción** (153 mensajes) y extenderla
   sintéticamente hasta ~170k con un replayer propio, turno a turno, para que los checkpoints
   salieran solos. El corpus quedó versionado
   (`bench/data/conv-diskindex-20261221.json`) para futuros ensayos de forma larga.
2. **Reproducir con material real**: último éxito `committed 130801`, primer fallo `failed
   133683`, **102 fallos** en esa ejecución.
3. **Arreglo mínimo** (15 líneas en una cabecera: calcular el tamaño real del índice antes de
   reservar), commiteado `b4ab5b803` con stamp `52ff5940d` → componente `0.1.87.2`.
4. **Verificar en dos niveles**: los cinco tests del subsistema, 5/5; y la ejecución dirigida con
   el binario reconstruido → **0 fallos** (antes 102), 62/62 capturas. En los reinicios del
   usuario esa tarde: `indexed 5 entries` (antes 0) y restauraciones de 90.424 y 152.351 tokens en
   menos de un segundo.
5. **Cerrar el hueco de familia**: los árboles q4lite (Qwen4) no llevaban el fix; se promovió
   también el 23-12 con un árbol nuevo, validado con el replayer contra un objetivo de 150.000
   tokens (0 fallos, `indexed 8 entries` tras reinicio). La reutilización efectiva por un turno
   posterior en Qwen4 **no** se probó — está declarado.

La lección que el propio repo sacó de aquí está en A15: nuestros subsistemas se auditan igual que
las ideas ajenas — reproducir, acotar la frontera, arreglar mínimo, verificar en dos niveles.

## Las series acumuladas: seis generaciones de divergencia, nada absorbido

El journal no viajó solo: vive dentro de una cadena de re-plantaciones que mantiene nuestro
trabajo sobre el motor a medida que upstream avanza. El inventario fichero a fichero, con su
estado, está en [patches/README.md](patches/README.md); el porqué del corte de eras, en
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md). Resumen de la cadena (todo lo nuestro; lo tomado de fuera
está atribuido en [CREDITOS.md](CREDITOS.md)):

| Generación | Base | Qué lleva de nuestro |
|---|---|---|
| era anterior | 0.1.49–0.1.57.x | el porte CacheKV (idea del fork de kinoyu-ai) y su tabla de estado |
| 5 divergencias | v0.2.16 (20-11) | fixes de compilación del porte IL, endurecimiento del servidor con imágenes, build con ROCm 10.3 |
| 4 parches | v0.2.31 (15-12) | carrera en `close()` del serve, guard de índice en el host q4-lite, guard del test de paridad bf16, re-porte de la caché asíncrona con nuestro cambio «esperar en vez de saltar» |
| serie journal | v0.2.33 (18-12) | el journal KV fase a fase (F1–F6, la crónica de arriba) |
| diff acumulado | v0.2.34 (18-12 noche) | la misma cadena re-plantada sobre la base del día |
| serie | v0.2.35 (19-12 noche) | la misma serie re-plantada que la generación siguiente, sin el arreglo del índice (la ventana K/V elástica viaja como interruptor del motor, no como parche) |
| serie actual | v0.2.36 (21-12) | journal + asíncrono + mmB + guards + stamp + **el arreglo del índice de arriba** |

Y un dato de la sonda del 22-12 (sexto addendum de [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md)):
**ninguna de estas series fue absorbida por upstream hasta `v0.2.38`** — `conversation_disk*`,
`STRATA_JOURNAL_KV` y `STRATA_DISK_CACHE_ASYNC` no existen en `.37`/`.38`. Re-sondeado el 26-12
hasta `v0.2.44`: seguimos con cero absorción (el mando, en el séptimo addendum). Cualquier adopción
futura seguiría necesitando nuestros `env`.

**Lo que NO es nuestro, dicho en la misma página** (la frontera completa en
[CREDITOS.md](CREDITOS.md)): el CacheKV original es del fork de kinoyu-ai (lo nuestro fue el
re-porte y el ajuste «esperar en vez de saltar»); la ruta IL-mmvq es del fork de bsorensen110
(porteo y control de paridad, nuestros); las guardas anti-bucle son del fork de AlligatorDan; el
knob `STRATA_ROUTE_TAIL_SKIP` es opción del propio motor con la pista y el valor de un fork de
pemwong; y la receta `spec5kv16` es de PolyStrata.

## El mapa: qué vive dónde

| Qué | Dónde |
|---|---|
| Definición en una línea | [GLOSARIO.md](GLOSARIO.md), entrada «journal KV» |
| Base verificable de lo que existe (formato, cadena, índice, recuperación, pruebas) | [JOURNAL-KV-BASE.md](JOURNAL-KV-BASE.md) |
| Propuesta de usarlo fuera de Strata (no construida, sin medir ni presupuestar) | [JOURNAL-KV-INDEPENDIENTE.md](JOURNAL-KV-INDEPENDIENTE.md) |
| Arquitectura, diagrama con la rama de rechazo y riesgos conocidos | [ARQUITECTURA.md](ARQUITECTURA.md), «por qué el journal KV es un subsistema y no un apaño» |
| Diseño y plan, en markdown: plan de **5 fases** (F1–F5, siendo F5 el despliegue) | [patches/era-actual/journal-kv/](patches/era-actual/journal-kv/) — los dos primeros parches. La F6 no tiene plan en markdown: entró después, como parche adicional (0007 en [journal-kv-0234/](patches/era-actual/journal-kv-0234/)) |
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
  que apuntan al mismo directorio se purgan entre sí (la descrita en
  [ARQUITECTURA.md](ARQUITECTURA.md), «la debilidad estructural»). Hoy cada brazo lleva su propio
  kv-disk (el diagrama de [ARQUITECTURA.md](ARQUITECTURA.md)); para cerrarlo hace
  falta decidir entre directorios por brazo o cambiar el camino del borrado.
- [ ] **Reanudar transferencias asíncronas interrumpidas**: hoy el resto se limpia al arrancar
  ([ARQUITECTURA.md](ARQUITECTURA.md)). Para cerrarlo: trabajo de motor.
- [ ] **Identidad por contenido**: la idea transferible nº 1 ([LO-PROPIO.md](LO-PROPIO.md)); exige
  separar «esta entrada no es compatible» de «esta entrada se va»
  ([ARQUITECTURA.md](ARQUITECTURA.md)).
- [ ] **Desacoplarlo del motor** (dirección del 23-12, en [ARQUITECTURA.md](ARQUITECTURA.md)):
  una interfaz de almacenamiento estable y pruebas de recuperación propias permitirían reutilizarlo
  en otros motores de inferencia. Sería trabajo de motor: sin medir y sin presupuestar. La
  propuesta, sus prerrequisitos y la ficha para portarlo están en
  [JOURNAL-KV-INDEPENDIENTE.md](JOURNAL-KV-INDEPENDIENTE.md).
