# Changelog — append-only (workspace de notas rx9070xt)

Actividad de la jornada en curso (2026-12-21). Histórico compactado, verbatim y sin resumir:
`archive/2026-11.md` (5 de noviembre → 20 de noviembre) y `archive/2026-12.md` (15 → 20 de diciembre).
Regla del archivo: append-only en la sesión; al pasar de ~500 líneas se vuelca el mes cerrado a
`archive/AAAA-MM.md` y se indexa en `contexto-index.md`. Nunca se borra ni se reescribe un histórico.

## 2026-12-21 — documento `LO-PROPIO.md`: la frontera entre lo propio y la idea general

- Por orden del usuario, a partir de su análisis «what is actually our own» + el despiece
  pieza4 de `~/Strata-upstream` (21-12): creado `LO-PROPIO.md` — respuesta corta (la economía
  «pagar por uso» es externa: paginación SO 1962 citada por el propio paper de PagedAttention,
  SOSP'23 arXiv 2309.06180 cuya fecha verifiqué con websearch propia; vLLM pool fijo + techo
  como frontera de config; SGLang HiCache; MLX step-grow; LMCache); lo propio acotado (realizarla
  en la línea llama.cpp de slots estáticos con el ciclo medido 19-12; la lección medida del techo
  20-12; la capa kv-disk/journal); apartado «Qué nos diferencia de lo visto fuera, y cuándo
  importa» (perímetro hardware: modelo no-residente en VRAM vs pool de servidor, mitad de swaps
  medido; single-user vs políticas multi-request; nuestras medidas todas con especulación activa
  como condición declarada; índice argv vs contenido = debilidad estructural y idea nº1; tabla
  «cuándo gana cada vía»); genealogía honesta (flag zombi → «¿sobrante o intención?» →
  experimento → el usuario escala y sube 236k; despiece posterior, no inspiración); corrección
  declarada de «nadie lo hace». Cita AMPERE va verbatim en inglés (traducirla rompió una frase
  al corregirla; detectado al releer con grep). Enganches: README punto 5 de «Por dónde empezar»,
  A13 con puntero, tabla de CONTEXT. **Publicado**: commit `879eb00`, empujado con orden
  («commit y push»), verificado `ls-remote` = `879eb00`, `status -sb` sin adelantados.


## 2026-12-21 (II) — sync de la era v0.2.36 / motor `0.1.87.2` + skill `sync-notas-strata` + revisión de créditos
- **Encargo**: trasladar a las notas lo hecho el 20-21/12 en `~/Strata-upstream`, creando antes la skill
  reutilizable `~/.opencode/skills/sync-notas-strata/SKILL.md` (solo invocable, sin copia publicable, por
  decisión del usuario). Encargo completo en `SESSION.md` (21-12).
- **Artefactos nuevos**: `patches/era-actual/series-{engine,serve}-v0.2.36.patch` (IP saneada solo en las
  líneas `+`; verificados aplicando limpios sobre un worktree desechable del tag), `configs/0.1.87.2/`
  (3 configs + 3 launchers + README con difusiones campo a campo vs `0.1.85.1/`) y `benches/0.1.87/`
  (pareja tail-skip con `audit-tailskip.txt` y `calidad/`, y la serie de sondas de copia larga con
  payloads versionados). Commits locales `669e66c` (artefactos) → `1823f3c` (textos) → `96863a7`
  (congruencia + versión actual) → `944d1f5` (**documento nuevo `MEDIR-SIN-BANCO.md`**) → `605d1ee` (engancharlo al índice de la portada). **Sin push** (no lo pidió el usuario; `git status -sb` = adelante 3).
- **Cifras publicadas con verificación propia**: A/B del knob externo **chat +19,45 %, agente +14,75 %**
  (mediana de turnos +14,03 %), decode 4K +7,68 % / 16K +6,04 %, sin empeoramiento de prefill ni TTFT;
  gate de calidad top-1 90,05 %, KL 0,081 (p99 1,055), PPL 4,086 vs 4,135. Arreglo propio del índice del
  espejo: de **102 fallos a 0**, `committed 149675`. Readgate **archivada** (solo saltaría con >2,3 GiB;
  las nuestras ~1,85 GB). NemoChonk **2,7 tok/s**. Gates `.36`: 5 fallos conocidos **por nombre** sobre
  439 y py-serve 3.199/0/39.
- **Medidas observacionales del 21-12** (registro del brazo, no banco): la sesión del asistente llegó a
  **214.012 tokens vivos** y acumuló **176 rechazos** de captura; la curva de la guarda es
  **3.061 MiB para 159.541 tokens → 3.684 MiB para 202.323** (~15,5 KB/token). Restauraciones grandes del
  día: 188.861 tokens/171 ms (sesión de las 10:46, **lanzada por el usuario al compactar** — él lo
  confirmó) y 163.882/144 ms tras el relanzamiento de las 20:32.
