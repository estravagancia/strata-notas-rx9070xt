# El equipo

| Pieza | Detalle |
|---|---|
| Gráfica | AMD Radeon **RX 9070 XT**, 16 GiB de VRAM (RDNA 4) |
| CPU | AMD Ryzen 7 **9800X3D** (8 núcleos / 16 hilos, Zen 5, con AVX-512) |
| Placa base | ASUS **PRIME X870-P WIFI** (BIOS 1644, 03/2026) |
| RAM | **64 GB** DDR5 — Corsair Vengeance RGB, 6400 MHz, 2×32 GB (dual channel) |
| Almacenamiento | NVMe **Crucial T700 1 TB** (PCIe Gen5, `CT1000T700SSD5`): ahí viven los modelos, sus packs y la caché KV de disco (`/`, 184 GB libres a 13-11). |
| Sistema | Ubuntu Linux, kernel 7.0.0-48-generic (x86_64) en uso; las ejecuciones de noviembre se hicieron con 7.0.0-43 y las de octubre con 7.0.0-38 y 7.0.0-42 |
| Driver | amdgpu (sin ROCm del sistema; ver más abajo) |

Nota: donde otras notas hablan de "60 GB de RAM" se refieren a lo que el modelo llega a
ocupar en esta caja, no a la capacidad instalada (64 GB nominales). El informe del sistema
dice hoy **62,4 GiB utilizables** (`MemTotal` = 65.471.136 kB, verificado el 21-12); las
notas de noviembre citaban 61,2-61,4 GiB, cifra que no se repite con esta lectura.

## La rareza: la tarjeta se reporta como "gfx1200", no "gfx1201"

Las tarjetas RDNA 4 tienen dos nombres de arquitectura: **gfx1201** (Navi 48, la RX 9070)
y **gfx1200** (Navi 44). La distinción oficial llegó con ROCm; las librerías GPU (wheels
TheRock **7.10.0a20251120**) que Strata instala en su propio entorno Python (`venv`, sin
instalar ROCm en el sistema) **son anteriores a esa distinción** y en esta caja la
tarjeta aparece como **gfx1200**. El log del motor lo dice textualmente.

Consecuencia práctica: Strata empaqueta sus tablas de ajuste de rendimiento
(hipBLASLt) por nombre de arquitectura. Una tarjeta que se reporta con el nombre
hermano **no encuentra la tabla de su familia** y pierde la ruta rápida de prefill.
Ese es exactamente el caso de esta caja, y es el motivo del parche C1
([patches/](patches/)) y de la tabla recalibrada C2.

Nota (2026-10-27): el comprobador de hardware de Strata ya reporta la tarjeta como
gfx1201, pero el motor con esos wheels sigue arrancando como gfx1200. El motor lleva
compiladas **ambas** arquitecturas (`gfx1200;gfx1201`), así que el motor funciona igual;
lo que cambia es **qué tabla de ajuste encuentra**.

**Actualización (2026-10-30, con ROCm 10.3 propio): la sospecha "ROCm 10.x rotula gfx1201
en Linux" es falsa.** El runtime 10.3, su `rocminfo` y su propio afinador de hipBLASLt
siguen diciendo **gfx1200** en esta tarjeta; el rótulo gfx1201 que aparece en Windows es
del driver de Windows. Lo que da velocidad no es el nombre de la arquitectura: es el stack
BLAS más nuevo (chat +3,5 % al pasar de los wheels 7.10 a ROCm 10.3, ver
[LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md)). Los kernels nuevos de v0.2.9 para gfx12 (GDN
chunked) sí rinden igual aquí con el nombre "hermano".

## Dos avisos materiales sobre esta caja (21-12)

### El toolchain ROCm histórico está preservado en la caja; no hay vía pública garantizada para volver a descargarlo

Todos los motores de la era actual se compilan con el **SDK ROCm 10.3** del bundle de la caja: en
el entorno de la instalación están instalados los cinco paquetes `rocm-sdk-*` en versión
**`10.3.0a20261030`** (comprobado con `pip list` en el entorno `.venv-rocm103`), y el SDK de
desarrollo ocupa **4,4 GB** en `~/Strata-data/rocm-10.3` (comprobado con `du -sh`). Los builds no
pasan por el selector por defecto del instalador del port (`rocm_pick` solo aparece en
`terminal/setup.py` de Strata y trae una serie 7.x distinta): cada directorio de build fija
`CMAKE_HIP_COMPILER` apuntando derecho al bundle — los `CMakeCache.txt` de los árboles de build lo
dejan literal (`…/rocm-10.3/devel/_rocm_sdk_devel/lib/llvm/bin/clang++`) y `build.ninja` lo usa con
`--rocm-path` en el mismo sitio. Compilar no descarga ningún ROCm: se compila contra lo que hay en
disco.

Hay tres niveles de reproducibilidad y no conviene mezclarlos (la redacción anterior, «no es
reproducible desde fuera», era ambigua; corregida el 23-12):

