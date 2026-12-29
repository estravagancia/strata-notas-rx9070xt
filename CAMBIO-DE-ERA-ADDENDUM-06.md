# Addendum 6 (22-12-2026): la era `.36` se revisó contra las bases nuevas — y decidí **no** avanzar

> Índice de la serie: [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md) (el corte original y la tabla de addenda).
> Anterior: [Addendum 5 (21-12-2026): v0.2.36 adoptada — motores `0.1.87.1` y `0.1.87.2`](CAMBIO-DE-ERA-ADDENDUM-05.md) · Siguiente: [Addendum 7 (24-12-2026): v0.2.41 adoptada — motor `0.1.93.2` (tramo P17)](CAMBIO-DE-ERA-ADDENDUM-07.md)

# Sexto Addendum (22-12-2026): la era `.36` se revisó contra las bases nuevas — y decidí **no** avanzar

Este addendum no trae una adopción: trae la decisión contraria, tomada con sondas hechas. Sirve
para que quien lea estas notas dentro de seis meses no vuelva a pagar el mismo sondeo.

## La escalera oficial sobre nuestra base (sonda del 22-12)

`git fetch --tags` + `git merge-base --is-ancestor` en todos los pares: linaje **lineal**
`v0.2.36 → v0.2.36.1 → v0.2.37 → v0.2.38`, con `origin/main` solo 2 commits de documentación y
docker por delante de `.38`. Los números de componente salen de leer el propio árbol en cada tag
(`engine/CMakeLists.txt:13`):

| base | motor | tamaño sobre la anterior | contenido que nos toca | estado aquí |
|---|---|---|---|---|
| `v0.2.36.1` | 0.1.88 | 4 commits | hotfix del pp-pool **solo NemoChonk** + documentación | irrelevante (NemoChonk descartado); absorbido por `.37` |
| `v0.2.37` | 0.1.89 | 11 commits | monolito `642d27b6a` «Qwen4-35B-A3B engine overhaul» (756 ficheros, 136k inserciones), cuantización BF16 del cabezal MTP blk.40, fix de una puerta QSA inactiva en 16 GiB | absorbido por `.38` |
| **`v0.2.38`** | **0.1.90** | 39 commits (9 merges) | familia **Muse-Glimmer** con motor limpio y backends SYCL/Metal/HIP/Ada, repaquetado sin pérdidas para HIP, catálogo ISTA GSQ-RCO oficial | **candidata única** si algún día se avanza |

Corregimos una nota nuestra del addendum anterior: decir que `.36.1` «no es ancestro de nuestra
rama» seguía siendo cierto, pero **sí lo es de `.37` y `.38`**, así que la lectura útil es que las
tres quedan absorbidas y solo hay una puerta que abrir.

## Qué pasó con nuestras cosas (los negativos, con su mando)

- **Ningún parche nuestro fue absorbido.** `git ls-tree -r --name-only v0.2.38 | grep -iE
  'conversation_disk|journal'` → solo un fichero del panel de control, ajeno al subsistema;
  `STRATA_JOURNAL_KV` y `STRATA_DISK_CACHE_ASYNC`, ausentes en `.37` y `.38` (`git grep -c`, sin
  salida). El **journal KV sigue siendo nuestro trabajo** y nuestros `env` seguirían haciendo falta
  después de cualquier adopción hasta la `.38`.
- **#879 sigue sin arreglo.** `git log v0.2.36..v0.2.38 --grep '#879' -i`, `--grep non-finite -i`
  en el mismo rango, y `git log v0.2.38..origin/main --grep non-finite -i`: los tres **vacíos**. Lo
  que `.37` incorpora es refuerzo del manejo (no conservar la caché al terminar ante un `nonfinite`)
  —contención, no arreglo [atribución abierta: inferencia sobre el contenido del commit]—.
- **El interruptor de ruteo sigue apagado de fábrica** en `.38`. Cita leída en su fuente
  (`engine/src/program/generate.cpp:19660`): «STRATA_ROUTE_TAIL_SKIP: OFF BY DEFAULT on every
  backend (owner decision 2026-11-19…)». Nuestro A14 (+19,45 % chat) no lo trae ninguna release.
- `STRATA_ADAPT_MID` sí está presente en `.38`.

## El coste de esperar, medido en seco (esta es la parte útil del addendum)

