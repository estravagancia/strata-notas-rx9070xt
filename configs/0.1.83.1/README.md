# Configs de la era v0.2.33 (motores `0.1.83` / `0.1.83.1`, desde el 16-12)

Selección representativa de los brazos en uso, con sus launchers. Convención de nombres de
esta etapa: los brazos activos van **sin sufijo de versión**; los sustituidos se archivan en
`terminal/_old/` de nuestro espacio de trabajo. Todos comparten datos y componentes bajo
`~/.local/share/strata/components/engine/`.

| Fichero | Qué es |
|---|---|
| `strata-iq3_s-vision-up.json` | brazo principal IQ3_S con visión (contexto 94.000, DFlash2 pack `strata1.q4_0-selq4`, caché de conversación en disco persistente con escritor asíncrono) sobre el componente instalado `0.1.83.1` |
| `strata-qwen4-xlq8-vision.json` + `run-strata-qwen4-xlq8-vision.sh` | brazo Qwen4-35B-A3B **UD-Q8_K_XL** con visión: motor principal con geometría q4_lite (no el host `strata-q4-lite`, retirado por upstream en v0.2.34), drafter DFlash2 w4 adoptado el 17-12, vector de control de velocidad y contexto >64k verificado en vivo |
| `strata-iq3_s-journal-test.json` + `run-strata-iq3_s-journal-test.sh` | brazo experimental del **journal KV propio** (`STRATA_JOURNAL_KV=1`, binario de la rama `local/journal-kv-0233`, contexto 131.072): el launcher documenta qué greps auditar en el log y el rollback |

## Saneado (regla del repo, ampliada el 18-12)

En estas copias se ha sustituido la `"host"` de la red local por `"127.0.0.1"`. Rutas y
puertos quedan intactos: el puerto de producción es 8081 y los de bench 8094–8103.

## Notas de contenido
- La clave de compatibilidad de la caché de conversación en disco incluye **todos los argv y
  el env** del engine: cambiar un flag o una ruta de perfil entre reinicios descarta la
  caché (prefill en frío). Los configs declaran `--conversation-cache-dir` por brazo.
- El vector de control (`--cvec-mode`/`--cvec-dir` + el `.gguf` de proyección en
  `terminal/data/experimental-speed-projection/`) está activo en los dos brazos de producción
  publicados aquí (IQ3_S visión y Qwen4 XLQ8 visión); verificado grepeando estos configs.
- Perfiles de expertos aprendidos (`expert-profile-learned-*.bin`): se reaprenden en cada
  arranque con `--expert-profile-save`; el A/B del 17-12 no justificó cargarlos (ver
  [benches/0.1.81-0.1.83/](../../benches/0.1.81-0.1.83/2026-12-17-profile-learned-qwen4/)).