| Qué se quiere hacer | Lo que realmente vale |
|---|---|
| Repetir el build en la máquina original | posible mientras sobreviva el bundle en disco |
| Repetirlo en otra máquina llevando el bundle | técnicamente posible; sujeto a las dependencias del entorno (el árbol del motor con su serie de parches, el venv con los cinco `rocm-sdk-*`, la tabla de ajuste) |
| Volver a descargar ese snapshot del feed público | no garantizado: el barrido de índices públicos del 21-12 no encontró ninguna versión `≥ 10.3.0a20261030` en los canales nightly ni en PyPI, y los índices nightly se podan (el máximo vivo hallado era `10.1.0a20260822` en `whl-multi-arch`; los mandos y sus salidas quedan en el registro de la caja de trabajo) |

**Identidad exacta de la copia preservada** (para reconocer ese bundle o comprobar la integridad de
una copia; medido en esta caja el 23-12): **16.878 ficheros**, **4.658.476.313 bytes**, sha256 del
manifiesto ordenado de ficheros `4851e317ffa5d983d3850d5c02adcb7eeae7fc2f710546f32d95d1beedbe5f79`.
Se reproduce con:

```sh
cd ~/Strata-data/rocm-10.3 && find . -type f -print0 | LC_ALL=C sort -z \
  | xargs -0 sha256sum | sha256sum
```

**Respaldo: lo que regía al escribir este aviso y lo que rige ahora.** El 21-12, cuando se escribió,
el guion de respaldo de ficheros de la caja cubría los perfiles de expertos y los packs de borrador
de `~/Strata-data` pero **no** `rocm-10.3` (verificado: cero coincidencias de `rocm` en el guion),
así que la copia única vivía en un solo disco. Desde el 23-12 el guion del árbol del motor
(`bench/backup-files.sh` de `~/Strata-upstream`) sí cubre el bundle `rocm-10.3` y el venv
`.venv-rocm103`, ambos por `rsync` al respaldo USB (verificado este 23-12 en el propio guion; ver
también [CREDITOS.md](CREDITOS.md)). Si el disco de la caja muere, el toolchain exacto sobrevive en
el USB.

**La tabla de ajuste va pegada al toolchain**: la tabla hipBLASLt 100500 que da velocidad
(ver más arriba y [RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md)) se generó con este SDK; cambiar de toolchain
exige volver a generarla.

**Actualización 27-12: el nightly `10.3.0a20261203` se evaluó y no se adopta.** Gates sobre
árboles nuevos: engine ctest 10/524 (tres candidatas nuevas sin atribuir: `arch_defaults_test`,
`native_dense_types_parity`, `r9700_suffix_sam_test`), py-serve verde, q4_lite sin baseline; y el
A/B en el brazo QFN salió **no comparable** (el chunk efectivo difiere con el mismo env y el
runtime nuevo no usa la tabla hipBLASLt). Decisión del usuario: seguir con `0.1.93.2` y el bundle
`10.3.0a20261030`; la línea nightly queda cerrada por ahora
([LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md)).

**Siguiente paso declarado (23-12, aceptado de [OBSERVACIONES-EXTERNAS.md](OBSERVACIONES-EXTERNAS.md))**:
escribir una **segunda receta solo con ROCm público** — compilar y medir en el árbol del motor
(`~/Strata-upstream`) — para que otro pueda reproducir la *arquitectura* aunque no las *cifras*
exactas de este repo. Sus resultados no serán idénticos y se etiquetarán como tales. Todavía no
está hecha.

### El límite de esta caja es la RAM, no la VRAM

> # **262.144**
> ### tokens de contexto admitido en una caja con 64 GB de RAM, y el techo no es lo que acota
>
> | lo que aguanta | la cifra |
> |---|---|
> | conversación real atendida | **222.943 tokens** (máximo vivo, 21-12) |
> | lo que sí acota | la guarda del espejo: **294 rechazos** al cerrarse el proceso; al capturar pide una **pendiente de ~15,3 KB por token** (no la media de un punto: ver el cuerpo) |
> | si el espejo no está | relectura en frío ≈ **tokens ÷ 3.300**: 221.955 tokens en **66,9 s** |
>
> *Letra pequeña: el techo alto se sostiene; lo que hay que medir es el aire en la RAM y cuántos
> clientes entran a la vez. Y esto va de hardware, no de banco: las cifras son el registro de la
> caja, acotado por sus líneas de `engine started` → [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md).*

