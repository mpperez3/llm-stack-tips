---
id: FIND-010
doc_kind: reference
date: 2026-12-16
confidence: high
scope: RTX 3070 Ti 8 GB VRAM + 30 GB RAM (poly-nas); llamAmpere v0.9.0.1; Qwen4-35B-A3B ATX-8GB-2.9bpw
read_when: "When choosing an engine config for the local 3070 Ti 8 GB GPU; when evaluating the 8qwen4 preset vs the custom v2-plestream config"
tags: [llamampere, 8qwen4, preset, rtx3070ti, 8gb, benchmark]
---

# Finding: the official 8qwen4 preset does NOT beat the custom v2-plestream config on the 8 GB 3070 Ti

- **Author**: own measurement 2026-12-16 (Hermes) on RTX 3070 Ti 8 GB + 30 GB RAM
- **Scope**: Qwen4-35B-A3B ATX-8GB-2.9bpw + PLE IQ4_NL, llamAmpere v0.9.0.1, Hindsight stopped during the measurement
- **Status**: applied (measured on this machine)
- **Source**: bench_lever.py on the canary on :8202 (scope MemoryMax=26G)

## Claim

The official `--preset 8qwen4` (one slot, ctx 212992) performs within the range of the custom `v2-plestream` config (`-c 85196 -np 2`) but gives up parallelism, which is the measurable advantage of the custom one.

## Method

Canary with the official preset on :8202, VRAM freed (service stopped), 26G systemd scope. `bench_lever.py` benchmark (single x3, cache, parallel x2, quality 14). Compared against the v2-plestream + Q8_0 baseline measured on 2026-12-15.

## Evidence

- Preset fit verified in the log: `chosen context 212992, ubatch 4096; fit margin 1024 MiB`, draft window 65536, 5599 MiB VRAM.
- 8qwen4 preset: single median **83.8** (76.3 / 87.0 / 83.8), parallel **65.6**, cache 72.7, **quality 14/14**.
- v2-plestream + Q8_0 baseline (2026-12-15): single 79.6-98.5, parallel **75.4-75.8**, quality 14/14.
- Canary pitfall: launched inside Hermes' cgroup it only gets 3.7 GiB of RAM and dies while loading the experts (`usable RAM is 3.7 GiB`); it has to be launched with `systemd-run --user --scope --property=MemoryMax=26G`.

## Implication

- **Do not promote the preset**: the custom `-np 2` wins on concurrent load (Hindsight's parallel recalls). The one-slot preset is only better for isolated single decode, and it does not even beat the custom's range.
- llamAmpere's official measurement (106.7 tok/s on an 8 GB 3070, ctx 212992) is with the GPU dedicated; with another server on top the fit degrades.
- The canary needs a 26G scope, not the agent's cgroup.

## Related

- FIND-004 (baseline-v2-plestream): the winning config this is compared against.
- FIND-011 (dflash2-forzado-8gb): the other lever measured on this same GPU.
