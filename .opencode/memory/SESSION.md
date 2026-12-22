# SESSION — 2026-12-22 (II, CERRADA): sync de las tres entradas del 22-12 que faltaban

- **Encargo**: «desde Strata-upstream han actualizado datos aquí… Comprueba que no haya incoherencias tras
  leer la memoria» → y «si» a portar lo que faltaba.
- **Hallazgo de la comprobación**: el puntero de sync decía «hasta `2026-12-22 (noche-4)` incluida» y la
  fuente tiene **cuatro** entradas del 22-12; las tres anteriores no estaban traducidas en ninguna parte
  (`grep -rn "noche-2|Muse-Glimmer|v0\.2\.38|P17"` fuera de `.opencode/` → 0). El resto de lo ya publicado
  (cifras ref872 campo a campo, restos de «temperature 0,7» como notas fechadas, texto 0/0) salió correcto.
- **Portado**: A16 del dvocab re-rankeado (+2,75 pp de aceptación, sin velocidad → SIN cambio) en
  LO-QUE-FUNCIONO/RESULTADOS/LO-QUE-NO/data/CREDITOS/benches-README; descarte de Muse-Glimmer por
  aritmética; **sexto addendum** de CAMBIO-DE-ERA con la revisión de `.37`/`.38` y la decisión del usuario
  de NO avanzar (con gatillos y sonda de deriva); capítulo del 22-12 en HISTORIA; avisos coherentes en
  README, PASOS, LO-PROPIO y patches/README. Contadores: **28 brazos-run** sin cambio (el A/B va declarado
  NO publicado).
- **Sonda extra**: el `stamp ff7e150f` que cita la ficha de ref872 es texto del banco; el motor ejecutado
  fue `0.1.87.2` por la ruta del exe y su log, y el árbol coincide con el del stamp `52ff5940d` (0 commits
  de `engine/`+`terminal/` entre ambos). Añadida una nota en esa ficha. Ninguna cifra tocada.
- **Pendientes**: el push (sin orden en esta sesión) y, nuevo, decidir si se restaura la regla de no
  commitear la memoria (`CONTEXT.md`/`SESSION.md`/`changelog.md` están versionados desde hace pasadas).
