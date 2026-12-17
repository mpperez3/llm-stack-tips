---
id: FIND-008
doc_kind: reference
date: 2026-12-16
confidence: high
scope: Basalt-Ada v0.7.3-ada.5 (--ablate), Qwen4-35B-A3B, controlvector bank qwen4exp from alesha-pro
read_when: "When looking for refusal ablation in Qwen4 with Basalt-Ada or when using --ablate with a controlvector GGUF"
tags: [basalt-ada, qwen4, ablate, cov, uncensored, control-vector]
---

# Finding: Basalt-Ada's --ablate accepts alesha-pro's cvec-nht bank (Qwen4)

- **Author**: AdaHermes (tested 2026-12-16 on the local 4090)
- **Scope**: Basalt-Ada v0.7.3-ada.5, Qwen4-35B-A3B, file `qwen4-35b-a3b-cvec-nht.gguf`
- **Status**: applied
- **Source**: https://huggingface.co/alesha-pro/Qwen4-35B-A3B-GSQ-RCO-Uncensored-GGUF ; doc
  `docs/configuration/index.md` (Refusal-direction bank)

## Claim

Basalt-Ada supports refusal-direction banks with `--ablate FILE` (GGUF
`general.architecture=controlvector`, `controlvector.model_hint=qwen4exp`, tensors
`direction.<layer>` F32 of model width, layers 1..39; post-MoE projection `h ← h - (h·v)v`).
alesha-pro's `qwen4-35b-a3b-cvec-nht.gguf` (0.3 MB) matches exactly and the engine loads it.

## Method

Download of the cvec, copied next to the pack in `/mnt/workvol2/gsqpack/`, override
`"ablate": "/mnt/workvol2/gsqpack/qwen4-35b-a3b-cvec-nht.gguf"` in `server_overrides.ninfer`,
`llm-server update` (adds `--ablate` to the 4 routes) + restart; smoke request.

## Evidence

- Startup: `qwen4 ctx=393216 kv=k8v4 resident-experts ablate=/models/qwen4-35b-a3b-cvec-nht.gguf`.
- `engine.log`: `basalt generate: refusal direction: site=stream_moe layers=1..39 steered=39 (unit directions)`.
- GGUF: 39 `direction.1..39` tensors, F32, [2048]; `model_hint=qwen4exp` (checked in the header).
- Author's figures (GSQ-RCO-IQ3_XXS, his Strava/Strata fork): harmful-train refusals 62/64 → 0/64;
  JailbreakBench 67/82 → 1/82; harmless 0/32. Not re-measured here.

## Implication

- Behavior lever (quality/safety), not speed; it changes the model's outputs.
- Do not confuse it with nchapman's Heretic LoRA (for llama.cpp --lora; Basalt-Ada does not load LoRA):
  the equivalent path in Basalt is `--ablate` with this controlvector.
- Revert: remove the `ablate` override, `llm-server update`, restart.

## Related

- FIND-014, FIND-015 (other Basalt-Ada 0.7.3 levers).
