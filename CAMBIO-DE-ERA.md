# Cambio de era: del motor 0.1.57.x al 0.1.62.9x (base v0.2.16)

Este fichero explica el corte que dimos entre el 17 y el 19 de noviembre de 2026: la caja
dejó de ejecutarse sobre los motores `0.1.57.x` y pasó a unos nuevos (`0.1.62.9x`)
construidos sobre una base de Strata distinta. No es una actualización de versión: cambió
la forma de construir y de servir el modelo.

Todo lo publicado en este repositorio hasta el 17-11 pertenece a la **era anterior** y
sigue siendo válido para ella. Lo de la **era actual** va separado, con sus fechas y sus
versiones. Este documento es el índice de las dos.

> **Actualizado el 15-12, extendido el 18-12:** la era actual no quedó congelada en v0.2.16 —
> siguió rebaseándose con upstream hasta v0.2.33 (motores `0.1.65` … `0.1.83.1`; v0.2.34 en
> evaluación). Lo escrito debajo sobre el corte 0.1.57.x → 0.1.62.9x se conserva tal como se
> publicó; los addenda del final cuentan la extensión de la era.

## Las dos eras de un vistazo

| | era anterior (documentada hasta el 17-11) | era actual (desde el 18-11) |
|---|---|---|
| checkout de trabajo | `~/Strata`: línea local anclada en v0.1.45, con serve y documentación espejo de tags oficiales hasta v0.2.15 | `~/Strata-upstream`: clon de Strata anclado al tag **v0.2.16**, sin tocar `~/Strata` |
| motores construidos | 0.1.49 → **0.1.57.91** (el último, sobre la etiqueta v0.2.11 + CacheKV + IL-mmvq) | **0.1.62.90** y **0.1.62.91** (sobre v0.2.16 + CacheKV + IL-mmvq) |
| de dónde sale el servidor | del checkout viejo (`serve/`) | del propio clon nuevo (`terminal/serve/`), que es como upstream organiza el proyecto desde su reestructuración |
| herramienta de medida | `~/Strata/bench/` | `~/Strata-upstream/bench/` (portada el 19-11) |
| en marcha al cierre del corte (verificado 20-11) | parado | motor **0.1.62.91** con IQ3_S, contexto 94.000, en la red local (la línea siguió después hasta la era v0.2.36 y el motor `0.1.87.2`, con contextos de más de 200.000 — ver los addenda del final) |

## Por qué se cortó, si la era anterior funcionaba

Tres cosas se juntaron el 17 y el 18 de noviembre:

1. **El método de trabajo se rompió con v0.2.16.** Hasta entonces manteníamos el serve y la
   documentación como espejo del tag oficial y re-aplicábamos encima nuestros parches
   locales. En v0.2.16 upstream reestructuró todo el repositorio (separó el proyecto en
   `app/`, `engine/` y `terminal/`, con llama.cpp incluido dentro): las rutas del espejo
   ya no existían. El ciclo se cerró sin hacer el porte (allí, ADR-048).
2. **Las bases nuevas, probadas sin todo, iban más lentas.** En la era anterior medimos un
   motor sobre base v0.2.15 con CacheKV pero **sin** IL-mmvq (`0.1.61.90`): perdió contra
   nuestro `0.1.57.91` un 1,35 %/3,85 % en chat y un 3,08 %/1,99 % en agente, teniendo
   además mejores borradores (allí, T33/ADR-047). De ahí la regla fija de la era actual:
   **ninguna versión intermedia sin IL-mmvq**.
3. **Los cambios locales seguían haciendo falta.** CacheKV (el KV en disco que sobrevive a
   los reinicios) y el porteo de IL-mmvq a la ruta HIP no están aguas arriba. Hacerlos
   valer sobre la base nueva exigía un sitio propio, y el usuario decidió crearlo: el clon
   `~/Strata-upstream` (allí, ADR-U01, 18-11).

La alternativa descartada fue seguir re-portando a mano en `~/Strata`: mezclaba historias y
series de medidas de dos bases distintas. Por eso hoy hay dos repositorios conviviendo;
comparten los datos (`~/Strata-data`) y la carpeta de motores instalados, pero no sus
historias ni sus benches. Los motores del clon nuevo se numeran `0.1.62.x` para no chocar
con los `.90`/`.91` de la línea vieja.

## Cómo son los motores nuevos

*(Estado del 20-11; ambos quedaron luego sustituidos por la cadena `0.1.65` … `0.1.80.1`
del addendum al final de este fichero.)*

Los dos comparten el mismo código: el commit propio `4a7d49cb9`, que es v0.2.16 más los
portes locales. Lo único que cambia entre ellos es el compilador:

| componente | base | compilado con | estado |
|---|---|---|---|
| `0.1.62.90` | v0.2.16 + CacheKV (`local/t33-rebase-0215`) + IL-mmvq portado a HIP | ROCm del sistema (apt 7.2.1) | en producción el 18-11; queda instalado como vuelta atrás |
| `0.1.62.91` | **el mismo commit** | SDK ROCm 10.3 del bundle (hipcc 7.18 / clang 24) | en producción el 19-11 (luego sustituido, ver nota arriba) |

La comparación entre los dos se hizo para decidir con qué toolchain quedarse. Con la misma
suite y el mismo chunk de prompt (16.384): paridad bit a bit en la prueba de paridad IL,
sin regresión demostrable en la suite de CacheKV, y una ejecución de control contra otra
con chat un 3,9 % mejor en los dos modelos (con aceptación de borradores idéntica) y agente
desigual (−5,2 % con IQ3_S, +10,5 % con IQ3_XXS). Con una sola pareja de ejecuciones **no
podemos atribuir ni ganancias ni pérdidas**; lo que sí está medido es que no hay una caída
sistemática en todas las métricas. La decisión (allí,
ADR-U02) fue quedarse con el SDK 10.3 —el entorno de ejecución real de la caja ya era
10.3— y conservar el `.90` como vuelta atrás cambiando una línea de la config. Las tablas
completas están en [RESULTADOS.md](RESULTADOS.md), sección de la era actual.

