# Parches propios, separados por era

| carpeta | contenido |
|---|---|
| [`era-anterior/`](era-anterior/) | los 6 ficheros de la época 0.1.49–0.1.57.x (incluido el parche CacheKV del fork ajeno kinoyu-ai, que sigue vivo en los motores nuevos) con su tabla de estado |
| [`era-actual/`](era-actual/) | siete generaciones de ficheros, una por base: las 5 divergencias sobre v0.2.16 (motores `0.1.62.9x`, publicadas el 20-11), los 4 parches propios sobre v0.2.31 (motores `0.1.80`/`0.1.80.1`, añadidos el 15-12), la serie sobre v0.2.33 con el journal KV propio fase a fase (añadida el 18-12), el diff acumulado sobre v0.2.34 (18-12 noche), la serie sobre v0.2.35 (añadida el 20-12), la serie sobre v0.2.36, motores `0.1.87.x` (añadida el 21-12) y **la serie actual sobre v0.2.41 (tramo P17)** — en dos variantes: motor `0.1.93.2` (añadida el 26-12: `series-engine-v0.2.41.patch` 5.200 líneas y `series-serve-v0.2.41.patch` 35.549, generados del par de ramas `local/up15-base-0241`→`local/up15-rebase-0241`, 294 commits) y **motor `0.1.93.3` con los tres portes sueltos, añadida el 30-12**: `series-engine-v0.2.41-ports.patch` 5.345 líneas y `series-serve-v0.2.41-ports.patch` 35.709, generados de `v0.2.41..local/up15-rebase-0241` en su tip `c539885a1` (los tres portes + el stamp de versión; la serie ya sin portes queda como la variante `.93.2` para la vuelta atrás). En ambos casos se excluye `terminal/_old/` — 147 backups que la rama versiona — y la IP LAN aparece sustituida solo en las líneas `+`; verificado aplicando limpio con `git apply --check` sobre un árbol desechable del tag v0.2.41 (30-12 para los `-ports`) |

**Actualizado el 22-12 con la sonda de las bases nuevas:** ninguna de estas series fue absorbida
por upstream hasta `v0.2.38` (motor `0.1.90`). La comprobación, con su mando, en el sexto addendum
de [../CAMBIO-DE-ERA-ADDENDUM-06.md](../CAMBIO-DE-ERA-ADDENDUM-06.md): no existe `conversation_disk*` en `.37`/`.38`, y
`STRATA_JOURNAL_KV` y `STRATA_DISK_CACHE_ASYNC` están ausentes en ambos. Cualquier adopción futura
seguiría necesitando nuestros `env`.

**Re-sondeado el 26-12 hasta `v0.2.44` (motores `0.1.94/.95/.96`): seguimos con cero absorción**
(`git cherry` de nuestra serie contra `.42/.43/.44` → 294 `+`, 0 equivalencias; los seis `env`
propios sin cambios en el rango). Mando y alcance completo en el séptimo addendum de
[../CAMBIO-DE-ERA-ADDENDUM-07.md](../CAMBIO-DE-ERA-ADDENDUM-07.md).

Contexto del corte: [CAMBIO-DE-ERA.md](../CAMBIO-DE-ERA.md).

## era-actual/ — divergencias sobre v0.2.16

Ninguna está enviada a Strata (el clon donde se desarrollan tiene el upstream de solo
lectura). CacheKV e IL-mmvq no están aquí como parche: forman parte del commit base del
motor (`4a7d49cb9`); lo que sí va como parche suelto es lo que hubo que tocar para poder
portarlos y compilarlos.

| Fichero | Qué hace | Estado |
|---|---|---|
| `p1-hip-gate-y-shim-l2.patch` | extiende a HIP el control de paridad IL (upstream solo lo ejecuta en CUDA) y quita un guard de AMD al shim de nivel 2 | aplicado; es lo que permite verificar la paridad bit a bit del porteo IL en esta tarjeta |
| `p1-sink-try-catch.patch` | protege con try/catch el punto de salida del servidor, para que un fallo no tumbe el proceso | aplicado |
| `p1-dedupe-snapshot-sources.patch` | quita una lectura duplicada en las pruebas de instantánea de conversación (ese test no compilaba en ningún build) | aplicado |
| `serve-local-hardening-v0.2.16.patch` | endurecimiento del servidor con imágenes: respuesta neutra y razón legible ante peticiones inválidas, y control de la arquitectura gfx1201 | aplicado y verificado en vivo el 19-11 (puerto de visión) |
| `p5-rocm-sdk-103-build.patch` | hace posible compilar con el SDK ROCm 10.3: los paquetes nuevos no propagan el flag de compilación HIP y sin él los `.cu` se compilaban como CUDA | aplicado; es la base del motor en producción (`0.1.62.91`) |

