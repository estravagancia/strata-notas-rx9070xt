# Community benchmark on AMD Radeon

Measured on 2026-12-22 with `tools/strata_bench.py` (suite 1, 3 runs per test, medians with ranges). Speeds are the engine's own timings; first-token times are measured by the client over HTTP. Speed only: no correctness check was run.

## Hardware and software

- GPU and VRAM: AMD Radeon, 16 GiB VRAM
- CPU: AMD Ryzen 7 9800X3D 8-Core Processor (8 cores, 16 threads); installed RAM: 62.4 GiB; storage: not measured
- OS: Linux 7.0.0-48-generic; GPU driver: not read; CUDA: not read
- Strata: project ?, commit 657dd036; engine 0.1.87.2
- Background workloads and power limits: not recorded

## Model and configuration

- Model and quantization: qwen3.8-flash-next-iq3_s
- Context: 262144 tokens; parallel slots: 1
- Settings: the install's own configuration, unchanged; thinking off for the suite; temperature 0

## Method

Run by `python tools/strata_bench.py` against the HTTP API of a Strata server (already running); model loading is not timed. One warm-up chat and a 1K prompt are discarded first. Every prompt starts with a unique tag, so the conversation cache cannot help the fresh-prompt tests.

- short chat: the three questions of `tools/ab_engine.py`, up to 100 new tokens, 3 runs
- 4K / 16K prompts: generated word lists sized by a calibration request, 24 new tokens, 3 fresh prompts each
- agent session: system prompt and four tools, then 5 turns that each add about 1500 words of a project file and continue from the model's own earlier answers (the way agent clients resend a conversation), 64 new tokens per turn, 3 sessions; the cache numbers come from the answer's usage (`cached_tokens`) and timings (`prompt_n`)
- concurrency (when run): N requests sent at the same moment, total tokens over the wall time of the burst, latency over all requests

## Results

| Configuration | Actual prompt tokens | Reused tokens | Generated tokens | Runs | Prompt tok/s median and range | Decode tok/s median and range | TTFT seconds median and range |
| --- | ---: | ---: | ---: | ---: | --- | --- | --- |
| short chat | 46 (43-51) | 0 | 100 (100-100) | 9 | not measured | 85.3 (79.3-111.7) | 0.48 (0.46-0.69) |
| 4K prompt, fresh | 4019 (4019-4019) | 0 (0-0) | 24 cap | 3 | 2297.2 (2295.9-2583.9) | not measured | 1.77 (1.58-1.78) |
| 16K prompt, fresh | 16058 (16058-16058) | 0 (0-0) | 24 cap | 3 | 3409.8 (3408.2-3443.9) | not measured | 4.74 (4.69-4.74) |
| agent session, follow-up turns | 15678 (15659-15694) at the last turn | see below | up to 64 | 3 | see below | 88.5 (76.5-113.2) | 1.51 (1.35-1.84) |

Ranges are the lowest and highest of the runs; `Runs` counts requests that returned a token.

### Agent session (conversation cache)

Cache hit over the follow-up turns: 71.5 % (71.5-71.5); earlier-turn tokens read again per session: 5 (5-5) (earlier turns that the cache did not hold; the 14831 (14831-14832) new tokens of the files are read once); first turn (nothing cached) first token: 1.48 s (1.38-1.71).

| Turn (run 1) | Prompt tokens | Reused | Read | Prompt tok/s | First token (s) | Decode tok/s |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 0 | 609 | 0 | 609 | 447.5 | 1.384 | 70.6 |
| 1 | 5761 | 630 | 5131 | 2848.0 | 1.827 | 76.5 |
| 2 | 7297 | 5824 | 1473 | 1064.0 | 1.408 | 79.4 |
| 3 | 10594 | 7360 | 3234 | 2136.3 | 1.541 | 83.2 |
| 4 | 12703 | 10633 | 2070 | 1437.4 | 1.467 | 88.5 |
| 5 | 15659 | 12731 | 2928 | 1978.0 | 1.507 | 86.6 |

Per-request data: `results.json`. Engine log lines from the start: `engine-log-excerpt.txt` (when this run started the server).

## Correctness and limitations

Not measured: this is a speed suite. The conversation uses the model's own replies, so token counts differ a little between runs. Machine details come from the server, `nvidia-smi`/`rocm-smi` and the OS; background load and power limits are not recorded. Total time of the suite: 77 s.