Detalle importante heredado de la lección anterior: en v0.2.16 la prueba de paridad IL está
colgada del camino CUDA y el preset HIP la apaga, así que hubo que extender ese control a
HIP para poder verificar el porteo. Es una de las divergencias locales registradas.

## Qué se llevó al clon nuevo (inventario de parches propios)

Cinco divergencias sobre v0.2.16, cada una con su parche en `patches/` de este repo:

| parche | qué hace |
|---|---|
| `p1-hip-gate-y-shim-l2` | extiende a HIP el control de paridad IL (que upstream solo ejecuta en CUDA) y quita un guard de AMD a un shim de nivel 2 |
| `p1-sink-try-catch` | protege con try/catch el punto de salida del servidor para que un fallo no tumbe el proceso |
| `p1-dedupe-snapshot-sources` | elimina una lectura duplicada en las pruebas de instantánea de conversación (el test no compilaba en ningún build) |
| `serve-local-hardening-v0.2.16` | endurecimiento del servidor con imágenes: respuesta neutra y razón legible ante peticiones inválidas, y control de la arquitectura gfx1201 |
| `p5-rocm-sdk-103-build` | hace posible compilar con el SDK 10.3 (los paquetes nuevos ya no propagan el flag de compilación HIP: sin él, los `.cu` se compilaban como CUDA) |

CacheKV e IL-mmvq no van como parche suelto: forman parte del commit base del motor. El
porteo de IL no fue copiar y pegar tres commits: upstream ya había absorbido nuestro fix de
cabeceras, pero las familias de kernels seguían cerradas para HIP, así que hubo que
abrirlas y traer las celdas de las tablas gfx12 del fork ajeno (bsorensen110, ver
[CREDITOS.md](CREDITOS.md)).

## Qué cambió en la forma de servir (y qué es herencia)

Las flags del motor son **las mismas** de la era anterior: mismo pack, mismos modelos,
mismo contexto de 94.000, KV en int8 con 16.384 residentes, anillo de prompt, DFlash2,
CacheKV en disco. *(Estado del 18-11, así se publicó; luego la era siguió: el brazo de
producción subió a contexto 131.072 con vector de control y el journal KV se sumó a la
serie — tercer addendum.)* Lo que cambia es de dónde se arranca y dos decisiones de uso ajenas al
motor:

- El servidor y las configs viven ahora en el clon nuevo (`terminal/`), con sus propios
  `run-*.sh`. Al arrancar se sigue aplicando la comprobación fija de siempre: que la línea
  de arranque del motor lleve `--draft dflash2` y que el log diga cuántos tokens admite el
  cabezal borrador.
- La config pasa de escuchar solo en `127.0.0.1` a hacerlo en la dirección de la red local
  (para servir a otros equipos). Esto es una decisión de uso, no una novedad del motor.
- El muestreo cambió (temperatura 0,6 → 0,7 y tres parámetros más explícitos). También es
  una decisión de uso.
- El pack del borrador pasó de `dflash2.q4_0.pack` a `dflash2.strata1.q4_0-selq4.pack`.
  **Importante para las cifras:** todas las medidas de la era actual se hicieron con el pack
  antiguo; la producción cambió después. Ver más abajo.

## Qué está medido en la era actual y con qué configuración

Actualizado el 15-12: hay quince ejecuciones publicadas (cinco del 19-11 en
`benches/0.1.62.9x/muestras/` y diez del tramo 22-11 → 14-12 en
`benches/0.1.65-0.1.80/`). Lo publicado aquí el 20-11 se conserva:

Cinco ejecuciones publicadas, todas del 19-11, con su `results.json` y su lectura en
[RESULTADOS.md](RESULTADOS.md) (sección de la era actual). Suite y chunk están en el nombre:

| serie | motor | chunk de prompt | modelo | pack del borrador |
|---|---|---|---|---|
| `ctrl90-chunk16384-iq3-s` | 0.1.62.90 | 16.384 | IQ3_S | `dflash2.q4_0.pack` |
| `ctrl90-chunk16384-iq3-xxs` | 0.1.62.90 | 16.384 | IQ3_XXS | idem |
| `p5-91-chunk8192-iq3-s` | 0.1.62.91 | 8.192 | IQ3_S | idem |
| `p5-91b-chunk16384-iq3-s` | 0.1.62.91 | 16.384 | IQ3_S | idem |
| `p5-91b-chunk16384-iq3-xxs` | 0.1.62.91 | 16.384 | IQ3_XXS | idem |

Dos avisos de comparabilidad, que son la regla de siempre:

- Solo son comparables entre sí las ejecuciones de la **misma suite y el mismo chunk**. Aquí
  eso significa: `ctrl90` contra `p5-91b` (ambas con chunk 16.384). La serie con 8.192 queda
  aparte, y ninguna de estas es comparable con las tablas de la era anterior: son otros
  motores, otro servidor y otros controles.
- Estas cifras pertenecen a la configuración con el pack de borrador antiguo. La producción
  actual usa otro pack; hasta que no haya una serie con esa configuración, lo publicado
  describe **cómo se construyó y validó la era nueva**, no lo que rinde hoy la producción.

## Lo que no sabemos / límites de esta nota

