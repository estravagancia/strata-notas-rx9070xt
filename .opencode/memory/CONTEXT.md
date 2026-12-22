# CONTEXT — workspace de notas rx9070xt

Repo público de notas en español sobre montar Strata en una RX 9070 XT (Linux). No es un fork ni un parche oficial: documenta lo que funcionó y lo que no en esta caja.

## Qué es este workspace
- Propósito: **comunicación/difusión**. Publicar lo ya medido en `~/Strata`; aquí NO se re-mede.
- Remoto: GitHub `estravagancia/strata-notas-rx9070xt`, rama `master`. Empujar solo con orden expresa.
- La memoria del workspace (`.opencode/`) está excluida del git vía `.git/info/exclude`: NUNCA se commitea al remoto.
- Alcance: este workspace es aparte de `~/Strata` (cuya tarea es evaluar mejoras upstream aplicables a la caja). Su gestión no se vuelca en la memoria de ~/Strata; allí solo queda un vínculo de sync.

## Estado del repo (2026-12-22, tras la segunda pasada del 22-12: referencia ref872 + sync de las tres entradas de la mañana)
- HEAD local = **`b74c225`** = `origin/master` (empujado el 22-12 con orden expresa del usuario; verificado
  con `git status -sb` sin ahead/behind). Cadena del 22-12: `336e789` **referencia de la era con la
  configuración actual** (muestra `benches/0.1.87/2026-12-22-ref872-iq3-s/`, tablas nuevas en README y
  RESULTADOS, HISTORIA al día, corrección del método temperature 0) → `b74c225` memoria (trampa del
  helper de credenciales: hay que vaciar los heredados con `-c credential.helper=` antes del de gh; el
  store devolvía la cuenta equivocada y daba 403). Excepción a la regla de no commitear la memoria:
  `changelog.md` ya estaba versionado a la fuerza en el índice (via `.git/info/exclude` + `git add -f`);
  el resto de `.opencode/` sigue fuera del git.
- **Puntero de sync (22-12, segunda pasada)**: traducido el changelog de la fuente (`~/Strata-upstream`)
  hasta su entrada `2026-12-22 (noche-4)` y las tres anteriores del mismo día que habían quedado fuera
  (`2026-12-22` upstream-check, `noche-2` dvocab, `noche-3` Muse), todas portadas. Tip de
  `local/up14-rebase-0236` traducido: **`657dd036e`** (memoria del 22-12). Próxima sync: desde la entrada
  posterior a la de cierre del 22-12.
- **Sonda hecha al revisar el puntero (22-12) — la ficha de ref872 no desmiente nada**: su
  `meta.txt:6` cita la rama en `d0f6dbca8`, que es el **stamp `0.1.87.1`** (20-12 22:18), y el campo
  «promo stamp 0.1.87.2 HEAD `ff7e150f`» es texto de la herramienta de banco, no una comprobación.
  Aun así el motor ejecutado sí fue `0.1.87.2`: su `meta.txt:4` apunta al exe instalado
  (`~/.local/share/strata/components/engine/0.1.87.2-linux-x86_64-hip-local/strata`) y la auditoría lo
  confirma (`engine=0.1.87.2-…`). La cadena es coherente: el stamp `52ff5940d` solo toca
  `engine/CMakeLists.txt` (1 línea) y `git rev-list --count 52ff5940d..657dd036e -- engine/ terminal/`
  = **0**, así que el árbol construido es idéntico salvo el número de versión. Las menciones a `.87.2`
  quedan bien; no se cambió ninguna cifra.

## Estado del repo (2026-12-21, tras la sync de la era .36, su doble revisión, la nota de cierre, la segunda corrección de las cifras y la corrección del inventario de modelos)
- HEAD local = **`38d0440`** = `origin/master` (empujado el 21-12 con orden expresa del usuario; verificado
  con `git ls-remote origin master` → `38d04404…` y `git status -sb` sin ahead/behind; `git status
  --porcelain` vacío). El pendiente de push queda **cerrado**. Cadena del 21-12:
  `669e66c` artefactos de la era .36 (parches, `configs/0.1.87.2/`, `benches/0.1.87/`, índices +
  5 enlaces rotos arreglados) → `1823f3c` textos al día → `96863a7` congruencia de la segunda revisión
  + versión actual → `944d1f5` `MEDIR-SIN-BANCO.md` → `605d1ee` su enganche en la portada → `b2c3ed2`
  **nota de cierre del 21-12 + corrección de acotación por sesión** → `7f377b5` herramienta
  `tools/audit-texto.py` → `a873441` **segunda corrección: un `engine started` acota un proceso, no una
  conversación** → `38d0440` **corrección del inventario de modelos** (CREDITOS + HARDWARE). Los dos pushes del
  21-12 usaron la vía de credenciales de un solo uso (`gh auth git-credential`).
