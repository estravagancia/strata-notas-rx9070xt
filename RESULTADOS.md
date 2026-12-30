# Resultados y cómo los mido: índice de la serie

Este documento era un solo fichero de 82 KB. El 29-12 lo partí por sus fronteras
naturales —el método, cada tramo de la era actual y el histórico— para que cada tabla viva en un
documento de tamaño legible. Aquí queda **el método completo**, que es común a todas las tablas, y
el índice. Ninguna cifra se movió: los bloques se trasladaron tal cual.

# Resultados y cómo los mido

> Antes de leer ninguna fila: qué vara usa cada tabla y qué la invalida, en
> [COMO-LEER-UNA-TABLA.md](COMO-LEER-UNA-TABLA.md). Los términos, en [GLOSARIO.md](GLOSARIO.md).

Este fichero tiene dos bloques separados, porque la caja cambió de base el 18-11:

- **Era actual** (motores propios `0.1.62.9x` … `0.1.93.3`, bases v0.2.16 → v0.2.41 + portes sueltos): lo
  publicado desde el 19-11.
- **Histórico — era 0.1.57.x** (base v0.2.11 para el motor, del 21-10 al 16-11): todo lo
  publicado hasta el 17-11, tal cual se publicó. Sigue siendo válido para aquella base.

Por qué hay dos bloques y qué cambió entre uno y otro:
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md). **No comparar cifras entre bloques**: son motores
distintos, otro servidor y controles propios. Dentro de cada bloque vale la regla de siempre:
solo comparables las ejecuciones de la misma suite y el mismo chunk de prompt.

## El método (para que nuestros números se puedan comparar y repetir)

- Herramienta: `tools/strata_bench.py` del propio Strata (3 pasadas por cada prueba;
  el informe guarda `results.json` con el esquema "schema 1"). Vocabulario de estos
  textos: un **brazo** es una ejecución de un lado de un A/B; una **era** es cada bloque
  de la serie con su config; una **ancla** es la ejecución de referencia del protocolo.
- **Consola fría**: producción parada, OpenCode/agentes parados, servidor exclusivo de
  la ejecución con su propio log. Scripts: `scripts/0.1.57.x/run-bench.sh` (era anterior)
  y `scripts/0.1.62.9x/run-bench.sh` con sus brazos de bench (era actual; los brazos del
  tramo `0.1.65`–`0.1.80` en `scripts/0.1.80.x/`).
- 2 ejecuciones por sesión: **run1 = calentamiento (se descarta), run2 = la válida**, tras
  auditar el `server.log` (cero prompts ajenos ≥20k tokens) y el `meta.txt` (engine,
  config con sha256, flags reales).
- Cada celda lleva el estadístico con el que se computó. Donde la tabla no lo dice,
  "chat" es la **media de los 9 requests de conversación** y prefill es la media de sus
  3 pasadas. Las filas del 03-11 y del 05-11 publican **medianas** (de los 9 requests y
  de las 3 pasadas). La línea resumen del script muestra la mediana. No mezclar las dos.
- Del agente se usan dos ventanas distintas según la tabla y cada una lo declara: los
  **18 turnos** completos (3 sesiones de 6) —filas del 14-11— y el agregado del
  `results.json` (`turn_decode_tps`), que **excluye el turno 0 de cada sesión (n=15)**
  —filas del 12-11—. Las dos dan números distintos (p. ej. en el brazo con disco del
  14-11: mediana 79,6 sobre 18 turnos frente a 82,0 sobre n=15).
- No todas las filas tienen muestra publicada en `benches/0.1.57.x/muestras/`: `-anclaje98`,
  `-iqpc1`, toda la serie 27-10→29-10 y las filas del 30-10 no la tienen; esos datos
  viven en el banco privado de la caja.
- Nada de comparar con la serie anterior al 23-10 (aquella se midió "en caliente" y no
  es comparable en absoluto).
- **Cada bloque de la tabla lleva su configuración**: el 26-10 el contexto pasó de
  98.304 a 131.072 y el 27-10 cambió la reserva de VRAM; el 30-10 pasamos a un runtime
  ROCm propio. Comparar entre bloques arrastra esos cambios; dentro de un bloque los
  A/B cambian una sola variable.
- **Visión**: todas las muestras de la serie IQ3_XXS corrieron con visión en GPU
  (`images: true` en su `results.json`) y las de IQ3_S, sin visión (`images: false`).
  La visión en GPU ocupa ~1 GiB de VRAM estable que se resta de la cache de expertos
  (ver [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md) §"Visión (imágenes) en la GPU").
  Dentro de una misma serie el flag es idéntico en todos los brazos y los A/B valen;
  entre series es un factor más de diferencia junto a la cuantización.
- **El suelo de ruido de esta caja, medido por mí (30-12).** Por primera vez comparé el MISMO
  ejecutable contra sí mismo dentro de una sola ventana (A-B-B-A, mismo perfil sembrado): **±5…10 % en
  decodificación y ±8 % en chat en pases sueltos con la suite corta**. Consecuencias prácticas, todas
  pagadas en dinero propio: (1) cualquier Δ pequeño medido «contra la referencia de otro día» es ruido
  — dos veces creí ver costes de −3…−8 % que eran eso; (2) la suite corta con n=2 **no resuelve
  efectos menores de ~10 %**: para un A/B fino hace falta suite larga o una métrica con menos ruido;
  (3) la métrica más limpia de la suite para un futuro A/B fino es **dec 4K (ruido ±3 %)**, no 16K ni
  agente (hasta ±19 % y ±12 %). Un «neutro» solo se puede afirmar con auto-controles del mismo día.


## Índice de la serie

**El método está arriba.** Cada tramo de la era actual, en su documento:

| Documento | Qué contiene |
|---|---|
| [RESULTADOS-19-11-control-era.md](RESULTADOS-19-11-control-era.md) | Serie del 19-11 (IQ3_S e IQ3_XXS, contexto 94.000): control de la era y comparación de compiladores |
| [RESULTADOS-2211-1412-cadena.md](RESULTADOS-2211-1412-cadena.md) | Series del 22-11 al 14-12: la cadena de rebases y sus A/B |
| [RESULTADOS-1512-1812-series.md](RESULTADOS-1512-1812-series.md) | Series del 15-12 al 18-12 (bases v0.2.32/.33/.34) |
| [RESULTADOS-2212-referencia.md](RESULTADOS-2212-referencia.md) | Referencia de la era con la configuración actual (22-12, motor `0.1.87.2`) |
| [RESULTADOS-2012-medida-observacional.md](RESULTADOS-2012-medida-observacional.md) | Medida observacional de producción: 227.000 tokens (20-12) |
| [RESULTADOS-2112-series.md](RESULTADOS-2112-series.md) | Series del 21-12 (base v0.2.36): el knob externo, dos cosas que no, y las curvas de la guarda de RAM |
| [RESULTADOS-2312-qwen4.md](RESULTADOS-2312-qwen4.md) | Qwen4 al día con la receta completa (23-12) |
| [RESULTADOS-2712-experts.md](RESULTADOS-2712-experts.md) | Experts en VRAM y presupuesto de adaptación (27-12) |
| [RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md) | Histórico — era 0.1.57.x (publicado hasta el 17-11) |

Sigue la regla de siempre: **no comparar cifras entre eras**, y dentro de una era solo
comparar ejecuciones de la misma suite y el mismo chunk de prompt.
