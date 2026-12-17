---
id: FIND-014
doc_kind: reference
date: 2026-12-16
confidence: high
scope: Basalt-Ada v0.7.3-ada.5, Qwen4-35B-A3B (pack GSQ-RCO IQ3_XXS .basalt), RTX 4090 24 GB, 2 slots
read_when: "When serving Qwen4-35B-A3B on Basalt-Ada with concurrent clients or when tuning --max-running and --kv"
tags: [basalt-ada, qwen4, batching, nvfp4, max-running, rendimiento]
---

# Finding: real batching in Qwen4 requires --kv nvfp4; with k8v4 the slots take turns

- **Author**: AdaHermes (measured 2026-12-16 on the local 4090, main node)
- **Scope**: Basalt-Ada v0.7.3-ada.5, `--max-running 2` (2 slots), `--max-context 393216`
- **Status**: applied
- **Source**: local run, 4090, GSQ-RCO IQ3_XXS pack (`/mnt/workvol2/gsqpack/`)

## Claim

`--max-running 2` only gives a concurrency gain if the KV is `nvfp4` (it has batch kernels).
With `--kv k8v4` and 2 slots the engine warns: `--kv k8v4 with 2 slots: the slots take turns (no batch
kernels for this K/V)` — the slots take turns and there is no batching. `nvfp4` also brings the KV down to
7.0 KB/token (vs ~10.9 with k8v4) and costs +0.004..0.008 KLD vs int8 (model doc).

## Method

Two 512-token requests (`max_tokens=512`, same prompt) launched at once against the engine
directly (:18091) with 1 slot vs 2 slots, and a single request as control. `--kv nvfp4` in both.

## Evidence

- 1 slot (nvfp4): 2 simultaneous requests → 7.4 s wall (~140 tok/s aggregate); 1 alone: ~218 tok/s.
- 2 slots (nvfp4): 2 requests → 3.3 s wall, ~300-310 tok/s aggregate (each ~155 tok/s);
  1 alone: ~218-223 tok/s (same).
- 2 slots with k8v4: "slots take turns" warning (no batch gain).
- 3 requests with 2 slots: ~275-281 tok/s aggregate (ordered queue).

## Implication

- For concurrent load (several agents): `--max-running 2 --kv nvfp4`. For a single request nothing
  changes.
- Quality cost: accept nvfp4's +0.004..0.008 KLD (opt-in per the doc).
- With `--kv k8v4` there is no point asking for more than 1 slot: there are no batch kernels.

## Related

- FIND-015 (1M ctx with kv-resident in RAM) uses the same `nvfp4`.
