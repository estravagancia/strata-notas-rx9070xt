# IQ3_S: engine 0.1.77 (`local/up7-rebase-0229`, build `build-rocm103d-0229`) vs engine 0.1.74.2 (the production component `0.1.74.2-linux-x86_64-hip-local`)

Date: 2026-12-08. Machine: AMD Radeon (gfx1200, 16 GB), Ryzen 7 9800X3D, 62.4 GiB RAM,
Linux 7.0.0-48-generic. Context 94000, KV int8, `--kv-resident 16384`, expert cache auto,
`--prefill auto`, dflash2 drafting, `STRATA_GFX12_CHUNK=16`.

Both arms ran the same `tools/strata_bench.py --long` suite, one run each, on a quiet
machine with no production server: 8095 for 0.1.77, 8094 for 0.1.74.2. The two configs
(`bench/bench-iq3_s-77.json`, `bench/bench-iq3_s-74c.json`) are byte-identical except
exe/log/profile-save/lib_dirs/port, and both start from the same base expert profile
(`terminal/data/expert-profile.bin`) — unlike the 2026-11-26 pair, no profile confound.
`results-ech77.json` / `results-ech74c.json` are the raw run2 outputs; the `audit-*.txt`
are `bench/audit-bench.py` over the run folders: both chunk 16384, tabla 100500,
`dlopen=0`, `FATAL=0`, zero `non-finite logits` lines.

First control attempt (`build-rocm103d-0227b`, the v0.2.27 base **without** our local
series) aborted with `unknown argument: --conversation-cache-dir`: the bench flags of our
series need the series. That build stays valid as the ctest gate baseline, not for this
A/B. The failed attempts are kept in `bench/runs/2026-12-08-18{19,25}-ech74b`.

## Results (run2, means as reported by `bench/audit-bench.py`)

| metric | 0.1.77 | 0.1.74.2 | Δ |
|---|---|---|---|
| chat decode tok/s (n=9) | 77.12 | 76.70 | +0.55% |
| chat drafts accepted % | 73.0 | 72.5 | +0.5 pp |
| 4K prompt tok/s (n=3) | 2535 | 2535 | +0.01% |
| 4K first token max (s) | 1.620 | 1.615 | +0.3% |
| 4K decode tok/s | 54.8 | 54.6 | +0.37% |
| 16K prompt tok/s (n=3) | 3571 | 3554 | +0.46% |
| 16K first token max (s) | 4.543 | 4.558 | −0.3% |
| 16K decode tok/s | 64.9 | 59.3 | +9.38% |
| 32K prompt tok/s (n=3) | 3562 | 3555 | +0.2% |
| 32K first token max (s) | 9.082 | 9.093 | −0.1% |
| 32K decode tok/s | 55.1 | 58.9 | −6.40% |
| agent mean tok/s (n=18) | 72.29 | 73.86 | −2.11% |
| agent median-turn tok/s | 75.20 | 73.00 | +3.01% |
| agent expert cache hit % | 70.83 | 70.89 | −0.06 pp |
| total bench wall time (s) | 107.7 | 108.7 | −1.0% |

## Noise context and verdict

The historical spread of this family (`bench/series.py --spread`, chunk 16384 + long,
n=8): CV 16K-dec 7.9%, 32K-dec 6.3%, 4K-dec 14.5%, chat 9.8%, agent ~6%; prefill CV
1.1–4.3%. Against that:

- Prefill is the only stable index and it is equal (+0.01% at 4K, +0.46% at 16K).
- The 16K-dec (+9.4%) and 32K-dec (−6.4%) moves are at the noise scale **and flip
  sign between run1 and run2** (run1: +2.6% / +2.2%), so they are not signal.
- Draft acceptance, cache hit and profile behaviour match (73.0 vs 72.5 %, 70.83 vs
  70.89 %).

**0.1.77 is performance-equivalent to the production 0.1.74.2 on our IQ3_S path.**
No regression. This is the P10.4 gate for the promotion (P10.5).

## Limits

- One bench run per arm, not repeated; decode deltas of a few percent are not
  measurable this way (same limits as the 2026-11-26 pair).
- The 0.1.77 arm is a build-tree binary, not an installed component; both arms use the
  same ROCm 10.3 runtime libraries.
