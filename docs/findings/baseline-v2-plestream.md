---
id: FIND-004
doc_kind: reference
date: 2026-12-15
confidence: high
scope: llamampere v0.9.0.1, Qwen4-35B-A3B-ATX-8GB-2.9bpw, RTX 3070 Ti
read_when: "antes de comparar rendimiento de Qwen4-35B-A3B o de cambiar args del servicio llamampere-qwen4"
language: es
tags: [qwen4, llamampere, gpu-local, baseline]
---

# Finding: baseline v2-plestream Qwen4-35B-A3B en RTX 3070 Ti

- **Author**: Martín Pérez Pérez (medición propia con `bench_lever.py`)
- **Scope**: llamampere v0.9.0.1 + Qwen4-35B-A3B-ATX-8GB-2.9bpw + tabla Q8_0
- **Estado**: aplicado
- **Fuente**: benchmark propio (llamampere v0.9.0.1, `bench_lever.py`)

## Afirmación

La config de referencia v2-plestream con tabla Q8_0 rinde ~80-98 tok/s single y ~75 tok/s paralelo aggregate con calidad 14/14 en RTX 3070 Ti, y es la línea base contra la que se mide cualquier cambio.

## Método

Config de referencia (medida):

- Motor: llamAmpere v0.9.0.1 (fork llama.cpp para RTX 30-series Ampere).
- Modelo: `Qwen4-35B-A3B-ATX-8GB-2.9bpw.gguf` (13 GB).
- Tabla PLE: Q8_0 stream desde NVMe (`LLAMA_PLE_RESIDENT=0`) — ver `FIND-001`.
- Args: `-c 85196 -np 2 -fa on -ctk sjkvarn4 -ctv sjkvarn4 --cpu-moe --moe-cache auto --moe-cpu-split --threads 12 --moe-cache-mib 3000`.
- Servicio: `llamampere-qwen4.service` (systemd user, enabled), scope `MemoryMax=26G`.
- Endpoint: `http://127.0.0.1:8200/v1`, alias `qwen4`. Hindsight (`:9177`) lo usa como LLM.

## Evidencia

Rendimiento medido (2026-12-15, con Q8_0):

- Single mediano: 79.6-98.5 tok/s (histórico IQ4_NL: 84.7, rango 73.6-90.7).
- Paralelo aggregate: 75.4-75.8 tok/s (histórico IQ4_NL: 57.9).
- Calidad: 14/14.
- VRAM: 6223 MiB de 8192. RAM scope: ~17.5 GiB de 26 GiB.

## Implicación

Cualquier cambio de args, tabla o motor se compara contra estas cifras. Los expertos MoE (9.61 GiB) no se pinnean (necesitarían 29 GiB RAM pinables): el decode sigue en páginas del fichero, trade-off aceptado por `LLAMA_PLE_RESIDENT=0`. Reversión del swap de tabla: `service-qwen4.sh.bak-plestream-iq4nl`.

## Related

- `FIND-001` (tabla Q8_0)
