---
read_when: "when a domain term is ambiguous or a new term enters the documentation"
tags: [glossary, terminology]
---

# Glossary

One line per term, with the project's **operational** definition (not the dictionary one).

| Term | Operational definition | Synonyms NOT used |
| --- | --- | --- |
| engram table | The per-layer n-gram table (`per_layer_token_embd.weight`) Qwen4 streams as PLE; it can be swapped independently of the base quant. | "embedding", "PLE weights" |
| PLE | Per-Layer Embedding: the table streamed from NVMe with `LLAMA_PLE_RESIDENT=0` instead of held in RAM/VRAM. | "embeddings" |
| tip / finding | One measured or sourced entry, `docs/findings/<slug>.md` with `FIND-NNN` id and Claim/Method/Evidence/Implication. | "note", "post" |
| estado: aplicado | Measured on this machine and in use, with numbers. | "done", "tested" |
| estado: referencia | Taken from an external source, not measured here. | "info" |
| baseline | The v2-plestream numbers in FIND-004 that every later change is compared against. | "reference" |
| AI module | `.agents/`, the worktree of the knowledge repository on branch `ai`. | "docs repo", "submodule" |
