---
id: FIND-004
doc_kind: reference
date: 2026-12-15
confidence: high
scope: llamampere v0.9.0.1, Qwen4-35B-A3B-ATX-8GB-2.9bpw, RTX 3070 Ti
read_when: "before comparing Qwen4-35B-A3B performance or changing args of the llamampere-qwen4 service"
tags: [qwen4, llamampere, gpu-local, baseline]
---

# Finding: baseline v2-plestream Qwen4-35B-A3B on RTX 3070 Ti

- **Author**: Martín Pérez Pérez (own measurement with `bench_lever.py`)
- **Scope**: llamampere v0.9.0.1 + Qwen4-35B-A3B-ATX-8GB-2.9bpw + Q8_0 table
- **Status**: applied
- **Source**: own benchmark (llamampere v0.9.0.1, `bench_lever.py`)

## Claim

The v2-plestream reference config with the Q8_0 table delivers ~80-98 tok/s single and ~75 tok/s parallel aggregate with 14/14 quality on RTX 3070 Ti, and is the baseline against which any change is measured.

## Method

Reference config (measured):

- Engine: llamAmpere v0.9.0.1 (llama.cpp fork for RTX 30-series Ampere).
- Model: `Qwen4-35B-A3B-ATX-8GB-2.9bpw.gguf` (13 GB).
- PLE table: Q8_0 stream from NVMe (`LLAMA_PLE_RESIDENT=0`) — see `FIND-001`.
- Args: `-c 85196 -np 2 -fa on -ctk sjkvarn4 -ctv sjkvarn4 --cpu-moe --moe-cache auto --moe-cpu-split --threads 12 --moe-cache-mib 3000`.
- Service: `llamampere-qwen4.service` (systemd user, enabled), scope `MemoryMax=26G`.
- Endpoint: `http://127.0.0.1:8200/v1`, alias `qwen4`. Hindsight (`:9177`) uses it as LLM.

## Evidence

Measured performance (2026-12-15, with Q8_0):

- Single median: 79.6-98.5 tok/s (IQ4_NL historical: 84.7, range 73.6-90.7).
- Parallel aggregate: 75.4-75.8 tok/s (IQ4_NL historical: 57.9).
- Quality: 14/14.
- VRAM: 6223 MiB of 8192. RAM scope: ~17.5 GiB of 26 GiB.

## Implication

Any change of args, table or engine is compared against these figures. The MoE experts (9.61 GiB) are not pinned (they would need 29 GiB of pinnable RAM): decode stays on file pages, a trade-off accepted for `LLAMA_PLE_RESIDENT=0`. Reverting the table swap: `service-qwen4.sh.bak-plestream-iq4nl`.

## Related

- `FIND-001` (Q8_0 table)