- **Inventario de modelos en la caja (corregido el 21-12 por aviso del usuario)**: son **dos** — **IQ3_S** en
  producción y **Qwen4-35B-A3B UD-Q8_K_XL** como familia alternativa. **IQ3_XXS ya no está**: fue la producción
  del 20-10 al 12-11 y sirvió de brazo de control en octubre-noviembre; la sonda del 21-12 es
  `find ~ -xdev -iname '*iq3_xxs*.gguf'` → sin coincidencias y `ls ~/Strata-data/models/` → solo `IQ3_S/` y
  `Qwen4-35B-A3B-UD-Q8_K_XL/`. Las menciones a IQ3_XXS en PASOS, `configs/README.md` y la portada HISTÓRICA del
  16-11 son **bloques fechados** y se conservan. Regla: un `.gguf` que desaparece invalida cualquier «queda como
  alternativa» anterior → changelog.md (2026-12-21 VIII y IX)
- **Dos correcciones propias publicadas el mismo día (leer antes de citar cifras observacionales del 21-12)**.
  Primera (commit `b2c3ed2`): la entrada que escribí por la mañana salía de `grep`/`tail -n +N` sobre el log
  **sin emparejar con `engine started`** y mezclaba tres ejecuciones. Segunda (commit `a873441`, al cerrarse el
  proceso): **una línea de `engine started` acota un proceso, no una conversación**, y un contador de proceso
  vivo es una instantánea. Estado actual de las cifras, todas re-medidas en ese turno:
  **20-12 01:38:46** (líneas 44324..47122) = 227.876 tokens / **309 rechazos** / curva 1.139→4.060 MiB;
  **21-12 18:49:51** (76397..78034) = ahí estaba el `need 3061 MiB`, **30 rechazos**, máximo 192.190;
  **21-12 20:32:19** (79919..86562, cerrada con su banner `(exit)`) = máximo **222.943** con **294 rechazos**
  y curva 1.556→3.988 MiB; la conversación de 222.943 se abrió a las **21:14:40** (cruce `reused` ↔
  `cache.read` de `opencode.db`). Los extremos «11.314 → 903 MiB» que cité del 20-12 son del proceso de las
  **09:15:55**. La pendiente de la guarda, re-medida en tramos comparables (140k–210k tokens): **15.279 y
  15.268 bytes/token**, 0,07 % de diferencia (sustituye a «~14,2 y ~15,1 KB/token», que cruzaba fronteras de
  proceso). Corregidos RESULTADOS, LO-QUE-NO-FUNCIONO, HISTORIA, HARDWARE y MEDIR-SIN-BANCO.
- **Memoria compactada el 21-12** (entrada VI del changelog activo): el histórico está **verbatim** en
  `archive/2026-11.md` (05→20-11) y `archive/2026-12.md` (15→20-12). Cualquier puntero tipo «changelog.md
  (2026-11-xx)» o «(2026-12-15…20)» se busca ahí, no en `changelog.md`, que solo tiene la jornada en curso.
  Nada se borró ni se reescribió (verificado: 25 entradas antes = 25 después, `diff` sin diferencias).
- **Auditor del texto propio (herramienta publicada, commit `7f377b5`)**: `tools/audit-texto.py`, dos pasadas
  — ideogramas por **nombre** Unicode (`grep -P '\p{Han}'` cuenta una tilde como Han en esta máquina y no
  sirve ni para afirmar ni para negar) y `--tildes` para la tilde caída. Paso del protocolo de la skill
  `calidad-texto`: **auditar en disco los ficheros que tocó una sesión corrupta**, porque la sesión muere y
  sus ficheros siguen en las siguientes. Estado: 0 líneas con ideogramas y 0 sospechas de tilde caída.
