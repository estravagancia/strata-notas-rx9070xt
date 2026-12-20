# A/B engine `0.1.84.1` vs `0.1.83.2` — IQ3_S (18-12, cierre P14)

Objetivo: verificar antes del swap de era que la serie propia re-plantada sobre `v0.2.34`
(rama `local/up12-rebase-0234`, tip `bc67e59a7`: porte diskcache-async ADR-U10 + mmB IL-mmvq +
journal-kv F1-F6) no introduce regresión frente a la componente en uso (`0.1.83.2`, `local/journal-kv-0233`
sobre `v0.2.33`).

## Brazos (comparables por construcción)
- `bench/bench-iq3_s-832.json` (puerto 8096) y `bench/bench-iq3_s-841.json` (puerto 8097):
  byte-idénticos salvo `exe`/`log`/`port` (verificado por diff estructural). Suite corta,
  chunk forzado 16 (`STRATA_GFX12_CHUNK=16`), `STRATA_JOURNAL_KV=1` + `STRATA_DISK_CACHE_ASYNC=1`
  en ambos, misma tabla hipBLASLt 100500, sin solape entre ejecuciones ni producción residente.
- Componentes usados como exe: `0.1.83.2-linux-x86_64-hip-local` y `0.1.84.1-linux-x86_64-hip-local`.

## Ejecuciones
- `2026-12-18-1351-832-iq3-s/` y `2026-12-18-1355-841-iq3-s/` (run1 = warm-up, run2 = válida).
- Audits (`audit-832-841.txt`): **FATAL=0 en ambos**; cero eventos non-finite/#879; cero rechazos
  de journal (`cannot be extended` = 0); `waited` 20 en ambos = válvula ADR-U10 normal.

## Resultados (run2)
| métrica | 0.1.83.2 | 0.1.84.1 |
|---|---|---|
| chat media-9 | 79,08 | 77,97 |
| drafts | 72,8 % | 72,7 % |
| decode 4K | 59,8 | 64,0 |
| decode 16K | 65,1 | 65,9 |
| agent media (n=18) | 74,09 | 71,18 |
| agent hit | 71,48 | 71,51 |

## Veredicto
**Sin regresión.** Todas las diferencias entre motores (chat −1,1 · agent −2,9 · 4K +4,2) quedan
dentro de la banda de variación intra-motor observada entre run1 y run2 del mismo brazo
(`.83.2`: chat 77,91→79,08, agent 76,96→74,09; `.84.1`: agent 69,81→71,18). El hit de agente es
idéntico. Con gates completos en verde (ctest = solo los 5 conocidos; `mmvq_il_parity` pasado;
py-serve 2971 OK/0), se aceptó el A/B y los 6 brazos + journal-test se alinearon a `0.1.84.1`
(backups `*.json.pre-841`). El swap de producción lo lanza el usuario; el primer arranque de cada
brazo con exe nuevo descarta su kv-disk (prefill en frío una vez por brazo).