- **Atribuciones corregidas / fijadas** (iban borrosas o mal dichas): readgate y el flag
  `--conversation-cache-min-free-mib` = **Vop3p/Strata**, rama `prod/q4dec-readpool` (sonda `gh api
  …/branches`: `prod/q4dec*`); lo nuestro fue bajar el suelo 2.560 → 1.024 → 128 MiB. El knob
  `STRATA_ROUTE_TAIL_SKIP` es del propio motor; la pista y el 7 son de **pemwong/2080ti-strata-swift**,
  que matiza su propia cifra («not separable»). Receta `spec5kv16` = **simplexai-labs/PolyStrata**.
  **NemoChonk vino con el propio motor**: Mistral el modelo, `strata-engine` el pack; la cifra
  58-67 tok/s/RTX 3090 es de su documentación y **su ficha de hoy publica otras tablas** (64-77 Ultra,
  78-90 Compact) — re-fetch del 21-12 y divergencia declarada en RESULTADOS/LO-QUE-NO-FUNCIONO/CAMBIO.
  Añadidos los PRs de fuera (llama.cpp #33562/#35301, ik_llama.cpp #3215) y los antecedentes de
  LO-PROPIO con sus enlaces. Todo en `CREDITOS.md`.
- **Documentos nuevos**: `MEDIR-SIN-BANCO.md` (cómo se lee el registro de producción: siete lecturas con
  los mandos exactos y tres avisos — un log contiene muchas jornadas, el panel no es la vara del banner,
  los contadores acumulativos no son comparables). LO-PROPIO ganó el apartado «El filtro en acción: dos
  ideas externas, un sí y un no» + sondas de PRs. HARDWARE ganó dos avisos materiales (el bundle ROCm
  `10.3.0a20261030` no está en ningún índice público y no está en el guion de respaldo; **el límite de la
  caja es la RAM, no la VRAM**) y corrigió la cifra de `MemTotal` (62,4 GiB a 21-12).
- **Versión actual, sondeada y publicada como «sin decidir»**: `v0.2.36.1` (motor 0.1.88, 20-12 23:06) no
  es ancestro de nuestra rama; **`v0.2.37` (motor 0.1.89, 21-12 17:24) contiene a `.36.1`** y son 11
  commits sobre nuestra base. Queda en PASOS, README y el quinto addendum como sonda, no como adopción.
- **Auditoría de enlaces (pase 1 de «revisar 2 veces»)**: 279 enlaces internos, **5 rotos preexistentes**
  por un `../` de menos (configs/0.1.84.1/README:30, benches/0.1.81-0.1.83/README:12, su serie
  2026-12-16:5, su serie 2026-12-18:6, benches/0.1.84/README:9) → corregidos; re-pase = 0 rotos.
  **Contadores verificados**: la unidad de recuento del repo es el **brazo-run** (carpetas con `run1`) →
  5+10+9+2+2 = **28 de la actual** + 19 de la anterior; fichas de `benches/README.md` y `patches/README.md`
  alineadas (esta decía «cuatro generaciones» → seis, una por base).
- **Congruencia (pase 2)**: concordancia de las colas lentas — HISTORIA decía «ninguna por debajo de
  45 tok/s» sin método; ahora va con su ámbito (0,0 % en el corte por segmentos del pase de 26 días,
  1 de 262 —0,38 %— en la medida observacional del 20-12). Gate de vocabulario = 0 restos de «corrida».
- **Errores de herramienta que corregí en el turno** (regla 17): dos `edit` fallidos en RESULTADOS y
  CAMBIO-DE-ERA por anclar sin los 2 espacios de la continuación (confirmado con `sed | cat -A`); un
  `edit` en CREDITOS que se comió el encabezado de la viñeta «Wheels GPU» (reintegrado); erratas propias
  «58-67/3090.queda», «crossó», «reproducjo», «Ajuses», y un enlace roto que escribí al editar
  (`series-engine-0236.patch` → `series-engine-v0.2.36.patch`).
- **Patrones registrados**: (a) la documentación externa cambia debajo de una cifra ya citada → re-fetch y
  declarar la divergencia antes de publicar; (b) un flag que «usamos» puede no ser nuestro: la atribución
  se lee en el origen del port, no en el config; (c) ante un arranque inesperado de MI propia sesión,
  preguntar el origen (aquí: «la compactación la lancé yo») y usar la sonda solo para documentar el hecho.


## 2026-12-21 (III) — nota de cierre del 21-12 y **corrección de acotación por sesión**
- **Encargo**: «antes de empujar añade una última nota … sobre el estado actual, tras haber escrito y
  revisado todo, estamos con 220k+ de contexto y no ha habido errores» (esta vez la compactación no la
  lanza el usuario).
- **Nota escrita** en RESULTADOS («Nota de cierre (21-12, misma sesión): la caja llegó a 222.943 tokens
  sin errores»), con sondas dobles en el mismo turno: máximo vivo 222.943, último request
  `222706 reused + 237 read in 929 ms`, decode 62-76 tok/s, **0 coincidencias** de los patrones de fallo
  (las 7 líneas con «error» son las verificaciones `upload no error, sync no error` del arranque), 9
  prefijos en frío (todos ≤93.134 tokens), `MemAvailable` 2,0 → 1,4 GiB, `oom_kill 4` sin nuevos muertos.
- **Hallazgo de la revisión (error propio publicado el mismo día)**: la entrada del 21-12 que escribí horas
  antes salía de `grep`/`tail -n +N` sobre el log **sin emparejar con `engine started`** y mezclaba tres
  sesiones. Las cifras acotadas: sesión **20-12 01:38:46** = 227.876 tokens / **309 rechazos** / curva
  11.314→903 MiB … 228.101→4.060 MiB; sesión **21-12 18:49:51** = ahí estaba el `need 3061 MiB` que cité
  como «de mi sesión», solo **30 rechazos**, máx 192.190; sesión **21-12 20:32:19** (la mía) = 214.012 era
  una **lectura a mitad de sesión**, su máximo real es **222.943** con **191 rechazos** y curva
  56.200→1.556 … 223.192→3.988 MiB. Los `committed 127090` y `restored 163882` sí eran de mi sesión.
- **Lo que sobrevive y se refuerza**: la pendiente de la guarda. Dos sesiones de días distintos dan
  **~14,2 KB/token** (150.833→223.192) y **~15,1 KB/token** en el tramo comparable (140.511→202.851);
  se abandona el «~15,5 KB/token» único y se publica el rango con sus dos curvas.
- **Ficheros corregidos**: RESULTADOS (párrafo de la guarda reescrito con tres sesiones + «para que no se
  confundan» + nota de cierre), LO-QUE-NO-FUNCIONO, HISTORIA (capítulo 21-12), HARDWARE (la curva en la
  ficha de la caja) y MEDIR-SIN-BANCO (mando de conteo acotado `tail -n +<línea de arranque>` + su aviso 1
  cuenta el incidente real: curva falsa por mezclar sesiones y «máximo» que era lectura a mitad de sesión).
- **Commits**: `b2c3ed2` (sexto del día). Estado verificado con `git status -sb`: **adelante 6** sobre
  `origin/master` = `879eb00`, **sin push**. Auditoría tras el cambio: enlaces 289 internos / 0 rotos,
  vocabulario 0 restos, restos de cifras sin acotar 0.
- **Errores de herramienta corregidos en el turno** (regla 17): un `SyntaxError` en el script de auditoría
  de enlaces por una línea mal escrita al copiarla (re-ejecutado limpio, 289/0); un `edit` que introdujo
  un comentario `#rechazos` pegado a un comando y borró la línea de `async disk cache` (reintegrado en el
  siguiente `edit`).
- **Patrones registrados**: (d) **un número de log sin acotar por sesión no es un número de sesión** — el
  gate es: antes de publicar cualquier conteo/máximo de un log que rota por `engine started`, la sonda
  lleva el acotado por línea de arranque y el texto nombra la sesión y su hora. (e) una «última nota de
  estado» sobre una sesión viva exige re-sondear en el mismo turno: la primera pasada daba 220.539 y la
  cifra real al escribir era 222.943.


## 2026-12-21 (IV) — portada la skill `calidad-texto` + trampa de la sonda de ideogramas
- **Origen**: al escribir la nota de cierre me salieron **caracteres de otros idiomas y cifras deformadas**
  en prosa propia (mezclas tipo `56_normal`, `4normal`, `19ra`, `acic`) y varios `edit`/`read` fallaron por
  anclar texto corrupto. El usuario lo señaló y recordó que **ya existe una skill para esto**: vive en
  `~/Strata-upstream/.opencode/skills/calidad-texto/` (fuera de este workspace, por eso no se me cargó).
- **Portada a este proyecto** por orden expresa del usuario («en este proyecto»): copia byte a byte
  (`md5sum` coincidente) a `.opencode/skills/calidad-texto/SKILL.md` + sección local «Uso en ESTE
  workspace» (aquí no se corren sondas ni benches; el paso que aplica es el 3 del protocolo 2b: auditar en
  disco los ficheros que tocó una sesión corrupta) + aviso de que la IP del primer párrafo es LAN y no se
  publica. **No está en `skills/` (publicable)**: contendría la IP LAN; falta decisión del usuario.
- **Trampa nueva, con sonda propia**: `grep -P '\p{Han}'` **cuenta como ideograma una tilde española**
  (`printf 'conversación\n' | grep -cP '\p{Han}'` = 1). Dio 1/1/1/17/7 líneas «con CJK» en cinco ficheros
  que no tienen ni un ideograma. Con `rg '\p{Han}'` = 0 coincidencias. Conclusión operativa: ese mando no
  permite afirmar **ni** presencia **ni** ausencia de ideogramas en texto en español.
- **Herramienta propia publicada**: `tools/audit-texto.py` (audita .md por categoría Unicode
  —`unicodedata.name` con CJK/KANA/YI/HANGUL—; no borra nada). Estado de la sonda en este turno:
  **0 líneas en los textos publicados**; el único hit del repo es la cita deliberada `尥` dentro de la
  propia skill privada.
- **Correcciones de texto de esta sesión**: rehechos los fragmentos corruptos en MEDIR-SIN-BANCO (párrafo
  de las dos curvas, dos veces: el primero quedó mal rehecho y se volvió a corregir) y un spanglish propio
  «discoverí» → «descubrí» en CAMBIO-DE-ERA, detectado **al releer mi propio `newString`** (regla 14).
  Enganches añadidos: cuarto aviso en MEDIR-SIN-BANCO («revisa el texto que tú escribiste», con la sonda
  buena y la mala) y una bala de «trampas de la propia caja» en el quinto addendum de CAMBIO-DE-ERA.
- **Autodiagnóstico de la causa** (etiquetado como inferencia, no medido aquí): la degradación apareció
  en la parte tardía de una sesión larga y **contaminó mis anclas de `edit`**, que es por lo que fallaban;
  la skill dice que el razonamiento contiene bastante más ruido que la salida visible (189 vs 43 hits en su
  medición) y que OpenCode reenvía el razonamiento. No corro sondas aquí: eso pertenece a `~/Strata-upstream`.
- **Pendiente del usuario**: (1) el push (**adelante 6**, `origin/master` = `879eb00`); (2) si la skill
  `calidad-texto` debe publicarse también en `skills/` (hay que sanear su IP LAN); (3) la IP en los títulos
  de `img/`.

## 2026-12-21 (V) — Cierre de las cifras del proceso de las 20:32 y auditor de texto en dos pasadas

Continuación pedida con un solo «continua»: había trabajo a medias en el árbol (cifras leídas de un proceso
**vivo**, el guion `tools/audit-texto.py` y un párrafo nuevo que contaba la trampa de la corrupción y venía
corrupto él mismo). Commits locales `7f377b5` (herramienta) y `a873441` (correcciones de texto). **Sin push:
adelante 8 sobre `origin/master` = `879eb00`** (verificado con `git status -sb` en el turno).

- **Disparador: el proceso del brazo se cerró.** Aparecieron dos arranques nuevos (22:35:06 y 22:43:56) y,
  por el canal directo, el usuario dijo **«lo he arrancado yo»**. Con eso, la ventana 79919..86562 del log
  (`engine started` 20:32:19 → banner `expert profile saved … (exit)`) es un número fijo: **294 rechazos**.
  Lo publicado hasta ahora (191, luego 230 «sigue subiendo») eran instantáneas de un proceso vivo. Mando:
  `sed -n '79919,86562p' strata-iq3_s-vision-up.log | grep -c "RAM floor admission refused"`.
- **Corrección de atribución (vale más que la cifra): `engine started` acota un proceso, no una
  conversación.** La que llegó a 222.943 tokens se abrió a las **21:14:40** en este workspace. Prueba cruzada:
  la línea 85335 del log dice `prompt 222943 tokens = 222706 reused + 237 read` y el paso de las 22:23:36 de
  `session_message` en `~/.local/share/opencode/opencode.db` (`?mode=ro`) registra `cache.read = 222706`.
  El otro candidato del mismo tramo (abierta 21:00:49) se descarta con la misma sonda: su máximo de paso es
  101.790.
- **Corrección de la pareja del 20-12.** Acotando 44324..47122 (arranque 01:38:46): **309 rechazos**, de
  `27534 → 1139 MiB` a `228101 → 4060 MiB`. La pareja `11314 → 903 MiB` publicada como suya está en la
  línea 48051, dentro del proceso abierto a las **09:15:55**.
- **La pendiente sale igual y más fuerte.** Con los dos tramos comparables (140.000–210.000 tokens):
  **15.279** bytes/token (20-12, de 140.017 → 2.777 MiB a 188.676 → 3.486 MiB) y **15.268** (21-12, de
  140.511 → 2.784 a 209.738 → 3.792). Diferencia: 0,07 %. Sustituye a «~14,2 y ~15,1 KB/token», que salía de
  tramos cruzando la frontera entre procesos. Queda escrito en RESULTADOS, LO-QUE-NO-FUNCIONO, HISTORIA y
  HARDWARE.
- **Orden ≠ reloj** (aviso nuevo en MEDIR-SIN-BANCO): el extremo pequeño del proceso del 21-12 (`56200 →
  1556 MiB`) está en la línea 85346, *después* del grande (85334..85343) y justo antes de
  `prompt 56027 tokens = 0 reused`.
- **Herramienta publicada: `tools/audit-texto.py`** (commit `7f377b5`). Dos pasadas: ideogramas por **nombre**
  Unicode y `--tildes` (la tilde caída es otro síntoma: sin caracteres extraños, los ideogramas no la ven).
  Quita citas, `code`, rutas, URLs y etiquetas `[tag:subtema]` antes de contar. Estado de hoy: **0 líneas con
  ideogramas y 0 sospechas de tilde caída**. Prueba de la sonda vieja, repetida en el turno:
  `printf 'conversación\n' | grep -cP '\p{Han}'` = 1 (una tilde contada como Han), por eso `grep -P` no vale
  aquí ni para negar.
- **Dónde rompe la corrupción (medido sobre la conversación ya cerrada, DB en `mode=ro`, citas fuera)**:
  **59 ideogramas en el razonamiento, 19 en los argumentos de una sola llamada, 0 en la prosa visible y 0 en
  las salidas**. La muestra de los argumentos es `191教程` — estropeaba un mando de recuento de rechazos; así
  se explica que los `edit` fallaran con prosa legible. Guion de la sonda: `/tmp/opencode/auto-sondeo.py`
  (efímero; si algún día se publica, versionarlo). Nota de calibración: la versión inicial de la sonda contaba
  mal las unidades afectadas y lanzaba los argumentos con `ensure_ascii=True` (ocultaba los ideogramas de los
  `args`): corregido antes de publicar los números.
- **Contraste de RAM que faltaba**: con el proceso grande cerrado y un solo engine (pid 619421), 22:50:48
  `MemAvailable: 3464… kB` frente a los 1.359.496 kB que leía la nota de cierre; `oom_kill 4` sin moverse.
  Aclarado también que `oom_kill` es acumulado desde el encendido: HISTORIA y HARDWARE ya no dicen «el kernel
  mató cuatro procesos» en aquella noche.
- **Búsqueda negativa con método (no publicada)**: candidateé como causa de la muerte de ~20:31 una cascada de
  errno de descriptor de fichero. Buscado: `grep -c "file descriptor, and opening one failed"` sobre el log → 0;
  `grep -rl` en `~/Strata-upstream` → sin coincidencias. No entra en los textos. Lo que sí queda como lectura
  posible y todavía no publicada: **detectar arranques sin banner de salida previo** (149 arranques en el log;
  los de 18:49:51 y 20:32:19 cierran limpio, el de 19:36:28 no). Pendiente de pedirlo.
- **Auditorías del turno**: 294 enlaces internos, 0 rotos; auditor de texto 0/0; `git status -sb` = adelante 8.
- **Patrones registrados**: (a) **un `engine started` no es el nacimiento de una conversación**: si una cifra
  grande se atribuye a «la sesión abierta a las HH:MM» sin cruzar con la base de datos del cliente, está
  huérfana de dueño; (b) **el contador de un proceso vivo no es un dato**: hay que esperar al cierre o decir
  que es una instantánea (aquí: 191 → 230 → 294); (c) **un párrafo que describe la corrupción puede venir
  corrupto**: la auditoría se hace sobre el fichero escrito, no sobre lo que recuerdo haber escrito; (d) la
  **descarga del descriptor** que barajé no estaba en el log: una idea que «encaja» no es evidencia — se busca
  y, si no está, no se escribe.

## 2026-12-21 (VI) — Compactación de la memoria (changelog 613 líneas, umbral 500)

Petición expresa del usuario («2 sí» a la propuesta de compactar). Regla del workflow aplicada: **mover, nunca
borrar ni reescribir** el histórico.

- **Vuelco a `archive/`**: `archive/2026-11.md` (entradas del 05-11 → 20-11, 8 entradas) y
  `archive/2026-12.md` (15-12 → 20-12, 12 entradas). En lo activo queda solo el 21-12 (5 entradas) con una
  cabecera que señala los archivos. Líneas: `changelog.md` de 613 → **214**; los archivos, 132 y 285.
- **Verificación de integridad, con mandos**: `grep -c '^## '` antes del movimiento = 25, después del
  movimiento = 25 (8 + 12 + 5); `diff` de los cuerpos movidos contra las porciones originales
  (`sed -n '3,128p'`, `'129,406p'`, `'407,$p'`) → **sin diferencias**; `diff` de la lista de títulos ordenada
  antes/después → sin diferencias. Copia de seguridad del fichero original en
  `/tmp/opencode/changelog-original.md` (mientras exista /tmp, auditable). Las entradas añadidas **después** del
  vuelco son esta (VI) y la VII del push: verificado al cerrar con `grep -c '^## '` → 7 activas + 8 + 12 = 27,
  es decir, las 25 preexistentes preservadas más dos nuevas de esta sesión.
- **Índice reescrito a mano** (`contexto-index.md`): los 18 tags que había siguen presentes (verificado
  comparando programáticamente el conjunto de tags con la lista anterior: salida `faltan: ninguno`), más dos
  nuevos (`notas:archivo`, `notas:cifras2112`). Los punteros a entradas archivadas apuntan ahora a `archive/…`.
  Líneas: de 141 → **100** (el disparador es actuar por encima de 100; la skill admite excederse, ver entrada X).
- **Motivo declarado del corte por mes**: el disparador es de tamaño, no de contenido; al ser verbatim, la
  re-auditoría de cualquier entrada vieja sigue siendo grepear la cita en su archivo.
- **Autocomprobación**: `tools/audit-texto.py` y `--tildes` sobre el árbol (incluida la memoria) → **0 y 0**.

## 2026-12-21 (VII) — Push con orden expresa: `origin/master` = `a873441`

- **Orden del usuario**: «commit y push». No había nada que commitear: `git status --porcelain` salió vacío
  (los textos públicos ya estaban en `7f377b5` + `a873441`, y la memoria de este workspace está excluida del
  remoto vía `.git/info/exclude`). Se dijo en la respuesta en vez de inventar un commit vacío.
- **Push ejecutado**: `879eb00..a873441 master -> master` con la vía de credenciales de un solo uso
  (`git -c credential.helper= -c credential.helper="!gh auth git-credential" push origin master`) — la config
  global `credential.helper=store` guarda credenciales HTTPS de otra cuenta y da 403 (trampa registrada 18-12;
  no se tocó la config global).
- **Verificación del cierre**: `git ls-remote origin master` → `a873441ff5f09…`; `git status -sb` →
  `## master...origin/master` sin ahead/behind. Queda cerrado el pendiente de push abierto en la sesión XII.
- **Sigue pendiente del usuario**: la IP LAN visible en los títulos de las capturas de `img/`.

## 2026-12-21 (VIII) — Corrección del inventario de modelos: en la caja hay dos (IQ3_S y Qwen4)

Aviso del usuario: `CREDITOS.md` decía que **IQ3_XXS** «queda como alternativa para contexto largo» y eso ya
no es cierto. Los modelos en uso son **dos**: **IQ3_S** (producción) y **Qwen4-35B-A3B UD-Q8_K_XL** (familia
alternativa).

- **Sonda hecha en el turno** (no destructiva): `find ~ -xdev -iname '*iq3_xxs*.gguf'` → **sin coincidencias**;
  `ls ~/Strata-data/models/` → solo `IQ3_S/`, `Qwen4-35B-A3B-UD-Q8_K_XL/` y los `mmproj` de Qwen3.8.
  `du -sh`: 78G y 96G (GiB; las cifras publicadas de 83,6 GB son del 13-11 en GB, sin contradicción).
- **`CREDITOS.md`**: el apartado «Modelos» reescrito — dos modelos, con la nota de que IQ3_XXS salió de uso y
  ya no está en la caja, y de que las tablas de octubre y noviembre lo siguen nombrando con su etiqueta porque
  son medidas de entonces. Quitada la duplicación que creó la primera edición («el segundo modelo» aparecía dos
  veces).
- **`HARDWARE.md`**: la etiqueta de modelos añadía solo «fue la producción del 20-10 al 12-11»; ahora dice
  también que quedó fuera de uso, con la sonda. Las cifras de tamaño en disco quedan como medida del 13-11.
- **Completitud, con salida pegada**: `grep -rn "queda como alternativa|como alternativa para contexto|IQ3_XXS
  como alternativa"` → quedan tres restos, **todos fechados y correctos**: `PASOS.md:434` (entrada fechada
  12-11: lo que se decidió ese día), `configs/README.md:5` (describe `configs/0.1.57.90/`, era anterior) y
  `README.md:201` (dentro del bloque «HISTÓRICO — era 0.1.57.x», portada del 16-11). Sin tocar por regla del
  workspace: las afirmaciones fechadas se conservan.
- **Autocomprobación**: `tools/audit-texto.py .` → 0 líneas con ideogramas; `--tildes .` → 0 sospechas.
- **Sin commit**: se pidió corregir el texto, no commitear. Queda `CREDITOS.md` y `HARDWARE.md` modificados a la
  espera de orden.

## 2026-12-21 (IX) — Commit y push de la corrección de modelos: `origin/master` = `38d0440`

- **Orden del usuario**: «si» a commitear y empujar los dos ficheros corregidos en la entrada VIII.
- **Commit**: `38d0440` «CREDITOS y HARDWARE: el inventario de modelos son dos (IQ3_S y Qwen4); IQ3_XXS fuera
  de uso» — solo `CREDITOS.md` y `HARDWARE.md` (`git add` explícito de esas dos rutas).
- **Push**: `a873441..38d0440 master -> master`, con la vía de credenciales de un solo uso
  (`git -c credential.helper= -c credential.helper="!gh auth git-credential" push origin master`).
- **Verificación**: `git ls-remote origin master` → `38d0440451cc…`; `git status -sb` → sin ahead/behind;
  `git status --porcelain` → vacío (árbol limpio).
- **Lección para la próxima corrección de inventario**: la sonda que decide es `ls ~/Strata-data/models/` +
  `find ~ -xdev -iname '*<cuantización>*.gguf'`; un `.gguf` que ya no está invalida cualquier «queda como
  alternativa» escrita meses antes.

## 2026-12-21 (X) — Autocrítica: micro-recortar el índice por debajo del umbral (aviso del usuario)

Aviso del usuario: «te veo mucho tiempo con el tema del límite de las líneas, y no creo que sea tan exhaustivo».
Tenía razón: la receta estaba en la skill y la apliqué después del fallo, no antes (regla 19 de la disciplina).

- **Lo que dice la receta**, verbatim `.opencode/skills/memoria-workflow/SKILL.md`:
  - línea 77: «compactar cuando … `contexto-index.md` > 100 líneas» → es **disparador para actuar**, no techo de
    diseño;
  - línea 80: «Umbral = disparador, no presupuesto: al compactar manda la integridad de tags y datos; **excederse
    un poco está aceptado**».
- **Lo que hice mal**: tras subir el índice a 105 líneas (por el tag nuevo `[notas:modelos]`) lo recorté a 103
  comprimiendo entradas ajenas ya completas (`era34`, `era35`, `tramo1518`). Eso no mejora la integridad: es
  gastar el turno en el número. La línea 15 del propio SKILL.md ya pide `contexto-index.md` **~10 líneas** como
  forma canónica, así que 103 es una desviación larga del ideal, pero la respuesta correcta era **dejarlo y
  compactar en el siguiente hito**, no limar entradas.
- **Estado aceptado**: índice en 103 líneas con 21 tags (verificado `faltan: ninguno`). Próximo compactado real:
  cuando la jornada del 22-12 abra changelog o el índice pase de forma sostenida; ahí el vuelco va a
  `archive/2026-12.md` (ya existe) en vez de recortar texto.

- **Pendiente del usuario (nuevo, 22-12)**: restaurar o no la regla de no commitear la memoria —`CONTEXT.md`,
  `SESSION.md` y `changelog.md` están versionados en git desde hace pasadas (`git ls-files .opencode/`), en
  contradicción con la regla declarada. Ver detalle en changelog.md (2026-12-22 II). **Hecho en esta sesión**:
  se registró la excepción y quedó commit `85d4bf3`.

## 2026-12-22 (II) — Sync de las tres entradas del 22-12 que habían quedado fuera + una sonda sobre el stamp de ref872

- **Encargo**: el usuario avisó de que la fuente había traído datos nuevos y pidió comprobar
  incoherencias tras leer la memoria. Hallado y corregido el puntero: decía «hasta noche-4 incluida»
  cuando el changelog de la fuente tiene **cuatro** entradas del 22-12; las tres anteriores
  (`upstream-check` matutino, `noche-2` dvocab, `noche-3` Muse) no estaban traducidas en ninguna parte
  (sonda: `grep -rn "noche-2|Muse-Glimmer|v0\.2\.38|P17" --include="*.md" .` sin `.opencode/` → 0).
  Con orden «si» se portaron.
- **Publicado en los textos** (commits locales de esta pasada):
  - **A16 en `LO-QUE-FUNCIONO.md`**: re-rankeo del vocabulario de borradores con tráfico propio →
    aceptación **+2,75 puntos consistente 4/4**, velocidad sin ganancia (dec 4K −1,98 % en las 4
    parejas) → **sin cambio**. Ficha propia en `RESULTADOS.md` con la tabla por pareja y las 8 rutas de
    `runs/`; entrada de descarte en `LO-QUE-NO-FUNCIONO.md`; aviso fechado en `LO-QUE-FUNCIONO.md` §2,
    `data/README.md` (el `es-modern` sigue vigente) y `CREDITOS.md` (FR-Spec arXiv:2502.14856 + PR
    llama.cpp #25187). Muestras **NO publicadas** y declarado en `benches/0.1.87/README.md`.
  - **Descarte sin brazo: Muse-Glimmer-1.5-30B** (`LO-QUE-NO-FUNCIONO.md`) — reside en GPU pero es un
    denso de 29,6 B: ~10 GB leídos por token frente a ~1,5 GB de nuestro MoE [inferencia etiquetada];
    sin evidencia cruzable de calidad. Postura del usuario citada: «lo probaría una vez y volvería».
  - **Sexto addendum en `CAMBIO-DE-ERA.md`**: escalera `.36 → .36.1 → .37 → .38` (motores 0.1.88/0.1.89/
    **0.1.90**), linaje lineal; **ningún parche nuestro absorbido** hasta `.38`; #879 sigue sin fix
    (tres negativos con mando); el tail-skip sigue OFF de fábrica en `.38` (cita de su fuente,
    `generate.cpp:19660`); la reconstrucción en seco **para en el commit 2/262** con tres conflictos
    (±459/±1458/±7661 líneas) atribuibles al monolito `642d27b6a`; `.38` no agrava. **Decisión del
    usuario: no se abre era de captura**, con dos gatillos y la sonda de vigilancia de deriva. Regla
    escrita: el coste es proporcional a lo que upstream toque en territorio propio.
  - Actualizaciones coherentes: `README.md` (añadido tras el párrafo de v0.2.37), `PASOS.md` (entrada
    del 21-12 ampliada con la actualización del 22-12), `LO-PROPIO.md` (apartado nuevo «El filtro al
    día: tres casos más»), `HISTORIA.md` (capítulo del 22-12), `patches/README.md` (series no absorbidas).
- **Aclarado un matiz propio publicado el 21-12**: decir que `.36.1` «no es ancestro de nuestra rama»
  seguía siendo cierto, pero **sí lo es de `.37` y `.38`** → queda absorbido; la candidata única es `.38`.
- **Sonda sobre el stamp de ref872 (no desmiente nada)**: su `meta.txt:6` cita `d0f6dbca8` = stamp
  `0.1.87.1` y el campo «promo stamp … HEAD ff7e150f» es texto de la herramienta. El motor ejecutado sí
  fue `0.1.87.2`: `meta.txt:4` apunta al exe instalado en esa carpeta y `audit-ref872.txt:2` lo confirma.
  Coherente: `52ff5940d` solo toca `engine/CMakeLists.txt` y hay **0** commits de `engine/`+`terminal/`
  entre el stamp y el tip actual. Añadida una nota en la ficha de la muestra para que el `ff7e150f` no se
  lea como el árbol usado.
- **Contadores**: brazos-run publicados de la era siguen siendo **28** (el A/B del dvocab va declarado
  como NO publicado). Enlaces: **317 internos, 0 rotos**. Auditor de texto: **0 ideogramas / 0 tildes**.
  Vocabulario: gate de «corrida» sin restos nuevos.
- **Excepción de hecho en el commit `cf7bffa` (registrada 22-12)**: al hacer `git add -f .opencode/memory/changelog.md`
  se colaron también `CONTEXT.md` y `SESSION.md` en el commit — ya estaban en el índice desde una pasada
  anterior, por eso aparecían como modificados pese a la exclusión. Verificado con `git ls-files .opencode/`:
  **los tres ficheros están versionados** (contradice la regla de no commitear `.opencode/`);
  `contexto-index.md` y `decisiones.md` siguen fuera. No se des-hizo el commit (no hay orden para reescribir
  historia). Si se quiere restaurar la regla: `git rm --cached` de esos tres, o dejarlo como está y corregir
  la regla en AGENTS/CONTEXT. **Pendiente de decisión del usuario.**
- **Errores de herramienta corregidos en el turno** (regla 17): un `edit` fallido en `PASOS.md` por
  anclar un `---` que no existía ahí (releído el tramo y corregido con el encabezado real); otro `edit`
  que se comió una línea en blanco de `LO-QUE-NO-FUNCIONO.md` (reintegrada en el siguiente); y dos
  cifras mal escritas al citar rutas de `runs/` (las escribí como `-1100-…`; corregido tras listar los
  directorios reales con `ls bench/runs/`).
- **Patrones registrados**: (a) un puntero de sync «hasta la entrada X» no basta con nombrar la última:
  hay que grepear la lista completa de encabezados de la fuente y comprobar que ninguna intermedia quedó
  sin portar —el disparador era una orden del usuario («no te sorprendas»), no mi propio repaso—; (b) un
  campo `stamp`/`HEAD` escrito por una herramienta es texto, no una comprobación: el motor que corrió se
  prueba por la ruta del ejecutable y la línea de su log.

## 2026-12-22 (I) — Pasada de referencia con la configuración actual: la tabla del README deja de ser «configuración de validación»

- **Encargo del usuario**: «ejecutar unas pruebas para actualizar los datos de la configuración de
  validación… tener como referencia el tiempo actual», con dos precisiones suyas: «sin cvec ni visión
  para comparar» y «solo sería para obtener datos, no para usar en producción».
- **Ejecución** (la lanzó el usuario con OpenCode y producción parados):
  `bench/runs/2026-12-22-1252-ref872-iq3-s` sobre el brazo nuevo `bench/bench-iq3_s-872-ref.json` =
  config de producción en uso (`strata-iq3_s-vision-up-spec5kv16.json`) menos `--vision` y menos el
  bloque cvec (diff programático args/env en el turno de creación: idénticos salvo eso + kv-disk/perfil/
  puerto propios), chunk fijado 16.384, suite larga. Motor `0.1.87.2`, MTP verificado en su log
  (`strata mtp: draft layer loaded`), dlopen=0 FATAL=0, cero prompts ajenos (audit-bench).
- **Cifras run2** (audit-bench): chat media 88,56 (mediana 82,8; rango 78,6-110,1); agente media 86,56
  (mediana turnos 86,1, hit 71,52 %); prefill mediano 2.372/3.322/3.302 (4K/16K/32K), TTFT máximos
  1,75/4,90/9,75 s; dec sobre contexto 81,0/69,4/67,4. run1→run2 ±4 % en chat/agente, signos cambiantes
  en dec = dentro de la dispersión ya documentada. Publicadas como referencia puntual, con la salvedad de
  que la comparación contra el 14-12 NO es un A/B (cambian motor+drafter+knobs+techo a la vez).
- **Corrección de método encontrada al hacerla**: las notas decían «la producción usa strata1.q4_0-selq4
  y temperature 0,7» en el banco. Falso en dos puntos: (a) IQ3_S produce con MTP `mtp/rt` desde hace
  eras (verificado en la cmdline viva del engine), el pack strata1 lo llevaban los brazos de bench de la
  era .80; (b) `strata_bench.py` fija temperature 0 en cada request (línea 146 de su fuente; su propio
  README publica «temperature 0») — el campo `"temperature": 0.7` de los configs de brazo es decorativo
  (no existe en los strata-bench.json del 21-12). Corregidos PASOS:42, PASOS:135, RESULTADOS §tramo y
  RESULTADOS §.84 sin borrar el contexto histórico.
- **Portado a las notas**: muestra `benches/0.1.87/2026-12-22-ref872-iq3-s/` (results+meta+audit+README,
  saneado sin IP LAN); tabla nueva en README (la del 14-12 queda como instantánea histórica con su
  etiqueta); sección nueva en RESULTADOS «Referencia de la era con la configuración actual»; HISTORIA
  cap. comparativo: columnas chat/agente/relecturas actualizadas a la columna «receta de producción
  (21-22/12)» y fila «Contexto máximo» del README a 262.144; fila «Reinicio o corte» con el coste en frío
  medido (tokens÷3.300, 169.414 en 50,2 s) + restauración real 152.351 tok/929,5 ms del 21-12.
- **Trampa de herramienta**: `bench/audit-bench.py` espera el DIRECTORIO de la corrida, no el
  results.json (NotADirectoryError al pasarle el fichero). Fallo propio corregido en el turno: primero se
  le pasó el JSON y falló; con el directorio, verde. Segunda trampa confirmada (push): el helper del
  store de credenciales devolvía la cuenta equivocada (`estravagancia-wq`, 403) incluso con
  `-c credential.helper='!gh auth git-credential'` añadido — porque el helper global seguía activo y
  respondía primero. El remedio que sí funcionó: `-c credential.helper=` (vaciar los heredados) y
  después el de gh → push OK a la primera.
- **No portado**: nada. La auditoría con visión+lector de imágenes sigue pendiente (declarada tal cual).
