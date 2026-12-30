# Pasos: de cero a producción (octubre – diciembre 2026)

Cronología real de esta caja. Cada paso dice qué se hizo y qué salió. Las versiones
"0.1.4x" son versiones del **motor** de Strata; "v0.2.x" son los lanzamientos de Strata
(de donde salen los códigos que compilo).

Este fichero tiene dos bloques: la **era actual** arriba y debajo el **Histórico** de la era
anterior (18-10 → 17-11), tal como se publicó. El contexto completo del corte está en
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md).

# ERA ACTUAL — clon v0.2.16 → v0.2.41 + portes, motores 0.1.62.9x … 0.1.93.3 (desde el 17-11)

## 17-11 — Dos decisiones que prepararon el corte

En el espacio anterior: (a) el gate del motor `0.1.61.90` (base v0.2.15 **sin** IL-mmvq)
fallo contra nuestro `0.1.57.91` (−1,35 %/−3,85 % en chat; allí T33/ADR-047), de donde quedó
la regla de no probar ninguna base sin el IL portado; (b) se adoptó `0.1.57.91` —v0.2.11 +
CacheKV + IL-mmvq— como último motor de la línea vieja (allí ADR-046). Y v0.2.16 reestructuró
el proyecto upstream (`app/`, `engine/`, `terminal/`): el espejo de serve y documentación que
mantenía dejó de tener rutas donde aplicarse, y el ciclo se cerró sin hacer el porte
(allí ADR-048).

## 18-11 — Clon nuevo y primer motor propio de la era (0.1.62.90)

Decisión del usuario: crear un clon limpio anclado al tag **v0.2.16** (`~/Strata-upstream`),
sin tocar el checkout viejo; comparten datos y carpeta de motores, no historias (allí ADR-U01).
Sobre esa base se reaplicó lo propio que sigue haciendo falta: CacheKV del fork kinoyu-ai y
el porteo de IL-mmvq a la ruta HIP — para esto hubo que abrir las familias de kernels a HIP y
traer las celdas IQ3 de las tablas gfx12, y extender a HIP el control de paridad IL (que
upstream solo ejecuta en CUDA). Con el ROCm del sistema (apt 7.2.1) compiló el primer motor:
**`0.1.62.90`**, adoptado en producción el mismo día. Receta: `scripts/0.1.62.9x/install-016290.sh`.

## 19-11 — Segundo compilador (0.1.62.91) y serie de validación

Los paquetes del **SDK ROCm 10.3** no propagaban el flag de compilación HIP (los `.cu` se
compilaban como CUDA); con el parche `p5-rocm-sdk-103-build.patch` compiló **`0.1.62.91`**:
el mismo commit, otro compilador (receta: `install-016291.sh`). Serie de bench para comparar
los dos (chunk 16.384 forzado): paridad bit a bit del IL entre ambos motores y sin caída
sistemática; decisión de quedarse con el `.91` —el entorno real de la caja ya era ROCm 10.3—
conservando el `.90` como vuelta atrás (allí ADR-U02). Tablas en [RESULTADOS.md](RESULTADOS-19-11-control-era.md),
serie del 19-11. También ese día cambiaron decisiones de uso ajenas al motor: servir en la red
local, muestreo explícito del cliente (temperature 0,7; nota del 22-12: el banco siempre midió a
temperature 0, que es lo que fija su herramienta) y el pack del borrador a `strata1.q4_0-selq4`.

## 20-11 — Este repositorio se separa por eras

Los textos abren con la era actual y conservan abajo lo publicado hasta el 17-11; los
artefactos pasan a subcarpetas por era (`configs/`, `scripts/`, `patches/`, `benches/`) y se
publican las 5 muestras del 19-11. El documento puente es [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md).

## 22–26-11 — La cadena de rebases: `0.1.65` → `0.1.69`

Cuatro promociones en cinco días, todas con el mismo guion: sonda de rebase en seco (un
rebase de prueba que solo cuenta conflictos), compilación del motor, suites de pruebas del
proyecto, y A/B contra el motor en uso con la suite larga y chunk 16.384. Resultados en
[RESULTADOS.md](RESULTADOS-2211-1412-cadena.md): `.65` (v0.2.19) con ganancia pequeña —adoptado por
mantenimiento—; `.66` (v0.2.20) plano; `.67` (v0.2.21) **+7,3 % en 4K**, la única ganancia
del tramo y ajena; `.69` (v0.2.22) plano, sin regresión. Los brazos y muestras:
`scripts/0.1.80.x/` y `benches/0.1.65-0.1.80/`.

## 02–04-12 — No perseguir versiones: v0.2.23/.24/.25 se dejan pasar

Se revisan las notas y el código de tres tags nuevos: nada relevante para nuestra ruta. La
decisión registrada (allí ADR-U06) es no abrir fase sin un disparador concreto. El disparador
llegó con v0.2.27.

## 04–05-12 — Salto a v0.2.27 (motor `0.1.74.2`): visión y caché de conversación nativa

Sin A/B previo (el gate fue la suite de pruebas del proyecto más la verificación en runtime).
Upstream trae su propia caché de conversación en disco (`--conversation-cache-*`): nuestro
porte CacheKV **deja de existir como parche**. Al día siguiente la producción pasa al brazo
con visión (mmproj Q8_0). En el mismo tramo se descarta el modelo grande Qwen4 35B para esta
caja (no cabe con contexto largo) y se vuelve a IQ3_S.

## 08–14-12 — Hasta v0.2.31 (motores `0.1.77`, `0.1.80`, `0.1.80.1`)

`.77` (v0.2.29): sonda: serie de 74 commits, 73 aplicados y 2 paradas; A/B plano. v0.2.30 se sondea en
seco (101/101 sin conflictos) y **no se promociona**: el motor no aportaba nada. `.80`
(v0.2.31): rebase real **103 commits, 0 conflictos**, suites verdes, A/B plano → adoptado.
Sobre él se re-porta el escritor de disco **asíncrono** (`STRATA_DISK_CACHE_ASYNC`, único
parche sobreviviente de la idea CacheKV): su A/B del 14-12 no muestra beneficio y cero
regresión; se deja activo por la recuperación ante cortes (allí ADR-U10), que esa misma
noche se probó sola: un incidente real a 71.577 tokens se recuperó desde disco en 21,6 s.
Motor de producción: **`0.1.80.1`**, config en `configs/0.1.80.1/`.

## 15-12 — v0.2.32 (motor `0.1.81.1`): la decisión contra upstream

Sonda en seco: **0 parches propios absorbidos**. El día lo marcó un choque de diseño: la base
nueva traía su propio knob de instrucción extendida para AMD, incompatible con nuestra
portación IL-mmvq. Se montaron las dos variantes en paralelo y se verificó paridad bit a bit
en ambas → elegí la nuestra («mmB», A10 en [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md)). Gate
completo sobre mmB: build rc=0, ctest con solo los 5 conocidos, suite del servidor 2868 OK →
**`0.1.81.1` adoptado**. Ese día además: brazo Qwen4 XLQ8 recompilado bajo la nueva era, y el
hallazgo de que el fork CacheKV original había sido borrado de GitHub — nuestro porte es la
única copia viva del escritor asíncrono.

## 16-12 — v0.2.33 (motor `0.1.83.1`) y nace el journal KV

