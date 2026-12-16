---
id: FIND-013
doc_kind: reference
date: 2026-12-16
confidence: high
scope: Qwen4-35B-A3B; método de optimización con prueba de equivalencia (Lean); referencia Mac M3 36 GB vs GPU local RTX 3070 Ti 8 GB + 30 GB RAM
read_when: "Al buscar speedups del modelo local; al pedir cambios de config/kernel con recibo de equivalencia"
tags: [lean, equivalencia, speedup, qwen4, ple, spec-decode, rtx3070ti]
language: es
---

# Finding: las 5 optimizaciones con prueba Lean ya están cubiertas en la 3070 Ti de 8 GB; lo transferible es el método de recibo

- **Author**: paraschopra (fuente primaria, X 2026-12-16) + mapeo a nuestra config verificada 2026-12-16
- **Scope**: Mac M3 36 GB (unified memory) como referencia; nuestra caja es VRAM/RAM separadas
- **Estado**: aplicado (mapeo verificado en el proceso en vivo)
- **Fuente**: https://x.com/paraschopra/status/2133177883527176400 · https://agihunt.info/en/p/1a27ed898ef7fd988e6587826d7 · https://vqv.me/s/eWsC8/

## Afirmación

El ×1.9 de Qwen4 en Mac M3 (42.48 → 81.37 tok/s) viene de cinco optimizaciones, y las cinco ya están presentes o cubiertas en la config local; lo aprovechable es el método (exigir prueba de equivalencia), no una palanca nueva de velocidad.

## Método

Lectura de la fuente primaria y del eco técnico (AGI Hunt detalla las optimizaciones y las pruebas); verificación en el proceso en vivo de nuestra config (cmdline, wrapper, log del servicio).

## Evidencia

- Cifra reportada: **42.48 → 81.37 tok/s** (×1.9) en Mac M3 36 GB, sin pérdida de precisión.
- Optimizaciones (AGI Hunt): (1) tabla de embeddings de 11.52 GB **en disco**, leyendo solo las filas necesarias; (2) **GPU graph replay**; (3) **fused Metal kernels**; (4) **sparse attention** sobre bloques históricos; (5) **speculative decoding emparejada** con verificación.
- Pruebas: 21 ficheros Lean, 2,260 líneas, 101 declaration checks, **sin `sorry` y sin axiomas propios**; cuatro grupos: índices/layout, reescritas que preservan orden (float abstracto, valen bajo rounding BF16/FP32 y NaN), protocolo/estado (speculativa emparejada = salida serial exacta, con rollback de KV y paging a disco), aritmética de las speedups.
- Límite declarado por el autor: las pruebas garantizan "mismas operaciones en el mismo orden", **nunca "orden distinto, mismo resultado"**.
- Mapeo a nuestra config (verificado hoy): (1) `LLAMA_PLE_RESIDENT=0` streamea la PLE desde NVMe, una sola región `r--s`, cero páginas residentes, `PLEPF` 8-171 MiB por bloque; (5) `draft-mtp-adaptive` con acceptance **0.77** en el log del servicio; (2) graph replay ya viene en llamAmpere (whole-graph execution updates); (4) `sjkvarn4` es la compresión por región equivalente; (3) fused kernels son del motor CUDA.
- Lean no está instalado en esta caja (`lean`/`elan`/`lake` ausentes).

## Implicación

- **Ninguna palanca nueva de velocidad**: las cinco optimizaciones están cubiertas, y el techo de la caja son 8 GB de VRAM + 30 GB de RAM separadas (no unified memory), que limita sparse attention y graph replay. De ahí que no esperemos ×2.
- **Lo transferible es el método**: pedir el cambio con el recibo de invariantes conservadas y su límite declarado. En esta caja se aplica sin Lean, contrastando contra una medición (KLD / 0-ULP / calidad 14), que es lo que hicieron FIND-010/011/012.
- El valor de Lean es disciplinar el cuidado, no descubrir la optimización: coincide con la lectura del usuario en su PD.

## Verificación

Búsqueda literal sobre las fuentes guardadas (eco de AGI Hunt y señal de VQV.me, leídas en esta sesión): la lista de cinco optimizaciones aparece en el texto de AGI Hunt ("keep the 11.52GB embedding table on disk and fetch only needed rows; GPU graph replay…; fused Metal kernels…; sparse attention…; paired speculative decoding with verification"), y los conteos de las pruebas ("21 Lean files, 2,260 lines, 101 declaration checks, no `sorry` and no custom axioms") también. La ausencia de Lean en esta caja es búsqueda literal sobre el PATH (`which lean elan lake` → "Lean NO instalado"), no suposición (K-055).

## Related

- FIND-006 (engram sensitive/streameado): la optimización (1) verificada en detalle.
- FIND-004 (baseline-v2-plestream): la config con MTP nativo (acceptance 0.77).
- FIND-010 / FIND-011 / FIND-012: el mismo patrón de recibo aplicado a preset, DFlash2 y qwengine.