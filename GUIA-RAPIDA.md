# Guía rápida: qué copiar de aquí si quieres intentarlo en tu caja

Lo que se puede copiar de este repo **no son las cifras**: son las decisiones. Las cifras son
de esta máquina concreta, con su tarjeta, su RAM y su cuantización; las decisiones funcionan en
cualquiera.

> [!IMPORTANT]
> Si vienes a por la receta exacta: **el toolchain histórico está preservado en la caja de
> origen, pero no hay una vía pública garantizada para volver a descargarlo.** El paquete de
> ROCm con el que compila esta caja (`10.3.0a20261030`) ya no está en ningún índice público (los
> índices nightly se podan) y no viaja en este repo: quien no sea esa máquina tiene que aceptar
> otro toolchain o conseguir ese bundle. Y la tarjeta se reporta con el nombre de una
> arquitectura «hermana». Los tres niveles de reproducibilidad, con sus sondas, en
> [HARDWARE.md](HARDWARE.md).

## Qué hace falta, dicho sin rodeos

- Una gráfica AMD RDNA 4 o RDNA 3.5 (la rareza del nombre de arquitectura es más común de lo
  que parece).
- **RAM del sistema abundante.** En esta caja el techo lo pone la RAM, no la VRAM: cada token de
  conversación cuesta unos 15.300 bytes de espejo[^1]. Con 64 GB, las conversaciones de
  150.000 tokens ya se quedan sin margen.
- Tiempo para medir. Sin mediciones propias, lo que leas aquí — incluido lo que cuento yo — es una
  anécdota, no una medida.

## Los seis pasos que seguiría si volviera a empezar

1. **Aprenderse el raro del hardware antes de tocar nada.** `HARDWARE.md` y las notas de
   arquitectura: en octubre perdí tiempo buscando fallos que eran el nombre de la tarjeta.
2. **Anclarse a un tag oficial y no tocar el checkout viejo.** Nuestro clon vive aparte y
   comparte datos, no historia (decisiones ADR-U01 y ADR-U02, en [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md)).
3. **Sondear el rebase en seco antes de compilar.** Un rebase de prueba que solo cuenta
   conflictos: es lo que me dijo el 22-12 que `v0.2.38` no valía la pena todavía
   (sexto addendum de [CAMBIO-DE-ERA-ADDENDUM-06.md](CAMBIO-DE-ERA-ADDENDUM-06.md)).
4. **Compilar y pasar las suites del proyecto, no solo las nuestras.** Un gate verde del
   proyecto es la señal de que tu serie no rompió nada.
5. **Medir en consola fría y con dos ejecuciones.** El protocolo está escrito para que lo
   instale tu agente: [skills/ventana-limpia.md](skills/ventana-limpia.md). La primera ejecución
   es calentamiento y se descarta.
6. **Anotar qué era lo único que difería entre las dos caras.** Si no puedes escribir esa
   frase, no has medido una comparación: has mirado dos números.

Los lanzadores reales de la configuración actual están en [configs/0.1.93.3/](configs/0.1.93.3/);
la receta de compilación de cada era, en [scripts/](scripts/) y [PASOS.md](PASOS.md). Esos ficheros
llevan la versión en su nombre de carpeta y en los comentarios, para que se sepa a qué motor
pertenecen aunque cambien:

```bash
# era v0.2.41 + tres portes, motor 0.1.93.3 (base adoptada el 24-12; portes y promoción el 30-12)
# el orden manda: la configuración real del motor no es la del fichero de config,
# hay claves que reescriben argumentos. Ver skills/ventana-limpia.md, sección de flags reales.
ls configs/0.1.93.3/          # configs y lanzadores de la era actual
```

## Qué se ha probado en esta caja (para que no repitas experimentos)

Todas las filas comparten gráfica (RX 9070 XT, 16 GB) y la misma regla: el runtime ROCm varía por
era ([HARDWARE.md](HARDWARE.md) y [scripts/](scripts/)), y **ninguna cifra transfiere** sin medida
propia.

