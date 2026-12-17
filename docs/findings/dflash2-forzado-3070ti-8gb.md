---
id: FIND-011
doc_kind: reference
date: 2026-12-16
confidence: high
scope: RTX 3070 Ti 8 GB VRAM + 30 GB RAM (poly-nas); llamAmpere v0.9.0.1; Qwen4-35B-A3B ATX-8GB-2.9bpw + companion DFlash2 Q5_K_M
read_when: "When evaluating DFlash2 as a drafter on the 3070 Ti 8 GB; when comparing drafters (native MTP vs DFlash2) on 8 GB cards"
tags: [llamampere, dflash2, drafter, rtx3070ti, 8gb, benchmark]
---

# Finding: forced DFlash2 works on the 8 GB 3070 Ti but is a downgrade (it costs ~40% of speed and half the context)

- **Author**: own measurement 2026-12-16 (Hermes) on RTX 3070 Ti 8 GB + 30 GB RAM
- **Scope**: `--spec-type draft-dflash` + `--spec-draft-model Qwen4-35B-A3B-Dflash2-Q5_K_M.gguf` (331 MB), llamAmpere v0.9.0.1
- **Status**: applied (measured on this machine)
- **Source**: bench_lever.py on canary at :8202 (scope 26G); acceptance logs

## Claim

DFlash2 loads and drafts with real acceptance (~0.30-0.61), but the resident drafter consumes VRAM and the KV no longer fits with a useful context: on 8 GB it is a downgrade compared with native MTP (acceptance 0.77).

## Method

Canary with forced DFlash2 at :8202, VRAM freed, scope 26G. Several context/slot iterations until the KV fit. `bench_lever.py` benchmark.

## Evidence

- DFlash2 auto-detected from the companion: `auto-detected speculative type 'draft-dflash'`, tuning `n-max 7`, hybrid 4-gram relay ENGAGED.
- Acceptance measured on real tasks: 0.30, 0.346, 0.42, 0.51, 0.538, 0.607, 0.609 (median ~0.51). The native MTP of the winning config gives 0.77.
- `-c 85196 -np 2` → `Context size has been exceeded` (500 in the benchmark).
- `-c 32768 -np 2` → FNGUARD trims to 16384/slot and KV-TIER gives `VRAM budget infeasible (hot_ceiling_cells=24448)`.
- Config that does work (`-c 16384 -np 1 --moe-cache-mib 1000`): single **43.8**, parallel **40.6**, quality **14/14**, 4251 MiB VRAM.
- Runtime pitfalls: `-ctk/-ctv q4_0` breaks the drafter (`GGML_ASSERT(raw->type == F16 || Q8_0)`); `--kv-tier` does not exist in v0.9.0.1 (it is from v0.9.0.5); `-np 2` with DFlash2 does not fit the KV.

## Implication

- **Downgrade on 8 GB**: DFlash2 costs ~40% of speed (43.8 vs 79-98) and reduces the context to 16384. Native MTP (`draft-mtp-adaptive`, acceptance 0.77) delivers more with less VRAM and without trimming context.
- On 24 GB+ cards (3090/4090) DFlash2 does make sense (qwengine publishes 506-644 tok/s with it), but that is the 4090's turf, not this box's.
- If retested: keep `-np 1`, context <=16384, moe-cache <=1000, and sjkvarn4 KV (not q4_0).

## Verification

Literal search over the saved sources (canary logs and benchmark output, read in this session): the text `--kv-tier` appears in the v0.9.0.1 binary's help as an invalid argument (`error: invalid argument: --kv-tier`), which confirms that the flag does not exist in this version; and `GGML_ASSERT(raw->type == GGML_TYPE_F16 || raw->type == GGML_TYPE_Q8_0) failed` appears in the log of the attempt with `-ctk q4_0`, which confirms the drafter restriction. Both absences are findings from a literal search over the source (K-055), not assumptions.

## Related

- FIND-010 (preset-8qwen4): the other lever measured on this same GPU.
- FIND-004 (baseline-v2-plestream): the winning config (native MTP, acceptance 0.77).
- FIND-007 (solospec): the LoRA-drafter alternative (no runtime for llamAmpere).
