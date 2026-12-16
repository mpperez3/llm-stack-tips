---
id: FIND-006
doc_kind: reference
date: 2026-12-16
confidence: high
scope: Basalt-Ada v0.7.3-ada.5, Qwen4-35B-A3B (pack GSQ-RCO IQ3_XXS .basalt), RTX 4090 24 GB, 2 slots
read_when: "Al servir Qwen4-35B-A3B en Basalt-Ada con clientes concurrentes o al ajustar --max-running y --kv"
tags: [basalt-ada, qwen4, batching, nvfp4, max-running, rendimiento]
language: es
---

# Finding: batching real en Qwen4 exige --kv nvfp4; con k8v4 los slots se turnan

- **Author**: AdaHermes (medido 2026-12-16 en la 4090 local, nodo principal)
- **Scope**: Basalt-Ada v0.7.3-ada.5, `--max-running 2` (2 slots), `--max-context 393216`
- **Estado**: aplicado
- **Fuente**: ejecución local, 4090, pack GSQ-RCO IQ3_XXS (`/mnt/workvol2/gsqpack/`)

## Afirmación

`--max-running 2` sólo da ganancia de concurrencia si el KV es `nvfp4` (tiene kernels de batch).
Con `--kv k8v4` y 2 slots el motor avisa: `--kv k8v4 with 2 slots: the slots take turns (no batch
kernels for this K/V)` — los slots se turnan y no hay batching. `nvfp4` además baja el KV a
7,0 KB/token (frente a ~10,9 con k8v4) y cuesta +0,004..0,008 KLD vs int8 (doc del modelo).

## Método

Dos peticiones de 512 tokens (`max_tokens=512`, mismo prompt) lanzadas a la vez contra el motor
directo (:18091) con 1 slot vs 2 slots, y una sola petición como control. `--kv nvfp4` en ambos.

## Evidencia

- 1 slot (nvfp4): 2 peticiones simultáneas → 7,4 s de pared (~140 tok/s agregado); 1 sola: ~218 tok/s.
- 2 slots (nvfp4): 2 peticiones → 3,3 s de pared, ~300-310 tok/s agregado (cada una ~155 tok/s);
  1 sola: ~218-223 tok/s (igual).
- 2 slots con k8v4: warning de "slots take turns" (sin ganancia de batch).
- 3 peticiones con 2 slots: ~275-281 tok/s agregado (cola ordenada).

## Implicación

- Para carga concurrente (varios agentes): `--max-running 2 --kv nvfp4`. Para una sóla petición no
  cambia nada.
- Coste de calidad: aceptar el +0,004..0,008 KLD de nvfp4 (opt-in según doc).
- Con `--kv k8v4` no tiene sentido pedir más de 1 slot: no hay kernels de batch.

## Related

- FIND-007 (ctx 1M con kv-resident en RAM) usa el mismo `nvfp4`.
