# Configs de la era v0.2.34 (motor `0.1.84.1`, desde el 18-12 por la tarde)

Selección representativa de los brazos alineados a la era `.34` tras cerrarse P14 (ver
[benches/0.1.84/](../../benches/0.1.84/): A/B del motor nuevo sin regresión). Los configs
reales conservan backups `*.json.pre-841` en el espacio de trabajo; aquí van las copias ya
alineadas, con sus launchers.

| Fichero | Qué es |
|---|---|
| `strata-iq3_s-vision-up.json` + `run-strata-iq3_s-vision-up.sh` | brazo IQ3_S con visión sobre el componente instalado `0.1.84.1` (serie propia re-plantada sobre v0.2.34: journal KV F1–F6 + escritor asíncrono ADR-U10 + mmB IL-mmvq), DFlash2, caché de conversación en disco |
| `strata-iq3_s-up-cvec-on.json` + `run-strata-iq3_s-up-cvec-on.sh` | brazo IQ3_S sin visión con vector de control de velocidad y perfil de expertos aprendido, contexto 131.072; es el brazo que estaba en producción (8081) al documentarse esta era (`readlink /proc/<pid>/exe` = componente `0.1.84.1`) |
| `strata-qwen4-xlq8-vision.json` + `run-strata-qwen4-xlq8-vision.sh` | brazo Qwen4-35B-A3B UD-Q8_K_XL con visión: exe del árbol `build-rocm103d-0234-mmb-q4lite` (geometría q4_lite; el host `strata-q4-lite` fue retirado por upstream en v0.2.34), drafter DFlash2 w4 |

## Saneado (regla del repo)

En estas copias se ha sustituido la IP LAN de la caja por `127.0.0.1`. Rutas y puertos
quedan intactos: el puerto de producción es 8081 y los de bench 8094–8103.

## Notas de contenido
- **Journal KV en todos los brazos**: el env `STRATA_JOURNAL_KV=1` viene activado en los
  configs desde la promoción del 18-12 («está funcionando bien, así que en todos»). Sigue
  siendo opt-in por env; lo que cambió es que nuestros brazos lo encienden. Con F6, un delta
  que no cabe en el presupuesto se registra (`journal delta of … exceeds the compaction
  budget; whole write instead`) y cae a escritura completa: ruta normal, no error.
- **Trampa nueva de la era**: cambiar el serve (código del checkout) también descarta el
  kv-disk — el serve nuevo inyecta env nuevas al engine y la clave de compatibilidad incluye
  argv+env. Cada pase de era cuesta un prefill en frío por brazo, igual que un exe nuevo.
- El brazo `-up-cvec-on` carga `--expert-profile …/expert-profile-learned-iq3s-cvec-on.bin` +
  `--control-vector-scaled …:1.0`: para IQ3_S el perfil aprendido sí está en uso (el descarte
  del 17-12 fue el A/B en Qwen4 XLQ8, ver [benches/0.1.81-0.1.83/](../../benches/0.1.81-0.1.83/2026-12-17-profile-learned-qwen4/)).