- Upstream publica notas de versión hasta v0.2.7 en su repositorio; para el tramo
  v0.2.8 → v0.2.16 no hay resumen público, así que aquí solo describimos lo que verificamos
  en el checkout y lo que nos afectó a nosotros. No afirmamos qué más cambió entre versiones.
- La comparación de toolchains (`.90` vs `.91`) es una sola pareja de ejecuciones: vale para
  descartar regresiones, no para atribuir ganancias.
- El clon nuevo tiene configs y scripts para un brazo con visión; en la caja **no** se usó en
  producción y no hay medidas publicadas de ese brazo.

## Dónde vive cada cosa a partir de ahora

Los artefactos de este repositorio se separaron por era:

| | era anterior (0.1.49 – 0.1.57.x) | era actual (0.1.62.9x) |
|---|---|---|
| configs | `configs/0.1.57.90/` | `configs/0.1.62.91/` |
| scripts de medida e instalación | `scripts/0.1.57.x/` | `scripts/0.1.62.9x/` |
| parches propios | `patches/era-anterior/` | `patches/era-actual/` |
| ejecuciones publicadas | `benches/0.1.57.x/muestras/` | `benches/0.1.62.9x/muestras/` |

Y en los textos: cada fichero (`README.md`, `PASOS.md`, `RESULTADOS.md`,
`LO-QUE-FUNCIONO.md`, `LO-QUE-NO-FUNCIONO.md`) abre con la era actual y debajo conserva,
sin reescribir, un bloque **Histórico — era 0.1.57.x**, que es lo publicado hasta el 17-11.

**Saneado (ampliado el 18-12):** en todas las copias publicadas de esta era —configs, brazos
de bench, `run-bench.sh` y los `.patch` de `patches/era-actual/`— la IP LAN de la caja está
sustituida por `127.0.0.1`. En los `.patch` solo se toca la línea añadida (el host del config
de ejemplo), así que siguen aplicando igual; el historial git conserva los valores originales.

---

# Addendum (15-12-2026): la era siguió — v0.2.16 → v0.2.31

Lo publicado arriba se escribió el 20-11, cuando la era actual terminaba en `0.1.62.91`.
Entre el 22-11 y el 14-12 la cadena siguió: once fases de mantenimiento (P1–P11) llevaron
el clon de v0.2.16 a v0.2.31 y los motores de `0.1.62.9x` a `0.1.80.1`. Así fue cada salto
— la cifra de rendimiento de cada par está en [RESULTADOS.md](RESULTADOS.md):

| fecha | base nueva | motor | qué se midió / gate | decisión |
|---|---|---|---|---|
| 22-11 | v0.2.19 | **0.1.65** | A/B contra `0.1.62.90`: prefill +1,7…+2,1 %, chat en ruido | **adoptado** (mantenimiento + toolchain 10.3) |
| 23-11 | v0.2.20 | 0.1.66 | A/B contra `.65`: **plano** | promocionado solo para no quedar atrás |
| 24-11 | v0.2.21 | **0.1.67** | A/B contra `.66`: **+7,3 % en 4K**, +3,1 % en 16K | **adoptado** (única ganancia de la cadena, ajena) |
| 26-11 | v0.2.22 | 0.1.69 | A/B contra `.67`: **plano**, cero regresión | promocionado (mantenimiento) |
| 02–04-12 | v0.2.24/.25 | — | sonda: nada relevante para nosotros | **EN ESPERA** y descartado (ADR-U06) |
| 04-12 | v0.2.27 | **0.1.74.2** | sin A/B; gate = suite de pruebas del proyecto + verificación en runtime. Trajo la **visión a producción** (al día siguiente) y su caché de conversación nativa | **adoptado** |
| 08-12 | v0.2.29 | **0.1.77** | sonda de rebase (74 commits nuestros: 73 aplicados, solo 2 paradas, en artefactos generados; la ruta crítica limpia) + A/B: **plano** | **adoptado** (P10) |
| 13-12 | v0.2.30 | — | sonda en seco 101/101 sin conflictos; el motor `0.1.79` no aportaba nada | no se promocionó |
| 14-12 | v0.2.31 | **0.1.80** → **0.1.80.1** | sonda 102/102 y rebase real **103/103, 0 conflictos**; suites sin regresión; A/B: **plano** | **adoptado**; +0.1 solo por el re-porte del escritor asíncrono |

Lo que este tramo enseñó, en una línea cada punto:

- **Rebases en seco primero**: antes de tocar nada, un `rebase` de prueba sobre el tag nuevo
  cuenta cuántos commits nuestros siguen haciendo falta y cuántos absorbió upstream. En los
  dos últimos saltos salió 0 conflictos (101/101 y 102/102 en la sonda; el rebase real,
  103/103); en el de 08-12 solo 2 de 74 commits hicieron parada, y eran artefactos
  generados: el código nuestro pequeño y bien anclado se re-lava barato.
- **El gate es una suite de no-regresión, no una promesa**: un A/B con la misma suite y
  chunk que la serie anterior. Si mide plano y las suites de pruebas del proyecto están
  verdes, se promociona igual (mantenimiento); si baja algo, se para.
- Nuestro parche CacheKV **murió por absorción**: v0.2.27 trajo su propia caché de
  conversación en disco y sustituyó a nuestro porte del fork kinoyu. Es la mejor suerte
  posible para un parche local: dejar de necesitarlo. Solo sobrevivió su variante asíncrona
  ([patches/era-actual/](patches/era-actual/), 0009).
- Las tablas de artefactos de arriba siguen valiendo; lo nuevo vive en `configs/0.1.80.1/`,
  `scripts/0.1.80.x/` y `benches/0.1.65-0.1.80/`.

---