Con la configuración actual (contexto 262.144, K/V en int8 con 16.384 celdas residentes y ventana
elástica, packs de expertos en RAM), la VRAM está **siempre llena por diseño**: a plena sesión se
ven 15.520 de 16.304 MiB en uso (sonda del panel de control el 21-12) y eso no es lo que acota el
contexto. Lo que acota es la RAM: durante una conversación de ~200k tokens el uso declarado del
sistema era **59,4 de 62,4 GiB** (sonda del panel de control del MCP, 21-12), y la guarda del espejo
en disco **pide del orden de 15 KB por token de conversación** al capturar. Nota de lectura, porque
aquí se mezclan dos cuentas distintas: **15.279 y 15.268 son pendientes de curva**, medidas como
diferencia entre dos puntos de captura del mismo proceso, no el resultado de dividir los MiB de un
punto entre sus tokens. Las dos parejas publicadas lo cuadran por diferencia: en el proceso del 21-12
(de 1.556 MiB para una entrada de 56.200 tokens a 3.988 MiB para una de 223.192) da
(3.988 − 1.556) × 1.048.576 ÷ (223.192 − 56.200) ≈ **15.271 bytes por token**, y en el del 20-12
(de 1.139 MiB para 27.534 a 4.060 MiB para 228.101) da la misma cifra; los valores exactos 15.279 y
15.268 salen de tramos comparables más estrechos dentro de cada proceso. Lo que no cuadra es la
**media** de cada punto suelto: 29,0 KB/token en el de 56.200 y 18,7 en el de 223.192, porque la
recta de esos dos puntos arranca con un intercepto de unos 740 MiB propios del proceso (aritmética
sobre las mismas cifras publicadas). Ver la entrada del 21-12 en [RESULTADOS-2112-series.md](RESULTADOS-2112-series.md).
El 21-12,
con siete sesiones concurrentes sobre el brazo, la cadena entera murió y volvió a arrancar sola; el
contador de muertes por memoria del kernel marcaba 4 (`oom_kill 4`, acumulado desde que la máquina está
encendida: no sé repartirlo entre esa noche y lo anterior). Traducción para quien
repita esta caja: **el techo de contexto alto se sostiene, pero hay que dejar aire en la RAM y
saber cuántos clientes van a entrar a la vez.**

## Cómo encaja el hardware en el rendimiento

Etiqueta de modelos: la producción actual es **IQ3_S**; **IQ3_XXS de Qwen3.8-Flash-Next** fue la
producción del 20-10 al 12-11 y quedó fuera de uso: el 21-12 ya no había ningún `.gguf` de ese
modelo en esa cuantización (`find ~ -xdev -iname '*iq3_xxs*.gguf'` → sin coincidencias). Ojo con
la homonimia: desde el 26-12 sí hay **IQ3_XXS de otras familias** — el cuarto brazo Qwen4
(`Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS`) y el brazo Muse-Glimmer — que no son el mismo modelo ni se
comparan con estas cifras. Ninguna de estas cifras es intercambiable entre modelos.

- Tamaños del modelo en disco (medidos el 13-11 sobre los shards GGUF de
  `~/Strata-data/models/`): **IQ3_S, 83,6 GB** (2 shards de 51+27 GiB); **IQ3_XXS, 75,8 GB**
  (44+27 GiB). Ninguno cabe en los 16 GiB de VRAM: Strata mantiene en la tarjeta lo que se
  usa a menudo (cache de expertos y KV residentes, que el motor autogestiona) y el resto
  queda en RAM, trayendo expertos por el PCIe.
- La sonda PCIe del propio motor mide en esta caja **entre 47,4 y 55,3 GB/s según el
  arranque** (rango observado en los logs de octubre y noviembre de los dos modelos). El
  motor no se queda en un número fijo: autoajusta `pcie_frac` con el ritmo real de traslado
  de bytes de expertos (en producción con IQ3_S se observó 0,40 → 0,45). El cuello de
  botella del chat son esos traslados expertos/PCIe, no la GPU: la palanca es la tasa de
  acierto de la cache de expertos (observada del 60-84 % en los logs).
- Las ranuras de la cache de expertos **no son un número fijo ni generalizable**: dependen
  del modelo y de la reserva de VRAM (`--vram-reserve-mib`, 1536 por defecto). Ejemplos
  medidos en los logs: con **IQ3_S** en producción (era v0.2.36) **4.105-4.121 ranuras (7,83-7,86 GiB)**; con v0.2.41 el rango es 2.969 → 3.975/3.976 con `STRATA_Q6_PACKED=0` (ver A17)
  (en un arranque con menos VRAM libre, 9,88 GiB en vez de ~10,2, bajó a 3.170); con
  **IQ3_XXS** y visión activada **5.025 (8,15 GiB)** y 3.710 (6,05 GiB) en el laboratorio
  con 3.072 MiB reservados.
- La caja tiene un **guard de RAM que ajusta el chunk de prompt al arrancar**; su umbral
  es interno del motor y **no lo publica en GiB**, así que aquí solo van los arranques
  observados: el 13-11, con ~8,8 GiB libres (producción en marcha), el motor bajó el chunk
  de 16.384 a 8.192; el 16-11 a las 14:37 lo bajó también con 57,8 GiB disponibles
  («faltaban ~2,7 GiB» según el registro, ver [RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md)); en cambio,
  las ejecuciones válidas del 14-11 partieron de 58,4 GiB y mantuvieron 16.384. Con esos
  tres datos **no se puede fijar el umbral** (la exigencia del motor varía con lo que
  estaba corriendo antes del arranque) y no lo afirmo.
  En los benches aquí se fuerza el chunk con `STRATA_GFX12_CHUNK=16` y se audita el
  `server.log` de cada ejecución. Consecuencia práctica: dos ejecuciones grandes solo son
  comparables si la máquina estaba en condiciones parecidas al arrancar.
