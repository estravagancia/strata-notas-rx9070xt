# Addendum 1 (15-12-2026): la era siguió — v0.2.16 → v0.2.31

> Índice de la serie: [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md) (el corte original y la tabla de addenda).
> Anterior: [el corte original de la era](CAMBIO-DE-ERA.md) · Siguiente: [Addendum 2 (18-12-2026): v0.2.32 y v0.2.33; v0.2.34 en evaluación](CAMBIO-DE-ERA-ADDENDUM-02.md)

# Addendum (15-12-2026): la era siguió — v0.2.16 → v0.2.31

Lo publicado arriba se escribió el 20-11, cuando la era actual terminaba en `0.1.62.91`.
Entre el 22-11 y el 14-12 la cadena siguió: once fases de mantenimiento (P1–P11) llevaron
el clon de v0.2.16 a v0.2.31 y los motores de `0.1.62.9x` a `0.1.80.1`. Así fue cada salto
— la cifra de rendimiento de cada par está en [RESULTADOS.md](RESULTADOS.md):

| fecha | base nueva | motor | qué se midió / gate | decisión |
|---|---|---|---|---|
| 22-11 | v0.2.19 | **0.1.65** | A/B contra `0.1.62.90`: prefill +1,7…+2,1 %, chat en ruido | **adoptado** (mantenimiento + toolchain 10.3) |
| 23-11 | v0.2.20 | 0.1.66 | A/B contra `.65`: **plano** | promocionado solo para no quedar atrás |
| 24-11 | v0.2.21 | **0.1.67** | A/B contra `.66`: **+7,3 % en 4K**, +3,1 % en 16K | **adoptado** (única ganancia de la cadena, ajena) |
| 26-11 | v0.2.22 | 0.1.69 | A/B contra `.67`: **plano**, cero regresión | promocionado (mantenimiento) |
| 02–04-12 | v0.2.24/.25 | — | sonda: nada relevante para nosotros | **EN ESPERA** y descartado (ADR-U06) |
| 04-12 | v0.2.27 | **0.1.74.2** | sin A/B; gate = suite de pruebas del proyecto + verificación en runtime. Trajo la **visión a producción** (al día siguiente) y su caché de conversación nativa | **adoptado** |
| 08-12 | v0.2.29 | **0.1.77** | sonda de rebase (74 commits nuestros: 73 aplicados, solo 2 paradas, en artefactos generados; la ruta crítica limpia) + A/B: **plano** | **adoptado** (P10) |
| 13-12 | v0.2.30 | — | sonda en seco 101/101 sin conflictos; el motor `0.1.79` no aportaba nada | no se promocionó |
| 14-12 | v0.2.31 | **0.1.80** → **0.1.80.1** | sonda 102/102 y rebase real **103/103, 0 conflictos**; suites sin regresión; A/B: **plano** | **adoptado**; +0.1 solo por el re-porte del escritor asíncrono |

Lo que este tramo enseñó, en una línea cada punto:

- **Rebases en seco primero**: antes de tocar nada, un `rebase` de prueba sobre el tag nuevo
  cuenta cuántos commits nuestros siguen haciendo falta y cuántos absorbió upstream. En los
  dos últimos saltos salió 0 conflictos (101/101 y 102/102 en la sonda; el rebase real,
  103/103); en el de 08-12 solo 2 de 74 commits hicieron parada, y eran artefactos
  generados: el código nuestro pequeño y bien anclado se re-lava barato.
- **El gate es una suite de no-regresión, no una promesa**: un A/B con la misma suite y
  chunk que la serie anterior. Si mide plano y las suites de pruebas del proyecto están
  verdes, se promociona igual (mantenimiento); si baja algo, se para.
- Nuestro parche CacheKV **murió por absorción**: v0.2.27 trajo su propia caché de
  conversación en disco y sustituyó a nuestro porte del fork kinoyu. Es la mejor suerte
  posible para un parche local: dejar de necesitarlo. Solo sobrevivió su variante asíncrona
  ([patches/era-actual/](patches/era-actual/), 0009).
- Las tablas de artefactos de arriba siguen valiendo; lo nuevo vive en `configs/0.1.80.1/`,
  `scripts/0.1.80.x/` y `benches/0.1.65-0.1.80/`.

---