# Segundo Addendum (18-12-2026): v0.2.32 y v0.2.33; v0.2.34 en evaluación

Entre el 15 y el 18-12 la cadena dio dos saltos más y dejó uno evaluado sin ejecutar. Igual
que antes: cada fila con su sonda, su gate y su decisión — las cifras de rendimiento están en
[RESULTADOS.md](RESULTADOS.md).

| fecha | base nueva | motor | qué se midió / gate | decisión |
|---|---|---|---|---|
| 15-12 | v0.2.32 | **0.1.81** → **0.1.81.1** | sonda: 0 parches propios absorbidos; gate completo sobre la variante mmB: build rc=0, suite ctest con solo los 5 fallos conocidos del baseline, suite del servidor 2868 OK | **adoptado**; +0.1 por el re-porte del escritor asíncrono |
| 16-12 | v0.2.33 | **0.1.83** → **0.1.83.1** | sonda: 2 conflictos (ambos nuestros, no absorbidos); rebase real + gate completo: ctest con solo los 5 conocidos y la suite del servidor verde con 2 defectos nuevos **de upstream** reproducidos en el tag limpio (nuevo conjunto conocido de la era) | **adoptado**; `0.1.83.1` instalado y en producción desde el 16-12 21:43 |
| 18-12 | v0.2.34 | 0.1.84 (sin construir) | sonda en seco de la serie completa (185 commits desde v0.2.33): 181 aplican limpios, 4 paradas — solo los 4 conocidos: SETTINGS.md, CMakeLists (stamp), settings-register.json, server.py; 0 parches absorbidos; #879 sigue sin fix buscado en el rango | **EN EVALUACIÓN** (fase siguiente) |

Lo que este tramo añadió a la historia de la era:

- **Una decisión de diseño contra upstream y a sabiendas**: v0.2.32 trajo su propio knob de
  instrucción extendida para mmvq (`STRATA_HIP_MMVQ_IL`) con una estructura que no encajaba
  con nuestra portación gfx12. Estudiamos las dos variantes en paralelo (adoptar el knob
  upstream vs mantener el nuestro) y elegimos la segunda («mmB»): nuestras ramas HIP fuera de
  su control de compilación. La paridad bit a bit del mmvq propio verificada en ambas; la
  comparación con upstream queda como deuda declarada, no como riesgo silencioso.
- **Un subsistema completamente nuestro**: el **journal KV incremental** (rama aparte, diseño
  y plan publicados como parches en [patches/era-actual/journal-kv/](patches/era-actual/journal-kv/)).
  Nace de un problema que upstream no tiene —o no nombra—: con sesiones de >100.000 tokens la
  caché de conversación en disco reescribía ~1,9 GB **por turno**. El journal lo convierte en
  append de ~10–35 ms y ya está validado en producción (restauración de 114.693 tokens en
  775 ms; ver [benches/0.1.81-0.1.83/](benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/)).
- **Un aviso para quien siga las notas desde v0.2.34**: upstream retira allí el host separado
  `strata-q4-lite`. A nosotros no nos afecta si seguimos nuestros brazos Qwen4 por la vía del
  motor principal con geometría q4_lite, que es como ya corren desde la era `.33` — pero las
  notas antiguas que mencionaban ese host quedan obsoletas.
- La regla que sigue mandando todo: **sonda en seco primero**. En los tres saltos el número de
  conflictos dijo exactamente lo que había que hacer antes de tocar nada (0 absorbidos, 2
  nuestros, 4 nuestros).

# Tercer Addendum (18-12-2026, noche): v0.2.34 adoptada — motor `0.1.84.1`

El salto que estaba «en evaluación» se ejecutó el mismo 18-12. Cadena completa y decisiones,
como en los addenda anteriores; las cifras del A/B están en
[RESULTADOS.md](RESULTADOS.md) y la serie publicada en [benches/0.1.84/](benches/0.1.84/).

| paso | qué se hizo | gate / sonda | decisión |
|---|---|---|---|
| Fase B | rebase de nuestra serie sobre `v0.2.34` (187 commits, rama nueva de la era) | los 4 conflictos que anunció la sonda en seco, ni uno más: stamp (`--ours`), `server.py` (unión de imports), register/SETTINGS (regenerar con la herramienta, no a mano) | — |
| builds | dos árboles (variante mmB estándar y q4_lite para Qwen4) | `ninja` completo rc=0; trampa nueva: `ninja strata` no construye los binarios de test y ctest se llena de «Could not find executable» | — |
| gates | ctest + suite del servidor | ctest: solo los 5 fallos conocidos del baseline (**comparar por nombre, los ids cambian entre árboles**); paridad mmvq propia **Passed**; py-serve **2971 OK / 0 defectos** — los 2 defectos `qwen4_kind` de `.33` los arregló upstream en `.34`, nuevo baseline | verdes |
| componente | `0.1.84.1` instalado (el `strata-vision` se copia del anterior: git log del árbol de visión entre tags = vacío) | `--version` verificado | instalado |
| A/B de era | `.84.1` vs la componente en uso `.83.2`, brazos byte-idénticos salvo exe/log/port | run2: chat 77,97 vs 79,08 · agent 71,18 vs 74,09 · hit idéntico — todo dentro de la variación intra-motor run1→run2; FATAL=0, cero rechazos del journal | **sin regresión** → adoptado |
| alineación | los 7 brazos a `.84.1` (backups `*.pre-841`) | completitud: grep de las rutas viejas sobre configs+launchers activos = vacío; JSON válidos; exes listados uno a uno | hecha; el swap de producción lo lanza el usuario (18-12 14:05) |

Lo que este tramo añadió a la historia de la era:

