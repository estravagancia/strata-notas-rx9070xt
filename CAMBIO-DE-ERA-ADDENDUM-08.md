# Addendum 8 (29–30-12-2026): P18 medida y aparcada — la base se congela y llegan los portes sueltos (motor `0.1.93.3`)

> Índice de la serie: [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md) (el corte original y la tabla de addenda).
> Anterior: [Addendum 7 (24-12-2026): v0.2.41 adoptada — motor `0.1.93.2` (tramo P17)](CAMBIO-DE-ERA-ADDENDUM-07.md)

## Lo que publicaba el addendum 7, y qué pasó después

El séptimo addendum cerró el 26-12 con dos afirmaciones vigentes entonces: «sin nueva base por ahora»
y «si algún día se rebasa, candidata única `.44`». El 29-12 upstream ya estaba en `v0.2.46` (motor
`0.1.98`) y probé la baza siguiente de la serie — la llamé **P18**, un rebase completo sobre `.46`.
Salió más cara y más lenta de lo esperado, y el desenlace cambió la estrategia de la era: en vez de
seguir re-plantando la serie sobre bases nuevas, **la base P17 queda congelada y se portan
correcciones de upstream una a una**. Esta nota cuenta esa decisión con sus medidas, incluido un brazo
de control que construí para averiguar de quién era la culpa.

## P18 (29-12): gates casi limpios y un A/B de −9 a −11 % ⇒ aparcada

La serie se re-plantó completa sobre `v0.2.46` (rama `local/up16-rebase-0246`, worktree aparte, tip
`7f8857221`): ninguna de nuestras cosas fue absorbida por upstream tampoco en `.45`/`.46`. Los gates:
ctest con el mismo baseline de rojos de siempre **más uno nuevo** (`conversation_snapshot_test_ckpt_async`),
py-serve verde con sus rojos preexistentes excluidos, paridad IL OK. El A/B de velocidad en ventana
limpia, misma suite corta, chunk fijado a 16, `STRATA_Q6_PACKED=0` en ambos brazos:

| brazo | motor | run2 chat | run2 4K_dec | run2 16K_dec |
|---|---|---|---|---|
| P17 (producción, componente `0.1.93.2`) | v0.2.41 + nuestra serie | **86,09** | 66,4 | 70,6 |
| P18 (`build-rocm103d-0246-mmb`) | v0.2.46 + nuestra serie | **76,34 (−11,3 %)** | 60,1 (−9,5 %) | 64,4 (−8,8 %) |

(cifras re-auditas el 30-12 por mí con `bench/audit-bench.py` sobre las ejecuciones de la fuente
`2026-12-29-2304-p18-off` y `…-2308-p18-on`, igual que las del texto del banco; caveat: el P18 tenía
**más** slots de caché de expertos — 4095 frente a 3984 — y aun así iba ~10 % más lento.)

**Decisión del usuario: P18 aparcada.** No se estampa versión ni se promociona a componente; la rama
queda como prototipo. Con ella se aceptó la estrategia nueva (palabras del usuario: «siempre que no se
toque producción»): base congelada en P17, cada corrección de upstream en su rama `port-*` con su
build, ctest y A/B, y los descartes registrados.

## El brazo de control (30-12): la merma no era nuestra — la idea fue del usuario

Para separar «nuestra serie sobre la base nueva» de «la base nueva a secas», construí un segundo
checkout con **upstream `v0.2.46` pelado, sin ningún parche nuestro** (worktree `~/Strata-upstream-base-0246`,
solo el tag). Y lo ejecuté en esta caja. Lo que sentí en carne propia de entrada: el `v0.2.46` pelado
**no enlaza su test de layouts de expertos** (un fichero declara 7 parámetros y el otro define 8) y
**no conoce `--conversation-cache-dir`**, que es nuestro porte del disco — hubo que quitárselo del
config de control. Las dos ejecuciones abortadas por eso quedaron documentadas en la fuente.

La comparación (mismo modelo, chunk 16, suite corta; re-auditada el 30-12 por mí):

| ejecución | run2 chat |
|---|---|
| P17 (v0.2.41 + nuestra serie) | **86,09** |
| P18 (v0.2.46 + nuestra serie) | 76,34 |
| v0.2.46 **pelado** (control) | **75,27** |

