# Community benchmark on AMD Radeon

Measured on 2026-12-17 with `tools/strata_bench.py` (suite 1, 3 runs per test, medians with ranges). Speeds are the engine's own timings; first-token times are measured by the client over HTTP. Speed only: no correctness check was run.

## Hardware and software

- GPU and VRAM: AMD Radeon, 16 GiB VRAM
- CPU: AMD Ryzen 7 9800X3D 8-Core Processor (8 cores, 16 threads); installed RAM: 62.4 GiB; storage: not measured
- OS: Linux 7.0.0-48-generic; GPU driver: not read; CUDA: not read
- Strata: project ?, commit 7a67bb1b; engine 0.1.83.1
- Background workloads and power limits: not recorded

## Model and configuration

- Model and quantization: qwen4-35b-a3b-ud-q8_k_xl
- Context: 131072 tokens; parallel slots: 1
- Settings: the install's own configuration, unchanged; thinking off for the suite; temperature 0

## Method

Run by `python tools/strata_bench.py --long` against the HTTP API of a Strata server (already running); model loading is not timed. One warm-up chat and a 1K prompt are discarded first. Every prompt starts with a unique tag, so the conversation cache cannot help the fresh-prompt tests.

- short chat: the three questions of `tools/ab_engine.py`, up to 100 new tokens, 3 runs
- 4K / 16K prompts: generated word lists sized by a calibration request, 24 new tokens, 3 fresh prompts each
- agent session: system prompt and four tools, then 5 turns that each add about 1500 words of a project file and continue from the model's own earlier answers (the way agent clients resend a conversation), 64 new tokens per turn, 3 sessions; the cache numbers come from the answer's usage (`cached_tokens`) and timings (`prompt_n`)
- concurrency (when run): N requests sent at the same moment, total tokens over the wall time of the burst, latency over all requests

## Results

| Configuration | Actual prompt tokens | Reused tokens | Generated tokens | Runs | Prompt tok/s median and range | Decode tok/s median and range | TTFT seconds median and range |
| --- | ---: | ---: | ---: | ---: | --- | --- | --- |
| short chat | 57 (54-62) | 0 | 100 (100-100) | 9 | not measured | 92.9 (79.8-105.1) | 0.88 (0.75-0.98) |
| 4K prompt, fresh | 4020 (4020-4020) | 0 (0-0) | 24 cap | 3 | 2396.4 (2393.1-2816.7) | not measured | 1.70 (1.45-1.70) |
| 16K prompt, fresh | 16058 (16058-16058) | 0 (0-0) | 24 cap | 3 | 4321.3 (4184.7-4384.1) | not measured | 3.74 (3.69-3.86) |
| 32K prompt, fresh | 32049 (32049-32049) | 0 (0-0) | 24 cap | 3 | 4456.4 (4357.5-4462.8) | not measured | 7.22 (7.21-7.39) |
| agent session, follow-up turns | 15597 (15574-15617) at the last turn | see below | up to 64 | 3 | see below | 103.6 (87.6-117.1) | 0.94 (0.74-1.45) |

Ranges are the lowest and highest of the runs; `Runs` counts requests that returned a token.

### Agent session (conversation cache)

Cache hit over the follow-up turns: 71.3 % (71.3-71.3); earlier-turn tokens read again per session: 5 (5-5) (earlier turns that the cache did not hold; the 14819 (14819-14820) new tokens of the files are read once); first turn (nothing cached) first token: 1.13 s (1.10-1.45).

| Turn (run 1) | Prompt tokens | Reused | Read | Prompt tok/s | First token (s) | Decode tok/s |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 0 | 546 | 0 | 546 | 490.7 | 1.131 | 100.5 |
| 1 | 5686 | 557 | 5129 | 3581.0 | 1.453 | 106.6 |
| 2 | 7217 | 5747 | 1470 | 1770.9 | 0.849 | 90.8 |
| 3 | 10512 | 7280 | 3232 | 3526.8 | 0.939 | 113.4 |
| 4 | 12639 | 10571 | 2068 | 2251.7 | 0.94 | 104.4 |
| 5 | 15617 | 12691 | 2926 | 2918.1 | 1.025 | 93.6 |

Per-request data: `results.json`. Engine log lines from the start: `engine-log-excerpt.txt` (when this run started the server).

## Correctness and limitations

Not measured: this is a speed suite. The conversation uses the model's own replies, so token counts differ a little between runs. Machine details come from the server, `nvidia-smi`/`rocm-smi` and the OS; background load and power limits are not recorded. Total time of the suite: 90 s.
