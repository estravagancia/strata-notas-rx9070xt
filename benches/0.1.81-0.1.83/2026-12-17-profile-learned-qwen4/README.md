# A/B perfil de expertos uniforme vs aprendido — Qwen4 XLQ8 (17-12)

El motor puede aprender un perfil de enrutado de expertos durante el uso real
(`--expert-profile-save`) y cargarlo en el arranque siguiente en lugar del perfil estático
uniforme (`expert-profile-40x256.bin`). Se midió si el perfil aprendido (guardado el 16-12
tras uso real) compensaba.

## Brazos
- `bench/bench-qwen4-xl-profile-uniform.json` / `-learned.json`: exe idéntico
  (`0.1.83.1`, q4_lite sobre el motor principal), mismo brazo Qwen4 XLQ8, única diferencia
  el fichero `--expert-profile`. Suite corta, puertos consecutivos con producción intacta.

## Resultado (run2; Δ learned vs uniform)
| métrica | uniform | learned | Δ |
|---|---|---|---|
| chat media-9 tok/s | 91,96 | 91,77 | −0,2 % |
| decodificación 4K tok/s | 82,6 | 89,2 | **+8,0 %** (run1: +6,9 %) |
| decodificación 16K tok/s | 100,0 | 96,2 | **−3,8 %** (run1: −3,4 %) |
| agente media / mediana tok/s | 100,27 / 97,70 | 101,98 / 102,20 | +1,7 % / +4,6 % (run1: +0,3 % / −0,3 %) |

Gana en 4K de forma consistente entre runs y pierde en 16K también consistentemente; chat
plano y agente contradictorio entre runs. **Sin ganancia neta demostrable** → los tres
configs Qwen4 siguen cargando el perfil uniforme. Decisión del 17-12.

## Controles
- `audit-profile-uniform-learned.txt` (`bench/audit-bench.py`): slots 2084 en ambos,
  dlopen=0 FATAL=0; acierto de caché idéntico (71,3 %). El brazo learned muestra
  `discards_init=43`: al arrancar descartó entradas guardadas por la otra cara porque la
  clave de compatibilidad de la caché en disco incluye el argv completo (mecanismo ya
  documentado con `--conversation-cache-persist`).
