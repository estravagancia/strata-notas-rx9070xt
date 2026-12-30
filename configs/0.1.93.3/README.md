# Configs de la era v0.2.41 + portes (motor `0.1.93.3`, desde el 30-12 10:36)

Los brazos alineados a la base v0.2.41 con **tres portes sueltos adoptados** encima (tramo P17 de la
era actual, estrategia nueva: la base queda **congelada** y se portan correcciones de upstream una a
una). El motor es el componente instalado `0.1.93.3-linux-x86_64-hip-local`: tag v0.2.41 + nuestra
serie re-plantada + los tres portes + stamp local. La cadena, los gates, el A/B que dio los portes
por neutros y la promoción a componente están en el octavo addendum de
[CAMBIO-DE-ERA-ADDENDUM-08.md](../../CAMBIO-DE-ERA-ADDENDUM-08.md).

| Fichero | Qué es |
|---|---|
| `strata-iq3_s-vision-up-spec5kv16.json` + `run-strata-iq3_s-vision-up-spec5kv16.sh` | brazo en producción: el mismo de `configs/0.1.93.2/` con **una sola diferencia real** (diff verificado el 30-12 contra la config viva de la caja): los dos `exe` apuntan al componente `0.1.93.3`. Los `args` y el `env` (incluido `STRATA_Q6_PACKED=0` y el suelo `--conversation-cache-min-free-mib 256`) quedan idénticos |

## Qué cambia dentro del motor (no en la config)

La serie `local/up15-rebase-0241` avanzó por fast-forward hasta `d54676f46` y el stamp `c539885a1`
pone la versión en `0.1.93.3`. Lo adoptado son tres correcciones de upstream portadas una a una:

- `ea1392578` (← upstream `96c093d49`, #11228): conversación spill — conserva un snapshot idéntico
  que se descartaba en `drop_superseded`. Protege el subsistema kv-disk/journal nuestro.
- `50bf2d73f` (← upstream `521f582cf`, v0.2.46): el guard contra el `#879` (logits NaN/Inf por
  packing Q8_0 in-place en tarjetas ≤20 GiB — la ficha upstream cita esta RX 9070 XT). Con nuestros
  densos Q6_K el guard es inerte aquí (inferencia por la auditoría de switches del 26-12, sin sonda
  específica), pero el defecto existe: salió 9 veces en nuestro registro entre el 16-12 y el 22-12.
- `4b43152b0` (← upstream `8f301fa62`, #11144/#11150): serve — conserva los argumentos numéricos de
  las tool-calls y añade `charset=utf-8` a las respuestas JSON/SSE. Afecta a la API que usamos a diario.

Descartado quedó `f9d15a26f` (banderas NaN en ventanas >32 filas): eslabón de una cadena de cuatro
parches del mismo fichero, portado solo rompe `draft_policy_test`. El revert `d54676f46` lo deja fuera.

## Avisos para quien copie esta config

- Cambiar el `exe` **descarta el espejo en disco del brazo una vez** (la clave incluye argv +
  entorno): el primer arranque paga el prefijo en frío y el siguiente ya restaura.
- Los absolutos de tok/s **no cruzan la frontera a `0.1.93.3` sin re-establecer baseline** (aviso de
  la propia promoción). La capacidad (`slots`) de los arranques del 30-12 no se buscó.
- La comparación entre motores la separa el corte de era: esta versión sigue siendo v0.2.41 en base,
  pero **no es binariamente igual** a la `0.1.93.2` publicada el 22-12.

## Saneado (regla del repo)

En esta copia se ha sustituido la IP LAN de la caja por `"127.0.0.1"`. Rutas y puertos quedan
intactos: el puerto de producción es 8081. Los brazos Qwen4 no forman parte de esta carpeta: siguen
en el árbol `build-rocm103d-0236b-mmb-q4lite` (era v0.2.36, en `configs/0.1.87.2/`) a la espera de
decisión. El brazo glimmer sigue sin mediciones.

## Rollbacks

El componente `0.1.93.2` queda instalado como rollback inmediato, y los configs previos de los cinco
brazos IQ3_S en `terminal/_old/*.pre-01933` (sondeado el 30-12 con `ls` de la carpeta de
componentes). Rollbacks más atrás: `0.1.87.2`, `0.1.87.1`, `0.1.85.1`, `0.1.84.1`, `0.1.83.1`. A
nivel de serie, la vuelta atrás es `git branch -f local/up15-rebase-0241 pre-ports-up15-20261230`
(tag sobre `5a9eefc88`, el tip anterior a los portes).
