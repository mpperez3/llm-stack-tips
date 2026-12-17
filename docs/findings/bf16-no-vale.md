---
id: FIND-002
doc_kind: reference
date: 2026-12-15
confidence: medium
scope: any Qwen4-35B-A3B config with an engram table
read_when: "before choosing BF16 for the engram table or spending disk/NVMe on a larger table"
tags: [qwen4, engram, bf16, kld]
---

# Finding: BF16 engram isn't worth it

- **Author**: Unsloth (measured KLD) + user tip
- **Scope**: engram table precision choice, any config
- **Status**: reference
- **Source**: https://unsloth.ai/docs/models/qwen4

## Claim

BF16 on the engram table does not measurably improve on Q8_0: it doubles the disk size and the NVMe reads with no quality gain.

## Method

Unsloth measured KLD for each engram table precision (IQ4_NL, Q5_1, Q8_0, BF16) on WikiText with 32K-token documents.

## Evidence

- Q8_0 reduces mean KLD ~6% in UD-Q4_K_XL.
- BF16 (40.96 GB, lossless) shows NO improvement over Q8_0.

## Implication

The quality/size sweet spot is Q8_0 (21.76 GB, RMSE 0.0053). BF16 is ruled out for any config, including ours.

Note: the user's original tip said "BF16 is not worth it ime", confirmed by Unsloth's measurement.

## Related

- `FIND-001` (Q8_0 applied in the real config)