- **La era actual sigue extendida (decisión 15-12, ampliada 18-12, 19-12, 20-12 y 21-12)**: línea del
  clon v0.2.16→**v0.2.36**, motores `0.1.62.9x`→**`0.1.87.2`**. `CAMBIO-DE-ERA.md` lleva **cinco
  addenda fechados** (quinto = 21-12: v0.2.36 sin un solo conflicto, A/B del knob externo, readgate
  archivada, arreglo del índice del espejo, techo 262.144 y su pressure de RAM). **Base siguiente ya
  existe y está sin decidir**: `v0.2.36.1` (motor 0.1.88) no es ancestro de nuestra rama y `v0.2.37`
  (motor **0.1.89**, 21-12 17:24) contiene a `.36.1`; 11 commits sobre nuestra base — sondeado con
  `ls-remote`/`log`/`merge-base`, documentado en PASOS y en el quinto addendum como sondeado, no adoptado.
- **Producción documentada (desde 21-12)**: **`0.1.87.2`** = tag v0.2.36 + nuestra serie re-plantada
  (journal KV F1–F6 + escritor asíncrono + mmB + stamp/guards + **nuestro arreglo del índice del
  espejo**, A15). Brazo en uso: **`strata-iq3_s-vision-up-spec5kv16`** con **`--max-context 262.144`**,
  `STRATA_ROUTE_TAIL_SKIP=7` (A14: chat **+19,45 %**, agente +14,75 %, con gate de calidad top-1
  90,05 % / KL 0,081 / PPL 4,086 vs 4,135) y `--conversation-cache-min-free-mib 128` (flag del port
  de **Vop3p**; lo nuestro fue el valor). Configs en `configs/0.1.87.2/`; muestras en
  `benches/0.1.87/`. Vueltas atrás instaladas: `0.1.87.1`, `0.1.85.1`, `0.1.84.1`, `0.1.83.1`.
- **Contador publicado verificado con sonda (21-12)**: la unidad de recuento del repo es el **brazo-run
  publicado** (carpetas con `run1`), no la serie: 5+10+9+2+2 = **28 de la era actual** y 19 de la
  anterior (el A/B `.85` y las muestras NO publicadas no cuentan; declarado en sus addenda).
- **Atribuciones fijadas el 21-12 (estaban borrosas o mal dichas)**: readgate **y** el flag
  `--conversation-cache-min-free-mib` = fork **Vop3p/Strata** rama `prod/q4dec-readpool` (sonda
  `gh api …/branches`); knob `STRATA_ROUTE_TAIL_SKIP` = opción del propio motor, pista y valor 7 del
  fork **pemwong/2080ti-strata-swift** (que matiza su propia cifra); receta `spec5kv16` =
  **simplexai-labs/PolyStrata**; **NemoChonk vino con el propio motor** (modelo de Mistral, pack de
  `strata-engine`) y su cifra 58-67 tok/s/RTX 3090 es de su documentación — re-consultada el 21-12, la
  ficha de hoy publica otras tablas (64-77 Ultra / 78-90 Compact), declarado en el texto. Todo en
  `CREDITOS.md`.
- **Trampa de fuente registrada**: la documentación externa puede cambiar debajo de una cifra ya
  citada. Antes de publicar una cifra ajena, re-fetch y declarar la divergencia (paso exacto en
  `SESSION.md` 21-12).
- Estado anterior (20-12, tras la revisión «revisa todo»): HEAD = `origin/master` = **`67651ea`**
  (cadena `1cdd3ca` → `4aa3427` medida observacional → `6ba58c1` docs era .35 → `8a86515` capturas →
  `e749c29` fixes de revisión → `c582bb6` enlaces → `3d0c10e` errata → `22c4d75` recalcar lección →
  `897f76f` congruencia de cifra → `67651ea` jerarquía HISTORIA), empujado y verificado con `ls-remote`.
- **Aviso sobre `img/`**: las capturas del dashboard muestran en su título `192.168.0.35:8080` (IP de la
  caja visible en la imagen, no saneable sin recortar) y texto de la conversación del autor; decisión de
  publicación pendiente del usuario.