Sonda: 2 conflictos, ambos nuestros (ningún parche absorbido). Rebase real + gate completo:
ctest con solo los 5 conocidos; la suite del servidor verde salvo **2 defectos nuevos de
upstream**, reproducidos en el tag limpio → pasan a ser el conjunto conocido de la era.
**`0.1.83.1` instalado y en producción a las 21:43**, con los 6 configs de brazo alineados a
la era. Y arranca el proyecto **journal KV** (rama aparte `local/journal-kv-0233`): F1–F4
commiteadas entre el 16 y el 18, cada una con su gate. El disparador, contado al revés de como
suelen contarse las historias: no fue una idea nuestra brillante — fue un problema que apareció
por usar la caja en serio (reescrituras de ~1,9 GB por turno en sesiones de >100k tokens).

## 17-12 — Qwen4 XLQ8: drafter DFlash2 adoptado; perfil aprendido, descartado

A/B de tres caras del drafter en el brazo Qwen4 (MTP vs DFlash2 w6 vs w4): adoptada la
**ventana 4** (chat +3,8 %, agente +2,0 %, 32K +3,3 %); la w6 gana escribiendo y pierde en
agente y contexto largo. El A/B del perfil de expertos aprendido no mostró ganancia neta (+8,0 %
en 4K / −3,8 % en 16K) → se queda el uniforme. También: guardas anti-bucle de agente portadas
de un fork ajeno (opt-in, activación pendiente), y la retirada del host `strata-q4-lite` en
v0.2.34 nos pilla por delante: nuestros Qwen4 ya corrían por la vía del motor principal.

## 18-12 — Journal KV validado en producción; v0.2.34 sondeado

Día de uso real con el brazo journal en el puerto de producción: sesión viva que superó los
**105.000 tokens**, 167 añadidos de 10–35 ms, restauración tras reinicio de **114.693 tokens en
775 ms**, y dos rechazos fail-closed que cayeron a write completo (el diseño, funcionando).
Veredicto del usuario: «ha superado la prueba». Pendiente: promoverlo a motor instalado.
Sonda en seco de **v0.2.34** (motor `0.1.84`, 247 commits): 0 parches absorbidos, 4 conflictos
todos nuestros, #879 sigue sin fix, y upstream retira el host q4-lite separado → decisión de
subir o no, para la siguiente fase.

## 18-12 (noche) — v0.2.34 adoptada: motor `0.1.84.1` en producción y journal KV en todos los brazos

El mismo día se ejecutó el salto. La sonda en seco acertó de pleno: el rebase de nuestra
serie sobre `v0.2.34` (187 commits) tuvo exactamente los 4 conflictos anunciados (stamp,
`server.py`, register/SETTINGS). Gates completos verdes: ctest con solo los 5 fallos
conocidos —**compararlos por nombre, los ids cambian entre árboles**—, paridad mmvq propia
passed, y py-serve **2971 OK / 0 defectos**: los 2 defectos `qwen4_kind` que heredé de
`.33` los arregló upstream en `.34` (nuevo baseline). Componente `0.1.84.1` instalado y
A/B de era contra `.83.2` **sin regresión** — y esta vez con los argumentos y el entorno del engine de
producción (mismo pack y drafter; la nota «temperature 0,7» que se escribió entonces no aplicaba al banco:
la herramienta fija temperature 0 desde siempre), publicado en [benches/0.1.84/](benches/0.1.84/).
Los 7 brazos alineados (backups `*.pre-841`) y swap lanzado por el usuario a las 14:05.

El journal KV se cerró con **F6**: el presupuesto del delta debe comprobarse con los bytes
reales *antes* de capturar; sin eso, una sesión viva quedó congelada en 77.515 tokens y cada
turno pagaba captura + staging condenados (~100 GB de SSD desperdiciados, cero corrupción).
Promovido a todos los brazos («está funcionando bien, así que en todos»). Dos avisos nuevos
quedan documentados: cambiar solo el serve también descarta la caché en disco (la clave
incluye argv+env), y #879 apareció por primera vez a contextos pequeños (28.547/36.199) con
recuperación funcionando. Decisión ADR-U12: no portar los PRs abiertos del fork de las
guardas; esperar a v0.2.35+. Detalle completo en el tercer addendum de
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA-ADDENDUM-03.md).

## 19-12 — v0.2.35, adoptada el día que salió; la ventana K/V elástica encendida

