---
id: FIND-013
doc_kind: reference
date: 2026-12-16
confidence: high
scope: Qwen4-35B-A3B; optimization method with equivalence proof (Lean); reference Mac M3 36 GB vs local GPU RTX 3070 Ti 8 GB + 30 GB RAM
read_when: "When looking for speedups of the local model; when asking for config/kernel changes with an equivalence receipt"
tags: [lean, equivalence, speedup, qwen4, ple, spec-decode, rtx3070ti]
---

# Finding: the 5 Lean-proved optimizations are already covered on the 8 GB 3070 Ti; what transfers is the receipt method

- **Author**: paraschopra (primary source, X 2026-12-16) + mapping to our config verified 2026-12-16
- **Scope**: Mac M3 36 GB (unified memory) as reference; our box has separate VRAM/RAM
- **Status**: applied (mapping verified on the live process)
- **Source**: https://x.com/paraschopra/status/2133177883527176400 · https://agihunt.info/en/p/1a27ed898ef7fd988e6587826d7 · https://vqv.me/s/eWsC8/

## Claim

Qwen4's ×1.9 on Mac M3 (42.48 → 81.37 tok/s) comes from five optimizations, and all five are already present or covered in the local config; what is usable is the method (demand an equivalence proof), not a new speed lever.

## Method

Reading the primary source and the technical echo (AGI Hunt details the optimizations and the proofs); verification on the live process of our config (cmdline, wrapper, service log).

## Evidence

- Reported figure: **42.48 → 81.37 tok/s** (×1.9) on Mac M3 36 GB, with no precision loss.
- Optimizations (AGI Hunt): (1) 11.52 GB embedding table **on disk**, reading only the needed rows; (2) **GPU graph replay**; (3) **fused Metal kernels**; (4) **sparse attention** over historical blocks; (5) **paired speculative decoding** with verification.
- Proofs: 21 Lean files, 2,260 lines, 101 declaration checks, **no `sorry` and no custom axioms**; four groups: indices/layout, order-preserving rewrites (abstract float, valid under BF16/FP32 rounding and NaN), protocol/state (paired speculative = exact serial output, with KV rollback and paging to disk), arithmetic of the speedups.
- Limit declared by the author: the proofs guarantee "same operations in the same order", **never "different order, same result"**.
- Mapping to our config (verified today): (1) `LLAMA_PLE_RESIDENT=0` streams PLE from NVMe, a single `r--s` region, zero resident pages, `PLEPF` 8-171 MiB per block; (5) `draft-mtp-adaptive` with acceptance **0.77** in the service log; (2) graph replay already ships in llamAmpere (whole-graph execution updates); (4) `sjkvarn4` is the equivalent per-region compression; (3) fused kernels are the CUDA engine's.
- Lean is not installed on this box (`lean`/`elan`/`lake` absent).

## Implication

- **No new speed lever**: the five optimizations are covered, and the box's ceiling is 8 GB of VRAM + 30 GB of separate RAM (not unified memory), which limits sparse attention and graph replay. Hence we do not expect ×2.
- **What transfers is the method**: request the change with the receipt of preserved invariants and its declared limit. On this box it is applied without Lean, by contrasting against a measurement (KLD / 0-ULP / quality 14), which is what FIND-010/011/012 did.
- Lean's value is disciplining the care, not discovering the optimization: it matches the user's reading of his own PhD.

## Verification

Literal search over the saved sources (AGI Hunt echo and VQV.me signal, read in this session): the list of five optimizations appears in AGI Hunt's text ("keep the 11.52GB embedding table on disk and fetch only needed rows; GPU graph replay…; fused Metal kernels…; sparse attention…; paired speculative decoding with verification"), and so do the proof counts ("21 Lean files, 2,260 lines, 101 declaration checks, no `sorry` and no custom axioms"). Lean's absence on this box is a literal search over PATH (`which lean elan lake` → "Lean NOT installed"), not an assumption (K-055).

## Related

- FIND-006 (engram sensitive/streamed): optimization (1) verified in detail.
- FIND-004 (baseline-v2-plestream): the config with native MTP (acceptance 0.77).
- FIND-010 / FIND-011 / FIND-012: the same receipt pattern applied to preset, DFlash2 and qwengine.