- Trampa de push registrada 18-12: `credential.helper=store` tiene credenciales HTTPS de otra cuenta → 403;
  funcionó un solo uso con `git -c credential.helper= -c credential.helper="!gh auth git-credential" push`
  (`gh` autenticado como `estravagancia`). No se tocó la config global.
- Forma pública: textos en dos bloques + `CAMBIO-DE-ERA.md` (con addenda fechados). Artefactos por era:
  `configs/0.1.57.90/`, `configs/0.1.62.91/`, `configs/0.1.80.1/`, `configs/0.1.83.1/`,
  `configs/0.1.84.1/`, `configs/0.1.85.1/`, **`configs/0.1.87.2/` (nuevo el 21-12; sus launchers
  `run-*.sh` viven aquí, no hay `scripts/0.1.87.x/`)**; `scripts/0.1.57.x/`, `scripts/0.1.62.9x/`,
  `scripts/0.1.80.x/`, `scripts/0.1.83.x/`, `scripts/0.1.84.x/`; `patches/era-anterior/` +
  `patches/era-actual/` (5 parches v0.2.16 + `0006`–`0009` sobre v0.2.31 + `0010-guardas` + journal
  viejos + diffs acumulados sobre v0.2.33, v0.2.34 y v0.2.35 + cadena `journal-kv-0234/` + **para
  `.36`: `series-{engine,serve}-v0.2.36.patch`**, verificados aplicando limpios sobre un árbol
  desechable del tag); `benches/0.1.57.x/muestras/` (19), `benches/0.1.62.9x/muestras/` (5 series
  19-11), `benches/0.1.65-0.1.80/` (10 series), `benches/0.1.81-0.1.83/` (9 brazo-runs 15-18/12),
  `benches/0.1.84/` (2 brazo-runs `.841` vs `.832`), **`benches/0.1.87/` (pareja tail-skip con su
  auditoría y `calidad/`, la serie de sondas de copia larga con payloads versionados, y la pasada de
  referencia del 22-12 con la configuración actual sin visión/cvec)**. Cada carpeta
  con su README índice. **Además**: `img/` (5 capturas del panel de recursos del 20-12) y
  `skills/bench-limpio.md` (protocolo de bench sin contaminación, publicable como skill).
- **Etiqueta «configuración de validación»** (pack antiguo + temp 0): sigue vigente para las series del
  tramo 22-11→14-12 y las del 15-18/12, **pero NO** para la pareja del 18-12 (`.841` vs `.832`) ni para
  la del 21-12 (tail-skip): ambas usaron argumentos y entorno del engine del brazo de producción —la del
  21-12 era la ejecución auditada más cercana a la producción publicada, aunque sigue sin visión ni lector
  de imágenes del servidor y su muestreo es el de la herramienta de banco (verificado campo a campo con
  un script de diff sobre sus `strata-bench.json`: solo difieren `--max-context`, el perfil de expertos,
  el `kv-disk` y el flag del knob). **Actualizado 22-12: ya existe la pasada de referencia con la
  configuración actual completa menos visión/cvec** (`0.1.87.2`, drafter MTP vigente, todos los knobs;
  muestra en `benches/0.1.87/2026-12-22-ref872-iq3-s/`): chat 88,56 / agente 86,56 / prefill
  2.372-3.322-3.302 a chunk 16.384. El README lleva esa tabla desde el 22-12 y la del 14-12 quedó como
  instantánea histórica. **Corrección de método (hallada al hacer la referencia):** el campo
  `temperature: 0.7` de los configs de brazo es decorativo — `strata_bench.py` fija temperature 0 en
  cada request; todas las tablas del repo miden a temp 0. Las notas «muestreo temperature 0,7» de
  PASOS/RESULTADOS se corrigieron el mismo día. Auditoría con visión y lector de imágenes sigue pendiente.
- **Lo que NO es una serie publicada**: el A/B de cierre de la era `.35` y el de `.36` (no se corrió;
  la regla del espacio es hacerlo solo si el usuario lo pide). La medida de los 214.012 tokens y la curva
  de la guarda de RAM del 21-12 son **observacionales** (registro del brazo), no banco.