Por primera vez no esperé: la Fase A sobre `v0.2.35` (595 commits sobre `.34`) no encontró
ningún parche propio absorbido, y el re-plantado de la serie (206 commits, rama
`local/up13-rebase-0235`) tropezó solo con los 4 conflictos conocidos (stamp, `server.py`,
registro y SETTINGS). Gates completos verdes —ctest con solo los 5 fallos conocidos,
**py-serve 3177 OK / 0 defectos**— y el motor `0.1.85.1` instalado. El A/B de era contra
`0.1.84.1` no mostró regresión; el usuario cerró la cuenta «sin más mediciones»: la duda que
quedó (un posible −10 % en prefill 4K) no pasaba de ruido entre ejecuciones. Ese día también
se cerró el experimento de reciclaje de expertos (el LRU no: el perfil ya decide por
frecuencia) y se quedó con su único ganador, el calentamiento `ADAPT_MID`, en los tres brazos
IQ3_S. Y apareció una receta venida de fuera: el brazo `spec5kv16` (spec 5 + 16.384 celdas
K/V residentes) nació de mirar el proyecto **PolyStrata** ([simplexai-labs/PolyStrata](https://github.com/simplexai-labs/PolyStrata))
—independiente, construido sobre el
motor de Strata— y probar su receta con nuestros benches. Detalle en el cuarto addendum de
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA-ADDENDUM-04.md).

## 20-12 — 236.000 de contexto en uso real: la medida que invierte el consejo

Producción en `0.1.85.1` y `--max-context` subido a **236.000** en el brazo en uso, con la
ventana K/V elástica en todos los brazos IQ3_S. La caja publicó su primera medida
observacional a esta altura (262 generaciones con ~228k de conversación viva): **1 sola
generación por debajo de 45 tok/s (0,38 %)**, decodificación mediana 70 tok/s, y el coste en frío
resultó ser una fórmula simple — **prefill ≈ tokens ÷ 3.300**, medido a 169k (50,2 s) y a
222k (66,9 s)—. La lección contradice el consejo habitual de bajar el contexto cuando la
memoria es el límite: con ventana elástica **se paga por uso, no por techo**, y a 131k cruzar el
techo costaba perder el prefijo de golpe («0 reused» de 49 s en plena conversación). La
medida completa, en [RESULTADOS.md](RESULTADOS-2012-medida-observacional.md) (entrada del 20-12); el pase de 165
segmentos de logs que convirtió los «bajones» en dato de colas por configuración queda
descrito en el cuarto addendum de [CAMBIO-DE-ERA-ADDENDUM-04.md](CAMBIO-DE-ERA-ADDENDUM-04.md).

## 20-12 (noche) — v0.2.36 sin un solo conflicto: motor `0.1.87.1`

La base siguiente salió al día siguiente de cerrar la `.35`. El re-plantado de la serie propia
sobre `v0.2.36` (ramas `local/up14-base-0236` = tag `b802dafd8`, y `local/up14-rebase-0236`)
dio **cero conflictos**: el único choque anunciado por la sonda previa —nuestras guardas de bucle
del agente contra un cambio de upstream— se fusionó solo. Comprobación de que el cableado siguió
ahí, grepeando los símbolos: `git grep -c "shell_loop_feedback\|opencode_idle_guard" --
terminal/serve/tool_loop_guards.py` = 8 y la línea de `server.py` presente.

Los gates, con la caja parada (todos los recursos para el build):

- dos árboles de la era (`build-rocm103d-0236-mmb` y `-0236-mmb-q4lite`) con la receta de la era
  anterior; ambos binarios se reportan `strata 0.1.87.1`;
- ctest completo: **5 fallos sobre 439**, y son los 5 conocidos del baseline **comparados por
  nombre** (`155 hip_prefill_gr_write_norm_parity`, `170 native_grouped_parity`, `205 ple_parity`,
  `219 conversation_copy_streams_test`, `319 quant_parity`); el test de paridad de nuestra
  variante IL pasa;
- suite del servidor en 4 shards: **3.199 OK / 0 defectos / 39 saltos**. Aviso útil: el recuento
  base sube de 3.177 porque `.36` trae tests nuevos; comparar conteos totales entre eras es un
  error, hay que comparar los fallos por nombre.
- Trampa nueva de herramienta: el paso de la suite del servidor necesita **pytest del python del
  sistema**; con el entorno virtual de la instalación histórica sale «py-serve NOT RUN — pytest is
  not installed». La receta dice `python3` a secas: no sustituirla.

Instalado el componente `0.1.87.1` (la vía es `strata_control.local_engine.add_build` desde el
árbol, y se verifica siempre con `ls` + `--version`); alineados 9 configs y 9 launchers, con 18
backups a `terminal/_old/` con sufijo `.pre-871` y grep de rutas viejas vacío. El swap lo lanzó el
usuario. También existe un hotfix oficial posterior (`v0.2.36.1`, motor 0.1.88, arreglo del
pp-pool de NemoChonk): **no es ancestro de nuestra rama**, así que no se hizo micro-era. Y al cerrar
estas notas (21-12, sondeado con `git ls-remote --tags` + `git log`) la base oficial ya había vuelto
a moverse: **`v0.2.37` salió el 21-12 a las 17:24, motor `0.1.89`**, y contiene dentro a `v0.2.36.1`
(sonda: `merge-base --is-ancestor`). Son 11 commits sobre nuestra base: el hotfix del pp-pool, un
repaso del Qwen4-35B-A3B, arreglos de compilación multi-SO y de orden HIP con dos AMD, renovación
automática de configs obsoletas y una cuantización BF16 del cabezal MTP blk.40. **No lo re-planté
todavía**: la decisión de la siguiente micro-era es del usuario, y aquí solo queda la sonda hecha.

**Actualizado el 22-12 (sonda de tags y linaje; no es una adopción).** La escalera oficial siguió:
`v0.2.36.1` → `v0.2.37` → **`v0.2.38` (motor `0.1.90`)**, con linaje lineal verificado mediante
`git merge-base --is-ancestor` en todos los pares; `origin/main` solo va 2 commits de documentación
y docker por delante de `.38`. Aclarado queda un matiz nuestro: «no es ancestro de nuestra rama»
seguía siendo cierto para `.36.1`, pero **sí es ancestro de `.37` y `.38`**, así que está absorbido
y la candidata única, si algún día se avanza, es **`.38`**. Su contenido relevante: el monolito
`642d27b6a` «Qwen4-35B-A3B engine overhaul» (756 ficheros, 136k inserciones), la cuantización BF16
del cabezal MTP blk.40 y, en `.38`, el motor limpio de Muse-Glimmer más un repaquetado sin pérdidas
para HIP. **No se abre era de captura (decisión del usuario, 22-12)**: el beneficio medido hoy para
IQ3_S es cero; los gatillos son un pack de la sucesora de Flash-Next en el catálogo oficial o
mejoras medibles para los modelos actuales. Lo que sí deja la sonda es **el coste de esperar**: una
reconstrucción en seco sobre `.37`/`.38` se detuvo en el commit 2/262 de nuestra serie con
conflictos en `conversation_cache.hpp` (±459 líneas), `native_mmvq.cu` (±1458) y `generate.cpp`
(±7661), todo atribuible al monolito. Trampa de sonda registrada: los *pathspecs* de git con un
nombre suelto (`q4_main.cpp`) dan falsos negativos sin el glob `*ruta*`, y el `range-diff` después
de un `rebase --abort` es degenerado — lo que cubre la sonda es el punto de parada y la lista de
conflictos, no el range-diff. La vigilancia de deriva y su mando, en el sexto addendum de
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA-ADDENDUM-06.md).

## 21-12 — Un defecto propio encontrado usándolo, dos ideas externas medidas y el techo a 262.144

