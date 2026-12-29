# Addendum 5 (21-12-2026): v0.2.36 adoptada — motores `0.1.87.1` y `0.1.87.2`

> Índice de la serie: [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md) (el corte original y la tabla de addenda).
> Anterior: [Addendum 4 (20-12-2026): v0.2.35 adoptada — motor `0.1.85.1`](CAMBIO-DE-ERA-ADDENDUM-04.md) · Siguiente: [Addendum 6 (22-12-2026): la era `.36` se revisó contra las bases nuevas — y decidí **no** avanzar](CAMBIO-DE-ERA-ADDENDUM-06.md)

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
- **Una idea externa que pasó el filtro: `STRATA_ROUTE_TAIL_SKIP` (+19,45 % chat).** La traje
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
  decide si merece la pena leer el espejo en disco; lo implementé como knob propio opt-in y lo
  probé en dos fases más un caso dirigido. La cadena completa sí funciona (el espejo restaura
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
  52 GiB de RAM de esa máquina. El pack que probé (Ultra) **venía con el propio motor**; su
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
  MTP blk.40. No lo re-planté en este tramo: **la decisión de la micro-era siguiente es del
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