Los tres primeros son fixes de compilación del porte (P1); el cuarto es el endurecimiento
que ya existía en la era anterior, re-portado al servidor nuevo; el quinto pertenece al
cambio de compilador (P5).

## era-actual/ — segunda generación: divergencias sobre v0.2.31 (desde el 15-12)

La era siguió rebaseando (v0.2.19 → v0.2.31, ver [../CAMBIO-DE-ERA.md](../CAMBIO-DE-ERA.md)).
Sobre la base v0.2.31 nuestros cambios de código propios son estos cuatro commits
(volcados con `git format-patch` desde `~/Strata-upstream`, rama `local/up8-rebase-0231`).
Ninguna de estas versiones está enviada a Strata.

| Fichero | Qué hace | Estado |
|---|---|---|
| `0006-serve-close-no-leia-self.proc-...patch` | fix de una carrera en `close()` del servidor: con un `restart()` desde otro hilo mataba o alimentaba al engine sucesor; añade guard y prueba | aplicado; pasó las pruebas dirigidas el 05-12 |
| `0007-engine-q4lite-guards-del-idx-...patch` | en el host q4-lite, un índice de experto no finito escribía fuera de rango y provocaba un fallo de memoria HIP; ahora el índice queda acotado | aplicado (solo afecta a brazos Qwen4 `.strata`, no a IQ3_S) |
| `0008-Engine-bf16_gemv_parity-...patch` | el guard de la sección W64/DSM del test de paridad `bf16_gemv_parity` sí excluye HIP: el test dejaba de fallar en gfx1201 sin que nada lo arreglara | aplicado; cerró el falso negativo diagnosticado el 09-12 |
| `0009-Engine-port-STRATA_DISK_CACHE-...patch` | re-porte de la caché de disco **asíncrona** (la variante del fork kinoyu) sobre la caché de conversación que upstream ya trae desde v0.2.27, con nuestro cambio «esperar en vez de saltar» | es el motor `0.1.80.1` en producción; su A/B del 14-12: sin beneficio medible, cero regresión |

Qué pasó con el kit de la primera generación en esta base: parte de él ya no hace falta
(upstream absorbió el fix de cabeceras IL, como ya anotamos el 20-11, y desde v0.2.27 trae
su propia caché de conversación en disco, `--conversation-cache-*`, que usamos en la config
de producción); CacheKV **dejó de existir como parche propio** por eso. El IL-mmvq para HIP
sigue siendo nuestro y, con el toolchain 10.3 y los fixes P1, viaja dentro de los commits
base de la rama re-baseada (no como ficheros sueltos): esos commits son la continuación
re-baseada de lo descrito en la tabla de arriba. De lo que escribimos a mano sobre v0.2.31,
esto son los cuatro commits sueltos.

## era-actual/ — tercera generación: serie sobre v0.2.33 (desde el 16-12)

La cadena llegó a v0.2.33 (motor `0.1.83.1` en producción). Aquí publicamos la divergencia
de otra forma: un **diff acumulado** del engine sobre el tag limpio, más los commits del
journal KV en formato aplicable. La cadena verificada: tag `v0.2.33` + `series-engine-v0.2.33.patch`
+ los seis parches de `journal-kv/` aplican limpios y en ese orden (comprobado con un
worktree desechable el 18-12).