**El defecto y su arreglo** (lo cuento entero en [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A15 y
con cifras en [RESULTADOS.md](RESULTADOS-2112-series.md)). Receta que funciona para un fallo de este tipo:

1. **Exportar la conversación real antes de tocar nada** (`bench/data/conv-diskindex-20261221.json`,
   153 mensajes) y extenderla turno a turno con un reproductor propio hasta pasar la frontera
   sospechosa (`bench/replay-diskindex.py`).
2. Acotar la frontera: último éxito `committed 130801`, primer fallo `failed 133683`.
3. Leer el fuente propio antes de tocar nada (la asimetría entre dos rutas del mismo subsistema
   delataba el bug). Arreglo: 15 líneas en una cabecera.
4. Verificar en dos niveles: los cinco tests del subsistema contra el cabecero parcheado (5/5) y
   la ejecución dirigida con el binario reconstruido (de 102 fallos a **0**).
5. Promover a componente instalado para que llegue a producción (`0.1.87.2`, stamp `52ff5940d`),
   conservando el anterior como vuelta atrás. Para esto quedó una plantilla en la caja de trabajo
   (`bench/promote-component-clean.sh`: parar el consumidor → sistema a cero → build con la caja
   parada → instalar → configs con backup → rearme → reabrir la ventana).

**Dos trampas de compilación que contaminaron dos ejecuciones antes de verlas**: los árboles de la
era están configurados con `-S rebase-0236/engine`, o sea que **compilan el worktree** de la
re-plantación y no el checkout principal (un parche puesto solo en el checkout no llegaba al
binario); y sin ficheros `.d`, `ninja` no ve los cambios de cabeceras —da rc=0 en un segundo sin
recompilar. Salvaguardia: comprobar la fecha de `generate.cpp.o` después del build, y forzar con
`touch` del fuente que incluye la cabecera.

**Y la consecuencia de ordenar la carpeta (22-12): árboles «binario válido, sin fuente».** Al cerrar
el trabajo de la `0.1.87.2` se purgaron los worktrees de la re-plantación (`git worktree remove
--force` + `git worktree prune`; sonda de hoy: `git worktree list` → **solo el checkout principal**).
Con sonda propia sobre los árboles de build: `grep -oE '/home[^ ]*/rebase-[0-9]+/engine'
<árbol>/build.ninja` devuelve `rebase-0233`, `-0234`, `-0235` y `-0236` para los ocho árboles `*-mmb`
y `*-mmb-q4lite` de esas bases — es decir, **esos árboles ya no tienen fuente y no re-compilan**.
Los binarios siguen donde estaban (los catorce `build-rocm103d-023*/strata` están en su sitio, de
72,9 a 117,3 MB con sus fechas de build) y los brazos que los usan **no se enteran**; y las vueltas
atrás siguen disponibles como componentes instalados. Dos matices con la misma sonda: los árboles
`-0231*`, `-0232*` y `-0233-journal*` **no** referencian ningún `rebase-02NN` — se configuraron
contra el checkout principal, así que esos sí re-compilan, pero sobre la rama que esté montada ahora
**[I]** (binario equivocado en silencio, no error). Receta si algún día hace falta reconstruir una
era: volver a crear el worktree en el tag de la era **antes** de reutilizar su árbol.

**Las dos ideas externas** (recetas y cifras en [benches/0.1.87/](benches/0.1.87/)): el knob
`STRATA_ROUTE_TAIL_SKIP` se midió con pareja de brazos derivados de la receta de producción y
quedó **adoptado** (chat +19,45 %) tras su gate de calidad; la guarda de coste de lectura se
portó, se midió y se **archivó** porque calibrada no tiene caso en esta caja. Y el mismo par
sirvió de control negativo para un fenómeno de copias largas: **exonerado**, con los payloads
versionados para que la afirmación se pueda auditar. Regla de proceso que queda: versionar el
material de las sondas en el momento, si no la atribución no se cierra después.

**El techo, escalón a escalón, y su registro.** Los cambios de `--max-context` quedan en el log
del brazo (`grep -oE "engine started.*--max-context [0-9]+"` devuelve la escalera con hora; el
motor imprime en cada arranque `KV streaming: 16384 of <techo> cells per QSA`), y cada config
sustituido deja su foto en `terminal/_old/*.pre-*`. Fue 131.072 → 236.000 → 256.000 → 200.000 →
**262.144**. Con este último, siete sesiones concurrentes llevaron la caja a ~2,4 GiB disponibles,
la guarda de RAM rechazó capturas y el kernel mató cuatro procesos: la cadena de producción murió y
volvió a arrancar. La causa no está atribuida; si se repite, las palancas son la concurrencia o
`--conversation-cache-slots` / `-mib`.

**Un arranque caído que no era del motor.** `ValueError: bad marshal data (invalid reference)` al
importar la librería estándar: un byte-code de esa librería estaba corrupto y Python no lo
regeneraba porque su cabecía coincidía con la del fuente. Arreglo no destructivo: re-compilar ese
fichero. Quedó un diagnóstico independiente para no perder tiempo otra vez (intérprete del
lanzador → importaciones → re-paración de byte-code → puerto y procesos → últimos errores del
registro del config).

## 23-12 — Criterios de re-evaluación de la decisión de no avanzar a la `.38`

La decisión del 22-12 (no abrir era de captura sobre `v0.2.38`) es una decisión de mantenimiento,
y las decisiones de mantenimiento caducan. Esta entrada queda escrita para que su reevaluación no
dependa del recuerdo de nadie:

- **Gatillos que reabren la decisión** (sexto addendum de [CAMBIO-DE-ERA-ADDENDUM-06.md](CAMBIO-DE-ERA-ADDENDUM-06.md)):
  (a) que aparezca en el catálogo oficial un pack de la **sucesora** de Flash-Next, o (b) mejoras
  medibles para los modelos actuales de esta caja.
- **Vigilancia de deriva**: en cada pase de revisión de upstream, el mando del addendum sobre
  `generate.cpp`, `native_mmvq.cu` y `conversation_cache.hpp`. Si varios releases seguidos pisan
  el núcleo propio, se propone era de captura aunque no se haya disparado ningún gatillo.
- **Ciclo**: no hay recordatorio automático; el pase de revisión de upstream es el ciclo. Lo que
  sí queda fechado es el **coste de esperar**: la sonda en seco del 22-12 (parada en el commit
  2/262, tres conflictos gordos) es la foto de ese día, no una constante.

Si pasa un tiempo sin correr el mando, la decisión sigue siendo la registrada, pero su justificación
(«beneficio medido hoy») habrá caducado: lo primero que se hace es volver a correr la sonda, no
reabrir la fase.

---

## 24-12 — v0.2.41 adoptada (P17): todo vuelve a plantarse, y la base nueva pasa una factura de VRAM

**Disparador:** el barrido del día encontró seis versiones nuevas (`.36.1 → .41`) y una de ellas, el
mega-commit `642d27b6a` del overhaul Qwen4, **reescribe `core/conversation_*`: la zona donde vive
nuestro journal KV**. Eso cambió la decisión de esperar del 23-12: el usuario eligió avanzar sobre
`.41`. La reconstrucción en seco dio el mapa del coste: 12 de nuestros commits chocan, ~280
replayan con `-w`. Cadena: `local/up15-base-0241` (`b931c3063`) → `local/up15-rebase-0241`
(`5a9eefc88`), incluida la re-plantada de la variante mmB («mmb») sobre el código nuevo.

**Gates y rojos nuevos:** build verde a la segunda; ctest con los 5 conocidos + 3 nuevos. Decisión
del usuario «apagar iq4»: celdas IQ4_XS a 0 en las tablas IL (`39da4982e`) — ningún modelo de la
caja usa ese formato — y el test `mmvq_il_parity` ajustado para saltar las formas que el motor no
usaría, imprimiendo el salto (`5a9eefc88`): verde con `196 SKIP`, recuento que se audita en cada
era. `native_dense_types_parity` y `arch_defaults_test` quedaron documentados como desajustes de
upstream entre su test y su código. Los tres `conversation_snapshot_test*`: intermitentes sin causa,
9/9 verdes en ventana limpia, no se abre estudio.

**Promoción a componente:** `0.1.93.2` instalado con `add-build` y los cinco configs IQ3_S
reapuntados (backups `terminal/_old/*.pre-01932`). El lector `strata-vision` pasó a compilarse del
árbol y sustituirse en el componente, con prueba funcional por el protocolo real del serve
(salida bit-idéntica, sha `ca2cb9d8…`).

**Lo que la base nueva hizo sola (medido, no buscado):** el caché de expertos bajó 4.058 → 2.969
slots. Causa leída comparando dos arranques con la MISMA cmdline; la ficha con el knob que devuelve
+1.006 slots y el aviso de no-comparabilidad absoluta, en [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md)
A17.

**Trampas de la jornada, por si repites el camino:**

- El `CMakeCache.txt` de un árbol anterior **sí** es la fuente del valor literal de
  `-DCMAKE_HIP_FLAGS`: omitirlo da «cannot find ROCm device library».
- Los configs de brazos están gitignorados: `git show HEAD:<config>` devuelve vacío. El backup hay
  que hacerlo con `cp` **antes** de editar (un intento dejó un backup de 0 B).
- `cp` sobre un ejecutable en uso da **ETXTBSY**: escribir un nombre nuevo y `mv -f` encima; el
  proceso vivo sigue con el inode viejo (visible como `/proc/<pid>/exe → … (deleted)`), y hay que
  rearmar el brazo para que use el nuevo. Verificación: `sha256sum /proc/<hijo>/exe`.
- El prefill automático elige el chunk **según la VRAM libre**: un A/B de cualquier cosa que mueva
  VRAM sale NO COMPARABLE si no se fija `STRATA_GFX12_CHUNK` en ambos brazos.
- Cambiar el `env` del brazo descarta el espejo en disco una vez (la clave incluye argv + entorno);
  se paga el prefijo en frío una sola vez.

## 26-12 — Barrido hasta `v0.2.44`: la escalera sigue, el veredicto vuelve a ser esperar

Tres versiones más (`.42/.43/.44`, motores `0.1.94/.95/.96`), linaje lineal sobre la base nueva.
Los negativos con mando: ninguna de nuestras cosas absorbida (`git cherry` → 294 `+` / 0 `−`), #879
sin arreglo hasta `.44`, nuestros seis knobs sin cambios en el rango, y los 21 knobs nuevos son de
modelos y plataformas que no uso. El rebase en seco sobre `.44` se detiene en `63f6b9f27`
(nuestro porte de guards a `server.py`, que upstream tocó +166/−45). **Veredicto: sin P18; si algún
día se rebasa, candidata única `.44`.** Detalles y cabos sueltos, en el séptimo addendum de
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA-ADDENDUM-07.md). *(Ese veredicto quedó superado el 29–30-12: la P18
sí se corrió y se midió, y la escalera se paró — ver la entrada de abajo y el octavo addendum.)* Ese
mismo día se documentó el uso diario de la caja en lenguaje
llano (hoy [README.md](README.md), la portada de acceso) y la confirmación del journal en la era nueva en la
ficha A11.

