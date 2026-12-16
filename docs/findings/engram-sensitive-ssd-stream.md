---
id: FIND-006
doc_kind: reference
date: 2026-12-15
confidence: high
scope: Qwen4-35B-A3B, tabla per-layer n-gram (engram/PLE); runtime llamAmpere/llama.cpp; RTX 3070 Ti 8 GB
read_when: "Al cuantizar, offload o servir la tabla engram/PLE; al decidir qué precisión de tabla usar"
tags: [qwen4, engram, ple, cuantizacion, offload, nvme]
language: es
---

# Finding: el engram es el componente más sensible a cuantización y debe streamearse del SSD, no cargarse en RAM/VRAM

- **Author**: post comunitario (X) + verificación en fuente primaria y medición propia 2026-12-15
- **Scope**: Qwen4-35B-A3B (tabla `per_layer_token_embd.weight`, 128 x 160,003,584 = 20.5B valores)
- **Estado**: aplicado (verificado en nuestra máquina) + referencia (fuentes)
- **Fuente**: https://unsloth.ai/docs/models/qwen4 · https://github.com/QwenLM/Qwen4/issues/5 · https://arxiv.org/abs/2610.31646 · medición propia

## Afirmación

La tabla engram es el componente del modelo más sensible al error de cuantización y no necesita residir en RAM/VRAM: se streamea del SSD. El punto óptimo de precisión es Q8_0 (no BF16, y no bajar de ahí).

## Método

Verificación del proceso en vivo (mapeos del fichero PLE, páginas residentes, líneas PLEPF del log) + lectura de fuentes primarias (Unsloth, repo oficial Qwen, paper de n-gramas low-bit) + el benchmark de swap Q8_0/IQ4_NL del 2026-12-15.

## Evidencia

- Verificado en el proceso del modelo: el fichero PLE tiene una sola región `r--s` (mmap read-only compartido) y **cero páginas residentes**; `LLAMA_PLE_RESIDENT=0` streamea desde NVMe. Las líneas `[PLEPF]` del log muestran 8-171 MiB de páginas leídas por bloque de 4096 tokens, nunca la tabla entera.
- Sensibilidad a cuantización (fuente primaria, RMSE vs BF16): IQ4_NL 0.0758 · Q5_1 0.0377 · Q8_0 0.0053 · BF16 0.
- Qwen eliminando los n-gram embeddings sufre caída sustancial de calidad (issue #5 del repo oficial: "advise against removing the n-gram embeddings").
- Unsloth: la tabla vive en SSD (`--load-mode mmap --lazy-mode on`), ahorra >30% de RAM y VRAM.
- Benchmark propio (2026-12-15, bench_lever.py): Q8_0 vs IQ4_NL → calidad 14/14 en ambas; single 79.6-98.5 vs 84.7; **paralelo 75.4-75.8 vs 57.9 (+30%)**. La tabla Q8_0 no penaliza decode y mejora el paralelo.
- KLD (Unsloth, WikiText-32K): Q8_0 baja ~6% el KLD medio; **BF16 no mejora a Q8_0** → BF16 (40.96 GB) no vale la pena.
- Matiz de la fuente oficial (issue #5): los n-gram embeddings "toleran un nivel de cuantización más alto que los embeddings estándar"; el paper arXiv 2610.31646 muestra que la asignación de bits importa (en Qwen 4/3 > 3/4 para bigrams).

## Implicación

- Régimen correcto: **streamear la tabla del SSD** (ya lo hacemos con `LLAMA_PLE_RESIDENT=0`) y fijar la tabla en **Q8_0** (punto óptimo calidad/tamaño; BF16 no aporta, bajar de ahí degrada).
- No cuantizar la tabla por debajo de Q8_0 ni eliminarla. No intentar cargarla entera en RAM/VRAM en tarjetas de 8 GB.
- El post comunitario acierta en el énfasis (sensibilidad + no cargar en RAM) pero su "no cuantizar" es parcialmente falso: cuantizar a Q8_0 es el punto óptimo medido.
- La ficha oficial de Qwen menciona los n-gramas pero no el offload; Unsloth sí lo documenta. La confusión de la gente viene de que no está en el sitio de Qwen.

## Verificación

Búsqueda literal sobre la fuente guardada (README de engram en `unsloth/Qwen4-35B-A3B-GGUF`, carpeta `engram/README.md`): el término "offload"/"SSD" aparece en el README de Unsloth ("stores the n-gram embedding table (engram) on SSD… saves over 30% of RAM and VRAM"), y en la ficha oficial `Qwen/Qwen4-35B-A3B` los n-gramas se mencionan ("n-gram embeddings… improves model quality without extra compute or accelerator memory overhead") pero sin offload a SSD. Por eso la ausencia de offload en la ficha de Qwen es un hallazgo de búsqueda literal (K-055), no una omisión asumida.

## Related

- FIND-001 (engram-q8-0): el swap concreto y su benchmark.
- FIND-002 (bf16-no-vale): por qué BF16 no aporta.
- FIND-003 (engram-mix-and-match): cómo cambiar la tabla sin tocar el quant base.