# Series del 15-12 al 18-12 (bases v0.2.32, v0.2.33 y v0.2.34)

> Índice de la serie (con el método completo): [RESULTADOS.md](RESULTADOS.md).
> Anterior: [Series del 22-11 al 14-12: la cadena de rebases y sus A/B](RESULTADOS-2211-1412-cadena.md) · Siguiente: [Referencia de la era con la configuración actual (motor `0.1.87.2`)](RESULTADOS-2212-referencia.md)

## Series 15-12 → 18-12 (bases v0.2.32/v0.2.33/v0.2.34, motores `0.1.81.1`, `0.1.83.1` y `0.1.84.1`)

Cinco ejecuciones nuevas; todas comparables solo entre sí (otra base y otro protocolo de
brazo que la serie anterior). Mismo método: run1 warm-up, run2 válida, auditor publicado.
La última pareja (cierre de `.34`) es la primera con configuración de producción: ver su
sección al final del bloque.

### A/B largo del escritor asíncrono con visión (`0.1.81.1`, 16-12): sin poder discriminatorio

Suite larga `--long` y brazo de visión (más superficie que el A/B del 14-12): chat run2
82,37 tok/s off / 81,32 on; las Δ de decodificación van en sentido contrario entre runs
(4K +5,0 % en run2, −1,5 % en run1). La métrica objetivo —generaciones lentas (decodificación
≥50 tokens y <55 tok/s)—: **cero en ambas caras** (mínimos 62,7 y 61,7 tok/s). Cerró la
investigación del «escalón»: el flag no era el factor. [Serie](benches/0.1.81-0.1.83/2026-12-16-diskasync-long-vision-iq3-s/).

### Perfil de expertos aprendido vs uniforme — Qwen4 XLQ8 (17-12): sin ganancia neta

El perfil que el motor aprende durante el uso real gana un +8,0 % en decodificación de 4K
(coherente entre runs) pero pierde −3,8 % en 16K; chat plano y agente contradictorio. No se
adopta: los configs siguen con el perfil uniforme. [Serie](benches/0.1.81-0.1.83/2026-12-17-profile-learned-qwen4/).

### Drafter DFlash2 vs MTP — Qwen4 XLQ8 (17-12): adoptado w4

Tres caras con la suite larga: MTP `--spec 3` frente a DFlash2 ventana 6 y ventana 4. La w6
es la más rápida escribiendo (chat run2 98,71 vs 90,79 = +8,7 %) pero pierde en agente
(−2,4 %) y en 32K (−5,7 %). **La w4 gana o empata casi todo**: chat **+3,8 %**, agente
**+2,0 %**, 32K **+3,3 %**, primer token de 4K 1,70→1,44 s. Adoptada como combo de los tres
brazos Qwen4. Efecto colateral: +129 slots del expert cache (la VRAM del cabezal viejo pasa
al cache). [Serie](benches/0.1.81-0.1.83/2026-12-17-draft-dflash2-qwen4/).

### Journal KV propio off/on — IQ3_S (18-12): cero regresión en suite corta; la ganancia está en el >100k

El journal convierte las reescrituras de ~1,9 GB por turno de la caché de conversación en
añadidos de ~10–35 ms. En la suite corta no puede ganar (sus instantáneas son pequeñas): su
A/B demuestra **no-regresión** (chat +1,3 % / −1,1 % entre runs, acierto de caché idéntico).
La ganancia real es la evidencia pasiva con sesión viva de >105.000 tokens: restauración tras
reinicio de 114.693 tokens en 775 ms por segmentos, 167 añadidos en la jornada a 10–35 ms, y
decodificación sin cambio (63–79 tok/s). [Serie](benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/) con el fichero de evidencia y los greps de re-auditoría.

### Cierre de era: `0.1.84.1` vs `0.1.83.2` (18-12, base v0.2.34) — sin regresión

Primera pareja de la caja ejecutada **con la configuración de producción**: ambos brazos con el
mismo pack y el mismo drafter que los brazos vivos (`strata1.q4_0-selq4`); la nota «temperature 0,7»
que entonces se escribió sobre el banco no era exacta — la herramienta de banco fija temperature 0 en
todas sus muestras (lo verificamos el 22-12 en su fuente, línea 146); siguen sin visión ni
vector de control, y la suite es corta. Brazos byte-idénticos salvo exe/log/port; ambos con
journal+async ON y chunk forzado 16. Run2 válido; las medias por métrica están en los `audit-*.txt` publicados con la serie.

**Veredicto: sin regresión.** Las diferencias entre motores (chat −1,1 · agente −2,9 ·
4K +4,2) quedan dentro de la variación intra-motor observada entre run1 y run2 del mismo
brazo (`.83.2`: chat 77,91→79,08, agente 76,96→74,09; `.84.1`: chat 78,34→77,97, agente
69,81→71,18). El acierto de caché del agente es idéntico (71,48 vs 71,51). Con los gates
completos en verde (ctest = solo los 5 conocidos por nombre; paridad mmvq propia pasada;
py-serve 2971 OK/0 — los 2 defectos `qwen4_kind` de `.33` los arregló upstream), se aceptó
el A/B y los 7 brazos se alinearon a `0.1.84.1` (backups `*.pre-841`). FATAL=0 en ambos,
cero eventos non-finite, cero rechazos del journal; los 20 `waited` por brazo son la válvula
ADR-U10 funcionando normal. [Serie](benches/0.1.84/2026-12-18-p14-841-vs-832-iq3-s/) con
audits y README de la pareja.

### Balance del tramo nuevo

Dos promociones (`0.1.81.1`, `0.1.83.1`) otra vez planas en velocidad, una decisión de diseño
contra upstream (mmB, con paridad verificada), un drafter adoptado para el brazo grande
(+3,8 % chat) y un subsistema propio que cambia un coste estructural (gigabytes por turno →
milisegundos) sin tocar la velocidad. La tercera promoción del día (`0.1.84.1`, base
v0.2.34) también quedó plana: ver la pareja anterior, ya con configuración de producción.
El journal KV se promovió a todos los brazos tras F6 (tercer addendum de
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md)).

### Observaciones pasivas del 18-12 noche (sin bench: logs EN USO)

- Primer arranque de producción con `0.1.84.1` (14:05): journal F6 sin rechazos, dos caídas
  normales a escritura completa por presupuesto (`exceeds the compaction budget`), `waited` =
  válvula ADR-U10 normal.
- **#879 ×2 en la misma sesión a contextos pequeños** (non-finite en decode positions 28.547
  y 36.199) — antes todos los eventos conocidos estaban entre 52k y 80k; encaja con el
  comentario comunitario del 15-12 (~32k prefills frescos, gfx1201). La recuperación
  diseñada funcionó en ambos (descarte + relectura fría, servicio continuo). Sin fix
  upstream hasta `.34` incluido; sigue siendo el único defecto activo de la caja.
- **Trampa del pase de era**: cambiar solo el serve también descarta la caché en disco (el
  serve nuevo inyecta env nuevas al engine y la clave de compatibilidad incluye argv+env) →
  un prefill en frío por brazo y por pase, ya pagado.

