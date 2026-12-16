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

## Corrección de medida (curva limpia, 2026-12-16)

Mismo prompt en todos los puntos (lista del 1 al 60), 80 tokens de salida, thinking off, 1 slot;
se sondea `/slots` cada 100 ms y solo se acepta la medida si ningún otro slot procesa durante el
decode (si solapa, se repite). Decode tok/s: 15.891→467, 65.081→475, 130.161→410, 260.318→412,
390.478→390, 520.636→365, 650.793→377, 780.950→339, 911.108→348, 1.015.870→314; prefill
11,7k→8,5k tok/s. **No hay caída abrupta**: la curva baja ~34 % de forma gradual de 65k a 1M, y a
1M la decodificación sigue en ~314 tok/s. El dato previo de "65 tok/s a 1M" era un artefacto
(respuesta de 2 tokens y aceptación del drafter de ~60 % en prosa frente a ~100 % en la lista), y
el "4,6 tok/s" fue solape con tráfico real en el otro slot de la misma GPU. El cutoff de 262.144
que se probó por error ya se revirtió: `max_context` queda en 1.048.576 y `ctx_size` en 1.032.192.

- Prompt real probado: 1.023.534 tokens (prefill 124,9 s = 8.196 tok/s, `finish=stop`, VRAM
  17,1/18,4 GiB de 24,5; RSS por proceso 40,6→46 GiB, RAM disponible 29 GiB de 187).
- Por el gateway (:11435/:11436) el estimador recorta `max_tokens` (chars/3,6 + 5 % + 8192 + 1024)
  y deja ~815k tokens reales usables para prosa; no se tocó (decisión del usuario).

## Related

- FIND-006 (batching con nvfp4).