- **Ya NO existen**: `HISTORIA.html`, `LA-ANALOGIA-CON-LAS-PERSONAS.md`, `outbox/`, `blog/`, `AGENT.md`,
  `AGENDA.md`, `ROADMAP.md`, ni las rutas planas viejas (`benches/muestras/`, `configs/strata-*.json`…).
- Laguna abierta: notas de release upstream solo hasta v0.2.7; el tramo v0.2.8→v0.2.16 no se reconstruyó.
- `.vscode/mcp.json` (fichero local del editor, fuera de los textos publicados) contiene la IP LAN: no
  forma parte del saneado de los documentos.
- **Instantáneas de estado anteriores** (se conservan fechadas en el changelog, no duplicar aquí):
  20-12 → `67651ea` (revisión «revisa todo»: vocabulario, IP, índices, puntero, `img/` renombrado y
  enlazado, congruencia de cifras, jerarquía HISTORIA; detalle en changelog 2026-12-20 V-IX); 18-12
  noche → era `.34` (changelog 2026-12-18 IV); 15-12 → tramo 22-11→14-12 publicado (changelog
  2026-12-15). Regla de no-comparar-eras intacta; dentro de la era, mismo chunk y misma suite.

## Vocabulario del workspace
- La palabra es **ejecución** (plural: ejecuciones); nunca «corrida», ni en textos ni en esta memoria. Sustitución ya aplicada por el usuario en el repo público (commit `cdfc7a0`).

