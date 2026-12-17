---
id: FIND-007
doc_kind: reference
date: 2026-12-15
confidence: high
scope: NVIDIA SoloSpec (NVlabs/SoloSpec, MIT); PyTorch/SGLang/vLLM runtimes; models with a published checkpoint
read_when: "When evaluating decode acceleration via self-drafting speculative decoding (LoRA), or comparing with MTP/DFlash2"
tags: [solospec, nvidia, speculation, lora, decode, vram]
---

# Finding: SoloSpec — the LLM itself acts as drafter with a LoRA, ~3x decode without an external model

- **Author**: NVIDIA NVlabs (repo) + verification 2026-12-15
- **Scope**: any LLM with a published SoloSpec checkpoint; official measurement on GB200/GB300 and RTX PRO 6000
- **Status**: reference (not probed on our GPU)
- **Source**: https://github.com/NVlabs/SoloSpec · https://huggingface.co/collections/nvidia/solospec · paper nvlabs.github.io/SoloSpec

## Claim

SoloSpec turns an LLM into its own diffusion drafter: a LoRA adapter proposes several tokens in parallel and the same frozen model verifies which ones to keep, preserving the output distribution and with low VRAM overhead (LoRA ~33-400M parameters).

## Method

Reading of the official repo (NVlabs/SoloSpec, MIT, 139 stars, checkpoints published on 12-12-2026) and of the HF card of Qwen3.8-27B-SoloSpec; verification of which runtimes it supports and on which GPUs it is measured.

## Evidence

- Mechanism: two passes (two-pass: draft and verify in sequence) or one (one-pass: verifies the current proposal while drafting the next in the same forward pass). The LoRA modifies attention/Mamba projections; LiteTree orders the candidate continuations.
- Speed (card nvidia/Qwen3.8-27B-SoloSpec, batch 1, 71 coding prompts, GB200): SGLang AR baseline 168.29 tok/s decode → **3.22x and 3.21x** decode, **2.59x** end-to-end.
- Watch out with the 3x: on **GB300 it does not hold** — the released checkpoint reaches 2.45x, below DFlash2 (2.88x) in that config (source i10x). The 3x is from GB200 with the SGLang patch.
- VRAM: the LoRA is small (369 MB in fp32; quantized, less). Low overhead compared with an external drafter.
- Model zoo with checkpoints: Qwen3.8-27B (two-pass 92M / one-pass 402M), DiffusionGemma 26B-A4B (368M), Nemotron 3.5 Lightning 30B-A3B (293M). "Coming soon": Qwen3.6-35B-A3B, Qwen3.5-9B, Qwen3-8B, Gemma-4, Inkling-2-Mini.
- Runtimes: PyTorch, SGLang (Qwen3.8), vLLM (Nemotron). **There is no llama.cpp/llamAmpere runtime** → it does not apply directly to our local GPU or to the 4090 with llamAmpere.

## Implication

- Valid self-improvement signal for the loop: self-drafting speculative decoding via LoRA is a real line and NVIDIA already publishes it. For our 4090 (llamAmpere/llama.cpp) **it is not actionable today** because there is no runtime; it would be a signal to watch if a port appears or if the user sets up SGLang/vLLM on the 4090.
- Honest comparison: 3x on GB200 ≠ 3x on consumer. On GB300 it trails DFlash2. In our case we already use MTP/DFlash2 (llamAmpere draft-mtp-adaptive), which is the equivalent with an embedded drafter.
- SoloSpec's strong point is the low VRAM overhead (small LoRA) and not needing a second model; the weak point is that it depends on runtimes (SGLang/vLLM) that are not ours.

## Related

- FIND-004 (baseline-v2-plestream): we use draft-mtp-adaptive (MTP/DFlash2), the path with an embedded drafter in llamAmpere.
- FIND-005 (truetok): harness for comparing engines with sealed receipts if a port appears.
