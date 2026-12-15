# IQ3_S: engine 0.1.80 (the production component `0.1.80-linux-x86_64-hip-local`) vs engine 0.1.77 (the previous production component `0.1.77-linux-x86_64-hip-local`)

Date: 2026-12-14. Machine: AMD Radeon (gfx1201, 16 GB), Ryzen 7 9800X3D, 62.4 GiB RAM,
Linux 7.0.0-48-generic. Context 94000, KV int8, `--kv-resident 16384`, expert cache auto,
`--prefill auto`, dflash2 drafting, `STRATA_GFX12_CHUNK=16`, `STRATA_ROUTE_WIN=1`.

Both arms ran the same `tools/strata_bench.py --long` suite, one invocation each (run1 =
warm-up, run2 = valid), on a quiet machine with no production server, both on port 8094.
The two configs (`bench/bench-iq3_s-80.json`, `bench/bench-iq3_s-77c.json`) are derived
from the current production config `terminal/strata-iq3_s-up-231.json` and are identical
except `exe` / `log` / `expert_profile_save`; both start from the same base expert profile
(`terminal/data/expert-profile.bin`), so there is no profile confound. Both exes are
installed components carrying our local series (`BUILD.json`: `0.1.80` from
`local/up8-rebase-0231 9c8d665dc`, `0.1.77` from `local/up7-rebase-0229 c1f188232`), so
this A/B compares the engines, not a build-tree binary against a component.
`results-ech80.json` / `results-ech77c.json` are the raw run2 outputs; `audit-*.txt` are
`bench/audit-bench.py` over the run folders: both chunk 16384, ring 96, tabla 100500,
slots 4350, `dlopen=0`, `FATAL=0`, zero `non-finite` lines. Source runs:
`bench/runs/2026-12-14-1637-ech80-iq3-s` and `bench/runs/2026-12-14-1642-ech77c-iq3-s`.

## Results (run2, means as reported by `bench/audit-bench.py`)

Δ follows the project convention (positive = the 0.1.80 arm is slower).

| metric | 0.1.80 | 0.1.77 | Δ |
|---|---|---|---|
| chat decode tok/s (n=9) | 79.21 | 80.24 | +1.30% |
| chat drafts accepted % | 73.6 | 72.9 | −0.75 pp |
| 4K prompt tok/s (n=3) | 2564 | 2399 | −6.41% |
| 4K first token max (s) | 1.597 | 1.926 | +20.60% |
| 4K decode tok/s | 60.33 | 62.77 | +4.03% |
| 16K prompt tok/s (n=3) | 3575 | 3571 | −0.13% |
| 16K first token max (s) | 4.538 | 4.530 | −0.18% |
| 16K decode tok/s | 66.53 | 65.97 | −0.85% |
| 32K prompt tok/s (n=3) | 3568 | 3571 | +0.09% |
| 32K first token max (s) | 9.062 | 9.051 | −0.12% |
| 32K decode tok/s | 58.93 | 58.03 | −1.53% |
| agent mean tok/s (n=18) | 76.35 | 75.66 | −0.90% |
| agent median-turn tok/s | 77.35 | 75.20 | −2.78% |
| agent expert cache hit % | 71.51 | 71.52 | +0.01 pp |
| total bench wall time (s) | 108.55 | 109.53 | +0.91% |

## Noise context and verdict

Repetition spread measured now (`bench/series.py --spread ech --chunk 16384`, chunk 16384 +
long suite, n=4 historical runs): CV prefill 16K 0.56% / 32K 0.57% / 4K 3.21%; CV decode
4K 14.46%, 16K 7.13%, 32K 5.66%; chat 8.90%, agent mean 4.18%; hit 0.23%. (The group mixes
IQ3_S and IQ3_XXS runs, so its decode CVs are an upper bound; prefill stays the stable
index.) Against that:

- Prefill — the only stable index — is equal: −0.23% at 16K in run1 and −0.13% in run2,
  and +0.09% at 32K, all inside a 0.56–0.57% CV.
- Decode deltas are at or below noise and do not hold: 16K-dec −6.11% (run1) vs −0.85%
  (run2), 32K-dec −1.39% / −1.53%, agent median-turn +1.25% / −2.78% (sign flips).
- The only index with the same sign in both runs is 4K-dec (+5.31% / +4.03% slower on
  0.1.80). That is well inside the 14.46% CV of that index and the ordering was not
  alternated (the 0.1.80 arm ran first), so it is not a measured effect.
- Draft acceptance and expert routing match (73.6/72.9 vs 72.3/72.7 %, hit 71.51 vs
  71.52 %) — consistent with 0.1.80 carrying no engine source changes over 0.1.77 (the
  v0.2.31 bump adds no `engine/` code; its four `terminal/serve` commits only touch the
  standalone `strata-q4-lite` `.strata` path, which our `--pack` setup does not use).

**0.1.80 is performance-equivalent to 0.1.77 on our IQ3_S path. No regression: the P10.4
gate for the v0.2.31 / engine 0.1.80 promotion is passed.** The swap to 0.1.80 in
production was decided and run separately; this A/B only confirms it changed nothing.

## Limits

- One bench invocation per arm; decode deltas of a few percent are not measurable this way
  (same limits as the 2026-11-26 and 2026-12-08 pairs). A 4K-dec repeat would be needed to
  tell whether its consistent sign is anything.
- Arm order not alternated: 0.1.80 ran at 16:37, 0.1.77 at 16:42.
- The persistent disk cache (`--conversation-cache-persist`) behaved as expected: the 0.1.80 arm
  discarded 1 entry and the 0.1.77 arm discarded all 26, each with `different
  model/build/configuration` (production had written entries with 0.1.80 at 16:22). It does not
  affect the measurements: the serve reports a disk-cache floor of 60001 tokens, so the suite's
  ≤32K prompts never enter it (inference over the checked log lines).
- Not comparable with the 2026-12-08 (`0.1.77` vs `0.1.74.2`) numbers: the production config
  changed since — draft pack `qwen3.8-flash-next-dflash2.strata1.q4_0-selq4.pack`, cvec
  flags out, `--vram-reserve-mib 1280` and `STRATA_ROUTE_WIN=1`. These arms use today's
  production settings.
