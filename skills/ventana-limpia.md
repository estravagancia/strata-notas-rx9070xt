---
name: ventana-limpia
description: Protocolo general para ejecutar CUALQUIER tarea con todos los recursos de la máquina libres (OpenCode y el servidor local parados durante la ejecución): benches comparables, compilaciones, suites de tests, replays, A/B. El bench NO es obligatorio: si la tarea no indica un bench, no se corre ninguno. Usar cuando se quiera medir rendimiento de un servidor o modelo local de forma comparable, o al adaptar este protocolo a un caso nuevo.
---

# Ventana limpia (protocolo general)

> [!NOTE]
> Renombrada el 23-12 desde `bench-limpio` a petición del usuario («la palabra bench despista»):
> el protocolo no es de benches, es de **recursos libres**. Mismo contenido con el nombre viejo en
> el historial de este repo.

Esto es un protocolo para que el propio agente de OpenCode corra benchmarks de
cualquier servidor local **sin contaminarse**. La razón es una medida de esta
caja: la sesión del asistente (~130k tokens) mueve ~10 tok/s los benches del
motor que sirve esa misma sesión, y con diferencias pequeñas puede invertir el
veredicto. Por eso: **para medir en serio, el consumidor del motor tiene que
estar parado durante la medición**.

Origen: destilado del A/B que dio origen a este protocolo (documentado en este
repo). Aquí está solo la parte portable.

## Cómo usarla con OpenCode

Copia este contenido como una skill de OpenCode: un directorio de skills (por
ejemplo `~/.config/opencode/skills/ventana-limpia/`) con un fichero `SKILL.md`.
El bloque del principio (`name` y `description` entre las líneas `---`) es el
frontmatter que OpenCode lee para ofrecer la skill; vale tal cual.

## Los 3 parámetros de cualquier caso nuevo

El protocolo solo necesita que definas:

1. **PARAR**: patrón de proceso del servidor o servicios a matar y verificar con `pgrep`.
2. **ARRANCAR**: comando o launcher del brazo a medir + señal de listo (p. ej.
   `curl /health` con `"loaded": true`, timeout generoso).
3. **MEDIR**: herramienta de bench, URL y dónde guardar los JSON por pasada.

## Esqueleto del script (autocontenido, desprendido)

```bash
#!/bin/bash
# bench-clean.sh — mide un servidor local sin OpenCode en marcha.
# Uso: bench-clean.sh [pasadas] [sessionID]
set -u
PASSES="${1:-5}"; SESSION="${2:-}"
LOG=/tmp/opencode/bench-clean-$(date +%H%M).log; RESULTS=<dir persistente>
PURL=<URL del servidor>
mkdir -p "$RESULTS"; exec 3>>"$LOG"
say(){ echo "[$(date '+%F %T')] $*" | tee -a "$LOG" >&2; }
say "=== inicio (pid $$) ==="; sleep 15   # dejar terminar la respuesta que lanzó el script
# 1) matar OpenCode (me corta a mí) y verificar
pkill -x opencode; pkill -f 'opencode serve --service'; pkill -f 'opencode-pty'
# 2) dejar el sistema a cero: matar lo que vaya a medir/competir, verificar pgrep vacío, dormir
# 3) por cada brazo: arrancar, esperar "listo", VERIFICAR flags reales del engine:
#    tr '\0' ' ' < /proc/$(pgrep -f <patrón> | head -1)/cmdline | grep -oE '<flags a auditar>'
# 4) correr $PASSES pasadas del bench guardando $RESULTS/<brazo>-<n>.json
# 5) dejar en marcha lo que deba quedar de producción y REABRIR la ventana:
setsid nohup gnome-terminal --title="OpenCode" -- bash -lc "opencode ${SESSION:+-s }$SESSION; exec bash" &
say "=== DONE; analizar $RESULTS/*.json (medianas por métrica + tabla) ==="
```

El paso 5 usa `gnome-terminal` como ejemplo: cada escritorio usará su propio
lanzador (konsole, kitty, xterm...).

## Reglas duras (todas verificadas en el caso origen)

- Lanzar SIEMPRE `setsid nohup bash script.sh ... &`: si el script nace hijo del
  servicio de OpenCode, su propio `pkill` lo mata antes de medir.
- El aviso del harness NO llega (OpenCode muere a mitad). La señal de vuelta es
  la ventana que abre el script o `opencode -c`; el RESUMEN queda en el log, no
  en stdout del harness.
- Verificar los flags reales del motor desde `/proc/<pid>/cmdline`, nunca desde
  el config: hay claves que reescriben args (en nuestros servers, por ejemplo,
  la clave de borrador).
- Pasadas: 5 si la diferencia esperada <5 tok/s (dispersión típica ±3–5);
  quedarse con la MEDIANA por métrica y listar los valores de cada pasada;
  aserciones (needle/CoW) 5/5 o declarar el fallo.
- **Suelo de ruido propio, medido el 30-12**: el MISMO ejecutable contra sí mismo dentro de
  una sola ventana (orden A-B-B-A, perfil sembrado idéntico) varía **±5…10 % en decodificación
  y ±8 % en chat** con la suite corta. Con dos ejecuciones por brazo y esa suite no se resuelven
  efectos menores de ~10 %; si hace falta un A/B fino, usar la suite larga o la métrica con menos
  ruido propio (**dec 4K: ±3 %**, frente a ±19 % en 16K y ±12 % en agente). Un «no hay cambio»
  solo se puede afirmar con controles del mismo día, no comparando con los valores de otra jornada.
- Al analizar resultados, anclar los globs al número de pasada
  (`<brazo>-\d+.json`): los prefijos compartidos mezclan variantes (visto: un
  n=10 falso).
- `pgrep` con ruta absoluta no ve procesos lanzados con ruta relativa: usar
  patrones de substring (`serve/server[.]py`).
- Un cambio de argv/exe invalida cachés persistentes del brazo: la 1ª pasada
  tras un config nuevo puede llevar un prefill en frío (outlier); no excluirlo
  sin decirlo.

## Cierre del ciclo

Al volver: medianas de los JSON (python `statistics.median` por métrica), tabla
comparativa con lo ya medido, y nota de qué quedó como producción. Etiquetar
inferencias y salvedades de comparabilidad (arranque en frío, carga ajena).

## Cuándo NO aplica este protocolo

Si lo que quieres es una cifra de **uso real** (lo que hacía el motor mientras trabajabas), no hace
falta banco ni parar nada: se lee el registro del brazo. En este repo hay una guía con los mandos
exactos y sus avisos —`MEDIR-SIN-BANCO.md` en la raíz (ruta absoluta en la caja:
`~/strata-notas-rx9070xt/MEDIR-SIN-BANCO.md`)—. Lo que no se debe hacer es mezclar las dos varas: una
medida observacional no es comparable con una mediana de banco, y en los textos de este repo cada una
va etiquetada con su método.

---

Nota de seguridad: el script PARA OpenCode para medir y lo reabre al terminar;
si algo falla a mitad, el resumen queda en el log del script
(`/tmp/opencode/bench-clean-*.log`), no en la conversación.
