# Addendum 3 (18-12-2026, noche): v0.2.34 adoptada — motor `0.1.84.1`

> Índice de la serie: [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md) (el corte original y la tabla de addenda).
> Anterior: [Addendum 2 (18-12-2026): v0.2.32 y v0.2.33; v0.2.34 en evaluación](CAMBIO-DE-ERA-ADDENDUM-02.md) · Siguiente: [Addendum 4 (20-12-2026): v0.2.35 adoptada — motor `0.1.85.1`](CAMBIO-DE-ERA-ADDENDUM-04.md)

# Tercer Addendum (18-12-2026, noche): v0.2.34 adoptada — motor `0.1.84.1`

El salto que estaba «en evaluación» se ejecutó el mismo 18-12. Cadena completa y decisiones,
como en los addenda anteriores; las cifras del A/B están en
[RESULTADOS.md](RESULTADOS.md) y la serie publicada en [benches/0.1.84/](benches/0.1.84/).

| paso | qué se hizo | gate / sonda | decisión |
|---|---|---|---|
| Fase B | rebase de nuestra serie sobre `v0.2.34` (187 commits, rama nueva de la era) | los 4 conflictos que anunció la sonda en seco, ni uno más: stamp (`--ours`), `server.py` (unión de imports), register/SETTINGS (regenerar con la herramienta, no a mano) | — |
| builds | dos árboles (variante mmB estándar y q4_lite para Qwen4) | `ninja` completo rc=0; trampa nueva: `ninja strata` no construye los binarios de test y ctest se llena de «Could not find executable» | — |
| gates | ctest + suite del servidor | ctest: solo los 5 fallos conocidos del baseline (**comparar por nombre, los ids cambian entre árboles**); paridad mmvq propia **Passed**; py-serve **2971 OK / 0 defectos** — los 2 defectos `qwen4_kind` de `.33` los arregló upstream en `.34`, nuevo baseline | verdes |
| componente | `0.1.84.1` instalado (el `strata-vision` se copia del anterior: git log del árbol de visión entre tags = vacío) | `--version` verificado | instalado |
| A/B de era | `.84.1` vs la componente en uso `.83.2`, brazos byte-idénticos salvo exe/log/port | run2: chat 77,97 vs 79,08 · agent 71,18 vs 74,09 · hit idéntico — todo dentro de la variación intra-motor run1→run2; FATAL=0, cero rechazos del journal | **sin regresión** → adoptado |
| alineación | los 7 brazos a `.84.1` (backups `*.pre-841`) | completitud: grep de las rutas viejas sobre configs+launchers activos = vacío; JSON válidos; exes listados uno a uno | hecha; el swap de producción lo lanza el usuario (18-12 14:05) |

Lo que este tramo añadió a la historia de la era:

- **El journal KV se promovió y se cerró**: F5 (gates de era + A/B off/on sin regresión) y
  **F6** — el planificador comprobaba el presupuesto con un estimate y el commit lo rechazaba
  *después* de capturar; F6 comprueba los bytes reales antes de capturar y cae a escritura
  completa con aviso legible (`exceeds the compaction budget; whole write instead`). La causa:
  una sesión viva quedó congelada en 77.515 tokens porque cada delta nuevo pasaba del margen
  (`base/2`), pagando captura y staging condenados (~100 GB de SSD desperdiciados, sin
  corrupción: el fail-closed aguantó). Promovido a los 7 brazos por decisión del usuario
  («está funcionando bien, así que en todos»).
- **Aviso nuevo para quien siga la caja**: cambiar solo el **serve** (el código del checkout)
  también descarta la caché de conversación en disco — el serve nuevo inyecta variables de
  entorno nuevas al engine, y la clave de compatibilidad incluye argv+env. Cada pase de era
  cuesta un prefill en frío por brazo, igual que un exe nuevo.
- **#879 cambió de forma**: dos eventos non-finite en la misma sesión a **28.547 y 36.199**
  tokens — antes todos los eventos estaban entre 52k y 80k. La recuperación diseñada funcionó
  en ambos (descarte + relectura fría, el servicio continuó). Fix upstream: sigue sin existir
  hasta `.34` incluido.
- **Decisión de no-portar (ADR-U12)**: los PRs abiertos del fork ajeno que nos dio las guardas
  de bucle (#9857 y compañía) no se portan; se espera a v0.2.35+. Motivo: su beneficio está
  orientado al brazo Qwen4 y el uso principal de la caja es IQ3_S.
- **Los parches publicados cambian de forma**: para la era `.34` publiqué dos diffs
  acumulados —[series-engine-v0.2.34.patch](patches/era-actual/series-engine-v0.2.34.patch) y
  [series-serve-v0.2.34.patch](patches/era-actual/series-serve-v0.2.34.patch)— en lugar de
  parches sueltos, más la cadena por fases del journal en
  [patches/era-actual/journal-kv-0234/](patches/era-actual/journal-kv-0234/) (F1–F6 + diseño
  y plan). Verificado con sonda propia: los dos acumulados aplican limpios sobre el árbol
  limpio de `v0.2.34`, y la cadena del journal aplica en orden sobre su punto de la serie.