- **El journal KV se promovió y se cerró**: F5 (gates de era + A/B off/on sin regresión) y
  **F6** — el planificador comprobaba el presupuesto con un estimate y el commit lo rechazaba
  *después* de capturar; F6 comprueba los bytes reales antes de capturar y cae a escritura
  completa con aviso legible (`exceeds the compaction budget; whole write instead`). La causa:
  una sesión viva quedó congelada en 77.515 tokens porque cada delta nuevo pasaba del margen
  (`base/2`), pagando captura y staging condenados (~100 GB de SSD desperdiciados, sin
  corrupción: el fail-closed aguantó). Promovido a los 7 brazos por decisión del usuario
  («está funcionando bien, así que en todos»).
- **Aviso nuevo para quien siga la caja**: cambiar solo el **serve** (el código del checkout)
  también descarta la caché de conversación en disco — el serve nuevo inyecta variables de
  entorno nuevas al engine, y la clave de compatibilidad incluye argv+env. Cada pase de era
  cuesta un prefill en frío por brazo, igual que un exe nuevo.
- **#879 cambió de forma**: dos eventos non-finite en la misma sesión a **28.547 y 36.199**
  tokens — antes todos los eventos estaban entre 52k y 80k. La recuperación diseñada funcionó
  en ambos (descarte + relectura fría, el servicio continuó). Fix upstream: sigue sin existir
  hasta `.34` incluido.
