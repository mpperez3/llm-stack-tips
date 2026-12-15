---
id: FIND-001
doc_kind: reference
date: 2026-12-15
confidence: high
scope: llamampere-qwen4 :8200, RTX 3070 Ti 8 GB, PLE stream desde NVMe
read_when: "antes de cambiar la precisión de la tabla engram (--ple) o de tocar service-qwen4.sh"
language: es
tags: [qwen4, engram, ple, llamampere, gpu-local]
---

# Finding: usar la tabla engram Q8_0 en Qwen4-35B-A3B

- **Author**: Martín Pérez Pérez (medición propia con `bench_lever.py`)
- **Scope**: `llamampere-qwen4` (`:8200`, RTX 3070 Ti 8 GB), `LLAMA_PLE_RESIDENT=0`
- **Estado**: aplicado
- **Fuente**: tip de usuario (X @Biggest) + fuente primaria Unsloth (https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/blob/main/engram/README.md) + benchmark propio

## Afirmación

Qwen4-35B-A3B admite cambiar la precisión de su tabla engram por separado del quant base, y Q8_0 es la mejor relación calidad/tamaño: mejora la coherencia sin bajar el decode y sube el paralelo un ~30%.

## Método

Qwen4-35B-A3B tiene una tabla n-gram por capa enorme (`per_layer_token_embd.weight`, 128 x 160,003,584 = 20.5B valores). Cada quant la trae en su segundo fichero (`-00002-of-00002.gguf`), pero se puede cambiar la precisión de la tabla por separado sin tocar el quant base.

Precisions disponibles (fuente: Unsloth, verificado):

| Tabla | Tamaño | RMSE vs BF16 |
|---|---|---|
| BF16 | 40.96 GB | 0 (lossless) |
| Q8_0 | 21.76 GB | 0.0053 |
| Q5_1 | 15.36 GB | 0.0377 |
| IQ4_NL | 11.52 GB | 0.0758 |

KLD medido por Unsloth (WikiText-32K): Q8_0 baja el KLD medio ~6% en UD-Q4_K_XL; BF16 no mejora a Q8_0.

Por qué aplica a nuestra config:

- En `llamampere-qwen4` (Hindsight, `:8200`, RTX 3070 Ti 8 GB) la tabla PLE se streamea desde NVMe con `LLAMA_PLE_RESIDENT=0`: no reside en RAM ni ocupa VRAM.
- El swap de IQ4_NL (11 GB) a Q8_0 (21.76 GB) es VRAM-neutro: solo cambian los bytes leídos por fila desde NVMe.
- El modelo (pesos 13 GB, 2.9 bpw) no cambia: solo la tabla.

## Evidencia

Benchmark (2 corridas, `bench_lever.py`, 2026-12-15):

| Métrica | IQ4_NL (baseline) | Q8_0 |
|---|---|---|
| Calidad | 14/14 | 14/14 (ambas corridas) |
| Single mediano | 84.7 (rango 73.6-90.7) | 79.6 / 98.5 |
| Paralelo aggregate | 57.9 | 75.4 / 75.8 (+30%) |
| Cache mediano | — | 74.0 / 90.7 |
| VRAM | ~6438 MiB | 6223 MiB |

Cómo se aplicó:

- Tabla descargada de `unsloth/Qwen4-35B-A3B-GGUF/resolve/main/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file` (21,760,487,616 bytes, verificado exacto).
- `service-qwen4.sh`: `--ple` apunta a `.../engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file`.
- Backup reversible: `service-qwen4.sh.bak-plestream-iq4nl`.

## Implicación

PROMOVIDO. La tabla Q8_0 da la mejora de coherencia (RMSE 0.0053 vs 0.0758) sin bajar decode y con el paralelo +30%. Config permanente desde 2026-12-15.

## Related

- `FIND-002` (BF16 no vale la pena), `FIND-003` (mix and match), `FIND-004` (baseline)
