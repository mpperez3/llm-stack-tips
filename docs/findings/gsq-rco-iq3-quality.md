---
id: FIND-009
doc_kind: reference
date: 2026-12-16
confidence: high
scope: Qwen4-35B-A3B, cuantizaciones GGUF GSQ-RCO de ISTA-DASLab (IQ3_XXS, IQ3_S, IQ2_S, K builds)
read_when: "Al elegir cuantización de Qwen4-35B-A3B o al comparar IQ3_XXS/IQ3_S/IQ2_S por calidad y tamaño"
tags: [qwen4, gsq-rco, iq3_xxs, quantizacion, calidad, ist-daslab]
language: es
---

# Finding: IQ3_XXS GSQ-RCO da 100,2 % de la media del base y es el punto dulce

- **Author**: AdaHermes (revisión de la ficha de ISTA-DASLab, 2026-12-16)
- **Scope**: Qwen4-35B-A3B; 8 builds GGUF GSQ-RCO (dos familias: IQ y K)
- **Estado**: referencia (cifras del autor; nuestro pack local está hecho desde IQ3_XXS)
- **Fuente**: https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF ; arXiv 2604.18556 (GSQ), 2605.00649 (RCO)

## Afirmación

GSQ = Gumbel-Softmax Quantization (aprende asignaciones de rejilla y escalas por grupo);
RCO = Riemannian Constrained Optimization (asigna un tipo de quant por tensor bajo presupuesto
exacto de bits). Resultado no uniforme: IQ3_XXS (3,25 bpw, 14,03 GB en GPU) = 100,2 % de la media
del base en 5 benches (AIME25, GPQA-D, LCB v6, TB 2.1, DeepSWE 1.1, effort xhigh); IQ3_S (3,50)
= 98,4 % (diferencia dentro del ruido, 1,1 GB más grande); Q2_K_XL 96,0 %; IQ2_S (2,75 bpw,
11,88 GB) 95,3 %. K builds (4 benches): Q3_K_XXS 96,9 %, Q3_K 99,8 %, Q3_K_XL 99,6 %, Q4_K_S 100,6 %.

## Método

Lectura de la ficha de modelo (tablas de benchmarks y de asignación por tensor), sin medir aquí.
Los benchmarks son del autor, medidos a reasoning effort xhigh.

## Evidencia

- Base BF16: 69,06 GB en GPU, media 75,91. IQ3_XXS 76,08 (100,2 %).
- Asignación IQ3_XXS (161 elecciones): expertos gate/up 1 IQ1_M, 5 IQ2_XXS, 4 IQ2_XS, 9 IQ2_S,
  3 IQ3_XXS, 18 IQ3_S; down 1 IQ2_XXS, 1 IQ2_XS, 4 IQ2_S, 4 IQ3_XXS, 30 IQ3_S; atención/head
  20 IQ4_XS, 14 Q4_K, 37 Q5_K, 10 Q6_K. Shared experts y hyper-connections a Q8_0; K/V de la QSA,
  indexer, proyecciones n-gram y pequeños en BF16/F32. Las down reciben más bits que gate/up.
- Tabla n-gram aparte: BF16 40,96 GB (recomendada) o Q8_0 21,76 GB; embedding de tokens BF16;
  MTP Q4_K (0,49 GB); mmproj visión BF16 0,90 GB.
- Nuestro pack local `.basalt` está construido desde este IQ3_XXS (27,93 GiB con tabla propia,
  DFlash2 y visión): carga 13,3 GiB en cuda0 + 0,9 en RAM.

## Implicación

- No hay razón para bajar a IQ2_S/Q2_K_XL (pierde 3-5 puntos de media); subir a IQ3_S no da
  calidad medible y cuesta +1,1 GB.
- El precio real de la ganancia de calidad es que IQ3_XXS reparte los bits por tensor (no uniforme).
- Los K builds sólo usan tipos escalares (atención a Q8_0); Q3_K (3,50 bpw) 99,8 % a tamaño IQ3_S.

## Related

- FIND-006, FIND-007 (Basalt-Ada con el pack GSQ-RCO IQ3_XXS).