## Archivos del repo
| archivo | contenido |
|---|---|
| `README.md` | portada en dos bloques: producción actual (`0.1.87.2`, A/B del knob externo +19,45 % y medida observacional del 20-12) y bloque «Estado actual (21-12-2026)»; las instantáneas de estado anteriores quedan fechadas |
| `CAMBIO-DE-ERA.md` | fichero puente de las dos eras: por qué del corte, recetas .90/.91, 5 parches, herencia vs cambios de uso, mapa de carpetas + **cinco addenda fechados** (22-11→14-12; 18-12 .32/.33; 18-12 noche v0.2.34/P14/ADR-U12; 19-20/12 v0.2.35: ventana K/V elástica, spec5kv16, medida observacional; 21-12 v0.2.36: rebase sin conflictos, A/B del knob externo, readgate archivada, arreglo del índice del espejo, techo 262.144 y su presión de RAM, y la base siguiente `v0.2.37`/motor 0.1.89 sondeada y sin decidir) |
| `HARDWARE.md` | la caja (RX 9070 XT gfx1200/gfx1201, Ryzen 7 9800X3D, 64 GB) + dos avisos materiales (21-12): el bundle ROCm `10.3.0a20261030` no está en ningún índice público ni en el guion de respaldo → la receta no es reproducible desde fuera; y **el límite de esta caja es la RAM, no la VRAM** (curva de la guarda ~15,5 KB/token) |
| `PASOS.md` | cómo repetirlo, paso a paso (era actual arriba + histórico; entradas del tramo 15-18/12, 18-12 noche, 19-12, 20-12, 20-12 noche y 21-12 incluidas, con las recetas de un fallo propio y sus trampas de build) |
| `RESULTADOS.md` | cifras medidas con fecha y versión (bloque era actual: serie 19-11 + sección 22-11→14-12 con 6 parejas A/B + par async + «Series 15-12 → 18-12» + «Cierre de era `.841` vs `.832`» + «Medida observacional de producción: 227.000 tokens» (20-12, con las capturas de `img/`) + **«Series 21-12»** (tail-skip con su gate de calidad, control de copias largas, readgate archivada, arreglo del índice del espejo, NemoChonk, escalera de techos y las curvas medidas de la guarda de RAM, acotadas por sesión + la **nota de cierre**
con la sesión viva del asistente en 222.943 tokens sin errores); luego HISTÓRICO) |
| `LO-QUE-FUNCIONO.md` / `LO-QUE-NO-FUNCIONO.md` | inventario de aciertos y descartes (A1–**A15** actuales arriba + histórico; A10 mmB, A11 journal KV, A12 Qwen4+DFlash2 w4, A13 ventana K/V elástica + techo alto, **A14 knob externo medido con gate de calidad**, **A15 defecto propio encontrado usándolo y cerrado**; descartes del tramo + #879 + ADR-U12 + readgate archivada + copias largas exoneradas + NemoChonk + agotamiento de RAM + byte-code corrupto) |
| `LO-PROPIO.md` | la frontera entre lo propio y la idea general (21-12): la economía «pagar por uso» es externa (paginación SO 1962; K/V paginado vLLM SOSP'23 con pool fijo y techo sin coste; SGLang HiCache, MLX step-grow, LMCache); lo propio acotado = la realización en la línea llama.cpp de slots estáticos (kv-grow/VMM, ciclo medido 19-12), la lección medida del techo (20-12) y la capa kv-disk/journal que la hace asequible; genealogía honesta (flag zombi → «¿sobrante o intención?» → experimento 19-12 → el usuario escala y sube 236k); corrección declarada de «nadie lo hace» → «en nuestra línea arquitectónica, con patrón de búsqueda explícito»; apartado «Qué nos diferencia de lo visto fuera, y cuándo importa» (perímetro hardware: modelo no-residente vs pool de servidor; single-user vs multi-request; nuestras medidas con especulación activa como condición declarada; índice argv = debilidad estructural; tabla de cuándo gana cada vía) + **«El filtro en acción: dos ideas externas, un sí y un no»** (aceptar el knob externo con measurements y archivar la guarda ajena; sonadas de PRs de fuera con `gh api`) |
| `MEDIR-SIN-BANCO.md` | **nuevo el 21-12**: cómo se lee el registro de producción — siete lecturas con los mandos exactos (versión en marcha, escalera de techos, máximo vivo por sesión emparejando con `engine started`, coste en frío, rechazos de la guarda y su curva, restauraciones, `oom_kill`) y tres avisos (un log contiene muchas jornadas —incluye el incidente real del 21-12 con sus cifras corregidas—;
el panel no es la vara del banner; los contadores acumulativos no comparan), y el mando de conteo/curva
acotado por línea de `engine started`. Es la parte práctica de la política de cifras |
| `CREDITOS.md` | agradecimientos y licencia, con las atribuciones completas: bsorensen110 (IL-mmvq), kinoyu-ai (CacheKV), AlligatorDan (guardas de bucle), **Vop3p/Strata rama `prod/q4dec-readpool` (readgate y el flag `--conversation-cache-min-free-mib`; lo nuestro fue el valor)**, **simplexai-labs/PolyStrata (receta `spec5kv16`)**, **pemwong/2080ti-strata-swift (pista y valor 7 del knob `STRATA_ROUTE_TAIL_SKIP`, que es opción del propio motor)**, **NemoChonk: Mistral el modelo y `strata-engine` el pack (vino con el motor; su ficha cambió desde que citamos 58-67 tok/s)**, PRs de llama.cpp/ik_llama.cpp y los antecedentes de LO-PROPIO con enlaces; journal KV y arreglo del índice del espejo declarados trabajo propio |
| `HISTORIA.md` | crónica divulgativa; capítulos por tramo hasta **«21 de diciembre: un arreglo propio, un regalo ajeno y la factura de la RAM»** + tabla «Qué se logró» en **6 columnas** (ancla 23-10, era anterior, `.84.1`, banco del 21-12 con la receta de producción, y uso real del 20-12) con su nota de no-comparabilidad |
| `benches/` `configs/` `data/` `patches/` `scripts/` | material de apoyo, en subcarpetas por era (ver CONTEXT arriba) |
| `tools/audit-texto.py` | auditor del texto generado en el repo: ideogramas por nombre Unicode + `--tildes` (tilde caída). Salida esperada: 0 y 0. Usado al cerrar cualquier sesión sospechosa de corrupción |
| `img/` | 5 capturas del panel de recursos del 20-12 (02:01–02:02) durante la sesión medida con techo 236.000: Procesador, Memoria, GPU en dos momentos y unidad de disco de 1 TB; enlazadas en RESULTADOS; sus títulos muestran la IP LAN (ver aviso arriba) |
| `skills/bench-limpio.md` | protocolo de bench sin contaminación publicado como skill instalable |

## Regla de cifras (hardening editorial)
- Solo números medidos en esta caja, con fecha y versión del engine que los produjo.
- Distinguir cifras auditadas (mediana del bench) de estimaciones de uso real.
- Donde no hay medida, decirlo explícitamente. Sin claims sin medición.
- **Toda cifra de un log va acotada a su ejecución** (21-12, tras publicar y corregir dos veces una cifra
  mezclada): cualquier máximo o contador salido de un `<brazo>.log` se obtiene desde la línea de su
  `engine started` (`grep -n` para localizarla) **hasta su banner de salida `(exit)`**, con
  `sed -n 'INICIO,FINp'` — `tail -n +N` sin cerrar deja dentro las siguientes jornadas. Reglas que salieron
  de los dos incidentes del 21-12:
  - Un `grep`/`tail` sin acotar suma jornadas distintas del mismo fichero (así salió la curva falsa).
  - **`engine started` acota un proceso, no una conversación**: si el texto atribuye una cifra a «la sesión
    abierta a las HH:MM», hay que nombrar la conversación cruzando el `reused` del log con `cache.read` de
    `~/.local/share/opencode/opencode.db` (`?mode=ro`, tabla `session_message`).
  - Un contador de proceso **vivo** sube mientras se escribe (191 → 230 → 294): o se espera al cierre o se
    publica como instantánea con su hora. Una nota de estado sobre una sesión viva se re-sondea en el turno.
  - `sort -n` sobre los pares de la curva ordena **por tamaño, no por reloj**; si se cuenta un orden de
    eventos, no se usa `sort`.
  - Las líneas que suman «desde el inicio del proceso» (p. ej. los expertos omitidos del knob de ruteo) dan el
    orden de magnitud de un mecanismo, **no sirven para comparar entre ejecuciones**.
  - Las pendientes se miden en **tramos comparables dentro de la misma ventana**; un tramo que cruza la
    frontera de un proceso da otra cifra (así salieron los ~14,2/~15,1 que luego fueron 15.279/15.268).
- **No publicar el endpoint de conexión de la caja** (IP LAN tipo `192.168.x.x` ni puerto tipo `8081`)
  en los textos narrativos: basta «servido en la red local». **Criterio del 18-12, aplicado a TODO el repo**:
  la IP LAN se sustituye por `127.0.0.1` también en los artefactos publicados (logs crudos, configs, brazos
  de bench, scripts y `.patch`), y los READMEs no nombran el valor sustituido. En los `.patch` solo se toca
  la línea añadida (`+`), que no interviene en el emparejamiento de contexto: verificado con una sonda
  propia (18-12) — un parche con la línea `+` modificada sigue aplicando con `git apply --check` sobre el
  árbol limpio. El **historial git conserva los valores originales** (no se reescribe); en los ficheros de
  texto narrativos las citas verbatim de logs viejos no se alteran.

## Fuente de datos
`~/Strata/bench/results/` (serie del dashboard, era anterior), `~/Strata-upstream/bench/results/` (era
actual; las 5 series del 19-11, las 10 series del tramo 22-11→14-12, la pareja del 18-12
`2026-12-18-p14-841-vs-832-iq3-s/` y el A/B del 19-12 `.85.1` vs `.84.1` (muestras NO publicadas),
con sus brazos `bench/bench-iq3_s*.json`), configs repuntadas, logs de sesiones y el log de producción
`~/Strata-upstream/strata-iq3_s-vision-up.log` (fuente de las medidas observacionales del 20 y 21-12; se
acota por líneas de `engine started` → `(exit)`, ver «Regla de cifras»; sus números de línea son válidos
mientras el fichero no ruede: el brazo lo relanza el usuario y el log **crece**, no se reescribe). Para poner
nombre a una conversación: `~/.local/share/opencode/opencode.db` en `file:…?mode=ro` (tablas `session_v2` y
`session_message`). Herramientas: `bench/run-bench.sh`, `bench/log-sessions.py`,
`make-strata-dashboard.py`, `bench/audit-bench.py` y, para el texto, `tools/audit-texto.py` de este repo.
Memorias fuente de la era actual: `.opencode/memory/`
de `~/Strata-upstream` (ADR-U01/U02 y del tramo: ADR-U06…U12, P7–P14 y la era .35, archive/2026-12*.md
y su changelog) y changelog de `~/Strata` (T28j, T33/ADR-047, ADR-046/048).