## 27–28-12 — Cierres sin cambio de era: `Q6_PACKED`, experts, ROCm nightly, journal público

- **`STRATA_Q6_PACKED` (27-12)**: cerrado el pendiente del A/B de velocidad con chunk fijado —
  decisión del usuario de no correrlo. Medido el lado de VRAM/acierto (`=1`: 2.969 slots, h
  61,9–65,3 %; `=0`: 3.975–3.984, h 75,1 %). El 28-12 el flag `=0` se espejó a los 9 brazos
  operativos (fuera `journal-test` y glimmer) con backups `.pre-q6packed-mirror`.
- **Experts en VRAM (27-12)**: cadena del perfil activa (calentamiento d0 desaparecido: 76,65 %
  frente a 76,31 %); capacidad plana por encima de ~3,9k slots; 28,0 % de los 35,91 ms/ventana de
  decode en CPU por experts fuera de VRAM. A/B de `--adapt-every 1 --adapt-swaps 384` (+1,53 pp h,
  −2,9 % chat, −7,5 % 4K_dec, −10,4 % 16K_dec, −5,2 % agente) → **no adoptado** (ADR-U17).
- **ROCm nightly `a20261203` (27-12)**: no adoptable (3 ctest candidatas, tabla hipBLASLt
  incompatible, chunk efectivo distinto); decisión: seguir con `0.1.93.2` + bundle `10.3.0a20261030`.
- **Journal KV público (27-12)**: cerrado temporalmente; ejercicio de integración sobre Strata
  limpio con 34,9 s → 7,8 s al primer token a 120.031 tokens; ADR-U16 (sonda de fase 7 antes de
  un P18). Ver [JOURNAL-KV-INDEPENDIENTE.md](JOURNAL-KV-INDEPENDIENTE.md).
- **Prueba `ROUTE_TAIL_SKIP=6` (27-12)**: cerrada sin medir; sigue en 7 en los nueve brazos.
- **Origin**: re-checks 27 y 28-12 sin novedad (máximo `v0.2.44`, `origin/main` `464a7bde8`, sin P18).

## 29–30-12 — Medir antes de decidir: P18 aparcada, brazo de control, y la receta de los portes sueltos

La entrada completa con sus cifras está en el octavo addendum de
[CAMBIO-DE-ERA-ADDENDUM-08.md](CAMBIO-DE-ERA-ADDENDUM-08.md); aquí van los pasos repetibles y las trampas.

- **P18 (29-12)**: rebase completo de la serie sobre `v0.2.46` (rama `local/up16-rebase-0246`, worktree
  aparte). Gates con el mismo baseline de rojos de P17 + 1 test nuevo que al día siguiente resultó ser
  **flake de `-j8`** (dos reproducciones, tres PASS aislados — antes de atribuir un rojo, ejecución
  suelta y repetida). A/B en ventana limpia, chunk 16, `Q6_PACKED=0` en ambos: run2 chat
  **86,09 → 76,34 (−11,3 %)** con MÁS slots el brazo nuevo. Decisión del usuario: **aparcada**.
- **Brazo de control (30-12, idea del usuario: «clonar el repo original»)**: `git worktree add -b
  local/base-0246 … v0.2.46` y build del pelado solo con el target `strata` (el pelado `.46` **no
  enlaza su `expert_layout_test`** y **no conoce `--conversation-cache-dir`**: hay que quitar nuestros
  flags del config de control, y dos ejecuciones se abortaron antes de enterarse). Resultado: pelado
  75,27 vs nuestra serie sobre `.46` 76,34 — dentro del ruido — y ambos ~10–12 % bajo P17. La merma
  es de upstream `.42–.46` en esta caja. Con esto, congelar P17 dejó de ser corazonada.
- **Receta de porte suelto** (la estrategia vigente): candidato por hash desde la recolección
  (`git log --oneline --no-merges v0.2.41..v0.2.46 -- engine/src/program engine/src/core
  engine/include/strata/core terminal/serve/server.py` da los que tocan tu núcleo; aquí 112 de 539),
  rama `port-*` con `git cherry-pick -x` (el hash upstream queda en el mensaje), build + ctest + A/B
  propio, y registro del descarte. Dos trampas pagadas: (1) **el cherry-pick va a la rama de la serie,
  no a la del checkout** — la serie P17 vive en `local/up15-rebase-0241`, el checkout principal es solo
  portador de memoria/docs; (2) **un parche puede ser un eslabón**: `f9d15a26f` roto solo porque le
  falta la cadena de cuatro del mismo fichero (`git log v0.2.41..v0.2.46 -- <fichero>` antes de porte
  ninguno). Adoptados tres: `ea1392578`, `50bf2d73f` (el arreglo del #879, está en `.46` y mi barrido
  hasta `.44/.45` lo pasó por alto — barrer hasta el último tag o declarar el corte), `4b43152b0`.
- **A-B-B-A con auto-controles o no lo cuentes**: la primera medición de los portes («−3…−8 %») era
  **ruido entre días**. El mismo exe contra sí mismo en la misma ventana varía **±5…10 % en decode**
  y ±8 % en chat con la suite corta; n=2 no resuelve efectos <10 %. Los veredictos de «neutro» de este
  tramo (portes, control) salen de esos auto-controles, no de comparar contra la ficha de otro día.
- **Adopción por fast-forward, no cherry-pick repetido**: la serie avanzó al árbol exacto testeado
  (`d54676f46`), así los hashes y el binario siguen valiendo; vuelta atrás con tag
  (`pre-ports-up15-20261230`) y `git branch -f`. El árbol resultante es byte a byte el del A/B
  (`git diff` vacío, salida pegada en la fuente).
- **Promoción a componente (30-12)**: ventana limpia, build con la caja libre (~5,5 min), stamp
  `c539885a1` solo de versión (0.1.93.2→.93.3), `add-build`, reescritura de los cinco configs IQ3_S
  (backups `terminal/_old/*.pre-01933`), `strata-vision` compilado del mismo árbol, y verificación tras
  rearme: health, `pgrep` del componente `.93.3`, y el log declarando el cabezal MTP (la comprobación
  fija de arranque). El `.93.2` queda instalado como rollback.
- **A/B del drafter en el QFN (30-12)**: configs de bench propios (`bench-iq3_s-drafter-{mtp,dflash2}.json`,
  ahora trackeados), MISMO componente en los dos brazos, gate por lectura del log («draft head over
  47047 tokens» frente a «draft layer loaded»). Veredicto y tabla, en
  [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md). Si algún día se hace un A/B fino en esta caja, la
  métrica con menos ruido propio es **4K_dec (±3 %)**, no 16K/agent (hasta ±19 %).

---

