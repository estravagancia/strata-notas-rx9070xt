# IQ3_S: engine 0.1.67 (`local/up4-rebase-0221`) vs engine 0.1.66 (build local anterior)

Date: 2026-11-24. Machine: AMD Radeon (gfx1200, 16 GB), Ryzen 7 9800X3D, 62.4 GiB RAM,
Linux 7.0.0-44. Context 94000, KV int8, `--kv-resident 16384`, expert cache auto,
`--prefill auto`, dflash2 drafting, `STRATA_GFX12_CHUNK=16`.

Both arms ran the same `tools/strata_bench.py --long` suite, one run each, on a quiet
machine with no production server running: 8100 for 0.1.67, 8098 for 0.1.66.
`results-ech67.json` and `results-ech66.json` are the raw bench outputs.

## Results (median, range)

| metric | 0.1.67 | 0.1.66 | Δ |
|---|---|---|---|
| chat decode tok/s | 69.50 (62.0–90.4, n=9) | 70.30 (61.9–93.7, n=9) | −1.1% |
| chat first token (s) | 0.48 (0.45–0.49) | 0.48 (0.45–0.60) | 0 |
| 4K prompt tok/s | 2508.4 (2419.0–2521.2) | 2338.5 (2320.2–2403.9) | +7.3% |
| 4K first token (s) | 1.63 (1.62–1.69) | 1.75 (1.70–1.76) | −6.9% |
| 16K prompt tok/s | 3535.7 (3467.0–3550.8) | 3429.7 (3374.4–3430.6) | +3.1% |
| 16K first token (s) | 4.57 (4.55–4.66) | 4.71 (4.71–4.79) | −3.0% |
| 32K prompt tok/s | 3540.5 (3517.4–3551.5) | 3492.9 (3477.8–3507.3) | +1.4% |
| 32K first token (s) | 9.10 (9.07–9.15) | 9.22 (9.18–9.27) | −1.3% |
| agent cache hit % | 70.88 | 70.92 | 0 |
| agent turn first token (s) | 1.54 (1.34–2.41, n=15) | 1.65 (1.42–1.99, n=15) | −6.7% |
| agent decode tok/s | 72.90 (63.7–83.7, n=15) | 76.80 (65.1–95.3, n=15) | −5.1% |

The prefill gain at 4K is the largest and consistent one: the three 4K runs of 0.1.67 are
all faster than the three of 0.1.66, and their ranges do not overlap. The decode figures
carry a wide spread in both arms (61.9–93.7 tok/s), so the small differences there are
inside run-to-run noise with one run per arm.

## Limits

- One bench run per arm, not repeated. Decode medians are not a measurement of a small
  difference.
- The expert profiles differ: 0.1.67 read `terminal/data/expert-profile.bin`, 0.1.66 read
  the learned `expert-profile-learned-iq3s-66.bin`.
- The 0.1.67 arm ran from commit `1f71e3f9` (`local/up4-rebase-0221`), engine 0.1.67.
  The 0.1.66 arm used `build-rocm103d-0220b/strata` (engine 0.1.66) with the same server.
- No engine failures in either arm: `FATAL` and `dlopen` counts are 0, no
  `non-finite logits (#879)` line in either server log.

## The non-finite fault

`tools/repro_nonfinite_67k.py` was sent to both arms with a cold prompt of 68,066 tokens
and 100 generated tokens, so it crosses position 67,654, where the 2026-11-24 production
request (0.1.66, 67,407-token prompt plus 961 generated) died 20 times with
`non-finite logits (#879)`.

Neither arm failed: `repro-ech67.log` and `repro-ech66.log` both say the request completed.
A single cold prompt with 100 new tokens is not the same shape as the failing request
(a 67K conversation with cache reuse, drafting and 961 generated tokens), so this test
does not reproduce the fault in either engine and proves nothing about the fix. It only
shows that the fault does not fire on this simpler shape.
