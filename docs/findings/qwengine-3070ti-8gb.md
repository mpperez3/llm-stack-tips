---
id: FIND-012
doc_kind: reference
date: 2026-12-16
confidence: high
scope: qwengine v2.1 (satellitedown/qwengine); evaluated for RTX 3070 Ti 8 GB + 30 GB RAM
read_when: "When evaluating qwengine as an engine for the local 8 GB GPU; when deciding whether an engine 'for other GPUs' can run in 8 GB"
tags: [qwengine, nvfp4, dflash2, rtx3070ti, 8gb, motor]
---

# Finding: qwengine is not actionable on the 8 GB 3070 Ti (requires >=24 GB VRAM and 46 GB of weights), even though the sm_86 build exists

- **Author**: primary-source verification + installer requirement, 2026-12-16 (Hermes)
- **Scope**: satellitedown/qwengine v2.1 (release 2026-12-16), model `satellitedown/Qwen4-35B-A3B-NVFP4-Abliterated`
- **Status**: reference (primary source; not probed on 8 GB because the installer rejects it)
- **Source**: https://github.com/satellitedown/qwengine · get.sh · CMakePresets.json · HF of the NVFP4 model

## Claim

qwengine has a build preset for sm_86 (`release-sm86`), but the installer requires >=24 GB of VRAM and the NVFP4 pack is 46 GB of weights: on an 8 GB 3070 Ti + 30 GB RAM there is no documented offload path.

## Method

Reading of `get.sh` (VRAM check), `CMakePresets.json` (sm_86/89/120a/121a presets) and the README (requirements and per-GPU benchmarks); verification of the actual pack size on HF.

## Evidence

- `get.sh`: `"This installer needs Linux x86_64 or aarch64 with an NVIDIA GPU (>= 24 GB VRAM: RTX 3090 / 4090 / 5090 or DGX Spark GB10)"` → exit 1 below 24 GB.
- `CMakePresets.json`: `release-sm86` (arch 86), `release-sm89`, `release`, `spark` (121a) exist. The build for 8 GB Ampere is provided for.
- NVFP4 pack (HF, recursive tree): `model-00001` 10.01 GB + `model-00002` 10.01 GB + `model-00003` 4.77 GB + `model-fp8-mtp-ple` 21.29 GB = **46.07 GB** of weights.
- README: demand-paged KV (`--ctx auto`) "fits full 256K on 24-32 GB GPUs"; the DFlash2 codebooks go to pinned host RAM on 24 GB cards (256.4 MiB VRAM). No offload path for 8 GB.
- Published benchmarks: 5090 → 1,618 tok/s DFlash2 / 32,034 pp/s; 4090 (sm_89) → 644 tok/s DFlash2; 3090 (sm_86, 24 GB) → 506 tok/s. None of them is from 8 GB.

## Implication

- **On the 8 GB 3070 Ti: not actionable today** (the installer rejects it; 46 GB of weights with no offload). It would only be re-evaluable if qwengine publishes an offload path to host/NVMe or a pack <=8 GB.
- **On the user's 4090 (24 GB): it is a strong signal** (644 tok/s DFlash2, prefill ~2.5x), and that is its home turf.
- Judgment lesson: an engine publishing figures for 24-32 GB does not imply that it runs in 8 GB, but it does not rule it out either — the hard check is the installer requirement and the weight size, which here are verified.

## Related

- FIND-004 (baseline-v2-plestream): what runs today on the 8 GB 3070 Ti.
- FIND-010 / FIND-011: the other levers measured on this same GPU.
