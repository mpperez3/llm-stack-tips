---
id: FIND-012
doc_kind: reference
date: 2026-12-16
confidence: high
scope: qwengine v2.1 (satellitedown/qwengine); evalado para RTX 3070 Ti 8 GB + 30 GB RAM
read_when: "Al evaluar qwengine como motor para la GPU local 8 GB; al decidir si un motor 'para otras GPUs' puede correr en 8 GB"
tags: [qwengine, nvfp4, dflash2, rtx3070ti, 8gb, motor]
language: es
---

# Finding: qwengine no es accionable en la 3070 Ti de 8 GB (requiere >=24 GB VRAM y 46 GB de pesos), aunque el build sm_86 existe

- **Author**: verificación de fuente primaria + requisito del instalador, 2026-12-16 (Hermes)
- **Scope**: satellitedown/qwengine v2.1 (release 2026-12-16), modelo `satellitedown/Qwen4-35B-A3B-NVFP4-Abliterated`
- **Estado**: referencia (fuente primaria; no probeado en 8 GB porque el instalador lo rechaza)
- **Fuente**: https://github.com/satellitedown/qwengine · get.sh · CMakePresets.json · HF del modelo NVFP4

## Afirmación

qwengine tiene preset de build para sm_86 (`release-sm86`), pero el instalador exige >=24 GB de VRAM y el pack NVFP4 son 46 GB de pesos: en una 3070 Ti de 8 GB + 30 GB RAM no hay ruta de offload documentada.

## Método

Lectura del `get.sh` (check de VRAM), del `CMakePresets.json` (presets sm_86/89/120a/121a) y del README (requisitos y benchmarks por GPU); verificación del tamaño real del pack en HF.

## Evidencia

- `get.sh`: `"This installer needs Linux x86_64 or aarch64 with an NVIDIA GPU (>= 24 GB VRAM: RTX 3090 / 4090 / 5090 or DGX Spark GB10)"` → exit 1 por debajo de 24 GB.
- `CMakePresets.json`: existen `release-sm86` (arch 86), `release-sm89`, `release`, `spark` (121a). El build para Ampere 8 GB está previsto.
- Pack NVFP4 (HF, tree recursive): `model-00001` 10.01 GB + `model-00002` 10.01 GB + `model-00003` 4.77 GB + `model-fp8-mtp-ple` 21.29 GB = **46.07 GB** de pesos.
- README: KV demand-paged (`--ctx auto`) "fits full 256K on 24-32 GB GPUs"; los codebooks de DFlash2 van a pinned host RAM en tarjetas de 24 GB (256.4 MiB VRAM). Sin ruta de offload para 8 GB.
- Benchmarks publicados: 5090 → 1,618 tok/s DFlash2 / 32,034 pp/s; 4090 (sm_89) → 644 tok/s DFlash2; 3090 (sm_86, 24 GB) → 506 tok/s. Ninguno es de 8 GB.

## Implicación

- **En la 3070 Ti de 8 GB: no accionable hoy** (instalador lo rechaza; 46 GB de pesos sin offload). Sería re-evaluable solo si qwengine publica ruta de offload a host/NVMe o un pack <=8 GB.
- **En la 4090 (24 GB) del usuario: sí es señal forte** (644 tok/s DFlash2, prefill ~2.5x), y es su terreno.
- Lección de criterio: que un motor publique cifras para 24-32 GB no implica que corra en 8 GB, pero tampoco las descarta — el check duro es el requisito del instalador y el tamaño de los pesos, que aquí están verificados.

## Related

- FIND-004 (baseline-v2-plestream): lo que corre hoy en la 3070 Ti de 8 GB.
- FIND-010 / FIND-011: las otras palancas medidas en esta misma GPU.