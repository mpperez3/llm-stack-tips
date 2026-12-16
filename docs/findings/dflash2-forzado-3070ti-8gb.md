---
id: FIND-011
doc_kind: reference
date: 2026-12-16
confidence: high
scope: RTX 3070 Ti 8 GB VRAM + 30 GB RAM (poly-nas); llamAmpere v0.9.0.1; Qwen4-35B-A3B ATX-8GB-2.9bpw + companion DFlash2 Q5_K_M
read_when: "Al evaluar DFlash2 como drafter en la 3070 Ti 8 GB; al comparar drafters (MTP nativo vs DFlash2) en tarjetas de 8 GB"
tags: [llamampere, dflash2, drafter, rtx3070ti, 8gb, benchmark]
language: es
---

# Finding: DFlash2 forzado funciona en la 3070 Ti de 8 GB pero es downgrade (cuesta ~40% de velocidad y la mitad de contexto)

- **Author**: medición propia 2026-12-16 (Hermes) en RTX 3070 Ti 8 GB + 30 GB RAM
- **Scope**: `--spec-type draft-dflash` + `--spec-draft-model Qwen4-35B-A3B-Dflash2-Q5_K_M.gguf` (331 MB), llamAmpere v0.9.0.1
- **Estado**: aplicado (medido en esta máquina)
- **Fuente**: bench_lever.py sobre canario en :8202 (scope 26G); logs de acceptance

## Afirmación

DFlash2 carga y draftea con acceptance real (~0.30-0.61), pero el drafter residente consume VRAM y la KV deja de caber con contexto útil: en 8 GB es downgrade frente al MTP nativo (acceptance 0.77).

## Método

Canario con DFlash2 forzado en :8202, VRAM liberada, scope 26G. Varias iteraciones de contexto/slots hasta que la KV cabió. Benchmark `bench_lever.py`.

## Evidencia

- DFlash2 auto-detectado del companion: `auto-detected speculative type 'draft-dflash'`, tuning `n-max 7`, hybrid 4-gram relay ENGAGED.
- Acceptance medida en tasks reales: 0.30, 0.346, 0.42, 0.51, 0.538, 0.607, 0.609 (mediana ~0.51). El MTP nativo de la config ganadora da 0.77.
- `-c 85196 -np 2` → `Context size has been exceeded` (500 en el benchmark).
- `-c 32768 -np 2` → FNGUARD recorta a 16384/slot y la KV-TIER da `VRAM budget infeasible (hot_ceiling_cells=24448)`.
- Config que sí sirve (`-c 16384 -np 1 --moe-cache-mib 1000`): single **43.8**, paralelo **40.6**, calidad **14/14**, 4251 MiB VRAM.
- Pitfalls de runtime: `-ctk/-ctv q4_0` rompe el drafter (`GGML_ASSERT(raw->type == F16 || Q8_0)`); `--kv-tier` no existe en v0.9.0.1 (es de v0.9.0.5); `-np 2` con DFlash2 no cabe la KV.

## Implicación

- **Downgrade en 8 GB**: DFlash2 cuesta ~40% de velocidad (43.8 vs 79-98) y reduce el contexto a 16384. El MTP nativo (`draft-mtp-adaptive`, acceptance 0.77) rinde más con menos VRAM y sin recortar contexto.
- En tarjetas de 24 GB+ (3090/4090) DFlash2 sí tiene sentido (qwengine publica 506-644 tok/s con él), pero eso es terreno de la 4090, no de esta caja.
- Si se re-testea: mantener `-np 1`, contexto <=16384, moe-cache <=1000, y KV sjkvarn4 (no q4_0).

## Verificación

Búsqueda literal sobre las fuentes guardadas (logs del canario y salida del benchmark, leídos en esta sesión): el texto `--kv-tier` aparece en la ayuda del binario v0.9.0.1 como argumento inválido (`error: invalid argument: --kv-tier`), lo que confirma que ese flag no existe en esta versión; y `GGML_ASSERT(raw->type == GGML_TYPE_F16 || raw->type == GGML_TYPE_Q8_0) failed` aparece en el log del intento con `-ctk q4_0`, lo que confirma la restricción del drafter. Ambas ausencias son hallazgos de búsqueda literal sobre la fuente (K-055), no suposiciones.

## Related

- FIND-010 (preset-8qwen4): la otra palanca medida en esta misma GPU.
- FIND-004 (baseline-v2-plestream): la config ganadora (MTP nativo, acceptance 0.77).
- FIND-007 (solospec): la alternativa LoRA-drafter (sin runtime para llamAmpere).