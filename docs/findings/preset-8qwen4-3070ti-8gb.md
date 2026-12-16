---
id: FIND-010
doc_kind: reference
date: 2026-12-16
confidence: high
scope: RTX 3070 Ti 8 GB VRAM + 30 GB RAM (poly-nas); llamAmpere v0.9.0.1; Qwen4-35B-A3B ATX-8GB-2.9bpw
read_when: "Al elegir config de motor para la GPU local 3070 Ti 8 GB; al evaluar el preset 8qwen4 vs la config v2-plestream custom"
tags: [llamampere, 8qwen4, preset, rtx3070ti, 8gb, benchmark]
language: es
---

# Finding: el preset oficial 8qwen4 NO supera a la config custom v2-plestream en la 3070 Ti de 8 GB

- **Author**: medición propia 2026-12-16 (Hermes) en RTX 3070 Ti 8 GB + 30 GB RAM
- **Scope**: Qwen4-35B-A3B ATX-8GB-2.9bpw + PLE IQ4_NL, llamAmpere v0.9.0.1, Hindsight parado durante la medición
- **Estado**: aplicado (medido en esta máquina)
- **Fuente**: bench_lever.py sobre canario en :8202 (scope MemoryMax=26G)

## Afirmación

El preset oficial `--preset 8qwen4` (one slot, ctx 212992) rinde dentro del rango de la config custom `v2-plestream` (`-c 85196 -np 2`) pero renuncia al paralelo, que es la ventaja medible de la custom.

## Método

Canario con el preset oficial en :8202, VRAM liberada (servicio parado), scope systemd de 26G. Benchmark `bench_lever.py` (single x3, cache, paralelo x2, calidad 14). Comparado contra el baseline v2-plestream + Q8_0 medido el 2026-12-15.

## Evidencia

- Fit del preset verificado en log: `chosen context 212992, ubatch 4096; fit margin 1024 MiB`, draft window 65536, 5599 MiB VRAM.
- Preset 8qwen4: single mediano **83.8** (76.3 / 87.0 / 83.8), paralelo **65.6**, cache 72.7, **calidad 14/14**.
- Baseline v2-plestream + Q8_0 (2026-12-15): single 79.6-98.5, paralelo **75.4-75.8**, calidad 14/14.
- Pitfall del canario: lanzado dentro del cgroup de Hermes solo recibe 3,7 GiB de RAM y muere al cargar los expertos (`usable RAM is 3.7 GiB`); hay que lanzarlo con `systemd-run --user --scope --property=MemoryMax=26G`.

## Implicación

- **No promover el preset**: la custom `-np 2` gana en carga concurrente (los recalls paralelos de Hindsight). El presetone-slot es mejor solo para decode single aislado, y ni siquiera supera el rango de la custom.
- La medición oficial de llamAmpere (106.7 tok/s en una 3070 de 8 GB, ctx 212992) es con la GPU dedicada; con otro servidor encima el fit se degrada.
- El canario necesita scope de 26G, no el cgroup del agente.

## Related

- FIND-004 (baseline-v2-plestream): la config ganadora contra la que se compara.
- FIND-011 (dflash2-forzado-8gb): la otra palanca medida en esta misma GPU.