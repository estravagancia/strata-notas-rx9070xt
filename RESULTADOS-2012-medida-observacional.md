# Medida observacional de producción: una conversación viva de 227.000 tokens

> Índice de la serie (con el método completo): [RESULTADOS.md](RESULTADOS.md).
> Anterior: [Referencia de la era con la configuración actual (motor `0.1.87.2`)](RESULTADOS-2212-referencia.md) · Siguiente: [Series del 21-12 (base v0.2.36): un knob externo que gana, y dos cosas que no](RESULTADOS-2112-series.md)

## Medida observacional de producción: una conversación viva de 227.000 tokens (20-12, IQ3_S con visión, motor `0.1.85.1`, base v0.2.35)

**No es una consola fría: es una medida observacional sobre el log EN USO** de la noche del 19
al 20-12. La servía el brazo `strata-iq3_s-vision-up-spec5kv16` (spec 5, KV int8 con ventana
elástica `--kv-grow`, techo de contexto 236.000, perfil de expertos aprendido, proyección de
velocidad, journal KV y escritor asíncrono por env). No comparable con las tablas A/B de arriba:
aquí no hay run1/run2 ni suite fija, y se mezclan turnos de tamaño real. Método re-ejecutable: un
script ancla en los banners `engine started` del log y calcula percentiles del decode sobre todas
las líneas de generación con 2 < tok/s < 400 (el script vive en la caja, efímero; el método queda
aquí). Cifras congeladas al publicar la entrada: 7 arranques, 262 generaciones, 178.636 tokens
generados, conversación viva que llegó a 227.876 tokens de contexto (el techo propio de la caja
hasta ese momento era 94.000-131.000).

**Agregado de la noche:**

| Métrica | Valor |
|---|---|
| decode p5 / p10 / p50 / p95 | 53,8 / 56,9 / 70,2 / 88,1 tok/s |
| decode máx / mín | 98,7 / 43,7 tok/s |
| generaciones por debajo de 45 tok/s | 1 de 262 (0,38 %) |
| borradores aceptados | 109.714 de 170.313 (64,4 %) |

Por segmentos largos: el 00:22→01:08 (n=148, contexto hasta 168.804, varias conversaciones)
p5 59,2 y p50 73,3 con cero lentas; la conversación principal en dos tramos separados por un
reinicio — 01:08→01:38 (n=57, de 169k a 222k): p5 52,8, p50 63,2; 01:38→cierre (n=17 turnos
sobre contexto ≥220k, hasta 227.876): p5 46,1, p50 58,1; en los tres, cero generaciones por debajo de 45. La única de la
noche (43,7) cayó en el tramo corto de las 00:11. Es la cola más estrecha medida en esta caja, a
más del doble de contexto que cualquier época anterior; noviembre tuvo colas similares pero a
~86.000 tokens y otra configuración.

**El coste frío, lineal y predecible.** El prefill en frío tras un reinicio: 169.414 tokens en
50,2 s (3.373 tok/s) y 221.955 en 66,9 s (3.318). Regla práctica: **segundos ≈ tokens ÷ 3.300**,
plano hasta 222k. Por debajo de ~100k la caché de conversación en disco seguía funcionando
(restauraciones de 69.777 tokens en 0,54 s y de 92.159 en 0,70 s); a partir de ~170k la guarda de
RAM rechaza la foto (620 rechazos «RAM floor admission refused» en toda la noche; 309 en
el proceso largo de 01:38:46; pide ~3,2 GiB) y cada reinicio
paga el prefill entero. Decisión de la caja: **asumirlo** — el coste solo aparece al reiniciar;
los turnos cálidos a 224k siguen leyendo solo el delta (15-436 tokens) en 0,44-1,6 s.

**Y el techo de contexto, para subirlo.** Con el techo anterior de 131.072, la conversación que lo
cruzaba perdía el prefijo a mitad de sesión («157.790 tokens = 0 reused», 49 s) y cada turno
extra lo pagaba. Subirlo a 236.000 hizo que el mismo tráfico se sintiera como el de una sesión
corta. Lección registrada: con ventana K/V elástica **se paga por uso, no por techo**; techo generoso
y vigilar el decode y la guarda de RAM, no el número del techo.

**Salud**: cero non-finite (#879) en todos los tramos, cero rechazos del journal KV, `waited` = 21
en la noche (11 en el proceso previo al reinicio + 10 en el de 01:38:46; válvula ADR-U10 normal), cero alarmas de crecimiento. La cache de expertos subió del 70-77 % del
arranque a máximos del 86 % en la sesión larga; las lecturas K/V acertaron VRAM un 84-98 % y el
resto se sirvió de RAM sin caídas perceptibles de velocidad.

**Capturas de la sesión** (aportadas por el autor; panel de control del propio servidor con el
motor `0.1.85.1` en marcha, 02:01–02:02 de la noche medida). Son las pestañas del panel de
recursos durante la conversación larga: Procesador, Memoria, GPU (en dos momentos) y la unidad
de disco. El techo que muestran las tarjetas es el de la sesión medida (236.000) y el panel llega
a marcar 173,2k como máximo acumulado de contexto. Atención: los contadores del panel son
lecturas vivas del motor y no la misma vara de medir que el método del banner, así que sus
cifras no son comparables con las tablas de arriba (los valores concretos se leen en las
propias imágenes):

- [Procesador](img/2026-12-20-0201-procesador.png): CPU al 1 %, GPU al 40 % con 20,2/32 GB de
  VRAM, RAM 42,9/62 GB; 198,3k tokens de conversación marcados por el panel.
- [Memoria](img/2026-12-20-0201-memoria.png): uso máximo de memoria del proceso (50,5 GiB: el
  techo que motiva la guarda de RAM) y el detalle de procesos.
- [GPU, primer momento](img/2026-12-20-0201-gpu.png): el panel marca 173,2k de contexto máximo
  acumulado sobre el techo de 236.000.
- [Unidad de disco de 1 TB](img/2026-12-20-0201-disco-unidad-1tb.png): lecturas y escrituras por
  segundo de la unidad donde escriben el journal KV y el escritor asíncrono (inferencia).
- [GPU, dos minutos después](img/2026-12-20-0202-gpu-cierre.png): mismo panel en un segundo
  momento de la misma conversación.

