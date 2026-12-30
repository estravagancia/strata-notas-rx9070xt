# Addendum 7 (24-12-2026): v0.2.41 adoptada — motor `0.1.93.2` (tramo P17)

> Índice de la serie: [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md) (el corte original y la tabla de addenda).
> Anterior: [Addendum 6 (22-12-2026): la era `.36` se revisó contra las bases nuevas — y decidí **no** avanzar](CAMBIO-DE-ERA-ADDENDUM-06.md) · Siguiente: [Addendum 8 (29–30-12-2026): P18 medida y aparcada — la base se congela y llegan los portes sueltos (motor `0.1.93.3`)](CAMBIO-DE-ERA-ADDENDUM-08.md)

# Séptimo Addendum (24-12-2026): v0.2.41 adoptada — motor `0.1.93.2` (tramo P17)

El 23-12 quedó declarada la política de esperar y la candidata única `.38`. El 24-12 upstream
publicó seis versiones más en un día (`.36.1 → .41`, motores `0.1.88 → 0.1.93`) y la candidata
cambió: **la decisión del usuario fue avanzar sobre `v0.2.41` (motor `0.1.93.2`)**. El re-plantado
del tramo se llamó P17. Ramas: `local/up15-base-0241` (tip `b931c3063`) y
`local/up15-rebase-0241` (tip `5a9eefc88`), respaldadas en el bare del USB.

## Por qué esta vez sí, y por qué fue caro

La fase A (fan-out de seis sondeos, uno por tag) encontró el motivo del coste: todas las versiones
≥ `.37` contienen el mega-commit `642d27b6a` («Qwen4-35B-A3B engine overhaul», 756 ficheros), que
**reescribe `core/conversation_*`, nuestra propia zona del CacheKV y el journal**. La reconstrucción
en seco lo confirmó: la serie se detiene en el primer o segundo commit del motor y **12 de nuestros
commits chocan** (CacheKV, journal F1–F3–F4–F6, índice del espejo, escritor asíncrono, IL-mmvq,
stamps, register); unos 280 restantes replayan idénticos con `-w` (range-diff: 276 `=`). La
recomendación fue `.41` porque acumula todo lo anterior. Ninguna de nuestras cosas fue absorbida por
upstream en ninguna versión hasta `.41` (método: `git cherry` y `git grep` de nuestros símbolos sobre
cada tag → cero).

## La decisión de diseño del tramo: re-plantar la variante mmB

El IL-mmvq que planté en la era (variante mmB sobre sus tablas `1202`) no aplicaba en seco sobre
`.41`: el IL nuevo de upstream es solo para NVIDIA (sm_121/sm_86) y la estructura de los ficheros
cambió. La decisión del usuario («mmb») fue **re-plantarlo sobre el código nuevo**, con el criterio
de siempre intacto: IL con tablas medidas en esta tarjeta, antes que opt-in con tablas de otra.

## Los gates, y los tres rojos nuevos

El build sobre `v0.2.41` salió verde a la segunda (la primera caída fue del guion: omitió
`-DCMAKE_HIP_FLAGS`; la fuente de ese valor es el `CMakeCache.txt` del árbol anterior, nota ampliada
en la memoria de la fuente). El ctest completo (517 tests) dio los 5 rojos conocidos del baseline
**más tres nuevos**:

- `mmvq_il_parity`: 165 celdas FAIL, **todas de IQ4_XS** (sonda de unicidad: `uniq -c` → 165 IQ4_XS;
  los demás formatos pasan). Aquí no existe ningún modelo IQ4_XS y el formato no lo usa nadie de lo que
  corre en la caja, así que el usuario decidió **apagar el IL para ese formato** (celdas a 0 en las
  tablas `1202`, commit `39da4982e`), y el test se ajustó para **saltar las formas que el motor no
  usaría** imprimiendo el salto (commit `5a9eefc88`): quedó verde con `196 SKIP` contados y su
  recuento pasa a auditarse en cada era.
- `native_dense_types_parity` y `arch_defaults_test`: dos desajustes **de upstream** entre su test y
  su código en `.41` (las sondas lo aíslan: uno ni toca nuestro IL; el otro depende de ficheros que
  nuestra serie no toca en ninguna era). Quedan documentados como rojos ajenos, sin tocar.

## Lo que se midió del IL sobre la base nueva, y el veredicto

El banco de micro-mediciones (`--bench`, dos pasadas frias, 384 celdas) dice que la tabla `1202`
re-plantada **sigue ganando donde gana**: mediana Q5_K **+32,7 %**, Q4_K **+19,4 %**, Q3_K **+16,6 %**,
Q6_K **+14,1 %**; IQ3_S **+0,0 %**. Y el A/B de brazo completo ON vs OFF (n=4 por brazo, orden
alternado, `audit-bench.py` conforme: chunk 15616 idéntico en los 8, run2 válido en todos) dio
**paridad en run2**: ningún Δ supera su propia banda (chat +3,1 % ±3,2; 4K −1,3 % ±5,5; 16K +1,4 %
±6,2; agente −0,9 % ±2,5). La lectura encaja con el fuente: en nuestro brazo el IL no actúa en T=1 ni
en la verificación de spec5 (6 columnas). Veredicto: **mmB sigue default-ON** — ni beneficio ni coste
medido en QFN; la ganancia existe para familias de pesos que aquí no uso. Los Qwen4 ni se prueban:
sus tipos (Q8_0/BF16/F32) no están en la puerta del IL. Muestras del banco: 8 ejecuciones válidas en
la fuente, **no publicadas aquí** por ser un resultado neutro.

## La factura de VRAM que descubrí midiendo, y lo que se recuperó

