# Community benchmark on AMD Radeon

Measured on 2026-12-18 with `tools/strata_bench.py` (suite 1, 3 runs per test, medians with ranges). Speeds are the engine's own timings; first-token times are measured by the client over HTTP. Speed only: no correctness check was run.

## Hardware and software

- GPU and VRAM: AMD Radeon, 16 GiB VRAM
- CPU: AMD Ryzen 7 9800X3D 8-Core Processor (8 cores, 16 threads); installed RAM: 62.4 GiB; storage: not measured
- OS: Linux 7.0.0-48-generic; GPU driver: not read; CUDA: not read
- Strata: project ?, commit e8b4b557; engine 0.1.83.2
- Background workloads and power limits: not recorded

## Model and configuration

- Model and quantization: qwen3.8-flash-next-iq3_s
- Context: 94000 tokens; parallel slots: 1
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
| short chat | 46 (43-51) | 0 | 100 (100-100) | 9 | not measured | 74.8 (67.4-92.4) | 0.47 (0.45-0.64) |
| 4K prompt, fresh | 4019 (4019-4019) | 0 (0-0) | 24 cap | 3 | 1888.9 (501.1-2453.6) | not measured | 2.15 (1.66-8.05) |
| 16K prompt, fresh | 16058 (16058-16058) | 0 (0-0) | 24 cap | 3 | 2981.9 (2967.5-3084.9) | not measured | 5.42 (5.24-5.44) |
| agent session, follow-up turns | 15706 (15661-15707) at the last turn | see below | up to 64 | 3 | see below | 77.7 (60.9-99.4) | 1.53 (1.34-2.01) |

Ranges are the lowest and highest of the runs; `Runs` counts requests that returned a token.

### Agent session (conversation cache)

Cache hit over the follow-up turns: 71.5 % (71.5-71.5); earlier-turn tokens read again per session: 5 (5-5) (earlier turns that the cache did not hold; the 14831 (14831-14832) new tokens of the files are read once); first turn (nothing cached) first token: 2.30 s (2.14-2.50).

| Turn (run 1) | Prompt tokens | Reused | Read | Prompt tok/s | First token (s) | Decode tok/s |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 0 | 609 | 0 | 609 | 246.2 | 2.498 | 59.0 |
| 1 | 5771 | 640 | 5131 | 2592.1 | 2.009 | 71.6 |
| 2 | 7307 | 5834 | 1473 | 835.7 | 1.787 | 74.8 |
| 3 | 10604 | 7370 | 3234 | 1664.2 | 1.969 | 70.8 |
| 4 | 12731 | 10661 | 2070 | 1057.3 | 1.987 | 81.4 |
| 5 | 15707 | 12779 | 2928 | 1607.0 | 1.849 | 78.1 |

Per-request data: `results.json`. Engine log lines from the start: `engine-log-excerpt.txt` (when this run started the server).

## Correctness and limitations

Not measured: this is a speed suite. The conversation uses the model's own replies, so token counts differ a little between runs. Machine details come from the server, `nvidia-smi`/`rocm-smi` and the OS; background load and power limits are not recorded. Total time of the suite: 94 s.
