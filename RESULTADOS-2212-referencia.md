# Referencia de la era con la configuración actual (motor `0.1.87.2`)

> Índice de la serie (con el método completo): [RESULTADOS.md](RESULTADOS.md).
> Anterior: [Series del 15-12 al 18-12 (bases v0.2.32, v0.2.33 y v0.2.34)](RESULTADOS-1512-1812-series.md) · Siguiente: [Medida observacional de producción: una conversación viva de 227.000 tokens](RESULTADOS-2012-medida-observacional.md)

## Referencia de la era con la configuración actual: IQ3_S sin visión ni vector de control (22-12, motor `0.1.87.2`)

No es un A/B: es una **pasada de referencia** para responder a la pregunta que las tablas de esta
era dejaban abierta («¿qué rinde hoy esta caja con su configuración actual?»). El brazo era el
config de producción en uso con **dos exclusiones y solo dos**: fuera `--vision` y fuera todo el
vector de control, para que la serie sea comparable con la serie histórica IQ3_S (todas sus
ejecuciones fueron sin visión ni cvec). Lo demás, intacto: `--spec 5` con el cabezal borrador MTP
vigente, `--max-context 262.144`, K/V int8 con 16.384 celdas residentes y ventana elástica, y el
env completo de la era (tail-skip 7, journal KV, escritor asíncrono, ADAPT_MID, route-win). Chunk
de prompt fijado a 16.384 por env, como en toda la serie. Muestra completa y auditoría en
[`benches/0.1.87/2026-12-22-ref872-iq3-s/`](benches/0.1.87/2026-12-22-ref872-iq3-s/) (run1 =
calentamiento, run2 = la válida; `dlopen=0`, `FATAL=0`, cero prompts ajenos).

| Métrica (run2) | Valor | Comparado con la pareja del 14-12 (`0.1.80`, pack antiguo) — NO es un A/B |
|---|---|---|
| chat decode tok/s (media de n=9) | **88,56** (mediana 82,8; rango 78,6-110,1) | +11,8 % |
| agente media tok/s (n=18 turnos) | **86,56** (mediana de turnos 86,1; hit caché 71,52 %) | +13,4 % |
| relectura 4K prompt tok/s (mediana n=3) | 2.372 (primer token máx 1,75 s) | −7,0 % |
| relectura 16K prompt tok/s | 3.322 (primer token máx 4,90 s) | −7,0 % |
| relectura 32K prompt tok/s | 3.302 (primer token máx 9,75 s) | −7,4 % |
| decodificación sobre 4K / 16K / 32K | 81,0 / 69,4 / 67,4 | +34 % / +4,3 % / +14,4 % |

Lecturas honestas:

- **No es una pareja**: entre el 14-12 y hoy cambian a la vez el motor (siete eras), el drafter
  (dflash2 con pack antiguo → MTP con vocabulario vigente), los knobs adoptados (tail-skip,
  ADAPT_MID) y el techo de contexto. El porcentaje de borradores aceptados no es comparable entre
  drafteres distintos y por eso no se publica junto al del 14-12. Lo que esta tabla responde es:
  «esto es lo que rinde hoy la máquina con su configuración, sin visión ni vector de control».
- run1→run2 quedó dentro de ±4 % en chat y agente, con signo cambiante en las decodificaciones
  (4K +12,7 % y 32K +8,9 % entre pasadas): consistente con la dispersión ya documentada para esos
  índices (CV declarado del chat 8,9 %, del dec 4K 14,5 %). Las cifras se publican como referencia
  puntual, no como medida de precisión.
- El prefill —el índice estable— bajó ~7 % respecto al 14-12 en las tres longitudes, la misma
  dirección en todas. [I] Coincide con el cambio de drafter/knobs; sin A/B no se atribuye. La
  ganancia de chat/agente va en la dirección del tail-skip (su A/B del 21-12: +19,5 % / +14,8 %),
  pero aquí también queda **sin atribuir**.
- Con esto, la etiqueta «configuración de validación» queda solo para las series del tramo
  22-11→14-12 y 15-18/12 (drafter antiguo). La auditoría con visión y lector de imágenes se
  cerró el mismo 22-12, más abajo.

### Auditoría con la configuración completa de producción: visión + lector + vector de control (22-12, motor `0.1.87.2`)

La pareja que faltaba: un A/B de una sola variable entre el config de producción tal cual
(`--vision` + lector de imágenes en CPU + vector de control) y ese mismo config sin visión ni
cvec, con el lector presente en ambos brazos. Protocolo `ventana-limpia`, orden alternado,
semilla de perfil idéntica antes de cada ejecución, flags verificados desde
`/proc/<pid>/cmdline`. **n=2 por brazo (4 ejecuciones válidas y auditadas; slots de expertos
idénticos 4072: el lector en CPU no resta VRAM).** Muestra completa y auditoría en
[`benches/0.1.87/2026-12-22-audvision-iq3-s/`](benches/0.1.87/2026-12-22-audvision-iq3-s/).

| índice | Δ pareja 1 | Δ pareja 2 | lectura |
|---|---|---|---|
| chat media (n=9) | **+2,6 %** | **+2,7 %** | **positivo 2/2**: la producción real rinde ~93 tok/s de chat, por encima de los 88,6 de la referencia sin visión ni cvec |
| borradores aceptados | +3,6 pp | +3,2 pp | positivo 2/2 |
| agente media (n=18) | **−4,6 %** | **−4,5 %** | **negativo 2/2**, causa no dirimida |
| decodificación sobre 4K | **−6,9 %** | **−7,1 %** | **negativo 2/2**, causa no dirimida |
| decodificación sobre 16K | +7,0 % | −6,6 % | signo cambiante: sin señal |
| prefill y primer token | planos | planos | sin efecto |

