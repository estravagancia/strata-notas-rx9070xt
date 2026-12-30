# Cambio de era: del motor 0.1.57.x al 0.1.62.9x (base v0.2.16)

Este fichero explica el corte que di entre el 17 y el 19 de noviembre de 2026: la caja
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
| en marcha al cierre del corte (verificado 20-11) | parado | motor **0.1.62.91** con IQ3_S, contexto 94.000, en la red local (la línea siguió después hasta v0.2.41 y, con la base ya congelada y portes sueltos encima, el motor `0.1.93.3`, con contextos de más de 200.000 — ver los addenda del final) |

## Por qué se cortó, si la era anterior funcionaba

Tres cosas se juntaron el 17 y el 18 de noviembre:

1. **El método de trabajo se rompió con v0.2.16.** Hasta entonces mantenía el serve y la
   documentación como espejo del tag oficial y re-aplicaba encima nuestros parches
   locales. En v0.2.16 upstream reestructuró todo el repositorio (separó el proyecto en
   `app/`, `engine/` y `terminal/`, con llama.cpp incluido dentro): las rutas del espejo
   ya no existían. El ciclo se cerró sin hacer el porte (allí, ADR-048).
2. **Las bases nuevas, probadas sin todo, iban más lentas.** En la era anterior medí un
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
puedo atribuir ni ganancias ni pérdidas**; lo que sí está medido es que no hay una caída
sistemática en todas las métricas. La decisión (allí,
ADR-U02) fue quedarse con el SDK 10.3 —el entorno de ejecución real de la caja ya era
10.3— y conservar el `.90` como vuelta atrás cambiando una línea de la config. Las tablas
completas están en [RESULTADOS-19-11-control-era.md](RESULTADOS-19-11-control-era.md).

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

*(Actualizado el 30-12: el recuento vigente es **34 brazos-run publicados**, con su suma por carpeta
en [benches/README.md](benches/README.md) y las muestras no publicadas declaradas en sus fichas. Lo
de abajo queda como se escribió el 15-12, cuando la cuenta era quince.)*

Actualizado el 15-12: hay quince ejecuciones publicadas (cinco del 19-11 en
`benches/0.1.62.9x/muestras/` y diez del tramo 22-11 → 14-12 en
`benches/0.1.65-0.1.80/`). Lo publicado aquí el 20-11 se conserva:

Cinco ejecuciones publicadas, todas del 19-11, con su `results.json` y su lectura en
[RESULTADOS-19-11-control-era.md](RESULTADOS-19-11-control-era.md). Suite y chunk están en el nombre:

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

## Lo que no sé / límites de esta nota

- Upstream publica notas de versión hasta v0.2.7 en su repositorio; para el tramo
  v0.2.8 → v0.2.16 no hay resumen público, así que aquí solo describo lo que verifiqué
  en el checkout y lo que me afectó. No afirmo qué más cambió entre versiones.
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

---

## Los addenda, en su documento

El cuerpo de arriba se escribió el 20-11 sobre el corte `0.1.57.x → 0.1.62.9x`. La era siguió:
cada addendum fechado vive ahora en su propio documento, con el mismo orden que tenían dentro del
fichero. Ninguna cifra se movió; los bloques se trasladaron tal cual.

| Addendum | Qué cuenta |
|---|---|
| [Addendum 1 (15-12)](CAMBIO-DE-ERA-ADDENDUM-01.md) | La era siguió: v0.2.16 → v0.2.31, las once fases P1–P11 |
| [Addendum 2 (18-12)](CAMBIO-DE-ERA-ADDENDUM-02.md) | v0.2.32 y v0.2.33 adoptadas; v0.2.34 en evaluación |
| [Addendum 3 (18-12, noche)](CAMBIO-DE-ERA-ADDENDUM-03.md) | v0.2.34 adoptada — motor `0.1.84.1` |
| [Addendum 4 (20-12)](CAMBIO-DE-ERA-ADDENDUM-04.md) | v0.2.35 adoptada — motor `0.1.85.1`, la ventana K/V elástica |
| [Addendum 5 (21-12)](CAMBIO-DE-ERA-ADDENDUM-05.md) | v0.2.36 adoptada — motores `0.1.87.1` y `0.1.87.2`, el arreglo propio del índice, el techo 262.144 |
| [Addendum 6 (22-12)](CAMBIO-DE-ERA-ADDENDUM-06.md) | La era `.36` revisada contra las bases nuevas — y decidí **no** avanzar |
| [Addendum 7 (24-12)](CAMBIO-DE-ERA-ADDENDUM-07.md) | v0.2.41 adoptada — motor `0.1.93.2` (tramo P17), y su continuación del 27-28-12 |
| [Addendum 8 (29–30-12)](CAMBIO-DE-ERA-ADDENDUM-08.md) | P18 medida y aparcada (−9…−11 %): la base P17 se congela, portes sueltos, brazo de control (la merma es de upstream `.42–.46`), motor `0.1.93.3`, el arreglo del `#879` |

