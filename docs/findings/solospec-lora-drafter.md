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

## Extension (2026-12-16): what is published and what is not

- **Checkpoints on HF (`author=nvidia`, search=SoloSpec)**: only three — `Qwen3.8-27B-SoloSpec`, `diffusiongemma-26B-A4B-it-NVFP4-SoloSpec`, `NVIDIA-Nemotron-3.5-Lightning-30B-A3B-SoloSpec`. **None for Qwen4-35B-A3B**, which is the Hindsight model.
- **Model Zoo in the repo**: Qwen3.6-35B-A3B (260M), Qwen3.5-9B, Qwen3-8B, Gemma-4, Inkling-2-Mini are **"Coming soon"**; Qwen4-35B-A3B does not even appear as pending.
- **Post figures checked against the primary source**: 3.07× RTX PRO 6000, 2.45× GB300, 3.32× DGX Spark; 168 → 542 tok/s on GB200 coding (= 3.23×, coherent with the range). The ×2-3 belongs to GB200/PRO 6000; on GB300 it stays behind DFlash2.
- **Finding that changes the map**: the llamAmpere v0.9.0.1 binary **does load LoRA at runtime** (`--lora FNAME`, `--lora-scaled`, `--lora-init-without-apply`, verified in `--help`). The runtime is not the wall; the walls are (a) the missing adapter for Qwen4-35B-A3B and (b) the missing draft-LoRA+verify mode in the engine.
- **Real training**: the repo ships `train/README.md` (online training in PyTorch + NVIDIA Model Optimizer); a 92M LoRA is not improvised without a datacenter GPU and a coding corpus.

## Implication

- Valid self-improvement signal for the loop: self-drafting speculative decoding via LoRA is a real line and NVIDIA already publishes it. For our 4090 (llamAmpere/llama.cpp) **it is not actionable today** because there is no runtime; it would be a signal to watch if a port appears or if the user sets up SGLang/vLLM on the 4090.
- Honest comparison: 3x on GB200 ≠ 3x on consumer. On GB300 it trails DFlash2. In our case we already use MTP/DFlash2 (llamAmpere draft-mtp-adaptive), which is the equivalent with an embedded drafter.
- SoloSpec's strong point is the low VRAM overhead (small LoRA) and not needing a second model; the weak point is that it depends on runtimes (SGLang/vLLM) that are not ours.

## Verification

Literal search over the sources kept in this session: the HF query `author=nvidia&search=SoloSpec` returned exactly three models (`Qwen3.8-27B-SoloSpec`, `diffusiongemma-26B-A4B-it-NVFP4-SoloSpec`, `NVIDIA-Nemotron-3.5-Lightning-30B-A3B-SoloSpec`) and none for Qwen4-35B-A3B; the repo README lists Qwen3.6-35B-A3B, Qwen3.5-9B, Qwen3-8B, Gemma-4 and Inkling-2-Mini as "Coming soon" with no Qwen4 row. The LoRA runtime claim is a literal search in the engine help (`./llama.cpp-server --help` → `--lora FNAME`, `--lora-scaled FNAME:SCALE,...`, `--lora-init-without-apply`). Both absences and the presence are literal findings over the saved source (K-055), not assumptions.

## Related

- FIND-004 (baseline-v2-plestream): we use draft-mtp-adaptive (MTP/DFlash2), the path with an embedded drafter in llamAmpere.
- FIND-005 (truetok): harness for comparing engines with sealed receipts if a port appears.
