---
id: FIND-006
doc_kind: reference
date: 2026-12-15
confidence: high
scope: Qwen4-35B-A3B, per-layer n-gram table (engram/PLE); llamAmpere/llama.cpp runtime; RTX 3070 Ti 8 GB
read_when: "When quantizing, offloading or serving the engram/PLE table; when deciding which table precision to use"
tags: [qwen4, engram, ple, quantization, offload, nvme]
---

# Finding: engram is the component most sensitive to quantization and must be streamed from SSD, not loaded into RAM/VRAM

- **Author**: community post (X) + primary-source verification and own measurement 2026-12-15
- **Scope**: Qwen4-35B-A3B (`per_layer_token_embd.weight` table, 128 x 160,003,584 = 20.5B values)
- **Status**: applied (verified on our machine) + reference (sources)
- **Source**: https://unsloth.ai/docs/models/qwen4 · https://github.com/QwenLM/Qwen4/issues/5 · https://arxiv.org/abs/2610.31646 · own measurement

## Claim

The engram table is the model component most sensitive to quantization error and does not need to reside in RAM/VRAM: it is streamed from SSD. The optimal precision is Q8_0 (not BF16, and do not go lower).

## Method

Verification on the live process (PLE file mappings, resident pages, PLEPF log lines) + reading primary sources (Unsloth, the official Qwen repo, the low-bit n-gram paper) + the Q8_0/IQ4_NL swap benchmark of 2026-12-15.

## Evidence

- Verified in the model process: the PLE file has a single `r--s` region (shared read-only mmap) and **zero resident pages**; `LLAMA_PLE_RESIDENT=0` streams from NVMe. The `[PLEPF]` log lines show 8-171 MiB of pages read per 4096-token block, never the whole table.
- Quantization sensitivity (primary source, RMSE vs BF16): IQ4_NL 0.0758 · Q5_1 0.0377 · Q8_0 0.0053 · BF16 0.
- Qwen removing the n-gram embeddings suffers a substantial quality drop (issue #5 of the official repo: "advise against removing the n-gram embeddings").
- Unsloth: the table lives on SSD (`--load-mode mmap --lazy-mode on`), saving >30% of RAM and VRAM.
- Own benchmark (2026-12-15, bench_lever.py): Q8_0 vs IQ4_NL → quality 14/14 in both; single 79.6-98.5 vs 84.7; **parallel 75.4-75.8 vs 57.9 (+30%)**. The Q8_0 table does not penalize decode and improves parallelism.
- KLD (Unsloth, WikiText-32K): Q8_0 lowers mean KLD ~6%; **BF16 does not improve on Q8_0** → BF16 (40.96 GB) is not worth it.
- Nuance from the official source (issue #5): n-gram embeddings "tolerate a higher level of quantization than standard embeddings"; arXiv paper 2610.31646 shows bit allocation matters (for Qwen 4/3 > 3/4 for bigrams).

## Implication

- Correct regime: **stream the table from SSD** (we already do, with `LLAMA_PLE_RESIDENT=0`) and keep the table at **Q8_0** (optimal quality/size; BF16 adds nothing, lower degrades).
- Do not quantize the table below Q8_0 and do not remove it. Do not try to load it whole into RAM/VRAM on 8 GB cards.
- The community post gets the emphasis right (sensitivity + do not load into RAM) but its "do not quantize" is partly wrong: quantizing to Q8_0 is the measured optimum.
- Qwen's official card mentions the n-grams but not the offload; Unsloth does document it. People's confusion comes from it not being on Qwen's site.

## Verification

Literal search over the saved source (engram README in `unsloth/Qwen4-35B-A3B-GGUF`, `engram/README.md`): the term "offload"/"SSD" appears in Unsloth's README ("stores the n-gram embedding table (engram) on SSD… saves over 30% of RAM and VRAM"), and in the official card `Qwen/Qwen4-35B-A3B` the n-grams are mentioned ("n-gram embeddings… improves model quality without extra compute or accelerator memory overhead") but with no SSD offload. So the absence of offload in Qwen's card is a literal-search finding (K-055), not an assumed omission.

## Related

- FIND-001 (engram-q8-0): the concrete swap and its benchmark.
- FIND-002 (bf16-no-vale): why BF16 adds nothing.
- FIND-003 (engram-mix-and-match): how to change the table without touching the base quant.