# HISTÓRICO — era 0.1.57.x (cronología 18-10 → 17-11)

Lo que sigue es la cronología de la era anterior, tal como se publicó.

## 18-10 — Primera instalación

Clon del repositorio [Niko1221/Strata](https://github.com/Niko1221/Strata) (rama main,
lanzamiento v0.1.45 de aquel momento) e instalación desde el código fuente con
`setup.sh --backend hip`. Strata no necesita ROCm en el sistema: instala unos *wheels*
TheRock **7.10.0a20251120** en su propio entorno Python y con ellos compila el motor
para la tarjeta (10-20 minutos, una vez). Primer motor: **0.1.45.3** compilado en casa.

## 19-10 — Endurecimiento de seguridad

Revisión del servidor Python (`serve/server.py`) y tres refuerzos, en
`patches/era-anterior/endurecimiento-server-v0.1.45.patch`:

- **tiempo de lectura de cabeceras** (15 s): una conexión que abre y no dice nada ya no
  puede secuestrar un hilo del servidor para siempre. `STRATA_REQUEST_HEADERS_S` lo ajusta.
- **backlog de escucha 5 → 256**: con 5 (el valor de la librería estándar), una ráfaga
  de 30-40 clientes a la vez rechazaba conexiones ("connection reset by peer"). Se midió
  con 4 Radeon R9700. `STRATA_HTTP_BACKLOG` lo ajusta.
- **límites a las imágenes**: cabeceras JPEG que prometen cientos de gigapíxeles,
  ficheros locales enormes, y URLs que apuntaban al propio servidor (un `302` a
  `127.0.0.1:8081` podía hacer que el servidor se llamara a sí mismo). Ahora son un 400
  honesto; las direcciones de tu red local siguen permitidas a propósito.
  (`STRATA_MAX_IMAGE_FILE_MIB`, `STRATA_IMAGE_DIR`, `STRATA_IMAGE_URL_ALLOW_INTERNAL`.)

## 20-21 — Motor 0.1.46 / 0.1.47 y las tablas de ajuste

Compilaciones desde etiquetas v0.2.1.x y v0.2.2. Con 0.1.47 descubrí el problema de
la tabla (ver [HARDWARE.md](HARDWARE.md)): sin tabla, el prefill pierde su ruta rápida.
Solución en dos partes, que además preparé como parches para subir arriba:

- **C1**: que la búsqueda de tabla caiga a la de la arquitectura hermana de la misma
  familia (gfx1200 ↔ gfx1201). Nunca enviado; el texto del PR está listo.
- **C2**: tabla recalibrada en esta tarjeta: `tools/hip/gfx1200-hipblaslt-100200.txt`
  *(ruta del árbol de la caja de entonces; en este repo el artefacto publicado es el parche
  [C2-tabla-gfx1200-hipblaslt-100200-67filas.patch](patches/era-anterior/C2-tabla-gfx1200-hipblaslt-100200-67filas.patch)
  y qué hay hoy en esa carpeta, aclarado con sonda en [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) §1
  del Histórico, añadida el 30-12)*,
  **67 filas**, con el afinador del propio Strata (`tune_hipblaslt`), contra la misma
  versión de hipBLASLt (1.2.0) que el motor va a cargar. Ganancia medida:
  **+1,2 % a 4K y +2,0 % a 16K** de prefill.

Detalle importante: las tablas **dependen de la versión exacta de hipBLASLt**; calibrar
contra la 1.2.2 de `/opt/rocm` mientras el motor carga la 1.2.0 de los wheels hace que
el motor rechace la tabla.

## 23-10 — Protocolo de medida en frío

Con los benches "en caliente" (con otros programas usando el PC) las diferencias de ±3 %
eran puro ruido. A partir de aquí toda decisión usa un protocolo fijo:

- Servidor de producción y todo lo demás **parados**; el script `scripts/0.1.57.x/run-bench.sh`
  (saneado) arranca el motor con la config de producción y lanza 2 ejecuciones completas:
  la primera es calentamiento, **la segunda es la válida**.
- Cada ejecución guarda su propio `server.log`: si se coló algo ajeno, se detecta y se repite.
- Los A/B cambian **una sola variable** (un flag o un valor) y se comparan contra una
  ejecución "ancla" del mismo día.

En RESULTADOS.md están las tablas; los resultados de cada experimento, en
LO-QUE-FUNCIONO / LO-QUE-NO.

## 24-10 — Popcount (Zen 5) y motor 0.1.49

Port de un atajo de decodificación cuantizada que arriba solo usaba con DeepSeek:
`_mm256_popcnt_epi32` aplicado a los expertos nativos IQ3. En micro-medidas puras era
**15-30 % más rápido**… y en el servidor completo salió **−1,5 %**. Moraleja: un kernel
más rápido no gana cuando el cuello es el PCIe. La bandera (`STRATA_IQ_POPCOUNT`) se
quedó apagada. Motor 0.1.49 compilado desde v0.2.4 (el `0.1.48.1` de las notas
anteriores era en realidad la versión del *Control* de esa release, no la del motor:
`CMakeLists.txt` de v0.2.4 declara `VERSION 0.1.49` y el `results.json` de la muestra
`-iqpc0` reporta `engine_version: 0.1.49`).

## 25-10 — Pasamos al motor **oficial** 0.1.50

Strata ya publicaba paquete HIP para esta tarjeta (lanzamiento v0.2.5, paquete
`linux-x86_64-hip-rx9070`, con los **mismos** wheels 7.10.0 y el mismo pin de llama.cpp
que nuestra compilación). Descarga de 90 MB con sha256 verificado y swap sin compilar
(una decena de segundos, con script de ida y vuelta). Medido: **neutral** (±0,4 %), así
que se quedó. Otro experimento del mismo día (`STRATA_IQ_GATHER`) tampoco pasó.

## 26-10 — Cambio de modelo y ajustes del usuario

Se ajustó la config de producción a mano (el modelo seguía siendo **IQ3_XXS**: el cambio
a **IQ3_S**, más calidad y 83,6 GB, no llegó hasta el A/B cerrado el 12-11 — ver más
abajo—): contexto 131.072, `--spec-min-p 0.5`, reserva de VRAM 1.536 MiB y
`STRATA_SELECT_WMMA=1`. Se midió ~17 % a 16K el mismo día (cifra informal; el A/B
formal no llegó a hacerse —el aviso está en [RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md)—). Además: **subset de vocabulario en español** para el cabezal
predictor MTP (ver [data/README.md](data/README.md)): +0,8 % en chat y +2,8 puntos
porcentuales de borradores aceptados, con 93 MiB menos de VRAM.

## 27-10 — Estado de entonces

Motor **0.1.50 oficial**, modelo **IQ3_XXS** (IQ3_S aún no en producción), contexto 131.072, subset español activo,
servidor a la escucha en la red local con el servidor endurecido (parche del 19-10
aplicado sobre v0.1.45 del clon). Documentación del clon sincronizada con v0.2.6.

## 27-10 (noche) — Motor 0.1.52: los defaults de gfx12 cuestan un 8,8 %

El paquete oficial de v0.2.7 (motor 0.1.52) traía cuatro interruptores nuevos de
decodificación y un reparto distinto de la ventana PCIe. Tal cual: **chat −8,8 %**
(91,7 → 71,5 tok/s en el primer prompt). La caza de culpables mostró que **ninguno
individual** lo explica — el daño aparece con los cuatro activos — y que apagando
`STRATA_EXPDEC` se recupera **+2,1 %** sobre el control (6 de 6 ejecuciones positivas).
Se adoptó el 0.1.52 con `STRATA_EXPDEC=0` y `STRATA_PLE_AUTO_RAM=0`.

