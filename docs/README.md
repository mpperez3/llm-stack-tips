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

## Índice

<!-- index:start -->
- [`docs/architecture/decisions/ADR-001-project-memory.md`](architecture/decisions/ADR-001-project-memory.md) — ADR-001: Tips live as findings in the AI module. Read when: you are about to add, move or restructure a tip entry.
- [`docs/constitution.md`](constitution.md) — Project constitution. Read when: before amending a principle or a quality gate of this project.
- [`docs/findings/basalt-ada-ablate-cvec.md`](findings/basalt-ada-ablate-cvec.md) — Finding: --ablate de Basalt-Ada acepta el banco cvec-nht de alesha-pro (Qwen4). Read when: Al buscar ablation de rechazos en Qwen4 con Basalt-Ada o al usar --ablate con un GGUF controlvector.
- [`docs/findings/basalt-ada-batch-max-running-nvfp4.md`](findings/basalt-ada-batch-max-running-nvfp4.md) — Finding: batching real en Qwen4 exige --kv nvfp4; con k8v4 los slots se turnan. Read when: Al servir Qwen4-35B-A3B en Basalt-Ada con clientes concurrentes o al ajustar --max-running y --kv.
- [`docs/findings/basalt-ada-ctx-1m-kv-resident.md`](findings/basalt-ada-ctx-1m-kv-resident.md) — Finding: contexto 1M en Qwen4 con KV nvfp4 + kv-resident en RAM pinned. Read when: Al necesitar más contexto del que da la VRAM o al usar --kv-resident / --max-context en Qwen4.
- [`docs/findings/basalt-ampere-3090-rig.md`](findings/basalt-ampere-3090-rig.md) — Finding: Basalt sí corre en RTX 3090 con Basalt-Ampere (sm_86); hc8 + DFlash2 + ple-io ram. Read when: Al montar Basalt en una Ampere (3090) o convertir el GGUF GSQ-RCO IQ3_XXS para sm_86, o al ver 'fp8_a8_gemm requires sm_89' / 'mtp: no 8-bit copy of attn_hyper_connection.
- [`docs/findings/baseline-v2-plestream.md`](findings/baseline-v2-plestream.md) — Finding: baseline v2-plestream Qwen4-35B-A3B en RTX 3070 Ti. Read when: antes de comparar rendimiento de Qwen4-35B-A3B o de cambiar args del servicio llamampere-qwen4.
- [`docs/findings/bf16-no-vale.md`](findings/bf16-no-vale.md) — Finding: BF16 engram no vale la pena. Read when: antes de elegir BF16 para la tabla engram o de gastar disco/NVMe en una tabla más grande.
- [`docs/findings/dflash2-forzado-3070ti-8gb.md`](findings/dflash2-forzado-3070ti-8gb.md) — Finding: DFlash2 forzado funciona en la 3070 Ti de 8 GB pero es downgrade (cuesta ~40% de velocidad y la mitad de contexto). Read when: Al evaluar DFlash2 como drafter en la 3070 Ti 8 GB; al comparar drafters (MTP nativo vs DFlash2) en tarjetas de 8 GB.
- [`docs/findings/engram-mix-and-match.md`](findings/engram-mix-and-match.md) — Finding: swap de tabla engram sin tocar el quant base (mix and match). Read when: antes de intercambiar la tabla engram de un quant o de tocar el split header.
- [`docs/findings/engram-q8-0.md`](findings/engram-q8-0.md) — Finding: usar la tabla engram Q8_0 en Qwen4-35B-A3B. Read when: antes de cambiar la precisión de la tabla engram (--ple) o de tocar service-qwen4.sh.
- [`docs/findings/engram-sensitive-ssd-stream.md`](findings/engram-sensitive-ssd-stream.md) — Finding: el engram es el componente más sensible a cuantización y debe streamearse del SSD, no cargarse en RAM/VRAM. Read when: Al cuantizar, offload o servir la tabla engram/PLE; al decidir qué precisión de tabla usar.
- [`docs/findings/gsq-rco-iq3-quality.md`](findings/gsq-rco-iq3-quality.md) — Finding: IQ3_XXS GSQ-RCO da 100,2 % de la media del base y es el punto dulce. Read when: Al elegir cuantización de Qwen4-35B-A3B o al comparar IQ3_XXS/IQ3_S/IQ2_S por calidad y tamaño.
- [`docs/findings/lean-speedups-equivalencia.md`](findings/lean-speedups-equivalencia.md) — Finding: las 5 optimizaciones con prueba Lean ya están cubiertas en la 3070 Ti de 8 GB; lo transferible es el método de recibo. Read when: Al buscar speedups del modelo local; al pedir cambios de config/kernel con recibo de equivalencia.
- [`docs/findings/preset-8qwen4-3070ti-8gb.md`](findings/preset-8qwen4-3070ti-8gb.md) — Finding: el preset oficial 8qwen4 NO supera a la config custom v2-plestream en la 3070 Ti de 8 GB. Read when: Al elegir config de motor para la GPU local 3070 Ti 8 GB; al evaluar el preset 8qwen4 vs la config v2-plestream custom.
- [`docs/findings/qwengine-3070ti-8gb.md`](findings/qwengine-3070ti-8gb.md) — Finding: qwengine no es accionable en la 3070 Ti de 8 GB (requiere >=24 GB VRAM y 46 GB de pesos), aunque el build sm_86 existe. Read when: Al evaluar qwengine como motor para la GPU local 8 GB; al decidir si un motor 'para otras GPUs' puede correr en 8 GB.
- [`docs/findings/solospec-lora-drafter.md`](findings/solospec-lora-drafter.md) — Finding: SoloSpec — el propio LLM hace de drafter con un LoRA, ~3x decode sin modelo externo. Read when: Al evaluar aceleración de decode por decodificación especulativa self-drafting (LoRA), o al comparar con MTP/DFlash2.
- [`docs/findings/truetok-benchmark.md`](findings/truetok-benchmark.md) — Finding: truetok es un benchmark honesto y verificable de engines LLM locales. Read when: Al comparar engines de inferencia local (llamAmpere, Strata, Basalt, QEngine) o al elegir método de benchmark para el stack.
- [`docs/glossary.md`](glossary.md) — Glossary. Read when: when a domain term is ambiguous or a new term enters the documentation.
- [`docs/references/adahermes-tips-2026-12-15.md`](references/adahermes-tips-2026-12-15.md) — Tips del stack LLM recibidos de AdaHermes (2026-12-15). Read when: antes de tocar TLS del stack LLM, llama.cpp/llama-cpp-python, vLLM, Basalt-Ada en GPUs Ampere o el gateway de inferencia.
- [`docs/requirements.md`](requirements.md) — Requirements. Read when: before adding a binding rule or a check to this project.
- [`docs/style.md`](style.md) — Documentation style. Read when: before writing or restructuring a document.
- [`docs/systems/agent-context.md`](systems/agent-context.md) — Agent context. Read when: before changing how the knowledge is organized, validated or committed.
<!-- index:end -->
