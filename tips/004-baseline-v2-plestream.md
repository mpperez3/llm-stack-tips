---
fecha: 2026-12-15
fuente: benchmark propio (llamampere v0.9.0.1, bench_lever.py)
estado: aplicado
tags: [qwen4, llamampere, gpu-local, baseline]
---

# Tip 004: baseline v2-plestream Qwen4-35B-A3B en RTX 3070 Ti

## Config de referencia (medida)

- Motor: llamAmpere v0.9.0.1 (fork llama.cpp para RTX 30-series Ampere).
- Modelo: `Qwen4-35B-A3B-ATX-8GB-2.9bpw.gguf` (13 GB).
- Tabla PLE: Q8_0 stream desde NVMe (`LLAMA_PLE_RESIDENT=0`) — ver tip 001.
- Args: `-c 85196 -np 2 -fa on -ctk sjkvarn4 -ctv sjkvarn4 --cpu-moe --moe-cache auto --moe-cpu-split --threads 12 --moe-cache-mib 3000`.
- Servicio: `llamampere-qwen4.service` (systemd user, enabled), scope MemoryMax=26G.
- Endpoint: `http://127.0.0.1:8200/v1`, alias `qwen4`. Hindsight (`:9177`) lo usa como LLM.

## Rendimiento medido (2026-12-15, con Q8_0)

- Single mediano: 79.6-98.5 tok/s (histórico IQ4_NL: 84.7, rango 73.6-90.7).
- Paralelo aggregate: 75.4-75.8 tok/s (histórico IQ4_NL: 57.9).
- Calidad: 14/14.
- VRAM: 6223 MiB de 8192. RAM scope: ~17.5 GiB de 26 GiB.

## Notes de operación

- Los expertos MoE (9.61 GiB) no se pinnean (necesitarían 29 GiB RAM pinables): decode sigue en páginas del fichero. Trade-off aceptado por `LLAMA_PLE_RESIDENT=0`.
- Reversión del swap de tabla: `service-qwen4.sh.bak-plestream-iq4nl`.