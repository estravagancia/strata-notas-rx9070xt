# Community benchmark on AMD Radeon

Measured on 2026-11-23 with `tools/strata_bench.py` (suite 1, 3 runs per test, medians with ranges). Speeds are the engine's own timings; first-token times are measured by the client over HTTP. Speed only: no correctness check was run.

## Hardware and software

- GPU and VRAM: AMD Radeon, 16 GiB VRAM
- CPU: AMD Ryzen 7 9800X3D 8-Core Processor (8 cores, 16 threads); installed RAM: 62.4 GiB; storage: not measured
- OS: Linux 7.0.0-44-generic; GPU driver: not read; CUDA: not read
- Strata: project ?, commit 0f1b1b3a; engine 0.1.66
- Background workloads and power limits: not recorded

## Model and configuration

- Model and quantization: qwen3.8-flash-next-iq3_s
- Context: 94000 tokens; parallel slots: 1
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
| short chat | 46 (43-51) | 0 | 100 (100-100) | 9 | not measured | 70.9 (65.4-102.2) | 0.47 (0.45-0.49) |
| 4K prompt, fresh | 4019 (4019-4019) | 0 (0-0) | 24 cap | 3 | 2535.2 (2533.7-2541.1) | not measured | 1.61 (1.61-1.61) |
| 16K prompt, fresh | 16058 (16058-16058) | 0 (0-0) | 24 cap | 3 | 3554.9 (3550.5-3573.0) | not measured | 4.54 (4.52-4.55) |
| 32K prompt, fresh | 32049 (32049-32049) | 0 (0-0) | 24 cap | 3 | 3567.9 (3546.4-3574.7) | not measured | 9.02 (9.00-9.07) |
| agent session, follow-up turns | 14621 (14591-14652) at the last turn | see below | up to 64 | 3 | see below | 81.1 (68.3-93.9) | 1.51 (1.33-2.21) |

Ranges are the lowest and highest of the runs; `Runs` counts requests that returned a token.

### Agent session (conversation cache)

Cache hit over the follow-up turns: 70.5 % (70.5-70.5); earlier-turn tokens read again per session: 5 (5-5) (earlier turns that the cache did not hold; the 13788 (13788-13788) new tokens of the files are read once); first turn (nothing cached) first token: 1.25 s (1.16-1.27).

| Turn (run 1) | Prompt tokens | Reused | Read | Prompt tok/s | First token (s) | Decode tok/s |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 0 | 609 | 0 | 609 | 536.2 | 1.161 | 55.4 |
| 1 | 4715 | 621 | 4094 | 2551.9 | 1.629 | 76.6 |
| 2 | 6251 | 4778 | 1473 | 1130.6 | 1.328 | 68.3 |
| 3 | 9521 | 6314 | 3207 | 1466.9 | 2.213 | 77.8 |
| 4 | 11612 | 9579 | 2033 | 1490.8 | 1.393 | 81.1 |
| 5 | 14652 | 11666 | 2986 | 2017.3 | 1.507 | 88.9 |

Per-request data: `results.json`. Engine log lines from the start: `engine-log-excerpt.txt` (when this run started the server).

## Correctness and limitations

Not measured: this is a speed suite. The conversation uses the model's own replies, so token counts differ a little between runs. Machine details come from the server, `nvidia-smi`/`rocm-smi` and the OS; background load and power limits are not recorded. Total time of the suite: 109 s.