## 29-10 — Un experimento que salió mal y su rollback

El usuario subió a mano el contexto a 262.144, el `--kv-resident` a 32.768 y añadió
`--pcie-frac 0` y `--adapt-every 0`. Medido en frío: **chat −28 %** y agente −21 %, con
prefill plano. La causa: sin la capa adaptativa el acierto de la caché de expertos cae de
~85 % a 60-68 % y sin lecturas PCIe no hay de dónde reponer. Rollback a la config
anterior y lección: `--adapt-every 0` **no** es gratis. (Ver [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md).)

## 30-10 — Motor 0.1.54 y runtime ROCm propio

El paquete oficial de v0.2.8 (motor 0.1.54) corrige un contador de ranuras de la caché de
expertos y dos fallos de arranque; en frío resultó **neutro o un pelín mejor** que el
0.1.52 y se quedó (con los mismos `STRATA_EXPDEC=0`, `STRATA_PLE_AUTO_RAM=0`,
`STRATA_HIP_WMMA=1`).

El descubrimiento del día fue otro: **el motor oficial corre sin recompilar sobre wheels
de ROCm más nuevos** que los 7.10 que empaqueta la release, con solo cambiar `lib_dirs`.
Probado con 10.1 (estable) y 10.3 (nightly): chat **+3,5 %** y agente **+2,5 %**, con
prefill casi igual. Adoptado 10.3 con su tabla de hipBLASLt 1.5.0 regenerada en casa
(168 filas). La idea que perseguía ("ROCm 10.x rotula gfx1201 y por eso va más rápido")
quedó **desmentida**: en Linux sigue diciendo gfx1200; lo que rinde es el stack BLAS.

## 31-10 — Motor 0.1.55 con GDN chunked en gfx12: la ganancia de prefill más grande

El paquete oficial de v0.2.9 (motor 0.1.55) trae `STRATA_GDN_CHUNKED`: la recurrencia GDN
del prefill pasa por un kernel con tensor cores para gfx12. En A/B del mismo día:
**4K +6,1 %/+3,7 %**, **16K +6,7 %/+5,9 %**, primer token −4/−6 %, chat dentro del ruido y
agente sin cambio. Detectado de antemano comparando los binarios: el kernel
(`gdn_w12_scan_kernel`) no existe en 0.1.54. Se adoptó, y antes de tocar producción se
hizo un *soak* de concurrencia (12 requests con 3 clientes a la vez + 10 minutos
continuos, 872 requests, 0 fallos), porque el contrato de la ruta chunked dice que usa un
único buffer de trabajo por dispositivo.

El mismo día, el servidor Python se puso al día con v0.2.9 (tres correcciones de
comportamiento: cierre de bloques de código en el render, herramientas "retiradas" del
turno que siguen contando si la conversación las usó, y el lector de imágenes siguiendo al
motor tras un cambio de versión) y la documentación del clon se resincronizó con v0.2.9.

## 03-11 — Motor 0.1.56: el drafter DFlash2 sustituye al cabezal MTP

El motor oficial 0.1.56 trae **DFlash2**, un modelo borrador con pack propio
(`qwen3.8-flash-next-dflash2.q4_0.pack`: el borrador ya va cuantizado en cuartos) que
sustituye al cabezal predictor MTP. A/B del mismo día contra el control MTP:
chat mediano **81,2 vs 77,0 (+5,5 %)**, 4K y 16K planos. Los rangos son anchos
(69,4-126,2 del drafter frente a 71,2-97,7 del control): la mediana mejora y la
varianza del borrador se nota. Se adoptó: la config de producción usa `--draft dflash2`,
`--draft-fallback none` y `--draft-conf 0.7`. Muestras:
`benches/0.1.57.x/muestras/mtp-0.1.56-control` y `df2-0.1.56-draft`.

## 05-11 — Motor 0.1.57: anillo de preparación de prompt más profundo (+10,7 % en 4K)

El 0.1.57 profundiza el anillo de preparación de prompt de gfx12 (`STRATA_GFX12_RING`:
256 ranuras bajo ~6K, 192 hasta 12K, 96 arriba; antes 96 en todo; upstream reporta
+16 % en 4K). A/B del mismo día (control desactivándolo con `STRATA_GFX12_RING=0`):
**4K 2.322,6 vs 2.098,0 (+10,7 %)**, 16K y 32K
dentro del ruido (±0,2 %); chat 82,2 vs 79,3. Se adoptó. Desde ese día el script de
medida añade el prompt de 32K (`--long`): **3.055,5 tok/s, 10,5 s hasta el primer
token**. Muestras: `benches/0.1.57.x/muestras/engine-0.1.57-ring0` y `engine-0.1.57-anillo`.

## 12-11 — Producción en IQ3_S y el KV en disco que sobrevive a los reinicios

Dos cosas el mismo día. Primero cerré el A/B de modelo (IQ3_S frente a IQ3_XXS):
**chat −5,5 % y agente −5,3 %** a cambio de **+3,2 pp** de tokens conocidos, con el techo
de pérdida fijado en −20 % de antemano → **IQ3_S pasa a producción** (contexto 94.000,
sin visión; IQ3_XXS queda como alternativa para contexto largo). Sus dos primeras ejecuciones
auditadas son las primeras sobre IQ3_S: `benches/0.1.57.x/muestras/cachekv-0.1.57-ctrl-iq3s` y
`cachekv-0.1.57.90-iq3s`.

Segundo: un fork ajeno, **kinoyu-ai/Strata-CacheKV-kinoyu**, añade un nivel de disco al
caché de conversación que **sobrevive al reinicio** del motor. Lo apliqué sobre la
etiqueta v0.2.11 (diff en `patches/era-anterior/CacheKV-fork-kinoyu-sobre-v0.2.11.patch`, autor
original kinoyu-ai) y lo compilé con el script del propio tag → motor propio
**`0.1.57.90`** (~6 min; el binario se declara `0.1.57`, ver §10 de
[LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md)).

Aquí llegó el problema metodológico: **el A/B estándar no ve nada**. Las dos parejas
quedan planas (4K −0,2 %, 16K +0,1 %, chat y agente dentro del rango), porque el parche no
afecta al camino caliente: lo que hace es cobrar el prefill ya pagado. Hubo que inventar un
protocolo (`scripts/0.1.57.x/kv-persist-test.sh`: arrancar → conversación larga → apagado normal →
segundo arranque → el mismo prompt): **0 reused + 29.347 read en 8.662 ms** frente a
**29.340 reused + 7 read en 634 ms → −92,7 %**. En la sesión real más larga que tenía
abierta, `restored 41612 tokens in 191.6 ms` y el primer request en 894 ms. Aprobado con
reserva en la métrica de agente (media −1,44 % / mediana +0,42 %, ambigua) y registrado así.

Dos detalles que vale la pena anotar porque sorprenden: el disco **se autolimita solo**
(techo duro con autoexpulsión + 512 MiB siempre libres, sin política de limpieza nuestra),
y la restauración solo sirve si el prompt **coincide** con lo espejado.

## 13-11 — Confirmación en vivo de los dos niveles (logs de producción, no bench)

Al día siguiente lo probé usándolo de verdad, y quedó la frontera entre capas
(detalle completo con las cifras en §10 de [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md)):