Al relanzar con `0.1.93.2`, el caché de expertos en VRAM bajó **de 4.058 a 2.969 slots (−26,8 %,
−2,07 GiB)**. La causa se leyó comparando dos arranques con la MISMA cmdline: v0.2.37+ empaqueta en
VRAM 128 matrices densas (+1.293,5 MiB) y los dos cabezales Q6_K (+497,3 y +94,2 MiB), y sube la
reserva tras el caché de 256 a 512 MiB. Es consecuencia del overhaul ajeno, no un defecto nuestro ni
un cambio de config. Consecuencia metodológica seria: **los valores absolutos de tok/s de este tramo
no son comparables con los de `.36` e inferiores** (menos expertos residentes, más swaps); los A/B
internos del tramo siguen valiendo. Apagar `STRATA_Q6_PACKED` devuelve **1.885 MiB** y **+1.006
slots** (medido en banco y confirmado en producción); su entrada con todas las cifras, en
[LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A17. El A/B completo de velocidad con el chunk fijado queda
**pendiente por decisión del usuario**.

## Promoción a componente y swap de los cinco configs

El 24-12 a las 11:00, `0.1.93.2` se promocionó a componente instalado (`add-build`, tres ficheros,
116.473.788 B) y los cinco configs IQ3_S apuntaron a él (backups `terminal/_old/*.pre-01932`). El
lector `strata-vision` pasó a estar **compilado del árbol `.41`** y sustituido en el propio
componente: la prueba funcional por el protocolo real del serve dio salida **bit-idéntica**
(3.932.180 B, sha `ca2cb9d8…`) con el lector anterior; el `--version` del hijo del lector se
verifica después del rearme con `sha256sum /proc/<pid>/exe`. Los tres brazos Qwen4 **no se
tocaron**: siguen en el árbol `0236b-mmb-q4lite`, con la decisión de moverlos o no aún abierta.

## 26-12: la escalera sigue hasta v0.2.44 y el veredicto vuelve a ser esperar

Barrido de las tres siguientes (`.42/.43/.44`, motores `0.1.94/.95/.96`): linaje lineal sobre la
base, **ninguna de nuestras cosas absorbida**, **#879 sigue sin arreglo hasta `.44`**, nuestros seis
knobs sin cambios en el rango y los 21 knobs nuevos del rango pertenecen a modelos y plataformas que
no uso. El rebase en seco sobre `.44` se detiene en `63f6b9f27` (nuestro porte de los guards de
bucle a `server.py`, que upstream tocó +166/−45). **Veredicto: sin nueva base por ahora**; si algún
día se rebasa, candidata única `.44`. La espera anterior (hasta `.38`) quedó así superada por los
hechos: avancé a `.41` un día después de decidir no avanzar a `.38`, y la regla implícita se
confirmó — el disparador de una era es lo que upstream hace en territorio propio, y esa zona ahora es
justo donde vive nuestro journal KV.

## Qué NO pasó a estas notas en este tramo

El trabajo interno del asistente (la compactación de su changelog, las reglas de sus índices), los
deslizamientos de caracteres de dos sesiones (contados y auditados en la fuente, sin consecuencia para
la configuración de la caja), la plantilla de ventana limpia y sus defectos de guion, y la corrección
de la procedencia de un `.so` propio mal etiquetado: nada de eso afirma nada sobre esta máquina. Lo
que sí se trasladó: el cambio de base con sus gates, la factura de VRAM medida y el knob que la
revierte a medias, la paridad del IL en nuestro brazo, y la decisión de no mover a los Qwen4 todavía.

## Actualización fechada (28-12-2026): cierres posteriores, sin cambio de era

Fragmentos del 27 y 28 de diciembre que completan el séptimo addendum sin tocar sus bloques:

- **`STRATA_Q6_PACKED` (24-12) cerrado el 27-12**: el A/B de velocidad con chunk fijado **no se
  corre** (decisión del usuario). Queda medido el lado de VRAM y acierto: con `=1`, el mismo
  `0.1.93.2` da 2.969 slots y h 61,9–65,3 % frente a 3.975–3.984 slots y h 75,1 % con `=0`
  (≈ −10 pp de acierto); el beneficio en tok/s queda sin medir por decisión. El 28-12 `=0` se
  espejó a los 9 brazos operativos (5 IQ3_S + 4 Qwen4; fuera `journal-test` y glimmer) con
  rollback por brazo en `terminal/_old/<config>.pre-q6packed-mirror`; un brazo recién espejado
  descarta su espejo en disco una vez al arrancar.
- **Expertos en VRAM (27-12)**: auditoría de capacidad, calentamiento y presupuesto de
  adaptación; el A/B de `--adapt-every 1 --adapt-swaps 384` da +1,53 pp de acierto y
  −2,9 % chat / −7,5 % 4K_dec / −10,4 % 16K_dec / −5,2 % agente → **no se adopta** (ADR-U17).
- **ROCm nightly `a20261203` (27-12)**: evaluado y **no adoptable tal cual**; producción sigue
  con `0.1.93.2` y el bundle `10.3.0a20261030`.
- **Journal KV público (27-12)**: veredicto «cerrado temporalmente» y ADR-U16 (sonda de fase 7
  antes de decidir modelo de porte si se asume un P18).
- **Familias**: cuarto brazo Qwen4 (`strata-qwen4-iq3xxs`, GSQ-RCO IQ3_XXS, 26-12 noche) y brazo
  glimmer indexado (motor `strata-glimmer 0.1.94`, sin mediciones). Los cuatro Qwen4 siguen en
  el árbol `0236b-mmb-q4lite` (`.36b`), con la decisión de moverlos abierta.
- **Origin**: re-checks del 27 y 28-12 sin novedad — máximo `v0.2.44`, `origin/main` en
  `464a7bde8`, veredicto sin P18 sin cambio; si se rebasa, candidata única `.44`.
