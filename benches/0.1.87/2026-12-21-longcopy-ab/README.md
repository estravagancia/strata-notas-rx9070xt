# Control negativo: copias literales largas vs `STRATA_ROUTE_TAIL_SKIP` — `0.1.87.2` (21-12)

**Por qué.** Un fenómeno observado en sondas de texto del mismo día: al pedir al motor la copia
literal de un texto largo, a partir de cierto tamaño la salida se truncaba a la mitad o devolvía
un texto incompleto. El sospechoso con knob era el `STRATA_ROUTE_TAIL_SKIP` que acabábamos de
adoptar, así que se probó con la misma pareja de brazos.

**Método.** Script autocontenido `bench/ab-longcopy-clean.sh` (protocolo `ventana-limpia` (hoy; entonces se llamaba `bench-limpio`): OpenCode
y producción parados) con **payloads fijos y versionados** `bench/data/longcopy-{13k,20k}.txt`
(rebanadas de `docs/DETAILS.md`): 8 intentos por cara, greedy. Cara OFF en 8097, cara ON en
8096, brazos alineados al componente `0.1.87.2`. El env real de cada cara se verificó leyendo
`/proc/<pid>/environ` (ON: `STRATA_ROUTE_TAIL_SKIP=7`; OFF: ausente), no confiando en el config.

**Identidad auditada en dos niveles** (args y env del engine, y claves del serve): idénticos
salvo dos rutas (perfil y kv-disk) y las diferencias deliberadas —el knob, el puerto y el nombre
de modelo—; misma pauta de muestreo y `reasoning_budget_tokens` igual en los tres casos. Los
brazos de bench no llevan lector de visión (es un proceso hijo de CPU, no interviene en copias
de texto). Al terminar, la producción se relanzó con el argv y el cwd capturados antes de matarla
(`production.argv`, `production.cwd`, `serve-restart.log`).

**Resultado.**

| cara | intentos | exactas | con diff | bucle sin terminar |
|---|---|---|---|---|
| OFF (sin knob) | 8 | **8/8** | 0 | 0 |
| ON (`TAIL_SKIP=7`) | 8 | **8/8** | 0 | 0 |
| control en la producción viva, mismos payloads | 4 | **4/4** | 0 | 0 |

**Qué significa.** El knob queda **exonerado** de ese fenómeno, y el fenómeno **no se reproduce**
con la receta actual y payloads fijos en contexto limpio. La tabla está en `script.log` (líneas
finales) y los datos crudos en `longcopy-{off,on}.json` y `produccion-longcopy-fijas.json`.

**Lo que queda abierto (y por qué no lo cerramos).** Al re-leer las sondas del mismo día que
sí habían fallado, esas fallas se concentraban en payloads sacados de sesiones reales del
asistente, que **no se versionaron**. El único eje no probado es el *contenido* del payload. La
afirmación «las copias largas fallan siempre» queda corregida por esta ejecución. Trampa
registrada: versionar los payloads de las sondas en el momento, si no, la atribución no se
puede cerrar después.

## Saneado y cómo auditar

En las copias publicadas se sustituyó la IP LAN por `127.0.0.1`; lo demás queda crudo.
Re-auditar: en la caja de trabajo, `bash bench/ab-longcopy-clean.sh` (repite las dos caras con
los mismos payloads versionados; requiere parar la producción).
