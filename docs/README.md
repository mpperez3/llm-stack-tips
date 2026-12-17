# Documentation of llm-stack-tips

One line per document. Update it in the same change that creates or archives a document.

## Read it if you are about to...

| If you are about to... | Read |
| --- | --- |
| Understand the project in 5 minutes | `../AGENTS.md` |
| Know where we are today | `../.memory-bank/active-context.md` |
| Touch how agents find and update the knowledge | `systems/agent-context.md` |
| Add or change a documented rule | `requirements.md` |
| Change architecture or dependencies | `architecture/decisions/` (only `accepted`) |
| Reuse a domain term | `glossary.md` |
| Read the first decision | `architecture/decisions/ADR-001-project-memory.md` |

Base rule: one fact, one home; everything else links.

## Index

<!-- index:start -->
- [`docs/architecture/decisions/ADR-001-project-memory.md`](architecture/decisions/ADR-001-project-memory.md) — ADR-001: Tips live as findings in the AI module. Read when: you are about to add, move or restructure a tip entry.
- [`docs/constitution.md`](constitution.md) — Project constitution. Read when: before amending a principle or a quality gate of this project.
- [`docs/findings/basalt-ada-ablate-cvec.md`](findings/basalt-ada-ablate-cvec.md) — Finding: Basalt-Ada's --ablate accepts alesha-pro's cvec-nht bank (Qwen4). Read when: When looking for refusal ablation in Qwen4 with Basalt-Ada or when using --ablate with a controlvector GGUF.
- [`docs/findings/basalt-ada-batch-max-running-nvfp4.md`](findings/basalt-ada-batch-max-running-nvfp4.md) — Finding: real batching in Qwen4 requires --kv nvfp4; with k8v4 the slots take turns. Read when: When serving Qwen4-35B-A3B on Basalt-Ada with concurrent clients or when tuning --max-running and --kv.
- [`docs/findings/basalt-ada-ctx-1m-kv-resident.md`](findings/basalt-ada-ctx-1m-kv-resident.md) — Finding: 1M context on Qwen4 with nvfp4 KV + kv-resident in pinned RAM. Read when: When you need more context than VRAM gives or when using --kv-resident / --max-context on Qwen4.
- [`docs/findings/basalt-ampere-3090-rig.md`](findings/basalt-ampere-3090-rig.md) — Finding: Basalt does run on RTX 3090 with Basalt-Ampere (sm_86); hc8 + DFlash2 + ple-io ram. Read when: When setting up Basalt on an Ampere (3090) or converting the GSQ-RCO IQ3_XXS GGUF for sm_86, or when you see 'fp8_a8_gemm requires sm_89' / 'mtp: no 8-bit copy of attn_hyper_connection.
- [`docs/findings/baseline-v2-plestream.md`](findings/baseline-v2-plestream.md) — Finding: baseline v2-plestream Qwen4-35B-A3B on RTX 3070 Ti. Read when: before comparing Qwen4-35B-A3B performance or changing args of the llamampere-qwen4 service.
- [`docs/findings/bf16-no-vale.md`](findings/bf16-no-vale.md) — Finding: BF16 engram isn't worth it. Read when: before choosing BF16 for the engram table or spending disk/NVMe on a larger table.
- [`docs/findings/dflash2-forzado-3070ti-8gb.md`](findings/dflash2-forzado-3070ti-8gb.md) — Finding: forced DFlash2 works on the 8 GB 3070 Ti but is a downgrade (it costs ~40% of speed and half the context). Read when: When evaluating DFlash2 as a drafter on the 3070 Ti 8 GB; when comparing drafters (native MTP vs DFlash2) on 8 GB cards.
- [`docs/findings/engram-mix-and-match.md`](findings/engram-mix-and-match.md) — Finding: engram table swap without touching the base quant (mix and match). Read when: before swapping a quant's engram table or touching the split header.
- [`docs/findings/engram-q8-0.md`](findings/engram-q8-0.md) — Finding: use the Q8_0 engram table in Qwen4-35B-A3B. Read when: before changing the precision of the engram table (--ple) or touching service-qwen4.sh.
- [`docs/findings/engram-sensitive-ssd-stream.md`](findings/engram-sensitive-ssd-stream.md) — Finding: engram is the component most sensitive to quantization and must be streamed from SSD, not loaded into RAM/VRAM. Read when: When quantizing, offloading or serving the engram/PLE table; when deciding which table precision to use.
- [`docs/findings/gsq-rco-iq3-quality.md`](findings/gsq-rco-iq3-quality.md) — Finding: IQ3_XXS GSQ-RCO gives 100.2 % of the base mean and is the sweet spot. Read when: When choosing a quantization for Qwen4-35B-A3B or comparing IQ3_XXS/IQ3_S/IQ2_S by quality and size.
- [`docs/findings/lean-speedups-equivalencia.md`](findings/lean-speedups-equivalencia.md) — Finding: the 5 Lean-proved optimizations are already covered on the 8 GB 3070 Ti; what transfers is the receipt method. Read when: When looking for speedups of the local model; when asking for config/kernel changes with an equivalence receipt.
- [`docs/findings/preset-8qwen4-3070ti-8gb.md`](findings/preset-8qwen4-3070ti-8gb.md) — Finding: the official 8qwen4 preset does NOT beat the custom v2-plestream config on the 8 GB 3070 Ti. Read when: When choosing an engine config for the local 3070 Ti 8 GB GPU; when evaluating the 8qwen4 preset vs the custom v2-plestream config.
- [`docs/findings/qwengine-3070ti-8gb.md`](findings/qwengine-3070ti-8gb.md) — Finding: qwengine is not actionable on the 8 GB 3070 Ti (requires >=24 GB VRAM and 46 GB of weights), even though the sm_86 build exists. Read when: When evaluating qwengine as an engine for the local 8 GB GPU; when deciding whether an engine 'for other GPUs' can run in 8 GB.
- [`docs/findings/solospec-lora-drafter.md`](findings/solospec-lora-drafter.md) — Finding: SoloSpec — the LLM itself acts as drafter with a LoRA, ~3x decode without an external model. Read when: When evaluating decode acceleration via self-drafting speculative decoding (LoRA), or comparing with MTP/DFlash2.
- [`docs/findings/truetok-benchmark.md`](findings/truetok-benchmark.md) — Finding: truetok is an honest, verifiable benchmark for local LLM engines. Read when: When comparing local inference engines (llamAmpere, Strata, Basalt, QEngine) or when choosing a benchmark method for the stack.
- [`docs/glossary.md`](glossary.md) — Glossary. Read when: when a domain term is ambiguous or a new term enters the documentation.
- [`docs/references/adahermes-tips-2026-12-15.md`](references/adahermes-tips-2026-12-15.md) — LLM stack tips received from AdaHermes (2026-12-15). Read when: before touching LLM-stack TLS, llama.cpp/llama-cpp-python, vLLM, Basalt-Ada on Ampere GPUs or the inference gateway.
- [`docs/requirements.md`](requirements.md) — Requirements. Read when: before adding a binding rule or a check to this project.
- [`docs/style.md`](style.md) — Documentation style. Read when: before writing or restructuring a document.
- [`docs/systems/agent-context.md`](systems/agent-context.md) — Agent context. Read when: before changing how the knowledge is organized, validated or committed.
<!-- index:end -->