Los valores absolutos del brazo con la configuración completa, que hasta el 22-12 solo estaban en la
portada y que la tabla de arriba no publica (allí van las Δ, que es lo que la pareja sostiene):

| índice | las dos ejecuciones válidas del brazo `with` |
|---|---|
| chat media (n=9) | 93,03 y 92,89 (la media publicada es **93,0**) |
| agente media (n=18 turnos) | 83,8 y 85,0 (mediana de turnos 86,5 en las dos) |
| relectura 4K prompt | 2.347 y 2.369 (primer token en ~1,8 s) |
| relectura 16K prompt | 3.313 y 3.422 (primer token en ~5,2 s) |
| decodificación sobre 4K | 64,5 y 67,6 |
| decodificación sobre 16K | 71,4 y 72,5 |
| caché de expertos | **4.072 slots en los cuatro brazos**: el lector en CPU no resta VRAM |

Son las dos ejecuciones del mismo brazo, no una pareja: la comparación pareada es la tabla de Δ de
arriba. La suite de esta pareja es la corta, así que sus relecturas no son comparables con las de la
pasada de referencia (suite larga); lo comparable de esta ejecución son las Δ.

Lecturas: el coste de VRAM temido (la nota del lector en GPU) **no aplica a esta configuración**
— el lector va en CPU y la caché de expertos no se reduce. La atribución entre cvec y vía de
visión queda **no dirimida**: separarla requeriría un tercer brazo (`--vision` sin cvec). **Decidido
el 22-12: no se corre** — el orden del usuario fue cerrar ahí la auditoría; la laguna queda abierta de
forma deliberada y este párrafo es su registro. No hay decisión de cambio: la producción sigue con su
configuración, ahora con su rendimiento auditado.

### El vocabulario de borradores re-rankeado: A/B cerrado **sin cambio** (22-12, motor `0.1.87.2`)

Un A/B de una sola variable, ejecutado con el protocolo de la skill `ventana-limpia` (OpenCode y
producción parados, siembra de perfil idéntica antes de cada pasada, flags verificados desde
`/proc/<pid>/cmdline`, orden de brazo alternado). Control A: el vocabulario vigente de 47.047 ids.
Brazo B: un candidato de **55.789 ids** generado con nuestro propio tráfico real de agente (40,8 MB
de noviembre-diciembre: texto del modelo ×3, 19.491 bloques de razonamiento y mensajes de usuario;
11,48 M de ocurrencias), con cobertura del 99,9 % — lo que quedaba fuera pasó del 1,67 % de las
ocurrencias reales al 0,06 %.

**n=4 por brazo, las 8 ejecutaciones válidas y comparables** (chunk 19.456, anillo 96 y tabla
100500 idénticos, 0 FATAL, `audit-bench.py` conforme). Medianas con su dispersión
±(máx−mín)/2:

| índice | A (vigente) | B (re-rankeado) | Δ por pareja | lectura |
|---|---|---|---|---|
| borradores aceptados (%) | 58,0 ±0,5 | **60,75 ±0,65** | **+2,75 puntos** (+1,7/+2,5/+3,6/+3,4) | **consistente 4/4: el mecanismo funciona** |
| chat media (n=9) | 91,0 ±0,4 | 92,8 ±2,45 | +1,97 % | señales 3+/1− — no consistente |
| decodificación 4K | 68,1 ±1,6 | 66,75 ±2,25 | **−1,98 %** | **negativo en las 4 parejas** |
| decodificación 16K | 70,85 ±3,4 | 73,5 ±0,65 | +3,74 % | la dispersión de A es mayor que el Δ |
| agente (media / mediana) | — | — | −0,67 % / −2,43 % | sin ganancia |

**Decisión del usuario tras ver la tabla: sin cambio.** El `rt/draft_vocab.bin` de producción sigue
siendo el vigente (verificado en el arranque de producción posterior a las 11:36). La aceptación
extra no se traduce en velocidad en esta caja; [I] encaja con el aviso externo «where it stops
paying» (contexto largo o verificación dominante) y con la economía de esta máquina, cuyo cuello es
traer expertos por PCIe, no el cabezal del borrador.

**Muestras NO publicadas** en este repo por ser una pareja descartada: quedan en
`~/Strata-upstream/bench/runs/2026-12-22-1100-dvocab-cur`, `-1104-dvocab-new`, `-1114-dvocab-new`,
`-1118-dvocab-cur`, `-1122-dvocab-cur`, `-1125-dvocab-new`, `-1129-dvocab-new`, `-1133-dvocab-cur`.
El candidato y el corpus sí están versionados (`~/Strata-data/mtp/dv-candidates/`, sha del B
`29a18193…`; `~/Strata-data/es-corpus/agent-202611-12/`) para el día que cambie el modelo o mande
un contexto corto. Trampas de herramienta registradas al hacerlo: una extracción de corpus con un
`except` que tragaba un `TypeError` de tuplas sqlite (los 19.492 bloques de razonamiento
desaparecían sin error), y un presupuesto de duración mal estimado —la carga por mapa de memoria
tarda ~3 min, no 40—.

