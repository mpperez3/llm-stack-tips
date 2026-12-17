---
id: FIND-009
doc_kind: reference
date: 2026-12-16
confidence: high
scope: Qwen4-35B-A3B, ISTA-DASLab GGUF GSQ-RCO quantizations (IQ3_XXS, IQ3_S, IQ2_S, K builds)
read_when: "When choosing a quantization for Qwen4-35B-A3B or comparing IQ3_XXS/IQ3_S/IQ2_S by quality and size"
tags: [qwen4, gsq-rco, iq3_xxs, quantizacion, calidad, ist-daslab]
---

# Finding: IQ3_XXS GSQ-RCO gives 100.2 % of the base mean and is the sweet spot

- **Author**: AdaHermes (review of the ISTA-DASLab model card, 2026-12-16)
- **Scope**: Qwen4-35B-A3B; 8 GGUF GSQ-RCO builds (two families: IQ and K)
- **Status**: reference (author's figures; our local pack is built from IQ3_XXS)
- **Source**: https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF ; arXiv 2604.18556 (GSQ), 2605.00649 (RCO)

## Claim

GSQ = Gumbel-Softmax Quantization (learns grid assignments and per-group scales);
RCO = Riemannian Constrained Optimization (assigns a quant type per tensor under an exact
bit budget). Non-uniform result: IQ3_XXS (3.25 bpw, 14.03 GB on GPU) = 100.2 % of the base
mean across 5 benches (AIME25, GPQA-D, LCB v6, TB 2.1, DeepSWE 1.1, effort xhigh); IQ3_S (3.50)
= 98.4 % (difference within noise, 1.1 GB larger); Q2_K_XL 96.0 %; IQ2_S (2.75 bpw,
11.88 GB) 95.3 %. K builds (4 benches): Q3_K_XXS 96.9 %, Q3_K 99.8 %, Q3_K_XL 99.6 %, Q4_K_S 100.6 %.

## Method

Reading of the model card (benchmark and per-tensor assignment tables), without measuring here.
The benchmarks are the author's, measured at reasoning effort xhigh.

## Evidence

- BF16 base: 69.06 GB on GPU, mean 75.91. IQ3_XXS 76.08 (100.2 %).
- IQ3_XXS assignment (161 choices): gate/up experts 1 IQ1_M, 5 IQ2_XXS, 4 IQ2_XS, 9 IQ2_S,
  3 IQ3_XXS, 18 IQ3_S; down 1 IQ2_XXS, 1 IQ2_XS, 4 IQ2_S, 4 IQ3_XXS, 30 IQ3_S; attention/head
  20 IQ4_XS, 14 Q4_K, 37 Q5_K, 10 Q6_K. Shared experts and hyper-connections at Q8_0; QSA K/V,
  indexer, n-gram projections and the small ones in BF16/F32. The down layers get more bits than gate/up.
- Separate n-gram table: BF16 40.96 GB (recommended) or Q8_0 21.76 GB; token embedding BF16;
  MTP Q4_K (0.49 GB); vision mmproj BF16 0.90 GB.
- Our local `.basalt` pack is built from this IQ3_XXS (27.93 GiB with its own table,
  DFlash2 and vision): loads 13.3 GiB into cuda0 + 0.9 in RAM.

## Implication

- There is no reason to drop to IQ2_S/Q2_K_XL (loses 3-5 points of mean); going up to IQ3_S gives no
  measurable quality and costs +1.1 GB.
- The real price of the quality gain is that IQ3_XXS spreads the bits per tensor (non-uniform).
- The K builds only use scalar types (attention at Q8_0); Q3_K (3.50 bpw) 99.8 % at IQ3_S size.

## Related

- FIND-014, FIND-015 (Basalt-Ada with the GSQ-RCO IQ3_XXS pack).
