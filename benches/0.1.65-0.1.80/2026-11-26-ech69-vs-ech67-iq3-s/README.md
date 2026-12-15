# IQ3_S: engine 0.1.69 (`local/up5-rebase-0222`) vs engine 0.1.67 (`local/up4-rebase-0221`)

Date: 2026-11-26. Machine: AMD Radeon (gfx1200, 16 GB), Ryzen 7 9800X3D, 62.4 GiB RAM,
Linux 7.0.0-44. Context 94000, KV int8, `--kv-resident 16384`, expert cache auto,
`--prefill auto`, dflash2 drafting, `STRATA_GFX12_CHUNK=16`.

Both arms ran the same `tools/strata_bench.py --long` suite, one run each, on a quiet
machine with no production server: 8094 for 0.1.69, 8100 for 0.1.67.
`results-ech69.json` is this run's raw output; the 0.1.67 output is
`../2026-11-24-ech67-vs-ech66-iq3-s/results-ech67.json`. `audit-ech69.txt` is
`bench/audit-bench.py` on the run folder: chunk 16384, `dlopen=0`, `FATAL=0`, no
`non-finite logits (#879)` line.

## Results (median, range)

| metric | 0.1.69 | 0.1.67 | Δ |
|---|---|---|---|
| chat decode tok/s | 71.40 (65.60–93.00, n=9) | 69.50 (62.00–90.40, n=9) | +2.7% |
| chat first token (s) | 0.47 (0.45–0.55, n=9) | 0.48 (0.45–0.49, n=9) | −2.1% |
| 4K prompt tok/s | 2498.1 (2494.3–2544.2, n=3) | 2508.4 (2419.0–2521.2, n=3) | −0.4% |
| 4K first token (s) | 1.64 (1.60–1.64, n=3) | 1.63 (1.62–1.69, n=3) | +0.6% |
| 16K prompt tok/s | 3523.0 (3522.1–3552.6, n=3) | 3535.7 (3467.0–3550.8, n=3) | −0.4% |
| 16K first token (s) | 4.59 (4.55–4.59, n=3) | 4.57 (4.55–4.66, n=3) | +0.4% |
| 32K prompt tok/s | 3555.2 (3504.2–3563.5, n=3) | 3540.5 (3517.4–3551.5, n=3) | +0.4% |
| 32K first token (s) | 9.06 (9.04–9.19, n=3) | 9.10 (9.07–9.15, n=3) | −0.4% |
| agent cache hit % | 72.29 | 72.28 | 0 |
| agent turn first token (s) | 1.46 (1.18–1.70, n=18) | 1.52 (1.22–2.41, n=18) | −3.9% |
| agent decode tok/s | 75.65 (49.00–89.20, n=18) | 72.60 (38.70–83.70, n=18) | +4.2% |

Nothing here is a real speed change. Prompt processing is flat at every size (the largest
move is 0.4%, inside the three-run spread), and decode carries a 30–40 tok/s spread in
both arms. `audit-bench.py` reports the same agent cache hit for the two arms (70.88) and
a 2.2 s longer total run for 0.1.69 (145 s vs 139 s), which is the same noise.

## Limits

- One bench run per arm, not repeated. A difference of a few percent in decode is not
  measurable this way; only the prefill figures are stable enough to compare (and they
  are equal).
- The expert profiles differ: 0.1.67 read `terminal/data/expert-profile.bin`, 0.1.69 read
  the learned `expert-profile-learned-iq3s-69.bin`.
- The 0.1.69 arm ran from commit `60e5dba0c` (`local/up5-rebase-0222`, the .69 bench arms
  commit) with `build-rocm103d-0222/strata`; the 0.1.67 arm ran from `1f71e3f9` with
  `build-rocm103d-0221b/strata`.
- The 0.1.69 build was made without `-DSTRATA_KEEP_SYMBOLS`, the same as 0.1.67, so the
  two binaries differ only in the upstream base and the replayed local series.
- The Python server that launched them is not the same file: 0.1.69 ran it from commit
  `60e5dba0c`, 0.1.67 from `1f71e3f9`. The only server change in between is how a local
  image path is passed to the reader (`encode()`), which no text request touches.
- No engine failures in either arm.