- **Sin reiniciar**, una sesión de 55k con la capa de RAM desalojando fue a prefill frío
  completo (~15,8 s): durante la sesión viva manda la RAM; el disco no la sustituye a
  mitad de sesión (era una espera errónea nuestra, no un fallo del parche).
- **Reiniciando**, el disco devuelve la conversación en cientos de ms y el primer request
  baja de ~17-18 s a **2,3 s** (sesión de ~60k) y a **1,1 s** (misma sesión ya en 64k,
  con el disco lleno y expulsión LRU en curso).
- El techo default de 12.288 MiB (≈12 GiB) **sí se alcanza en uso real** con sesiones de 60k+:
  caben ~8-10 entradas y las expulsiones LRU empezaron ese mismo arranque. Palanca:
  `--conversation-cache-disk-mib 30720` (a 13-11 quedaban 184 GB libres en `/`, ver
  [HARDWARE.md](HARDWARE.md); no urge subirlo).
- Dónde termina el umbral declarado del disco (`minimum 60001 tokens`) no lo aclara el
  log: se ven entradas aparcadas y restauradas por debajo. Lo registré como matiz,
  sin afirmar el mecanismo.

## 13-11 (tarde) — Cerramos el 32K pendiente (banco en frío, `--long`)

Quedaba pendiente la relectura de 32.000 tokens en la config actual: la pareja del 12-11
no usó `--long`. Lanzamos una ejecución suelta en frío con la misma config de producción
(puerto de banco aparte, la producción intacta): **3.161 tok/s y 10,17 s hasta el primer
token** en la mediana, ~3,4 % por encima del 3.055,5 de la era IQ3_XXS. Muestra en
`benches/0.1.57.x/muestras/long-0.1.57.90-iq3s/`.

El matiz, que casi nos pasa desapercibido: en esa ejecución quedaban ~8,8 GiB libres de RAM
al arrancar (en la del 12-11, ~9,8), y el motor adaptó solo el chunk de prompt de 16.384
a 8.192. En ese mismo run el 16K dio 3.220 tok/s, un 6,7 % por debajo del valor publicado.
O sea: el 32K es cota baja, y **la RAM libre al arranque es una variable de la medición**,
no solo del servicio. Antes de comparar dos ejecuciones grandes, hay que mirar el
`server.log` de cada una.

Queda abierta una consecuencia incómoda: el 14-11 por la mañana la producción llevaba ~13
min levantada con 3,3 GiB disponibles, y lo esperable es que el motor también le hubiera
bajado el chunk al arrancar. No puedo confirmarlo (el endpoint no expone ese estado), así
que lo dejé registrado como sospecha. Detalle en [RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md).

## 14-11 — ¿Cuánto cuesta llevar el KV en disco? (chunk 16.384 forzado)

Montamos la pareja que faltaba para medir el precio del CacheKV: brazo con disco idéntico a
la producción contra brazo sin disco (misma config salvo los 3 argumentos de disco), suite
`--long` y `STRATA_GFX12_CHUNK=16` forzado para que ambos brazos corrieran a chunk 16.384.
Resultado: **~1 % en la media del chat** (88,1 vs 89,1; las medianas quedan dentro del
ruido) y **1,4–2,9 % en el agente**; el coste se ve en el log como 79 escrituras de espejo
de 120-140 ms al cerrar respuestas. Decisión: **se mantiene el disco**, con el coste medido
y conocido — es una prima de seguro contra el prefill tras cada reinicio. Muestras:
`benches/0.1.57.x/muestras/cachekv-0.1.57.90-disk-16384-iq3s/` y su control sin disco. Tabla en
[RESULTADOS.md](RESULTADOS-HISTORICO.md).

## 15-11 — Gate del motor 0.1.60: fallado; barrido de `--draft-conf`: se queda 0,7

Instalé el motor 0.1.60 de la release v0.2.14 y corrí su gate contra el control sin
disco del 14-11 (misma config, solo motor nuevo). Falló: agente **+5,28 %** más lento, 16K
**+1,37 %**, 32K **+9,36 %** en decodificación (chat +0,78 %, dentro del gate de ±1,5).
Cerrado como *instalar sin usar*: producción intacta en 0.1.57.90. Muestra:
`benches/0.1.57.x/muestras/engine-0.1.60-iq3s/`.

La misma noche, barrido del umbral de aceptación de borradores: 0,55 → chat **+1,85 %** más
lento (68,3 % de borradores aceptados); 0,85 → **+3,01 %** más lento pese a 87,8 %. Los dos
peores que el 0,7 de siempre. Una pareja previa de 23:13/23:20 quedó inválida: el motor
bajó el chunk a 8.192 porque la ventana de producción ocupaba RAM — regla que quedó: **cerrar
la ventana de producción antes de cada bench**. Muestras: `dconf055-0.1.57.90-iq3s/` y
`dconf085-0.1.57.90-iq3s/`.

## 16-11 — Vocabulario de borradores nuevo (es-modern) y el lever `SPEC_ADAPT`, cerrado

Sustituimos el vocabulario de borradores del drafter por `data/draft_vocab_es-modern.bin`
(47.047 ids, ver [data/README.md](data/README.md)). Medido el 16-11 (run2, chunk 16.384):
borradores aceptados **+1,7 puntos** (79,1 %), pero chat −1,7 % y agente −2,6…−7,2 % frente
al control del 14-11. Todos los brazos del día comparten el vocab nuevo y el control es de
otro día: **la atribución no es separable**; se adopta con la duda declarada. Control vigente
desde entonces: `2026-11-16-1502-ctrl-nuevo-vocab-chunk16384-iq3-s`. Muestra:
`benches/0.1.57.x/muestras/vocab-es-nuevo-0.1.57.90-iq3s/`.

`STRATA_SPEC_ADAPT_EVERY`/`_WARM` (adaptación del borrador en vivo): dos parejas
independientes el mismo día dieron signos invertidos entre pasadas — firma de ruido. Lever
cerrado. Muestra: `benches/0.1.57.x/muestras/specadapt-0.1.57.90-iq3s/`.

Y otra lección de RAM: la pareja de las 14:37/14:48 no alcanzó chunk 16.384 pese a la ventana
cerrada (quedaban ~57,8 GiB disponibles y al guard le faltaban ~2,7 GiB; el motor bajó solo a
8.192). Re-lancé a las 15:02/15:12 con la máquina más limpia y ahí sí audité 16.384.
Las muestras publicadas son las de la re-lanzada.

Desde la v0.2.15, además, el servidor oficial **retiró la elección automática de DFlash2 en
gfx1201**: nuestras configs de [configs/](configs/) declaran `"drafting": "dflash2"`
explícitamente. El servidor y los docs del clon son ya espejo de v0.2.15; el motor en marcha
sigue siendo el 0.1.57.90 parcheado.

## Lección de fondo (octubre y principios de noviembre)

**Casi todo lo que prometía era ruido, y lo que funcionó son diez cosas concretas y
medidas**: la tabla C2, el subset español, la reserva/flags de la config final, el
protocolo de medición en sí, el runtime ROCm propio, GDN gfx12, el drafter DFlash2, el
anillo de prompt más profundo, el KV en disco persistente y el vocabulario de borradores en
español moderno (este último con atribución incompleta, declarada). Y una advertencia que aprendí
sobre la marcha: una mejora real puede ser **invisible para el bench estándar**; si el
cambio actúa sobre el arranque y no sobre el camino caliente, hay que medirlo con un
protocolo propio.
