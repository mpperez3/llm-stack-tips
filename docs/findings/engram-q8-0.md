---
id: FIND-001
doc_kind: reference
date: 2026-12-15
confidence: high
scope: llamampere-qwen4 :8200, RTX 3070 Ti 8 GB, PLE stream from NVMe
read_when: "before changing the precision of the engram table (--ple) or touching service-qwen4.sh"
tags: [qwen4, engram, ple, llamampere, gpu-local]
---

# Finding: use the Q8_0 engram table in Qwen4-35B-A3B

- **Author**: Martín Pérez Pérez (own measurement with `bench_lever.py`)
- **Scope**: `llamampere-qwen4` (`:8200`, RTX 3070 Ti 8 GB), `LLAMA_PLE_RESIDENT=0`
- **Status**: applied
- **Source**: user tip (X @Biggest) + Unsloth primary source (https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/blob/main/engram/README.md) + own benchmark

## Claim

Qwen4-35B-A3B supports changing the precision of its engram table separately from the base quant, and Q8_0 is the best quality/size ratio: it improves coherence without lowering decode and raises parallel throughput by ~30%.

## Method

Qwen4-35B-A3B has a huge per-layer n-gram table (`per_layer_token_embd.weight`, 128 x 160,003,584 = 20.5B values). Each quant ships it in its second file (`-00002-of-00002.gguf`), but the table's precision can be changed separately without touching the base quant.

Available precisions (source: Unsloth, verified):

| Table | Size | RMSE vs BF16 |
|---|---|---|
| BF16 | 40.96 GB | 0 (lossless) |
| Q8_0 | 21.76 GB | 0.0053 |
| Q5_1 | 15.36 GB | 0.0377 |
| IQ4_NL | 11.52 GB | 0.0758 |

KLD measured by Unsloth (WikiText-32K): Q8_0 lowers mean KLD ~6% in UD-Q4_K_XL; BF16 does not improve on Q8_0.

Why it applies to our config:

- In `llamampere-qwen4` (Hindsight, `:8200`, RTX 3070 Ti 8 GB) the PLE table is streamed from NVMe with `LLAMA_PLE_RESIDENT=0`: it does not reside in RAM nor take VRAM.
- Swapping IQ4_NL (11 GB) for Q8_0 (21.76 GB) is VRAM-neutral: only the bytes read per row from NVMe change.
- The model (weights 13 GB, 2.9 bpw) does not change: only the table.

## Evidence

Benchmark (2 runs, `bench_lever.py`, 2026-12-15):

| Metric | IQ4_NL (baseline) | Q8_0 |
|---|---|---|
| Quality | 14/14 | 14/14 (both runs) |
| Single median | 84.7 (range 73.6-90.7) | 79.6 / 98.5 |
| Parallel aggregate | 57.9 | 75.4 / 75.8 (+30%) |
| Cache median | — | 74.0 / 90.7 |
| VRAM | ~6438 MiB | 6223 MiB |

How it was applied:

- Table downloaded from `unsloth/Qwen4-35B-A3B-GGUF/resolve/main/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file` (21,760,487,616 bytes, verified exact).
- `service-qwen4.sh`: `--ple` points to `.../engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file`.
- Reversible backup: `service-qwen4.sh.bak-plestream-iq4nl`.

## Implication

PROMOTED. The Q8_0 table gives the coherence improvement (RMSE 0.0053 vs 0.0758) without lowering decode and with +30% parallel. Permanent config since 2026-12-15.

## Related

- `FIND-002` (BF16 isn't worth it), `FIND-003` (mix and match), `FIND-004` (baseline)
