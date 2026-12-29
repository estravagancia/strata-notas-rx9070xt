# Configs de la era v0.2.36 (motores `0.1.87.1` y `0.1.87.2`, desde el 21-12 14:55)

Selección representativa de los brazos alineados a la era `.36`. El motor de la era es primero el
componente instalado `0.1.87.1` (tag `v0.2.36` + nuestra serie re-plantada) y desde el 21-12 el
`0.1.87.2`, que añade **nuestro arreglo del índice del espejo en disco** (ver
[la portada de resultados](../../RESULTADOS.md)). Los brazos Qwen4 apuntan al árbol de build
`build-rocm103d-0236b-mmb-q4lite` (creado el 23-12 con el arreglo del índice del espejo, validado
con el replayer propio; el `-0236-mmb-q4lite` queda como vuelta atrás). Los configs reales conservan sus backups en
`terminal/_old/*.pre-871` y `*.pre-01872`.

| Fichero | Qué es |
|---|---|
| `strata-iq3_s-vision-up-spec5kv16.json` + `run-strata-iq3_s-vision-up-spec5kv16.sh` | brazo en producción (8081) al documentarse esta era: IQ3_S con visión, `--spec 5`, 16.384 celdas K/V residentes junto a la ventana elástica (`--kv-grow` + `--kv-resident 16384`), contexto **262.144**, kv-disk propio y suelo de RAM libre para el espejo (`--conversation-cache-min-free-mib 128`) |
| `strata-iq3_s-vision-up.json` + `run-strata-iq3_s-vision-up.sh` | hermano IQ3_S con visión «clásico» (contexto 131.072, `--spec 6`), ventana K/V elástica sin reserva fija |
| `strata-qwen4-xlq8-vision.json` + `run-strata-qwen4-xlq8-vision.sh` | brazo Qwen4-35B-A3B UD-Q8_K_XL con visión: exe del árbol `-0236b-mmb-q4lite` (geometría q4_lite, con el arreglo del índice), drafter DFlash2 w4, contexto **262.144**, `STRATA_ROUTE_TAIL_SKIP=7` + `STRATA_ADAPT_MID=1` y suelo de RAM 256 MiB (pase del 23-12) |

## Saneado (regla del repo)

En estas copias se ha sustituido la IP LAN de la caja por `"127.0.0.1"`. Rutas y puertos quedan
intactos: el puerto de producción es 8081 y los de bench 8094–8103.

## Difusiones reales contra la copia [`0.1.85.1/`](../0.1.85.1/) (campo a campo, no de memoria)

- **exe**: `0.1.85.1` → `0.1.87.2` en los dos brazos IQ3_S, incluido el lector de visión
  `strata-vision`. En el Qwen4 cambia el árbol: `-0235-mmb-q4lite` → `-0236-mmb-q4lite`, y esta
  copia ya refleja el pase del 23-12: árbol `-0236b-mmb-q4lite` (con el arreglo del índice),
  contexto 262.144, `STRATA_ROUTE_TAIL_SKIP=7`, `STRATA_ADAPT_MID=1` y suelo 256 MiB.
- **`--max-context` del brazo en uso**: 236.000 → **262.144**. La escalera completa está en el
  log del brazo, con marca de tiempo: 131.072 (hasta el 20-12 00:18) → **236.000** (20-12 00:21,
  la sesión medida de 227.876 tokens) → **256.000** (20-12 09:15) → **200.000** (21-12 12:20) →
  **262.144** (21-12 19:36). Cada escalón es una decisión del usuario; el log dice
  `KV streaming: 16384 of <techo> cells per QSA` en cada arranque.
- **`--conversation-cache-min-free-mib 256`**: aparece solo en el brazo spec5kv16 (valor vigente
  desde el 22-12 23:27; hasta entonces fue 128). Es el suelo de
  RAM libre que admite la captura del espejo en disco; la decisión explícita del usuario fue
  dejarlo solo en ese brazo. Procedencia: **el flag viene del port de la rama `prod/q4dec-readpool`
  de Vop3p** (no es desarrollo nuestro); lo nuestro fueron los valores —bajar el suelo de fábrica 2.560 →
  1.024 → 128 MiB, porque con el de fábrica el espejo no llegaba a escribir, y **subirlo a 256 el
  22-12** tras la presión de RAM de las sesiones largas, otra decisión del usuario (ver
  [CREDITOS.md](../../CREDITOS.md)).
- **`STRATA_ROUTE_TAIL_SKIP: "7"`**: nuevo en el env de los dos brazos IQ3_S de esta carpeta
  (adoptado tras el A/B y su gate de calidad; muestra publicada en
  [`benches/0.1.87/`](../../benches/0.1.87/)); el 23-12 pasó también a los brazos Qwen4 tras su
  propio A/B en esa familia (runs en el clon).
- **`slot_save_path`**: de `~/Strata/sessions` a `~/Strata-data/sessions` (los espacios de
  sesión pasan a convivir con los datos, no con la instalación histórica).

## Notas de contenido

- **Qué cambió de motor a motor**: la serie propia (journal KV F1–F6, escritor asíncrono con el
  ajuste ADR-U10, la variante mmB de IL-mmvq y las guardas del bucle del agente) se re-plantó
  sobre `v0.2.36` **sin un solo conflicto**; el arreglo del índice del espejo entró en `0.1.87.2`
  (commits `b4ab5b803` del arreglo y `52ff5940d` del stamp). Los `0.1.85.1` y `0.1.87.1` quedan
  instalados como vueltas atrás.
- **Los árboles de los Qwen4 no llevaban el arreglo del índice** (así quedó declarado al documentar
  esta era; a ese brazo solo le afecta en sesiones muy largas con espejo en disco). El 23-12 se
  creó `-0236b-mmb-q4lite` con el arreglo, validado con el replayer de la caja; los árboles viejos
  quedan como rollbacks.
- **Cada arranque con exe o env nuevo descarta el kv-disk del brazo** una vez (prefill en frío
  una sola vez); por eso cada brazo lleva su directorio propio,
  `kv-disk/iq3_s-vision-up-spec5kv16`.
- **Journal y escritor asíncrono siguen en todos**: `STRATA_JOURNAL_KV=1` +
  `STRATA_DISK_CACHE_ASYNC=1`, como en la era anterior.
