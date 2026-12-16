---
id: FIND-007
doc_kind: reference
date: 2026-12-16
confidence: high
scope: Basalt-Ada v0.7.3-ada.5, Qwen4-35B-A3B (pack GSQ-RCO IQ3_XXS), RTX 4090 24 GB, host con RAM libre
read_when: "Al necesitar más contexto del que da la VRAM o al usar --kv-resident / --max-context en Qwen4"
tags: [basalt-ada, qwen4, contexto, kv-resident, nvfp4, ram, rendimiento]
language: es
---

# Finding: contexto 1M en Qwen4 con KV nvfp4 + kv-resident en RAM pinned

- **Author**: AdaHermes (medido 2026-12-16 en la 4090 local)
- **Scope**: Basalt-Ada v0.7.3-ada.5; `--max-context 1048576 --kv nvfp4 --kv-resident 131072 --max-running 2`
- **Estado**: aplicado
- **Fuente**: ejecución local, 4090; doc `docs/models/qwen4-35b-a3b.md` (contexto nativo 1.048.576, nvfp4 7 KB/token)

## Afirmación

El contexto nativo de Qwen4-35B-A3B es 1.048.576. Con `--kv nvfp4` (7 KB/token) y `--kv-resident N`
(el resto del KV en RAM pinned) cabe en una 4090 de 24 GB: `kv 0.8/4.5 GiB cuda0 elastic slots=2
ceiling=2097152`, VRAM total ~17 GB; 2 slots × 1M. Verificado con un prompt de 420.046 tokens.

## Método

Cambio en el catálogo: `max_context=1048576`, `kv_resident=131072`, `ctx_size=1032192`; reinicio
del router (recarga en frío ~47 s, `loaded 24.9 GiB cuda0=13.3GiB ram=0.9GiB n-gram table=10.7GiB`).
Petición directa al motor :18091 con 420.046 tokens de prompt, `max_tokens=16`.

## Evidencia

- `200 en 40.8 s | prompt_tokens: 420046 | out: 16 | prefill: 10337 t/s | finish: length`
- Arranque: `kv 0.8/4.5GiB cuda0 elastic slots=2 ceiling=2097152`, `slots 2 × up to 1048576 ctx`.
- `nvidia-smi` durante/after: ~17,1 GB usados de 24,5; RAM del host disponible ~78 GB.
- 2 peticiones concurrentes a este estado: wall 3,3-3,4 s (~300-308 tok/s agregado), igual que a 393k.

## Implicación

- Se puede subir el contexto de 393.216 a 1.048.576 sin bajar cuantización, gastando RAM pinned del
  host (`--kv-resident 131072` deja 128k celdas por slot en VRAM y el resto en RAM).
- El prefill a ~420k tokens va a ~10,3k t/s (40 s); el cliente debe tolerar ese TTFT.
- Sin `--kv-resident` (KV entero en VRAM) 1M no cabe: 7,3 GiB × 2 slots + 13,3 de pesos > 24 GB.
  Con 1 solo slot sí cabría (~21 GiB).
- `--ple-io ram` probado aparte: sin mejora medible en NVMe (prefill ~12,5k igual), aunque fija
  10,7 GiB de n-gram table en RAM.

## Related

- FIND-006 (batching con nvfp4).
