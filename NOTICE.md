# Avisos de procedencia y licencia

Este repositorio está bajo la **Licencia MIT** —su texto íntegro, sin notas intercaladas,
está en [LICENSE](LICENSE). Esta nota separa lo que antes iba incrustado dentro de ese
texto, para que la detección automática de la licencia no se rompa. No es un contrato
distinto ni añade condiciones: solo atribuye. La fuente de detalle es
[CREDITOS.md](CREDITOS.md), que registra quién hizo qué pieza y con qué sonda se comprobó
cada licencia.

## Lo que viene de fuera

- Partes del código en [patches/](patches/) derivan de **Strata**
  ([github.com/Niko1221/Strata](https://github.com/Niko1221/Strata)), Licencia MIT,
  © 2026 Niko1221 y los contribuidores de Strata.
- El parche **CacheKV** deriva del fork de **kinoyu-ai**
  ([github.com/kinoyu-ai/Strata-CacheKV-kinoyu](https://github.com/kinoyu-ai/Strata-CacheKV-kinoyu));
  su autor original es kinoyu-ai, no este repositorio. Hereda la Licencia MIT de Strata.

Los `.patch` generados con `git format-patch` llevan el autor original en el commit, así que
la atribución viaja con cada parche suelto aunque no viaje este fichero encima. La tabla
completa —motor, los tres forks, los pesos y qué huecos siguen sin sonda— está en
[CREDITOS.md](CREDITOS.md) §«Licencias y créditos por parche».

## Lo que es de este repositorio

Los textos, las configs, los guiones y los parches propios (journal KV, el arreglo del índice
del espejo, las series acumuladas) son trabajo de **estravagancia** y quedan bajo la Licencia
MIT de arriba.

Esta nota registra procedencia y atribución; no es asesoramiento legal.
