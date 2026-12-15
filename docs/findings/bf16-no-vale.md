---
id: FIND-002
doc_kind: reference
date: 2026-12-15
confidence: medium
scope: cualquier config de Qwen4-35B-A3B con tabla engram
read_when: "antes de elegir BF16 para la tabla engram o de gastar disco/NVMe en una tabla más grande"
language: es
tags: [qwen4, engram, bf16, kld]
---

# Finding: BF16 engram no vale la pena

- **Author**: Unsloth (KLD medido) + tip de usuario
- **Scope**: elección de precisión de la tabla engram, cualquier config
- **Estado**: referencia
- **Fuente**: https://unsloth.ai/docs/models/qwen4

## Afirmación

BF16 en la tabla engram no mejora mediblemente a Q8_0: duplica el tamaño de disco y de lectura NVMe sin ganancia de calidad.

## Método

Unsloth midió KLD de cada precisión de tabla engram (IQ4_NL, Q5_1, Q8_0, BF16) sobre WikiText con documentos de 32K tokens.

## Evidencia

- Q8_0 reduce el KLD medio ~6% en UD-Q4_K_XL.
- BF16 (40.96 GB, lossless) muestra NO mejora respecto a Q8_0.

## Implicación

El punto óptimo calidad/tamaño es Q8_0 (21.76 GB, RMSE 0.0053). BF16 queda descartado para cualquier config, incluida la nuestra.

Nota: el tip original del usuario decía "BF16 is not worth it ime", confirmado por la medición de Unsloth.

## Related

- `FIND-001` (Q8_0 aplicado en la config real)
