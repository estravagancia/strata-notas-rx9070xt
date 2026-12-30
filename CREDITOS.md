# Créditos y procedencia de cada pieza

- **Strata** (motor, servidor, utilidades): [github.com/Niko1221/Strata](https://github.com/Niko1221/Strata),
  MIT, © Niko1221 y contribuidores. Todo lo que hay aquí por encima de Strata son notas
  y parches propios; lo que hay dentro de los parches (contexto de código) es de Strata.
- **Versiones usadas**: clon en el lanzamiento v0.1.45; compilaciones propias desde las
  etiquetas v0.2.2 (motor 0.1.47, verificado el 17-11 en su `CMakeLists.txt`), v0.2.3
  (`5c8dd322`, motor 0.1.48), v0.2.4 (`96ca4383`,
  motor 0.1.49); después, **paquetes oficiales** sin compilar: 0.1.50 (v0.2.5),
  0.1.52 (v0.2.7), 0.1.54 (v0.2.8), 0.1.55 (v0.2.9) y, desde el 03-11/05-11, **0.1.56 y
  0.1.57**, todos
  `linux-x86_64-hip-rx9070` con sha256 verificado contra el `SHA256SUMS.txt` de su release
  (0.1.55: `88a19b89…4a77`). Desde el 12-11, en producción un motor **propio: `0.1.57.90`**
  = la etiqueta v0.2.11 más el parche CacheKV de un fork ajeno (ver la siguiente viñeta),
  compilado por nosotros con el `packaging/build_hip_linux.sh` del tag
  (`scripts/0.1.57.x/install-01590.sh`). El 15-11 se instaló además el motor oficial **0.1.60**
  (v0.2.14) para su gate: NO adoptado (falló la no-regresión; ver
  [RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md)). La documentación y el servidor del clon están sincronizados
  con **v0.2.15** (con el endurecimiento local reaplicado; los motores en marcha siguen
  siendo los de la familia 0.1.57).
- **Versiones usadas (era actual, desde el 18-11)**: clon nuevo anclado a la etiqueta
  **v0.2.16** con un commit propio `4a7d49cb9` = v0.2.16 + CacheKV (kinoyu-ai) + IL-mmvq
  portado a HIP + las 5 divergencias de [patches/era-actual/](patches/era-actual/). Motores
  **`0.1.62.90`** (compilado con el ROCm del sistema, apt 7.2.1; queda como vuelta atrás) y
  **`0.1.62.91`** (el mismo commit con el SDK ROCm 10.3 del bundle; en producción desde el
  19-11). Recetas: `scripts/0.1.62.9x/install-016290.sh` e `install-016291.sh`. El checkout
  anterior sigue existiendo con su historia; conviven (ver [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md)).
  La era siguió rebaseando hasta **v0.2.41**, y desde el 30-12 la base queda **congelada** con tres
  portes sueltos encima: el motor de
  producción **`0.1.93.3`** es el tag v0.2.41 + nuestra serie (re-plantada completa el
  24-12, P17) + esos tres portes, que publiqué como dos diffs acumulados por era —
  [series-engine-v0.2.41-ports.patch](patches/era-actual/) y
  [series-serve-v0.2.41-ports.patch](patches/era-actual/); los de v0.2.36, v0.2.35 y v0.2.34 quedan al lado como
  historia de esas generaciones, y los serve de `.34` sustituyeron a su vez a los parches
  sueltos 0006 y 0010 de la era anterior: mismo contenido— (escritor asíncrono con ajuste
  ADR-U10, IL-mmvq variante mmB, guards de bucle del agente, guards q4lite, stamp local y
  **nuestro arreglo del índice del espejo en disco**; los tres portes y su descarte, contados uno a
  uno con sus hashes de origen en el octavo addendum de
  [CAMBIO-DE-ERA-ADDENDUM-08.md](CAMBIO-DE-ERA-ADDENDUM-08.md)).
  Además del journal KV, **el arreglo del índice del espejo (A15, 21-12) también es trabajo
  nuestro de principio a fin**: lo encontré usándolo, lo reproduje con material real y lo
  arreglé en quince líneas; viaja dentro de `series-engine-v0.2.36.patch` y no se envía arriba
  (es nuestro parche sobre nuestro subsistema).
  El **journal KV** es trabajo nuestro de principio a fin (diseño, código y gates), sin
  procedencia externa: sus fases completas, F1–F6, van como parches por fase en
  `patches/era-actual/journal-kv-0234/` (la cadena sobre v0.2.33 queda en `journal-kv/`).
  Desde el 18-12 (noche) el journal está activo en todos los brazos, promovido tras pasar
  sus gates y el uso real.
- **IL-mmvq en la ruta HIP** (desde los motores `0.1.57.91`/`0.1.62.9x` hasta la variante
  «mmB», en uso desde `0.1.81.1` y hoy en la serie actual `0.1.93.3`): el trabajo
  material es de **bsorensen110**, fork público [github.com/bsorensen110/Strata](https://github.com/bsorensen110/Strata)
  (otro usuario de AMD RDNA 4). Porté esas mejoras a nuestra base, abrí las
  familias de kernels a HIP y añadí el control de paridad; el porteo lo verifiqué aquí
  bit a bit. Su autor sí lo envió arriba: PR [Niko1221/Strata#4942](https://github.com/Niko1221/Strata/pull/4942)
  abierta por bsorensen110 el 01-11 (verificado por web el 23-12; estado de merge sin sondear).
  Nuestro porteo —la variante «mmB»— no está enviado a Strata.
- **Parche CacheKV** (el motor `0.1.57.90`): es trabajo de **kinoyu-ai**, fork público
  [github.com/kinoyu-ai/Strata-CacheKV-kinoyu](https://github.com/kinoyu-ai/Strata-CacheKV-kinoyu).
  Yo solo lo apliqué sobre una etiqueta concreta y lo medí; el diff que publico
  en `patches/` lleva el autor original (kinoyu-ai) en el commit. No está enviado a Strata:
  quien puede enviarlo arriba es su autor, no yo.
- **Guardas anti-bucle de agente (opt-in por config, en uso desde el 15-12)**: la idea y el código
  original son del fork público de **AlligatorDan** ([github.com/AlligatorDan/Strata-7900XTX](https://github.com/AlligatorDan/Strata-7900XTX),
  rama `q4-turbo-gfx1100`); yo lo porté a nuestra base y lo activé por config.
  Publicado primero como parche suelto (`patches/era-actual/0010-serve-guardas-de-bucle-opt-in-del-fork-AlligatorDan.patch`),
  desde la era `.34` viaja dentro de `series-serve-v0.2.34.patch` y en la actual dentro de
  `series-serve-v0.2.41.patch` (sonda 28-12: las guardas están en ese fichero). No está enviado a Strata.
  Sus PRs abiertos en ese fork no los porté (decisión propia del 18-12, ADR-U12, revisada
  el 20-12: `v0.2.35` no los absorbió — grep de los ids en la etiqueta = vacío — y siguen en
  lista de espera): si upstream los absorbe algún día, vendrán del clon sin trabajo nuestro.
- **Knob `STRATA_ROUTE_TAIL_SKIP` (en uso desde el 21-12; adoptado como definitivo para las dos familias el 23-12, A14)**: **no es código nuestro ni de un parche
  nuestro** — es una opción del propio motor, apagada por defecto arriba. Lo que vino de fuera es
  **la pista y la receta del valor**: el fork público **pemwong/2080ti-strata-swift** (el mismo modelo
  en una RTX 2080 Ti) lo pone en 7 y le atribuye su ganancia. Yo lo medí en esta caja con su
  control y su gate de calidad antes de encenderlo, y publico la autoría de la pista. La cifra de
  ese fork no la transfiero: es de otra máquina.
- **Modelo probado y descartado: NemoChonk-Nano-95B-A7B** (ensayo del 20-12, con su medición en
  [RESULTADOS-2112-series.md](RESULTADOS-2112-series.md)). **Vino con el propio Strata**: la familia de packs la trae el motor,
  y su autoría se reparte — el modelo original es de **Mistral**
  ([mistralai/NemoChonk-Nano-95B-A7B-Preview](https://huggingface.co/mistralai/NemoChonk-Nano-95B-A7B-Preview)),
  y el pack cuantizado que probé (`…-Ultra.strata`, 50,70 GB) es de los mantenedores de Strata en
  su espacio de Hugging Face
  ([strata-engine/NemoChonk-Nano-95B-A7B-Preview-Strata](https://huggingface.co/strata-engine/NemoChonk-Nano-95B-A7B-Preview-Strata)),
  bajo la licencia de pesos abiertos Mistral 5 Ecosystem. La cifra de velocidad que cito en la
  entrada del descarte **es de su documentación** (58-67 tokens/s en una RTX 3090, escenario Compact
  con ~52 GiB de expertos en RAM del host). Honestidad sobre la fuente: al volver a mirar su ficha de
  Hugging Face el 21-12, la tabla de velocidad que publica hoy es otra (64-77 con el pack Ultra y
  78-90 con el Compact, en máquinas que no incluyen la nuestra) y en ella no aparece el par
  58-67/3090; no lo uso como argumento en ningún sentido — la medición de esta caja es 2,7 tokens/s
  en esta tarjeta, y lo que digo es que **ninguna de esas cifras transfiere** a esta caja.
- **Proyectos externos que nombro sin deberles código** (los cito porque influyeron en una
  decisión o porque LO-PROPIO.md los usa como referencia; ninguno es código nuestro ni está en
  producción):
  - **PolyStrata** — [github.com/simplexai-labs/PolyStrata](https://github.com/simplexai-labs/PolyStrata),
    proyecto independiente construido sobre el motor de Strata. **De su lectura nació la receta del
    brazo `spec5kv16`** (la combinación de especulación y memoria que aquí quedó documentada en
    A13/A14 y en `configs/0.1.87.2/`). No uso su código ni sus números: probé la receta con
    mis bancos y publico nuestras cifras con su procedencia.
  - **Vop3p** — fork [github.com/Vop3p/Strata](https://github.com/Vop3p/Strata), ramas de producción
    `prod/q4dec-*` (verificado el 21-12 con `gh api …/branches`: `prod/q4dec`, `prod/q4dec-batch`,
    `prod/q4dec-dppeer`, `prod/q4dec-loanfit`, `prod/q4dec-pa8`). **De su rama `prod/q4dec-readpool`
    salió la puerta de coste de lectura** que porté y estudié; su estudio quedó archivado (no
    tiene caso en esta caja) y la rama del port se conserva. De ahí vino también el flag
    `--conversation-cache-min-free-mib`, que sí dejé activo en producción — lo nuestro fue bajar su
    suelo de fábrica (2.560 → 1.024 → 128 MiB), no el flag.
  - **pemwong** — fork [github.com/pemwong/2080ti-strata-swift](https://github.com/pemwong/2080ti-strata-swift)
    (el mismo modelo en una RTX 2080 Ti 22G), verificado el 21-12 con `gh api`. Su pista sobre
    `STRATA_ROUTE_TAIL_SKIP=7` es lo que me llevó a medirlo (viñeta arriba). Su propio README
    matiza su cifra con una frontera de evidencia («+18~24 % is a mixed effect … not separable,
    pending interleaved ≥3 re-tests», y retira un titular anterior de 61,1): cito esa advertencia
    porque es buen método, no solo su número.
  - **llama.cpp / ik_llama.cpp**: los PRs que se citan en [LO-PROPIO.md](LO-PROPIO.md) — llama.cpp
    [#33562](https://github.com/ggml-org/llama.cpp) (pausar y re-computar con el charco lleno,
    fusionado 18-12) y [#35301](https://github.com/ggml-org/llama.cpp) (calentamiento del charco de
    expertos al cargar, 21-12), y el PR #3215 de [ik_llama.cpp](https://github.com/ikawrakow/ik_llama.cpp)
    (política de checkpoints de contexto para carga agéntica, 21-12). Todos verificados con `gh api`
    el 21-12; ninguno entra en nuestra serie.
  - **vLLM, SGLang, LMCache, MLX (`mlx-lm`), Nibbler, ktransformers, PowerInfer**: se citan en
    [LO-PROPIO.md](LO-PROPIO.md) como antecedentes de la idea de «pagar por uso, no por techo»
    (vLLM SOSP'23, arXiv 2309.06180; SGLang con RadixAttention/HiCache; LMCache; el crecimiento por
    pasos de `mlx-lm`; la tabla de calidad de la caché de conversación de Nibbler,
    [HelgeMagnusKeck/Nibbler](https://github.com/HelgeMagnusKeck/Nibbler)). No uso su código; las
    citas van con su fuente y, donde su alcance no cubre nuestro caso, se dice.
- **Wheels GPU (ROCm/TheRock)**: la release empaqueta `7.10.0a20251120` (`gfx120X-all`);
  producción corre sobre un **runtime ROCm propio 10.3.0a20261030 con hipBLASLt 1.5.0**
  (wheels `nightly.repo.amd.com`, instalados aparte y apuntados con `lib_dirs`, sin
  recompilar el motor) y la tabla `gfx1200-hipblaslt-100500.txt` regenerada en esta caja
  con el afinador de Strata (168 filas). Ver [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md).
  Sin ROCm en el sistema. Actualización 23-12: el wheel `10.3.0a20261030` **ya no existe en
  ningún índice público de AMD** (los índices nightly se podan: barrido de feeds del 21-12,
  el máximo vivo era 10.1.0a20260822 en `whl-multi-arch`). La versión no es reproducible
  desde cero: la única copia es la de disco (`~/Strata-data/rocm-10.3`, 4,4 GB, y el venv
  `~/Strata/.venv-rocm103`, 7,9 GB), y desde el 23-12 ambas van al respaldo USB
  (`bench/backup-files.sh` del repo Strata-upstream las cubre). Los builds no descargan
  ROCm: el CMake apunta directamente al bundle (`…/rocm-10.3/devel/_rocm_sdk_devel/lib/llvm/bin/clang++`).
- **llama.cpp**: fijado en `3cf03257` (el pin del repositorio Strata de aquella rama).
- **Modelos**: en la caja hay **dos** modelos, y solo esos dos. En producción,
  **Qwen3.8-Flash-Next** en cuantización **IQ3_S** (lo es desde el 12-11), con los packs
  `…-GSQ-RCO-…` descargados por el propio setup de Strata. Procedencia exacta de los ficheros
  (verificada el 23-12 contra la API LFS de HF): son los `IQ3_S/*` de
  [ISTA-DASLab/Qwen3.8-Flash-Next-GSQ-RCO-GGUF](https://huggingface.co/ISTA-DASLab/Qwen3.8-Flash-Next-GSQ-RCO-GGUF)
  (3,50 bpw, método GSQ+RCO, arXiv 2604.18556 / 2605.00649); los tamaños de ambos shards
  coinciden exactamente. SHA-256 esperados según la API LFS: `4c1eb2ce…` (shard 1) y
  `316b46f3…` (shard 2); cotejo `sha256sum` local: pendiente. El segundo, como familia
  alternativa, es **Qwen4-35B-A3B** (párrafo más abajo). Lo que **ya no está en la caja**:
  **IQ3_XXS**, la cuantización pequeña, que fue la producción del 20-10 al 12-11 y sirvió como
  brazo de control en las series de octubre y noviembre. Sondeado el 21-12:
  `find ~ -xdev -iname '*iq3_xxs*.gguf'` → sin coincidencias, y `~/Strata-data/models/` solo
  contiene `IQ3_S/` y `Qwen4-35B-A3B-UD-Q8_K_XL/`. Las tablas históricas de octubre y noviembre
  siguen nombrando a IQ3_XXS **con su etiqueta de cuantización**, porque lo que publiqué de él
  son medidas de entonces.
  Vector de control de negación: `Huihui-Qwen3.8-Flash-Next-refusal-direction-r.gguf`, publicado en
  [alesha-pro/Qwen3.8-Flash-Next-abliterated-GSQ-RCO-Strata-GGUF](https://huggingface.co/alesha-pro/Qwen3.8-Flash-Next-abliterated-GSQ-RCO-Strata-GGUF)
  (la dirección de negativa procede de los pesos de huihui-ai; verificado el 17-11).
  Ese segundo modelo, **Qwen4-35B-A3B**, usa la cuantización
  **UD-Q8_K_XL** de **Unsloth** (descarga con `hf download`; los ficheros derivados del brazo
  —`trunk40.gguf`, el pack, la PLE-Q8_0 standalone y el `mmproj-BF16.gguf`— los preparé
  en esta caja con el molde de Strata, reutilizando por hardlink lo que ya estaba). Su
  drafter, **DFlash2 (ventana 4)**, viene de la base oficial de Strata; el cambio de cabezal
  MTP a DFlash2 fue una elección propia medida (A/B del 17-12, en [RESULTADOS-1512-1812-series.md](RESULTADOS-1512-1812-series.md)).
- **Vocabularios de borradores** (`data/draft_vocab_es.bin` y
  `data/draft_vocab_es-modern.bin`): propios, generados en esta caja a partir de corpus de
  chats reales en español; cómo se generan, en [data/README.md](data/README.md). El candidato
  re-rankeado con tráfico real de agente que medí y descarté el 22-12 (55.789 ids) también
  es propio: su idea sí viene de fuera — el paper **FR-Spec** ([arXiv:2502.14856](https://arxiv.org/abs/2502.14856))
  y el hilo abierto de llama.cpp [#25187](https://github.com/ggml-org/llama.cpp/pull/25187), que
  reporta +9 % «caliente» con este mismo modelo en otra máquina; esa cifra no la reproduje. Su descarte, medido, en A16 de [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md).
- **Herramienta de bench**: `tools/strata_bench.py` del propio Strata; el protocolo en
  frío y el script son propios (documentados aquí).
- Los docs de Strata [AMD_HIP.md](https://github.com/Niko1221/Strata/blob/main/docs/AMD_HIP.md)
  y [COMMUNITY_BENCHMARKS.md](https://github.com/Niko1221/Strata/blob/main/docs/COMMUNITY_BENCHMARKS.md)
  son la base del estilo "números medidos con lo que fueron medidos" que imita este repo.

## Licencias y créditos por parche (añadido el 23-12, aceptado de una revisión externa)

Lo que se sabe y lo que no; los huecos no se rellenan por suposición:

| Pieza | Procedencia | Licencia |
|---|---|---|
| Strata (motor, servidor, utilidades) | Niko1221 y contribuidores | **MIT** (documentada) |
| Parche CacheKV | fork de kinoyu-ai; el diff publicado lleva el autor original en el commit | **MIT** — hereda la de Strata; `gh api repos/kinoyu-ai/Strata-CacheKV-kinoyu` → `MIT` (23-12) |
| IL-mmvq (ruta HIP, variante mmB) | fork de bsorensen110; el porteo y el control de paridad son nuestros; el autor abrió PR arriba (#4942) | **MIT** — `gh api repos/bsorensen110/Strata` → `MIT` (23-12) |
| Guardas anti-bucle | fork de AlligatorDan; el porte es nuestro | **MIT** — `gh api repos/AlligatorDan/Strata-7900XTX` → `MIT` (23-12) |
| `STRATA_ROUTE_TAIL_SKIP=7` | opción del propio motor; la pista y el valor, del fork de pemwong | Strata (MIT) |
| Journal KV, arreglo del índice, series acumuladas | nuestros, de principio a fin (genealogía exacta, con citas de la sesión donde nació: [JOURNAL-KV.md](JOURNAL-KV.md)) | siguen a Strata; sin licencia propia declarada |
| Pesos de NemoChonk | Mistral | **Mistral 5 Ecosystem** (documentada) |
| Pack Ultra de NemoChonk | strata-engine (los mantenedores de Strata en HF) | no documentada en el repo |
| Packs GSQ-RCO (IQ3_S de Qwen3.8 en uso; su IQ3_XXS ya no está en la caja; desde 26-12 hay IQ3_XXS GSQ-RCO de Qwen4 y de Glimmer, otras familias) | ISTA-DASLab — [Qwen3.8-Flash-Next-GSQ-RCO-GGUF](https://huggingface.co/ISTA-DASLab/Qwen3.8-Flash-Next-GSQ-RCO-GGUF) | **Qwen Community License 1.0** — la ficha dice que los pesos «heredan la licencia de la base» y la base ([Qwen/Qwen3.8-Flash-Next](https://huggingface.co/Qwen/Qwen3.8-Flash-Next)) la declara en su cardData. El tag HF del repo GGUF dice `apache-2.0` y **contradice el texto de la ficha**: vale el texto (verificado 23-12) |
| Qwen4-35B-A3B UD-Q8_K_XL | cuantización de Unsloth; los derivados se prepararon en esta caja | **Apache-2.0** — la declara la base ([Qwen/Qwen4-35B-A3B](https://huggingface.co/Qwen/Qwen4-35B-A3B), HF cardData) y la metadata del GGUF (`general.license=apache-2.0`, `general.quantized_by=Unsloth`) (verificado 23-12) |
| Dirección de negativa (cvec) | pesos de huihui-ai, publicados por alesha-pro | no documentada en el repo |
| Vocabularios de borradores | nuestros, de corpus de chats en español | nuestros |

**Por parche**: los `.patch` generados con `git format-patch` llevan el autor original en el commit
(por ejemplo el de CacheKV); las series acumuladas (`series-*.patch`) son nuestras, y el mapa
«qué hace / estado» de cada generación está en [patches/README.md](patches/README.md) — ojo: un
`.patch` descargado suelto no se lleva el README encima, así que ahí donde haga falta, el crédito
que viaja solo es el del commit. **Huecos de licencia sondeados el 23-12**: los tres forks
(kinoyu-ai, bsorensen110, AlligatorDan) heredan **MIT** de Strata, verificado
con `gh api repos/<fork>` → `license.spdx_id: MIT`. Las dos familias de pesos en uso tienen
licencia documentada en su fuente (Qwen Community 1.0 / Apache-2.0, filas arriba).
**Quedan sin sonda**: el pack Ultra de NemoChonk y la dirección de negativa (huihui-ai a través
de alesha-pro).

### El aviso de licencia: `LICENSE` y `NOTICE.md` (añadido el 29-12)

El texto MIT de este repo está en [LICENSE](LICENSE) **sin notas intercaladas**. Hasta el 29-12
llevaba un párrafo mío incrustado entre la cláusula de atribución y la de garantía, con la
procedencia de `patches/`. Sonda del problema: GitHub lo publicaba como licencia
`NOASSERTION` («Other») —`gh api repos/estravagancia/strata-notas-rx9070xt/license`, 29-12—, mientras
el mismo mando sobre el fork de kinoyu-ai devuelve `MIT`. Comparé mi fichero párrafo a párrafo con
el MIT canónico: cuatro párrafos idénticos y dos ajenos (la línea de copyright, que es normal en
cualquier MIT, y ese párrafo intercalado). **Inferencia etiquetada**: el párrafo extra es lo que rompe
el emparejamiento automático; no hice la prueba de moverlo y medir.

Lo que decía ese párrafo está ahora en [NOTICE.md](NOTICE.md), que enlaza a esta ficha para el detalle.
No añade condiciones: solo atribuye, y deja la licencia detectable. No es asesoramiento legal.

**Comprobado tras empujar (29-12, commit `dafe3c1`)**: la misma sonda ahora da
`gh api repos/estravagancia/strata-notas-rx9070xt/license` → **`MIT` / «MIT License»**, ruta `LICENSE`.
La inferencia de arriba queda confirmada por lo observado: era el párrafo intercalado.

Los parches C1/C2 están **preparados pero no enviados** a Strata; si algún día se
publican arriba, aquí se enlazará el hilo correspondiente. Las notas de los motores
0.1.52/0.1.54/0.1.55 y del runtime ROCm propio (incluidos los negativos: defaults de
gfx12, contexto 262k con la capa adaptativa apagada) están en
[LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md) — son justo las que nos habría gustado
encontrar a nosotros.
