# Configs de la era v0.2.41 (motor `0.1.93.2`, desde el 24-12 11:00)

Selección representativa de los brazos alineados a la base v0.2.41 (tramo **P17** de la era actual).
El motor es el componente instalado `0.1.93.2-linux-x86_64-hip-local`: tag v0.2.41 + nuestra serie
re-plantada (journal KV F1–F6 + escritor asíncrono + variante mmB de IL-mmvq **re-plantada sobre el
código nuevo** + arreglo del índice del espejo + guards y stamp local). La cadena, los gates y el
coste en VRAM medido de este cambio de base están en el séptimo addendum de
[CAMBIO-DE-ERA-ADDENDUM-07.md](../../CAMBIO-DE-ERA-ADDENDUM-07.md).

| Fichero | Qué es |
|---|---|
| `strata-iq3_s-vision-up-spec5kv16.json` + `run-strata-iq3_s-vision-up-spec5kv16.sh` | brazo en producción: el mismo de `configs/0.1.87.2/` con **tres diferencias reales** (diff verificado): los dos `exe` apuntan al componente `0.1.93.2` y el `env` añade **`STRATA_Q6_PACKED=0`** |

## La línea nueva del `env`, y por qué

`STRATA_Q6_PACKED=0` desactiva el empaquetado en VRAM que v0.2.37+ trae de fábrica (cabezal de
salida + cabezal del borrador MTP + 128 matrices densas Q6_K). Coste medido del rebase sin tocarlo:
el caché de expertos bajó de **4.058 a 2.969 slots** (−26,8 %). Apagándolo volvió a **3.975 / 7,59
GiB** (+1.006, arranque del 24-12 12:25). La cuenta completa, el A/B que NO fue comparable y la verificación en vivo están en
[LO-QUE-FUNCIONO.md](../../LO-QUE-FUNCIONO.md) A17. **Cierre y espejo (27–28-12):** el A/B de
velocidad con chunk fijado no se corre (decisión del usuario; el beneficio en tok/s queda sin
medir por decisión, el coste en acierto es ≈ −10 pp con `=1`: h 61,9–65,3 % frente a 75,1 %), y
`STRATA_Q6_PACKED=0` se espejó a los 9 brazos operativos (5 IQ3_S + 4 Qwen4; fuera `journal-test`
y el brazo glimmer), con rollback por brazo en `terminal/_old/<config>.pre-q6packed-mirror`.

Dos avisos para quien copie esta config:

- Cambiar el `env` o el `exe` **descarta el espejo en disco del brazo una vez** (la clave incluye
  argv + entorno): el primer arranque paga el prefijo en frío y el siguiente ya restaura.
- La capacidad del caché de expertos de esta receta (`3976 slots / 7,59 GiB` en el arranque vivo del
  26-12) **no es comparable en valores absolutos** con las de `0.1.87.2` ni anteriores.

## Saneado (regla del repo)

En esta copia se ha sustituido la IP LAN de la caja por `"127.0.0.1"`. Rutas y puertos quedan
intactos: el puerto de producción es 8081. Los brazos Qwen4 no forman parte de esta carpeta: siguen
en el árbol `build-rocm103d-0236b-mmb-q4lite` (era v0.2.36, en `configs/0.1.87.2/`) a la espera de
decisión.

## Rollbacks

`0.1.87.2`, `0.1.87.1`, `0.1.85.1`, `0.1.84.1` y `0.1.83.1` quedan instalados como componentes
reversibles (sondeado el 26-12 con `ls` de la carpeta de componentes). Los configs reales de la caja
conservan sus backups en `terminal/_old/` (`*.pre-01932` y `*.pre-q6packed`).
