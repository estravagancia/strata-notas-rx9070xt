# Qwen4 al día con la receta completa (geometría `q4_lite`)

> Índice de la serie (con el método completo): [RESULTADOS.md](RESULTADOS.md).
> Anterior: [Series del 21-12 (base v0.2.36): un knob externo que gana, y dos cosas que no](RESULTADOS-2112-series.md) · Siguiente: [Experts en VRAM y presupuesto de adaptación](RESULTADOS-2712-experts.md)

## Qwen4 al día con la receta completa (23-12, base v0.2.36 con geometría `q4_lite`): comprobación de mejora en la familia alternativa

La familia alternativa de la caja (Qwen4-35B-A3B UD-Q8_K_XL, ver A12) estaba quedando descolgada
de todo lo ganado en diciembre. La pregunta del usuario fue directa: «¿podemos aplicar a Qwen4 los
extras que hemos aplicado a IQ3_S?». La evaluación encontró primero un detalle que cambia el
alcance: **el arreglo propio del índice del espejo (A15) no estaba en su binario** — la sonda del
`mtime` del ejecutable daba una fecha anterior al commit del arreglo. Así que la pasada no fue solo
encender knobs: fue construir un árbol nuevo de la familia (`build-rocm103d-0236b-mmb-q4lite`,
geometría `q4_lite` sobre la base con el arreglo) y medir la receta vieja contra la nueva. Y una
lección de protocolo corregida en el momento: **la compilación también necesita la ventana
limpia** — el build corrió con la producción residente y enlazó durante horas en vez de minutos.

**Pareja de configuración** (brazos derivados del config vivo de Qwen4, ventana limpia, la
activación auditada por `/proc` y el diff de los configs de brazo publicado en la muestra): la
cara OFF es la receta anterior (árbol sin el arreglo, techo 131.072, sin knobs), la cara ON la
receta nueva (árbol `0236b`, 262.144, suelo 256, `STRATA_ROUTE_TAIL_SKIP=7` +
`STRATA_ADAPT_MID=1`). **No es una pareja de una sola variable**: sus Δ se leen como «receta vieja
contra receta nueva en esta familia», y atribuir la ganancia al tail-skip es una inferencia
apoyada en el A/B limpio del 21-12 en IQ3_S y en que ADAPT_MID no mueve velocidad según su
propio gate; aquí no está separada. Suite corta: lo comparable son solo los Δ pareados entre
estas dos caras. Muestra, auditoría y diff en
[benches/0.1.87/2026-12-23-q4-tailskip-qq/](benches/0.1.87/2026-12-23-q4-tailskip-qq/).

| métrica (run2 = válida) | OFF | ON | Δ run2 | Δ run1 |
|---|---|---|---|---|
| chat media de 9 (tok/s) | 93,68 | 99,73 | **+6,46 %** | +10,60 % |
| agente media (tok/s) | 104,83 | 108,39 | **+3,40 %** | +4,94 % |
| agente mediana de turnos (tok/s) | 104,45 | 109,40 | +4,74 % | +7,51 % |
| decode 4K (tok/s) | 88,0 | 92,9 | +5,57 % | +11,16 % |
| decode 16K (tok/s) | 108,9 | 100,1 | −8,05 % | +2,74 % |
| prefill 16K (tok/s) | 5.219 | 5.163 | −1,09 % | −0,96 % |
| borradores aceptados | 57,0 % | 58,4 % | +1,4 pt | +2,0 pt |

Avisos de lectura, como siempre: el signo de `16K_dec` **cambia entre pasadas** (+2,74 % frente a
−8,05 %) → se declara **no consistente**, igual que los predecibles del espacio de trabajo; el
prefill de 16K baja un ~1 % **en ambas pasadas** (coste pequeño y consistente, a vigilar).
La muestra de esta pareja **no sube a anuncio**: es la misma palanca ya anunciada (el +19,45 % del
tail-skip en IQ3_S) replicada en otra familia, y aquí la variable está mezclada con el cambio de árbol
y de techo.

**Control de calidad del solo knob en Qwen4** (mismo exe, REF `TAIL_SKIP=0` / RUN `=7`, set fijo
de 4.995 posiciones en 5 segmentos; `compare.txt` en `calidad/` de la muestra):

| segmento | top-1 | KL (REF‖RUN) | PPL RUN | PPL ref |
|---|---|---|---|---|
| code | 97,00 % | 0,0171 | 1,936 | 1,957 |
| docs | 90,69 % | 0,0365 | 8,628 | 8,632 |
| english | 87,79 % | 0,0617 | 5,610 | 5,512 |
| multilingual | 94,59 % | 0,0343 | 2,993 | 3,023 |
| agent | 87,09 % | 0,2590 | 31,49 | 29,76 |
| **todo** | **91,43 %** | **0,0817** (p99 1,619) | **6,154** | **6,090** |

El perfil es el mismo que el del precedente IQ3_S aceptado el 21-12 (top-1 90,05 %, KL medio
0,081): el desvío se concentra en el tráfico más ramificado (`agent`, KL 0,259) y el PPL global
sube un 1,05 %, dentro de lo despreciable. Con esta evidencia y cinco días de uso real en el otro
modelo, el usuario declaró el knob **adoptado como definitivo para toda la familia** (23-12): deja
de tratarse como experimental. El rollback previsto está en los backups `.pre-q4fix`; cambiar el
env descarta el kv-disk del brazo una vez.

**La serie de escala del espejo en disco, medida en uso real** (cuatro reinicios reales del brazo
Qwen4, registros `terminal/strata-qwen4-xlq8-vision.log` de la caja de trabajo con líneas citadas
en la memoria de la fuente): **25.494 tokens restaurados en 87,2 ms → 121.658 en 255,6 ms →
141.391 en 361,7 ms → 174.162 en 440,1 ms**: el coste del restore crece de forma lineal con el
tamaño, sin saltos. La generación se mantiene plana mientras: los prompts medidos entre 25k y
179k de contexto dan **84,5-117,8 tok/s con mediana ~95**, la misma banda a un cuarto que al 66 %
del techo. Lo que sí cambia (inferencia del registro, no medido a fondo): la **primera lectura**
sobre el KV restaurado procesa los tokens nuevos a 15,8-32,6 tok/s antes de la primera respuesta.

**El arreglo del índice, validado en la familia** (replayer en el árbol nuevo, puerto aparte con
producción arriba): extendido hasta `último prompt=153243` (cruza la frontera ~131k donde el
binario viejo fallaba), tras reinicio `persistent disk cache: indexed 8 entries,
12.818.817.320 bytes` y **cero** `exceeded reservation`. Queda pendiente de observación en esta
familia la reutilización efectiva en una sesión larga posterior (se leerá como línea `reused` en
el uso real).

