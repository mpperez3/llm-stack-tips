---
id: FIND-005
doc_kind: reference
date: 2026-12-15
confidence: medium
scope: truetok v0.x (chenwainuo/truetok); leaderboard publicado en RTX 5090, Qwen4-35B-A3B 4-bit tier 2M
read_when: "Al comparar engines de inferencia local (llamAmpere, Strata, Basalt, QEngine) o al elegir método de benchmark para el stack"
tags: [benchmark, truetok, qwen4, engines, gpu]
language: es
---

# Finding: truetok es un benchmark honesto y verificable de engines LLM locales

- **Author**: chenwainuo (repo) + Hermes (evaluación 2026-12-15)
- **Scope**: cualquier engine que exponga OpenAI `/v1/chat/completions` SSE; cifras del leaderboard son de RTX 5090
- **Estado**: referencia
- **Fuente**: https://truetok.dev/?gpu=5090&tier=2m + https://github.com/chenwainuo/truetok

## Afirmación

`truetok` benchmarkiza cualquier engine local vía OpenAI SSE y emite receipts sellados SHA-256 con reglas anti-gaming (cache cold/warm separado, TTFR/TTFT/TTFA honestos, paridad greedy spec-on/off, 4 regímenes de decode), lo que permite comparar engines con evidencia verificable en vez de screenshots.

## Método

Lectura de la fuente primaria (repo GitHub + leaderboard publicado) el 2026-12-15; no se ha corrido contra nuestros engines aún.

## Evidencia

- Leaderboard publicado (RTX 5090, Qwen4-35B-A3B 4-bit, tier 2M): QEngine 83.3% Q · 584 tok/s; Strata 82.5% · 289; Basalt 81.8% · 835; qwen4_fast 80.5% · 912 (más rápido); BF16 anchor 79.5% · 303.
- Repo: Python 3.10+ stdlib, cero dependencias, MIT; 50 commits, 4 stars, 1 fork (adopción mínima).
- Matriz de diagnóstico: `hard_prose` sube + `0-DIFF` + `QUALITY-PASS` = ganancia real de kernel; `fresh_code` sube solo = win del drafter; `CACHE-TAINTED`/`LOSSY-SPEC` = atajo no lossy.

## Implicación

- Las cifras del leaderboard NO transfieren a nuestra 3070 Ti 8 GB ni a la 4090: son referencia de calidad relativa entre engines, no de velocidad local.
- El valor real es el harness: se puede correr contra `llamampere-qwen4` (:8200) y futuros engines para recibir receipts honestos sellados, encajando con el criterio de la KB (medir antes de promover).
- Caveat de adopción: repo muy nuevo; la metodología es sólida pero hay que verificar receipts propios antes de fiarse.

## Related

- FIND-004 (baseline v2-plestream): el engine local que se compararía con truetok.