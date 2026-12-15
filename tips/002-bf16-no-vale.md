---
fecha: 2026-12-15
fuente: https://unsloth.ai/docs/models/qwen4 (KLD medido) + tip de usuario
estado: referencia
tags: [qwen4, engram, bf16, kld]
---

# Tip 002: BF16 engram no vale la pena

## Qué dice la evidencia

Unsloth midió KLD de cada precisión de tabla engram (IQ4_NL, Q5_1, Q8_0, BF16) sobre WikiText con documentos de 32K tokens:

- Q8_0 reduce el KLD medio ~6% en UD-Q4_K_XL.
- BF16 (40.96 GB, lossless) muestra NO mejora respecto a Q8_0.

## Implicación

El punto óptimo calidad/tamaño es Q8_0 (21.76 GB, RMSE 0.0053). BF16 duplica el tamaño de disco y de lectura NVMe sin ganancia medible de calidad. Descartado para cualquier config, incluida la nuestra.

## Nota

El tip original del usuario decía "BF16 is not worth it ime", confirmado por la medición de Unsloth.