Una reconstrucción en seco de nuestra serie sobre `.37` y `.38` —no un rebase real: una sonda que
se detiene donde dolería— **paró en el commit 2/262** (`0a535fd1d`, el port CacheKV+IL-HIP) con
conflictos en tres ficheros: `conversation_cache.hpp` (±459 líneas), `native_mmvq.cu` (±1458) y
`generate.cpp` (±7661). Todo atribuible al monolito de `.37`: `git log --oneline v0.2.36..v0.2.38
-- <los tres>` devuelve solo `642d27b6a` y `c7e819cf8`, y `git log v0.2.37..v0.2.38 -- <los tres>`
está **vacío** — es decir, `.38` no agrava lo que ya rompió `.37`. A eso se suma que las variantes
nuevas de `il_cc()` de `.38` (1201/121/861) tocan el mismo territorio de nuestra variante mmB →
conflicto garantizado [inferencia].

Comparado con la era anterior: el rebase sobre `.36` fue **limpio, cero conflictos**. La diferencia
no es cuántos commits hay por delante, sino si upstream tocó **nuestro territorio**. De ahí la regla
que dejé escrita: **el coste de una era de captura es proporcional a lo que se cambie en el
territorio propio**; acumular releases que no lo reescriben añade trabajo mecánico, y el salto duro
ya está pagado dentro de `.38`.

Trampas de sonda registradas: los *pathspecs* de git con un nombre suelto (`q4_main.cpp`) dan
falsos negativos sin el glob `*ruta*`; y el `range-diff` después de un `rebase --abort` es
degenerado (todo sale igual porque la rama sonda no se movió) — lo que cubre la sonda es **el
punto de parada y la lista de conflictos**, no el range-diff.

## La decisión del usuario y sus gatillos (22-12)

**No se abre fase de captura ahora.** Racional declarado: el comportamiento actual gusta y casi solo
se usa IQ3_S; el beneficio medido hoy para ese brazo es **cero**. Candidata única futura: `.38`.
Gatillos para abrirla: (a) que aparezca en el catálogo oficial un pack de la **sucesora** de
Flash-Next, o (b) mejoras medibles para los modelos actuales.

**Vigilancia de deriva**, sin recordatorio automático, en cada pase de revisión de upstream:
`git log <base>..<tag> -- engine/src/program/generate.cpp engine/src/kernels/cuda/native_mmvq.cu
engine/include/strata/core/conversation_cache.hpp`. Si varios releases seguidos pisan el núcleo,
proponer era de captura en vez de acumular el salto. Y al llegar la fase: evaluar **retirar portes**
que upstream ya cubra de forma nativa —los knobs nuevos `STRATA_SLOT_CKPT_*` (puntos de control entre
arranques) se solapan con nuestro dolor del prefills en frío, y `STRATA_CONV_CACHE_GDSF` (desalojo
GDSF) con nuestra idea abierta de desalojo— para encoger la serie y abaratar eras futuras. Se
contaron **+259 knobs nuevos en `.37`** y **+266 −29 en `.38`** (método: `git diff v0.2.36..<tag>
-- terminal/data/settings-register.json | grep -cE '^\+\s+"name"'`), la mayoría de otras plataformas;
los que tocan nuestro perímetro están nombrados arriba, y `q4_rdna23.cu/.hpp` salen tocados por el
monolito — posiblemente favorable al brazo Qwen4 [inferencia], a verificar en una fase B.

## Lo que sí se midió en esta jornada dentro de la era (sin cambiar de base)

Dos cosas, ambas dentro de `0.1.87.2`, y ninguna abre ni cierra era:

- **Referencia con la configuración actual** (pasada `ref872` del 22-12): chat 88,56 / agente 86,56
  / prefill 2.372-3.322-3.302. Es la tabla que sustituye a la «configuración de validación» del
  14-12, con su muestra publicada en [benches/0.1.87/2026-12-22-ref872-iq3-s/](benches/0.1.87/2026-12-22-ref872-iq3-s/).
  Al hacerla apareció una corrección de método que afectaba a todas las tablas del repo: el banco
  **siempre** midió a temperatura 0; el campo `temperature` de los configs de brazo es decorativo.
- **Un A/B de vocabulario de borradores, cerrado sin cambio**: la aceptación sube +2,75 puntos de
  forma consistente y la velocidad no se mueve. Descarte con su medida, en A16 de
  [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md).

## Qué NO pasó a estas notas en este tramo

El trabajo interno del asistente (el orden de sus índices y su coste, las reglas de git), el barrido
de forks y proyectos ajenos sin consecuencia medida para esta caja, y la serie de sondas sobre la
calidad del texto generado por el propio motor —cuatro deslizamientos de caracteres en una sesión
larga, con su recuento y un reproductor que no los reproduce—: nada de eso es una afirmación sobre
la configuración de esta caja ni sobre su rendimiento. Lo único que sí se trasladó es la conclusión
que cambia decisiones: **un candidato de modelo nuevo (Muse-Glimmer-1.5-30B) descartado por
aritmética antes de gastar un brazo**, anotado en [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md).

---