- **Decisión de no-portar (ADR-U12)**: los PRs abiertos del fork ajeno que nos dio las guardas
  de bucle (#9857 y compañía) no se portan; se espera a v0.2.35+. Motivo: su beneficio está
  orientado al brazo Qwen4 y el uso principal de la caja es IQ3_S.
- **Los parches publicados cambian de forma**: para la era `.34` publicamos dos diffs
  acumulados —[series-engine-v0.2.34.patch](patches/era-actual/series-engine-v0.2.34.patch) y
  [series-serve-v0.2.34.patch](patches/era-actual/series-serve-v0.2.34.patch)— en lugar de
  parches sueltos, más la cadena por fases del journal en
  [patches/era-actual/journal-kv-0234/](patches/era-actual/journal-kv-0234/) (F1–F6 + diseño
  y plan). Verificado con sonda propia: los dos acumulados aplican limpios sobre el árbol
  limpio de `v0.2.34`, y la cadena del journal aplica en orden sobre su punto de la serie.

# Cuarto Addendum (20-12-2026): v0.2.35 adoptada — motor `0.1.85.1`

El salto que habíamos decidido esperar (ADR-U12 decía «esperar a v0.2.35+») se ejecutó el
19-12, el día que salió. Cadena y decisiones como en los addenda anteriores; la medida de
rendimiento de este tramo no es un banco en frío sino una **medida observacional con uso
real** y está en la entrada del 20-12 de [RESULTADOS.md](RESULTADOS.md).

| paso | qué se hizo | gate / sonda | decisión |
|---|---|---|---|
| Fase A | sonda en seco sobre `v0.2.35` (595 commits sobre `.34`) | 0 parches propios absorbidos; #879 sigue sin fix; knobs nuevos sin usar (`STRATA_KV_AUTO_RESIDENT`, `SPEC_COST`…) | seguir adelante |
| Fase B | re-plantar la serie sobre `v0.2.35` (rama `local/up13-rebase-0235`; 206 commits re-plantados) | los 4 conflictos conocidos: stamp (`--ours`), `server.py` (unión de imports), register/SETTINGS (regenerar con la herramienta) | — |
| builds | dos árboles (mmB estándar y q4_lite para Qwen4) | `ninja` completo rc=0 | — |
| gates | ctest + suite del servidor | ctest: solo los 5 fallos conocidos del baseline (comparar por nombre); py-serve **3177 OK / 0 defectos** | verdes |
| componente | `0.1.85.1` instalado; los Qwen4 pasan al árbol `-0235-mmb-q4lite` | `--version` verificado | instalado |
| A/B de era | `.85.1` vs `.84.1` en el espacio de bench de la caja (muestras no publicadas en este repo) | **sin regresión**; «chat 4K posiblemente +» y «prefill 4K posiblemente ~−10 %», orden entre ejecuciones no dirimido | **adoptado** — el usuario cerró la cuenta «sin más mediciones»: la duda no pasaba de ruido |
| alineación | 9 configs + 8 launchers a `.85.1` | grep de completitud de rutas viejas = vacío; los backups pasan a `terminal/_old/` con sufijo (preferencia nueva de la caja, no junto al config) | hecha; swap lanzado por el usuario el 20-12 a las 00:11 |

Lo que este tramo añadió a la historia de la era:

- **Ventana K/V elástica en todos los brazos IQ3_S (19-12)**: quitar `--kv-resident` y el
  env `STRATA_HIP_VMM` deja que la ventana crezca cediendo slots del expert-cache y sirva el
  excedente de RAM. El ciclo quedó verificado con un brazo de prueba (crecimientos escalonados
  de 8.192 celdas sin un solo «could not grow», restauraciones cruzadas de >100k, decode plano
  a 105–123k). Coste medido y aceptado: por encima de ~100k con la caja de 62 GiB llena, la
  guarda de RAM rechaza la captura en disco y cada reinicio paga el prefill en frío completo.
- **El techo de contexto, arriba**: el brazo en uso subió `--max-context` de 131.072 a
  **236.000** y la caja publicó su primera medida observacional a **227.876 tokens vivos**:
  1 sola generación por debajo de 45 tok/s en 262 (0,38 %, en un tramo corto al inicio de la
  noche), y coste en frío lineal y predecible
  (**≈ tokens ÷ 3.300**: 50,2 s a 169k, 66,9 s a 222k). La lección, incómoda para el consejo
  heredado: con ventana elástica **se paga por uso, no por techo** — subirlo mejoró la experiencia
  (a 131k, cruzar el techo perdía el prefijo: «0 reused» de 49 s en plena conversación).
- **Una receta venida de fuera**: el brazo `spec5kv16` (spec 5 + 16.384 celdas K/V residentes)
  nació de leer el repo de **PolyStrata** ([simplexai-labs/PolyStrata](https://github.com/simplexai-labs/PolyStrata))
  — proyecto independiente construido sobre el motor de
  Strata — y probar su receta primero en su campo y luego en el nuestro. Es la política de
  siempre aplicada a un proyecto nuevo: traer la idea, medirla aquí, quedarse con lo que aguanta.
- **Los «bajones» de velocidad, medidos por configuración**: un pase de 26 días de logs de
  producción (165 segmentos de arranque, ~14.000 generaciones) convirtió la observación del
  usuario en dato: las colas lentas fueron reales y dependían de la configuración (peor caso
  histórico: 16,2 % de generaciones bajo 45 tok/s con el brazo pegado a su techo), y la
  receta actual tiene la cola más estrecha registrada (0,0 % **en el corte por segmentos del
  pase**; la medida observacional de la noche del 20-12, con otro método y otro recuento, dio
  1 de 262 —0,38 %—) al doble de contexto que
  ninguna época. Atribución por factor sin dirimir (no se pidió A/B controlado).
- **kv-disk por brazo**: compartir directorio de caché purgaba en cruzado (la clave de
  compatibilidad incluye el argv completo de cada brazo); cada brazo tuvo su directorio propio
  y volvió a restaurar cruzado sin descartar nada.
- **Serie publicada**: los dos diffs acumulados de la serie sobre `v0.2.35` están en
  [series-engine-v0.2.35.patch](patches/era-actual/series-engine-v0.2.35.patch) y
  [series-serve-v0.2.35.patch](patches/era-actual/series-serve-v0.2.35.patch); la cadena por
  fases del journal sigue conservada en `journal-kv-0234/` como historial.

# Quinto Addendum (21-12-2026): v0.2.36 adoptada — motores `0.1.87.1` y `0.1.87.2`

La línea siguió un escalón más al día siguiente de cerrarse la `.35`. Este tramo es corto en
rebase y largo en otra cosa: **encontrar un fallo nuestro usándolo, arreglarlo y subirlo**, y
probar dos ideas externas —una pasó el filtro y la otra no.

| paso | qué se hizo | gate / sonda | decisión |
|---|---|---|---|
| Fase B | re-plantar la serie sobre `v0.2.36` (ramas `local/up14-base-0236` = tag `b802dafd8`, y `local/up14-rebase-0236`) | **cero conflictos**: el único choque previsto (nuestras guardas de bucle contra un cambio de upstream) se fusionó solo; verificado grepeando los símbolos en `tool_loop_guards.py` y su cableado en `server.py` | — |
| builds | los dos árboles de la era (`build-rocm103d-0236-mmb` y `-0236-mmb-q4lite`) | `ninja` completo rc=0; ambos binarios se reportan `strata 0.1.87.1` | — |
| gates | ctest completo + suite del servidor en 4 shards | ctest: **5 fallos sobre 439, los 5 conocidos del baseline por nombre** (log `bench/p16-ctest-1220-2220.log`, línea final «99% tests passed, 5 tests failed out of 439»); py-serve: **3.199 OK / 0 defectos / 39 saltos** (registro `bench/p16-pyserve-1220-2220.txt`; la base sube de 3.177 porque `.36` trae tests nuevos) | verdes |
| componente | `0.1.87.1` instalado; `0.1.85.1` queda como vuelta atrás; los Qwen4 pasan al árbol `-0236-mmb-q4lite` | `ls` de la carpeta de componentes + `--version` | instalado |
| alineación | 9 configs + 9 launchers a `.87.1`; 18 backups a `terminal/_old/` con sufijo `.pre-871` | grep de rutas viejas sobre los 18 = vacío; JSON validados | hecha; el swap lo lanzó el usuario el 20-12 por la noche |
| al día siguiente | **arreglo de un defecto propio** y promoción a componente `0.1.87.2` (stamp `52ff5940d`) | ver las dos verificaciones más abajo | adoptado en producción el 21-12 a las 14:55 |

## Lo que este tramo añadió a la historia de la era

- **Un fallo nuestro, encontrado usándolo y no buscándolo.** Con la sesión viva a ~163k, la
  captura del espejo en disco **se escribía y fallaba al commitear**:
  `async disk cache: failed 163100 tokens; disk index exceeded reservation`, y en el siguiente
  arranque el resultado era `indexed 0 entries` → dos prefills en frío de 46-47 s. La causa está
  en nuestro subsistema: la escritura completa reservaba un margen con **1 MiB fijos por etapa** y
  el índice serializado de la entrada lo reventaba; la ruta del journal sí reservaba el índice
  real — esa asimetría delataba el bug. La frontera se midió con la conversación real exportada
  y extendida hasta ~170k: último éxito `committed 130801`, primer fallo `failed 133683`, 102
  fallos en esa ejecución. El arreglo son 15 líneas en una cabecera (sumar el tamaño real del
  índice antes de reservar). Verificación en dos niveles: los cinco tests del subsistema, 5/5; y
  la ejecución dirigida con el binario parcheado → **0 fallos (antes 102)**, `committed 149675` y
  62/62 capturas. Luego se promovió a componente instalado para que estuviera en producción.
- **Una idea externa que pasó el filtro: `STRATA_ROUTE_TAIL_SKIP` (+19,45 % chat).** La trajimos
  de un fork que sirve el mismo modelo en una RTX 2080 Ti; upstream lo trae OFF por defecto sin
  explicar por qué. Medida aquí con pareja de brazos y protocolo limpio: **chat +19,45 %, agente
  +14,75 %, sin regresión en prefill ni TTFT**, y un gate de calidad antes de adoptarlo (top-1
  90,05 % sobre 4995 posiciones, KL medio 0,081 —del orden del paso de una recuantificación—, PPL
  levemente *mejor* con el knob). Muestra publicada en
  [benches/0.1.87/2026-12-21-tailskip-iq3-s/](benches/0.1.87/2026-12-21-tailskip-iq3-s/). El
  usuario decidió probarlo «unos días» en los cinco brazos IQ3_S.
- **El mismo par, como control negativo.** Días de duda sobre un fenómeno distinto (copias
  literales largas que se truncaban) apuntaban al knob recién adoptado. Con payloads **fijos y
  versionados**, 16/16 copias exactas con el knob y sin él, más 4/4 en la producción viva: el
  knob quedó **exonerado** y el fenómeno no se reprodujo. La lección de proceso vale más que el
  resultado: las sondas efímeras no permiten cerrar la atribución — hay que versionar el payload
  en el momento. Muestra en
  [benches/0.1.87/2026-12-21-longcopy-ab/](benches/0.1.87/2026-12-21-longcopy-ab/).
- **Otra idea externa que NO pasó el filtro: la guarda de coste de lectura.** El fork de
  **Vop3p** ([Vop3p/Strata](https://github.com/Vop3p/Strata), rama `prod/q4dec-readpool`)
  decide si merece la pena leer el espejo en disco; lo implementamos como knob propio opt-in y lo
  probamos en dos fases más un caso dirigido. La cadena completa sí funciona (el espejo restaura
  **81.135 tokens en 641 ms** frente a **23.550 ms** de prefill en frío del mismo binario), pero
  calibrada con costes medidos —coste fijo de una pasada y tasa real de lectura aprendida— la
  puerta **nunca saltaría aquí**: solo compensaría con entradas de más de 2,3 GiB y las nuestras
  rondan 1,85 GB. Archivada sin promoverla. Lo que sí se quedó es el suelo de RAM libre para el
  espejo (`--conversation-cache-min-free-mib`), que sí tenía caso: el flag viene de la rama portada
  de Vop3p, y lo nuestro fue bajar su suelo de fábrica (2.560 → 1.024 → 128 MiB) con el fin de que el
  espejo escribiera.
- **Un modelo descartado con la medición en la mano: NemoChonk-Nano-95B-A7B Ultra.** Un MoE de
  95 B con ~7 B activos por token: en los 16 GiB de esta caja solo caben 1.810-2.186 de 3.584
  expertos, así que cerca de un tercio de los fallos se sirve por PCIe a los 38-46 GB/s que mide
  la caja. Con prompt corto: **2,7 tok/s estables**; el prefill del contexto residente de un
  cliente de código (~44k tokens) tarda minutos. **La cifra de su documentación no transfiere**: el
  propio motor hablaba de 58-67 tok/s en una RTX 3090 (24 GiB) con su pack Compact y los expertos en
  52 GiB de RAM de esa máquina. El pack que probamos (Ultra) **venía con el propio motor**; su
  autoría —Mistral el modelo, los mantenedores de Strata el pack— y el aviso de que su ficha de hoy
  publica otras cifras, en [CREDITOS.md](CREDITOS.md). Descartado y purgado.
- **El techo subió otra vez — y apareció su precio.** La escalera quedó en el log del brazo, con
  marca de tiempo: 131.072 → 236.000 → 256.000 → 200.000 → **262.144** (21-12 19:36). A ese
  techo, con siete sesiones concurrentes de trabajo sobre el brazo, la caja llegó a ~2,4 GiB
  disponibles, la guarda de RAM rechazó capturas (ocho entradas aparcadas, 10,9 GB) y el kernel
  mató cuatro procesos (`oom_kill 4` en `/proc/vmstat` de ese arranque): la cadena de producción
  murió entera y volvió a arrancar. La causa exacta **no está dirimida**; los candidatos son la
  concurrencia y el techo nuevo. Mantiene la lección del cuarto addendum —con ventana elástica se
  paga por uso, no por techo— pero con el matiz: «uso» incluye cuántos clientes están a la vez.
- **Y apareció una trampa de lectura, con dos correcciones propias publicadas el mismo día.** La primera
  versión de las cifras de aquella noche salió de un `grep` sobre el log del brazo **sin acotar por línea de
  arranque**, y el fichero contiene muchas jornadas: mezcló **tres sesiones**. Corregido con las lecturas
  acotadas (los mandos están en [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md)), cada cifra queda en su sitio
  — dos ejecuciones sin concurrencia alguna, que es lo que demuestra que el fenómeno no necesita carga ajena
  — y la **pendiente de la guarda se refuerza** en vez de caerse: los dos tramos comparables dan
  15.279 y 15.268 bytes por token. Luego llegó la segunda corrección, porque la primera se quedó corta: una
  línea de `engine started` acota un **proceso**, no una conversación, y la conversación que aparecía como
  «abierta a las 20:32:19» había empezado a las **21:14:40** (se ve cruzando el `reused` del log con el
  `cache.read` de la base de datos de OpenCode). Además, un «máximo vivo» que cité era una lectura **a mitad
  de proceso**, y un contador de rechazos leído tres veces daba 191, 230 y 294: cerrado el proceso ya es
  fijo. Todo eso quedó escrito en [RESULTADOS.md](RESULTADOS.md).
- **Trampas de la propia caja, por escrito.** Y una de las últimas salió del propio texto generado: al
  escribir la nota de cierre del 21-12 aparecieron caracteres de otros idiomas, palabras sin tilde y frases
  a medias en texto mío. Al auditarlo salieron dos cosas. Primero, que la sonda habitual para buscar
  ideogramas (`grep -P '\p{Han}'`) **cuenta como ideograma una tilde española** (sonda:
  `printf 'conversación\n' | grep -cP '\p{Han}'` = 1), así que no servía ni para afirmar ni para negar.
  Segundo, que el párrafo que describía el problema **venía corrupto**: el auditor de este repo
  ([tools/audit-texto.py](tools/audit-texto.py), que clasifica por nombre Unicode en vez de por rangos) le
  encontró 3 ideogramas y 6 palabras sin tilde. Corregido y vuelto a pasar: **0 líneas con ideogramas y 0
  sospechas de tilde caída en los textos publicados**.
- **Dónde rompe la corrupción, medido sobre la conversación ya cerrada.** El auto-sondeo de la base de
  datos de OpenCode en modo solo lectura (quitando las citas antes de contar; el método completo está en la
  skill `calidad-texto` del proyecto de pruebas) da, para la conversación que llegó a 222.943 tokens:
  **59 ideogramas en el razonamiento, 19 en los argumentos de una sola llamada a herramienta, 0 en la prosa
  visible y 0 en las salidas de herramienta**. La muestra de los argumentos es `191教程`, es decir:
  estropeaba precisamente el mando que buscaba rechazos. Ahí es donde rompe los `edit`: la prosa se leía
  bien y aun así el trabajo fallaba. La regla que queda, y es la que se aplicó aquí: **auditar en disco los
  ficheros que tocó una sesión corrupta**, porque la sesión muere y sus ficheros siguen en las siguientes.
- Y las de siempre, ya archivadas. Una caché de byte-code corrupta de la librería
  estándar de Python tumbó el servidor (el launcher agotó sus reintentos) sin tocar la GPU; se
  arregló re-compilando ese fichero y quedó una herramienta de diagnóstico independiente. Y dos
  trampas de compilación que contaminaron dos ejecuciones antes de verlas: los árboles de la era se
  configuraron leyendo el *worktree* de la re-plantación (un parche puesto solo en el checkout no
  llegaba al binario) y, sin ficheros `.d`, `ninja` no ve los cambios de cabeceras. Salvaguardia
  nueva: comprobar la fecha del objeto compilado tras el build.
- **Serie publicada**: [series-engine-v0.2.36.patch](patches/era-actual/series-engine-v0.2.36.patch)
  y [series-serve-v0.2.36.patch](patches/era-actual/series-serve-v0.2.36.patch), verificados
  aplicando limpios sobre un árbol desechable del tag `v0.2.36`.
- **La siguiente base ya existe y queda abierta, sin decidir.** Sondeado el 21-12 con
  `git ls-remote --tags` y `git log`: **`v0.2.36.1` (motor 0.1.88, 20-12 23:06) no es ancestro de
  nuestra rama**, y **`v0.2.37` (motor 0.1.89) salió el 21-12 a las 17:24 conteniendo dentro a
  `.36.1`** (`merge-base --is-ancestor` = sí). Sobre nuestra base son 11 commits: el hotfix del
  pp-pool de NemoChonk, un repaso del Qwen4-35B-A3B, arreglos de compilación multi-SO y de orden
  HIP con dos AMD, renovación automática de configs obsoletas y una cuantización BF16 del cabezal
  MTP blk.40. No lo re-plantamos en este tramo: **la decisión de la micro-era siguiente es del
  usuario**; aquí queda la sonda hecha y su contenido, no una adopción.

## Qué NO pasó a estas notas en este tramo

Trabajo de la memoria del asistente (tamaño del contexto residente, orden de sus índices), los
barridos de proyectos ajenos sin consecuencia medida para esta caja, y el estudio de por qué el
reasoning del asistente se volvió más largo: nada de eso es una afirmación sobre el motor ni
sobre la máquina. La única consecuencia externa que sí se registró es el riesgo de que el bundle
ROCm de esta caja no sea reproducible desde ningún índice público (anotado en
[HARDWARE.md](HARDWARE.md); enmienda del 23-12: el riesgo se confirmó —el paquete ya no está en
los índices—, y el bundle quedó preservado en disco y en el respaldo USB, con su hash y sus tres
niveles de reproducibilidad en ese documento).

# Sexto Addendum (22-12-2026): la era `.36` se revisó contra las bases nuevas — y decidimos **no** avanzar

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
que dejamos escrita: **el coste de una era de captura es proporcional a lo que se cambie en el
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

El IL-mmvq que plantamos en la era (variante mmB sobre sus tablas `1202`) no aplicaba en seco sobre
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
medido en QFN; la ganancia existe para familias de pesos que aquí no usamos. Los Qwen4 ni se prueban:
sus tipos (Q8_0/BF16/F32) no están en la puerta del IL. Muestras del banco: 8 ejecuciones válidas en
la fuente, **no publicadas aquí** por ser un resultado neutro.

## La factura de VRAM que descubrimos midiendo, y lo que se recuperó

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
no usamos. El rebase en seco sobre `.44` se detiene en `63f6b9f27` (nuestro porte de los guards de
bucle a `server.py`, que upstream tocó +166/−45). **Veredicto: sin nueva base por ahora**; si algún
día se rebasa, candidata única `.44`. La espera anterior (hasta `.38`) quedó así superada por los
hechos: avanzamos a `.41` un día después de decidir no avanzar a `.38`, y la regla implícita se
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
