# A/B de drafter en Qwen4-35B-A3B XLQ8 — MTP vs DFlash2 (17-12)

Sobre el brazo Qwen4 **UD-Q8_K_XL** servido por el motor principal con geometría q4_lite
(`0.1.83.1`, base v0.2.33). Contexto: upstream publicó el drafter DFlash2 oficial de Qwen4
(RadixArk) y `.33` ya valida GGUF/q4_lite genérico para DFlash2; aquí se construyó el pack
con nuestro empaquetador (`qwen4-35b-a3b-dflash2.q4_0-selq4.pack`, 222,7 MB) y se midió si
sustituía al cabezal MTP en HIP.

## Brazos (suite larga, chunk automático, kv-disk por cara, puertos 8098/8099/8100)
- `bench-qwen4-xl-draft-mtp.json`: MTP con `--spec 3` (config de la era previa).
- `bench-qwen4-xl-draft-df2.json`: DFlash2 ventana 6 (`--spec 6 --draft-conf 0,35`, valores
  upstream del GGUF).
- `bench-qwen4-xl-draft-df2s4.json`: DFlash2 ventana 4 (`--spec 4 --draft-conf 0,35` +
  `--draft-tap block-input`).
- Dos ejecuciones por cara (run1 warm-up, run2 válida). Hay dos ejecuciones más de la cara w6
  (22:17 y 22:30) sin `results.json`; no se publican.

## Resultado (run2; Δ sobre MTP)
| métrica | MTP | DFlash2 w6 | DFlash2 w4 |
|---|---|---|---|
| chat media-9 tok/s | 90,79 | **98,71** (+8,7 %) | 94,24 (+3,8 %) |
| agente media tok/s (n=18) | 102,38 | 99,90 (−2,4 %) | **104,44** (+2,0 %) |
| decodificación 16K tok/s | 100,3 | **109,2** (+8,9 %) | 98,4 (−1,8 %) |
| decodificación 32K tok/s | 88,2 | 83,2 (−5,7 %) | **91,1** (+3,3 %) |
| primer token 4K (máx) | 1,70 s | 1,29 s | 1,44 s |
| borradores aceptados | 67,9 % | 58,1 % | 58,4 % |

w6 gana en chat y 16K pero pierde en agente y 32K; **w4 gana o empata en todo salvo 16K** →
adoptado w4 como combo de producción (chat +3,8 %, agente +2,0 %, 32K +3,3 %). Efecto
secundario medido: los slots del expert cache suben de 2084 a 2213 porque la VRAM que ocupaba
el cabezal MTP pasa al cache (diseño de upstream).

## Controles
- `audit-mtp-vs-df2-w6.txt` y `audit-mtp-vs-df2s4.txt`: salidas de `bench/audit-bench.py`;
  cero FATAL/non-finite; acierto de caché idéntico (71,3 %) en las tres caras.
- Nota ADR-044 para brazos Qwen4 con este combo: verificar `--draft dflash2` en la cmdline y
  la línea `strata dflash2: N-token draft head` en el log del arranque.