| Modelo y cuantización | Estado | Dónde mirar |
|---|---|---|
| Qwen3.8-Flash-Next **IQ3_S** | **producción** desde el 12-11 | referencia del 22-12 (chat 88,6) y A/B del tail-skip del 21-12 (90,1) en [RESULTADOS-2212-referencia.md](RESULTADOS-2212-referencia.md) y [RESULTADOS-2112-series.md](RESULTADOS-2112-series.md); medida viva del 20-12 (227.876 tokens) |
| Qwen3.8-Flash-Next **IQ3_XXS** | producción histórica (20-10 → 12-11) y brazo de control; el `.gguf` ya no está en la caja (sondeado el 21-12) | [CREDITOS.md](CREDITOS.md) (apartado de modelos) y las series de octubre-noviembre en [benches/0.1.57.x/](benches/0.1.57.x/) |
| **Qwen4-35B-A3B UD-Q8_K_XL** (cuantización de Unsloth) | familia alternativa del usuario; drafter DFlash2 w4 desde el 17-12; **desde el 23-12 recibe la receta completa de la era** (árbol `0236b` con el arreglo del índice, techo 262.144, tail-skip adoptado para la familia) | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A12 (w4 sobre MTP: chat +3,8 %, agente +2,0 %) y [RESULTADOS.md](RESULTADOS.md) «Qwen4 al día con la receta completa»: par de recetas +6,46 % chat (no es de una sola variable), control de calidad del knob 91,43 %/KL 0,0817 y la serie de restores 25.494→174.162 tokens |
| **NemoChonk-Nano-95B-A7B** (pack Ultra de strata-engine) | descartado el 20-12 | [RESULTADOS.md](RESULTADOS.md): con prompt corto, 2,7 tok/s estables |
| **Muse-Glimmer-1.5-30B** (ISTA GSQ-RCO) | descartado el 22-12 por aritmética, sin abrir banco | [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md) |

Los *knobs* descartados (la cuantización de K/V `k8v4`, los vocabularios re-rankeados,
`STRATA_PF_FUSED_IQD`…) no están en esta tabla: el inventario completo de descartes, con su tamaño
de muestra, está en [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md).

## Las tres decisiones que sí se pueden copiar

1. **No aceptar nada porque prometa.** Un cambio que sube la aceptación de borradores 2,75
   puntos y pierde un 1,98 % en decodificación larga cuatro veces de cuatro se archiva con sus
   dos cifras: [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md).
2. **No actualizar sin disparador.** Varias bases oficiales las dejé pasar sin abrir fase, y
   la decisión quedó registrada con su motivo: [PASOS.md](PASOS.md) 02–04-12.
3. **Publicar lo que no funcionó.** Es lo que hace fiable lo demás. Ahí está el inventario
   completo de descartes, con su tamaño de muestra.

## Lo que no copiaría de mi configuración

- **La configuración como si fuera neutral.** Mi brazo de producción lleva un knob de ruteo
  que cambia las respuestas un poco; lo acepté con un control de distribuciones y la cuenta
  de la calidad generada sigue abierta ([COMO-EMPEZO-ESTO.md](COMO-EMPEZO-ESTO.md) y
  [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A14).
- **El techo grande como objetivo.** Subir el máximo de contexto no cuesta casi nada con la
  ventana K/V elástica; lo que cuesta es la RAM y la relectura en frío cuando no hay espejo
  ([ARQUITECTURA.md](ARQUITECTURA.md)).
- **Confiar en el recuerdo del que escribe.** Dos cifras publicadas mal y corregidas el mismo
  día bastaron para que este repo tenga reglas de acotación y un auditor de texto propio
  ([MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md), [tools/audit-texto.py](tools/audit-texto.py)).

---

[^1]: Pendiente medida el 21-12 en tramos comparables de la misma ventana: 15.279 y 15.268
  bytes por token. Método y avisos de esa lectura: [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md).
