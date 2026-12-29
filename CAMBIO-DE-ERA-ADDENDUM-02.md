# Addendum 2 (18-12-2026): v0.2.32 y v0.2.33; v0.2.34 en evaluación

> Índice de la serie: [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md) (el corte original y la tabla de addenda).
> Anterior: [Addendum 1 (15-12-2026): la era siguió — v0.2.16 → v0.2.31](CAMBIO-DE-ERA-ADDENDUM-01.md) · Siguiente: [Addendum 3 (18-12-2026, noche): v0.2.34 adoptada — motor `0.1.84.1`](CAMBIO-DE-ERA-ADDENDUM-03.md)

# Segundo Addendum (18-12-2026): v0.2.32 y v0.2.33; v0.2.34 en evaluación

Entre el 15 y el 18-12 la cadena dio dos saltos más y dejó uno evaluado sin ejecutar. Igual
que antes: cada fila con su sonda, su gate y su decisión — las cifras de rendimiento están en
[RESULTADOS.md](RESULTADOS.md).

| fecha | base nueva | motor | qué se midió / gate | decisión |
|---|---|---|---|---|
| 15-12 | v0.2.32 | **0.1.81** → **0.1.81.1** | sonda: 0 parches propios absorbidos; gate completo sobre la variante mmB: build rc=0, suite ctest con solo los 5 fallos conocidos del baseline, suite del servidor 2868 OK | **adoptado**; +0.1 por el re-porte del escritor asíncrono |
| 16-12 | v0.2.33 | **0.1.83** → **0.1.83.1** | sonda: 2 conflictos (ambos nuestros, no absorbidos); rebase real + gate completo: ctest con solo los 5 conocidos y la suite del servidor verde con 2 defectos nuevos **de upstream** reproducidos en el tag limpio (nuevo conjunto conocido de la era) | **adoptado**; `0.1.83.1` instalado y en producción desde el 16-12 21:43 |
| 18-12 | v0.2.34 | 0.1.84 (sin construir) | sonda en seco de la serie completa (185 commits desde v0.2.33): 181 aplican limpios, 4 paradas — solo los 4 conocidos: SETTINGS.md, CMakeLists (stamp), settings-register.json, server.py; 0 parches absorbidos; #879 sigue sin fix buscado en el rango | **EN EVALUACIÓN** (fase siguiente) |

Lo que este tramo añadió a la historia de la era:

- **Una decisión de diseño contra upstream y a sabiendas**: v0.2.32 trajo su propio knob de
  instrucción extendida para mmvq (`STRATA_HIP_MMVQ_IL`) con una estructura que no encajaba
  con nuestra portación gfx12. Estudié las dos variantes en paralelo (adoptar el knob
  upstream vs mantener el nuestro) y elegí la segunda («mmB»): nuestras ramas HIP fuera de
  su control de compilación. La paridad bit a bit del mmvq propio verificada en ambas; la
  comparación con upstream queda como deuda declarada, no como riesgo silencioso.
- **Un subsistema completamente nuestro**: el **journal KV incremental** (rama aparte, diseño
  y plan publicados como parches en [patches/era-actual/journal-kv/](patches/era-actual/journal-kv/)).
  Nace de un problema que upstream no tiene —o no nombra—: con sesiones de >100.000 tokens la
  caché de conversación en disco reescribía ~1,9 GB **por turno**. El journal lo convierte en
  append de ~10–35 ms y ya está validado en producción (restauración de 114.693 tokens en
  775 ms; ver [benches/0.1.81-0.1.83/](benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/)).
- **Un aviso para quien siga las notas desde v0.2.34**: upstream retira allí el host separado
  `strata-q4-lite`. A mí no me afecta si sigo nuestros brazos Qwen4 por la vía del
  motor principal con geometría q4_lite, que es como ya corren desde la era `.33` — pero las
  notas antiguas que mencionaban ese host quedan obsoletas.
- La regla que sigue mandando todo: **sonda en seco primero**. En los tres saltos el número de
  conflictos dijo exactamente lo que había que hacer antes de tocar nada (0 absorbidos, 2
  nuestros, 4 nuestros).

