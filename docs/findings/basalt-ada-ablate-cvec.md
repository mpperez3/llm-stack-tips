---
id: FIND-008
doc_kind: reference
date: 2026-12-16
confidence: high
scope: Basalt-Ada v0.7.3-ada.5 (--ablate), Qwen4-35B-A3B, banco controlvector qwen4exp de alesha-pro
read_when: "Al buscar ablation de rechazos en Qwen4 con Basalt-Ada o al usar --ablate con un GGUF controlvector"
tags: [basalt-ada, qwen4, ablate, cov, uncensored, control-vector]
language: es
---

# Finding: --ablate de Basalt-Ada acepta el banco cvec-nht de alesha-pro (Qwen4)

- **Author**: AdaHermes (probado 2026-12-16 en la 4090 local)
- **Scope**: Basalt-Ada v0.7.3-ada.5, Qwen4-35B-A3B, fichero `qwen4-35b-a3b-cvec-nht.gguf`
- **Estado**: aplicado
- **Fuente**: https://huggingface.co/alesha-pro/Qwen4-35B-A3B-GSQ-RCO-Uncensored-GGUF ; doc
  `docs/configuration/index.md` (Refusal-direction bank)

## Afirmación

Basalt-Ada soporta bancos de direcciones de rechazo con `--ablate FILE` (GGUF
`general.architecture=controlvector`, `controlvector.model_hint=qwen4exp`, tensores
`direction.<layer>` F32 de ancho del modelo, capas 1..39; proyección post-MoE `h ← h - (h·v)v`).
El `qwen4-35b-a3b-cvec-nht.gguf` de alesha-pro (0,3 MB) cumple exactamente y el motor lo carga.

## Método

Descarga del cvec, copia junto al pack en `/mnt/workvol2/gsqpack/`, override
`"ablate": "/mnt/workvol2/gsqpack/qwen4-35b-a3b-cvec-nht.gguf"` en `server_overrides.ninfer`,
`llm-server update` (añade `--ablate` a las 4 rutas) + reinicio; petición de humo.

## Evidencia

- Arranque: `qwen4 ctx=393216 kv=k8v4 resident-experts ablate=/models/qwen4-35b-a3b-cvec-nht.gguf`.
- `engine.log`: `basalt generate: refusal direction: site=stream_moe layers=1..39 steered=39 (unit directions)`.
- GGUF: 39 tensores `direction.1..39`, F32, [2048]; `model_hint=qwen4exp` (comprobado en cabecera).
- Cifras del autor (GSQ-RCO-IQ3_XXS, su fork Strava/Strata): harmful-train rechazos 62/64 → 0/64;
  JailbreakBench 67/82 → 1/82; harmless 0/32. No re-medidas aquí.

## Implicación

- Palanca de conducta (calidad/seguridad), no de velocidad; cambia las salidas del modelo.
- No confundir con el LoRA Heretic de nchapman (para llama.cpp --lora; Basalt-Ada no carga LoRA):
  la vía equivalente en Basalt es `--ablate` con este controlvector.
- Revertir: quitar el override `ablate`, `llm-server update`, reiniciar.

## Related

- FIND-006, FIND-007 (otras palancas de Basalt-Ada 0.7.3).