Lectura: nuestra serie sobre `.46` rinde lo mismo que el pelado (76,34 vs 75,27: dentro del ruido) y
ambos van ~10–12 % por debajo del P17. **La regresión está en upstream `.42–.46` en esta caja**
(inferencia con la salvedad declarada en la fuente: el control corría sin kv-disk propio y con más
slots; el sesgo refuerza el resultado, no lo debilita). Con esto la congelación de P17 dejó de ser una
corazonada: está medida. Y el motivo del bajón del 29-12 en el A/B de P18 deja de ser misterio: casi
todo el −11 % es la base, no nuestro trabajo.

## Los portes sueltos (30-12): cuatro probados, tres adoptados, uno descartado

Recolección: entre `v0.2.41` y `v0.2.46` hay 539 commits; los que tocan nuestro núcleo (program, core,
serve) son 112. Se porteó lo que tenía pinta de servir aquí, cuatro cherry-picks con el hash original
en el mensaje. Gates en ventana limpia: build verde, ISA OK, ctest con los **mismos 11 rojos que ya
tenía P17 pelado** (probado uno a uno sin los portes — son fixtures e ISA de esta caja, no de los
portes), y un rojo nuevo real. El resultado, porte por porte:

| porte | ← upstream | qué arregla | veredicto |
|---|---|---|---|
| `ea1392578` | `96c093d49` (#11228) | conversación spill: un snapshot idéntico se descartaba en `drop_superseded`; protege el kv-disk/journal nuestro | **adoptado** |
| `50bf2d73f` | `521f582cf` (v0.2.46) | el guard contra el `#879` (ver la sección de abajo) | **adoptado** |
| `4b43152b0` | `8f301fa62` (#11144/#11150) | serve: argumentos numéricos de las tool-calls conservados + `charset=utf-8` en JSON/SSE — la API que uso a diario | **adoptado** |
| `3953136fc` | `f9d15a26f` | banderas NaN por fila en ventanas grandes + re-probe del suffix lookup | **descartado** |

El descartado tiene su motivo concreto: **no es un parche suelto, es un eslabón de una cadena de
cuatro** que toca el mismo par de ficheros (`d12889f91` → `1080bd06f` → `f9d15a26f` → `eabe265b5`).
Traído solo, deja la política de borradores incoherente con su propio test: `draft_policy_test` rojo.
La zanja (biseción con ramas desechables) lo probó: PASS en P17, FAIL con el porte, PASS al revertir.
Traer la cadena completa sería un cambio de política de especulación y exigiría su propio A/B; no valía
la pena por una bandera de NaN.

La adopción de los tres no fue un cherry-pick nuevo sobre la serie: la serie `local/up15-rebase-0241`
avanzó por **fast-forward** hasta `d54676f46` — el árbol exacto que se testeó, byte a byte, así que los
hashes de las verificaciones siguen valiendo y el binario ya estaba construido. **Vuelta atrás**: tag
`pre-ports-up15-20261230` sobre `5a9eefc88` (el tip anterior a los portes). Trampa que pagué en el
intento: el primer cherry-pick lo hice sobre la rama del checkout principal — que es solo portadora de
memoria y docs — y pidió conflicto; la serie P17 vive en `up15`. Abortado sin tocar nada.

## Y aprendí el suelo de ruido de mi propia caja (lección de método)

Durante el proceso medí la rama de portes dos veces «contra la referencia del día anterior» y salieron
−3…−8 % en decode. Puestas las dos ramas **en la misma ventana, alternadas A-B-B-A, con el mismo
perfil sembrado**: el efecto desapareció. Los auto-controles (el MISMO ejecutable comparado consigo
mismo) dieron el suelo: **±5…10 % en decode y ±8 % en chat en pases sueltos con la suite corta**. Es
decir: las medidas de esa mañana eran ruido entre días, y la suite corta con n=2 no resuelve efectos
menores de ~10 %. La regla y sus números están en [RESULTADOS.md](RESULTADOS.md) §El método, y cambia
cómo leo desde aquí cualquier A/B pequeño: por eso el veredicto honesto de los portes fue «neutros en
velocidad», y lo que decide su adopción es lo que arreglan, no lo que rinden.

## Promoción a componente: motor `0.1.93.3` en producción (30-12)

El 30-12, en ventana limpia: compilación del árbol (≈5,5 min con la caja libre), stamp `c539885a1`
(solo la cadena de versión: `0.1.93.2 → 0.1.93.3`), promoción a componente instalado con `add-build`,
reescritura de los cinco configs IQ3_S (backups `terminal/_old/*.pre-01933`) y rearme del brazo de
producción con `strata-vision` compilado del mismo árbol. Verificado tras el rearme: el servicio
responde y el proceso en marcha es `0.1.93.3` con la línea de siempre (MTP `--spec 5`, techo 262.144,
suelo de la guarda 256 MiB, `STRATA_Q6_PACKED=0`) y el log declara el cabezal borrador MTP cargado,
que es la comprobación fija de cada arranque. El arranque del control ADR-044 (el brazo QFN usa MTP,
no dflash2) quedó comprobado y sin discrepancia que preguntar: es lo que su config declara desde el
cierre del A/B del drafter que abajo se enlaza.

Rollbacks a dos niveles, nada destruido: el componente `0.1.93.2` sigue instalado con sus configs en
`_old/`, y a nivel de serie basta `git branch -f local/up15-rebase-0241 pre-ports-up15-20261230`.
La config publicada está en [configs/0.1.93.3/](configs/0.1.93.3/) (diff con la del `.93.2`: los dos
`exe`, nada más); las series completas de parches sobre `v0.2.41` con los portes están en
`patches/era-actual/series-{engine,serve}-v0.2.41-ports.patch` (apply-check verde sobre un árbol
desechable del tag, 30-12).

## El `#879` (hallazgo del 30-12): el arreglo existe, y ya lo llevamos puesto

El 26-12 escribí arriba que «#879 sigue sin arreglo hasta `.44`». Era cierto entonces y dejó de serlo:
el arreglo es `521f582cf`, entra en upstream **`v0.2.46`** — y es exactamente lo que porteé el 30-12
como `50bf2d73f`. Su mensaje describe el mecanismo tal cual: en tarjetas de ≤20 GiB (cita **esta
misma RX 9070 XT**) el empaquetado in-place de Q8_0 hacía que el kernel leyera pesos int8 como
escalas FP16 → logits NaN/Inf. Es decir: mi búsqueda del 30-12 con `grep '#879'` hasta `.45` daba
vacío porque el fix está en `.46`, un tag más allá de lo barrido. El defecto no es teórico: ya lo documenté en episodios reales de esta caja (seis bajo `0.1.69`
y dos más el 18-12 a 28.547 y 36.199 tokens; la entrada, actualizada con este hallazgo, en
[LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md)). Con nuestros densos en Q6_K el guard es inerte en
nuestra config (inferencia por la auditoría de interruptores del 26-12, sin sonda específica) — lo
adopto igual, porque lo que arregla ya me pasó.

## El A/B del drafter en el QFN: dflash2 probado y rechazado (30-12)

Prometido desde el 23-12 («el dflash2 no se toca en el QFN») y por fin medido en la base actual, con
el mismo ejecutable en los dos brazos y orden A-B-B-A: el borrador dflash2 **sube la aceptación de
+29 puntos y aun así rinde ~13 % peor en el decode largo**. El veredicto completo con su tabla está en
[LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md); el MTP del QFN no se toca, y el dflash2 de los brazos
Qwen4 es otra decisión con otro perfil de coste, sin reabrir.

## Lo que no sé / límites de esta nota

- No re-establecí la baseline de tok/s tras el salto a `0.1.93.3`: **los absolutos publicados del
  22-12 no cruzan la frontera**; solo valen las comparaciones internas a cada lado. La capacidad
  (`slots`) de los arranques del 30-12 no se buscó.
- Las muestras de las cinco familias de ejecuciones del 29-30-12 (P18, control, portes, drafter) quedan
  en la fuente con sus logs y ventanas (`~/Strata-upstream/bench/`); **no se publican aquí** como
  muestras: los veredictos van con las cifras re-auditadas, y el contador de brazos-run publicados de
  la era **no se mueve** (sigue en 34).
- El rojo `ckpt_async` que el 29-12 atribuía al bloque `0bcab671d` de upstream quedó en entredicho y
  se resolvió al día siguiente como **flake de `-j8`** (dos reproducciones y tres PASS aislados). La
  lista de rojos conocidos de los guiones subió a 11 nombres y la de py-serve a 7.
- La causa de los dos run2 colapsados del árbol port-fixes (chat −8,5…−10,5 %, prompts cortados) queda
  **sin explicar**; quedó como advertencia para lecturas de run2 ajenas.
- Sin cobertura: los brazos Qwen4 (siguen en el árbol `.36b`, decisión abierta), el brazo glimmer (sin
  mediciones), y el resto de `docs/` de cualquier proyecto ajeno. La rama local del brazo de control no
  está respaldada en el bare del USB (decisión pendiente en la fuente).
- P19 no existe: último tag `v0.2.46`; la estrategia de portes sueltos es mientras tanto.