| Fichero | Qué hace | Estado |
|---|---|---|
| `series-engine-v0.2.33.patch` | diff acumulado de nuestros cambios sobre `engine/` entre el tag v0.2.33 y la rama `local/up11-rebase-0233`: sustituye al 0009 (era .31) — escritor asíncrono con ajuste ADR-U10, **variante mmB de IL-mmvq** (rechazamos el knob upstream #9686 y mantenemos nuestro control gfx12), guards q4lite y stamp local | es el motor `0.1.83.1` en producción; gates completos verdes el 16-12 |
| `0010-serve-guardas-de-bucle-opt-in-del-fork-AlligatorDan.patch` | porte de las guardas anti-bucle de agente del fork AlligatorDan (detectan repeticiones idénticas de llamadas a herramientas y cortan el bucle), activación opt-in por config | aplicado en la rama desde el 15-12; py-serve verde con ellas; decisión de activar por brazo, pendiente |
| `journal-kv/` (6 parches) | los dos primeros llevan el **diseño y el plan** del journal KV incremental en markdown; cuatro commits de código F1–F4: session file v2 con `row_base` por capa, captura de cola delta, entradas segmentadas del disk cache (índice `STKVIX2`) con commit atómico y recuperación, restore multi-segmento y activación opt-in `STRATA_JOURNAL_KV=1` | rama `local/journal-kv-0233`; gates verdes + A/B sin regresión + validado en producción el 18-12 (ver [benches/0.1.81-0.1.83/](../benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/)); NO es aún un componente instalado |

## era-actual/ — cuarta generación: serie acumulada sobre v0.2.35 (desde el 20-12)

La cadena llegó a v0.2.35 (era P15, motor `0.1.85.1` en producción desde el 20-12
00:11). Publicamos la divergencia como **diff acumulado** del engine y del serve sobre el
tag limpio, generados con `git diff v0.2.35..HEAD` desde `~/Strata-upstream`, rama
`local/up13-rebase-0235`. Los ficheros de la generación anterior sobre v0.2.34
(`series-*-v0.2.34.patch`, `journal-kv-0234/`) quedaron en la carpeta sin sección propia;
estos dos los sustituyen como foto de la era actual.

| Fichero | Qué hace | Estado |
|---|---|---|
| `series-engine-v0.2.35.patch` | diff acumulado de nuestros cambios sobre `engine/` entre el tag v0.2.35 y la rama de la era (37 ficheros): la serie re-plantada completa — journal KV F1–F6 + escritor asíncrono con ajuste ADR-U10 + variante mmB de IL-mmvq + guards q4lite + stamp local | es el motor `0.1.85.1` en producción; verificado con `git apply -R --check` contra el árbol de la rama el 20-12 |
| `series-serve-v0.2.35.patch` | diff acumulado sobre `terminal/serve` entre el tag v0.2.35 y la rama (8 ficheros): guardas anti-bucle de agente del fork AlligatorDan con sus pruebas, y los cambios propios del serve | serve de la era en producción; misma verificación `git apply -R --check` el 20-12 |

## era-actual/ — quinta generación: serie acumulada sobre v0.2.36 (desde el 21-12)

La cadena llegó a v0.2.36 (era P16; motores `0.1.87.1` y `0.1.87.2`, en producción desde el
21-12 14:55). Misma forma que la generación anterior: **diff acumulado** del engine y del serve
sobre el tag limpio, generados con `git diff v0.2.36..local/up14-rebase-0236` desde
`~/Strata-upstream`. Los dos ficheros sobre v0.2.35 quedan como foto de la era previa.

| Fichero | Qué hace | Estado |
|---|---|---|
| `series-engine-v0.2.36.patch` | diff acumulado sobre `engine/` entre el tag v0.2.36 y la rama de la era (37 ficheros, 3.853 líneas añadidas): la serie re-plantada completa — journal KV F1–F6 + escritor asíncrono con ajuste ADR-U10 + variante mmB de IL-mmvq + guards q4lite + stamp local — **más el arreglo propio del índice del espejo en disco** (`b4ab5b803`, stamp `52ff5940d`) | es el motor `0.1.87.2` en producción; verificado aplicando limpio sobre un worktree desechable del tag `v0.2.36` el 21-12 |
| `series-serve-v0.2.36.patch` | diff acumulado sobre `terminal/serve` entre el tag v0.2.36 y la rama (8 ficheros, 1.314 líneas añadidas): guardas anti-bucle de agente con sus pruebas y los cambios propios del serve | serve de la era en producción; misma verificación sobre el árbol limpio del tag el 21-12 |

Saneado aplicado a estos dos ficheros: una línea añadida contenía la IP LAN de la caja y se
sustituyó por `127.0.0.1`. Solo se toca una línea `+`, que no interviene en el emparejamiento
de contexto — la sonda de arriba lo confirma: el fichero saneado sigue aplicando sobre el tag.

Nota de vocabulario: «aplicar el parche» aquí significa `git am` (commits) o `git apply`
(diff), siempre sobre el tag limpio indicado; no están enviados a Strata.
