# Addendum 4 (20-12-2026): v0.2.35 adoptada — motor `0.1.85.1`

> Índice de la serie: [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md) (el corte original y la tabla de addenda).
> Anterior: [Addendum 3 (18-12-2026, noche): v0.2.34 adoptada — motor `0.1.84.1`](CAMBIO-DE-ERA-ADDENDUM-03.md) · Siguiente: [Addendum 5 (21-12-2026): v0.2.36 adoptada — motores `0.1.87.1` y `0.1.87.2`](CAMBIO-DE-ERA-ADDENDUM-05.md)

# Cuarto Addendum (20-12-2026): v0.2.35 adoptada — motor `0.1.85.1`

El salto que había decidido esperar (ADR-U12 decía «esperar a v0.2.35+») se ejecutó el
19-12, el día que salió. Cadena y decisiones como en los addenda anteriores; la medida de
rendimiento de este tramo no es un banco en frío sino una **medida observacional con uso
real** y está en la entrada del 20-12 de [RESULTADOS.md](RESULTADOS.md).

| paso | qué se hizo | gate / sonda | decisión |
|---|---|---|---|
| Fase A | sonda en seco sobre `v0.2.35` (595 commits sobre `.34`) | 0 parches propios absorbidos; #879 sigue sin fix; knobs nuevos sin usar (`STRATA_KV_AUTO_RESIDENT`, `SPEC_COST`…) | seguir adelante |
| Fase B | re-plantar la serie sobre `v0.2.35` (rama `local/up13-rebase-0235`; 206 commits re-plantados) | los 4 conflictos conocidos: stamp (`--ours`), `server.py` (unión de imports), register/SETTINGS (regenerar con la herramienta) | — |
| builds | dos árboles (mmB estándar y q4_lite para Qwen4) | `ninja` completo rc=0 | — |
| gates | ctest + suite del servidor | ctest: solo los 5 fallos conocidos del baseline (comparar por nombre); py-serve **3177 OK / 0 defectos** | verdes |
| componente | `0.1.85.1` instalado; los Qwen4 pasan al árbol `-0235-mmb-q4lite` | `--version` verificado | instalado |
| A/B de era | `.85.1` vs `.84.1` en el espacio de bench de la caja (muestras no publicadas en este repo) | **sin regresión**; «chat 4K posiblemente +» y «prefill 4K posiblemente ~−10 %», orden entre ejecuciones no dirimido | **adoptado** — el usuario cerró la cuenta «sin más mediciones»: la duda no pasaba de ruido |
| alineación | 9 configs + 8 launchers a `.85.1` | grep de completitud de rutas viejas = vacío; los backups pasan a `terminal/_old/` con sufijo (preferencia nueva de la caja, no junto al config) | hecha; swap lanzado por el usuario el 20-12 a las 00:11 |

Lo que este tramo añadió a la historia de la era:

- **Ventana K/V elástica en todos los brazos IQ3_S (19-12)**: quitar `--kv-resident` y el
  env `STRATA_HIP_VMM` deja que la ventana crezca cediendo slots del expert-cache y sirva el
  excedente de RAM. El ciclo quedó verificado con un brazo de prueba (crecimientos escalonados
  de 8.192 celdas sin un solo «could not grow», restauraciones cruzadas de >100k, decode plano
  a 105–123k). Coste medido y aceptado: por encima de ~100k con la caja de 62 GiB llena, la
  guarda de RAM rechaza la captura en disco y cada reinicio paga el prefill en frío completo.
- **El techo de contexto, arriba**: el brazo en uso subió `--max-context` de 131.072 a
  **236.000** y la caja publicó su primera medida observacional a **227.876 tokens vivos**:
  1 sola generación por debajo de 45 tok/s en 262 (0,38 %, en un tramo corto al inicio de la
  noche), y coste en frío lineal y predecible
  (**≈ tokens ÷ 3.300**: 50,2 s a 169k, 66,9 s a 222k). La lección, incómoda para el consejo
  heredado: con ventana elástica **se paga por uso, no por techo** — subirlo mejoró la experiencia
  (a 131k, cruzar el techo perdía el prefijo: «0 reused» de 49 s en plena conversación).
- **Una receta venida de fuera**: el brazo `spec5kv16` (spec 5 + 16.384 celdas K/V residentes)
  nació de leer el repo de **PolyStrata** ([simplexai-labs/PolyStrata](https://github.com/simplexai-labs/PolyStrata))
  — proyecto independiente construido sobre el motor de
  Strata — y probar su receta primero en su campo y luego en el nuestro. Es la política de
  siempre aplicada a un proyecto nuevo: traer la idea, medirla aquí, quedarse con lo que aguanta.
- **Los «bajones» de velocidad, medidos por configuración**: un pase de 26 días de logs de
  producción (165 segmentos de arranque, ~14.000 generaciones) convirtió la observación del
  usuario en dato: las colas lentas fueron reales y dependían de la configuración (peor caso
  histórico: 16,2 % de generaciones bajo 45 tok/s con el brazo pegado a su techo), y la
  receta actual tiene la cola más estrecha registrada (0,0 % **en el corte por segmentos del
  pase**; la medida observacional de la noche del 20-12, con otro método y otro recuento, dio
  1 de 262 —0,38 %—) al doble de contexto que
  ninguna época. Atribución por factor sin dirimir (no se pidió A/B controlado).
- **kv-disk por brazo**: compartir directorio de caché purgaba en cruzado (la clave de
  compatibilidad incluye el argv completo de cada brazo); cada brazo tuvo su directorio propio
  y volvió a restaurar cruzado sin descartar nada.
- **Serie publicada**: los dos diffs acumulados de la serie sobre `v0.2.35` están en
  [series-engine-v0.2.35.patch](patches/era-actual/series-engine-v0.2.35.patch) y
  [series-serve-v0.2.35.patch](patches/era-actual/series-serve-v0.2.35.patch); la cadena por
  fases del journal sigue conservada en `journal-kv-0234/` como historial.

