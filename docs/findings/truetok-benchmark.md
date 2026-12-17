---
id: FIND-005
doc_kind: reference
date: 2026-12-15
confidence: medium
scope: truetok v0.x (chenwainuo/truetok); leaderboard published on RTX 5090, Qwen4-35B-A3B 4-bit tier 2M
read_when: "When comparing local inference engines (llamAmpere, Strata, Basalt, QEngine) or when choosing a benchmark method for the stack"
tags: [benchmark, truetok, qwen4, engines, gpu]
---

# Finding: truetok is an honest, verifiable benchmark for local LLM engines

- **Author**: chenwainuo (repo) + Hermes (evaluation 2026-12-15)
- **Scope**: any engine that exposes OpenAI `/v1/chat/completions` SSE; leaderboard figures are from RTX 5090
- **Status**: reference
- **Source**: https://truetok.dev/?gpu=5090&tier=2m + https://github.com/chenwainuo/truetok

## Claim

`truetok` benchmarks any local engine via OpenAI SSE and emits sealed SHA-256 receipts with anti-gaming rules (separate cold/warm cache, honest TTFR/TTFT/TTFA, greedy spec-on/off parity, 4 decode regimes), which lets you compare engines with verifiable evidence instead of screenshots.

## Method

Reading of the primary source (GitHub repo + published leaderboard) on 2026-12-15; it has not been run against our engines yet.

## Evidence

- Published leaderboard (RTX 5090, Qwen4-35B-A3B 4-bit, tier 2M): QEngine 83.3% Q · 584 tok/s; Strata 82.5% · 289; Basalt 81.8% · 835; qwen4_fast 80.5% · 912 (fastest); BF16 anchor 79.5% · 303.
- Repo: Python 3.10+ stdlib, zero dependencies, MIT; 50 commits, 4 stars, 1 fork (minimal adoption).
- Diagnosis matrix: `hard_prose` up + `0-DIFF` + `QUALITY-PASS` = real kernel gain; `fresh_code` up alone = drafter win; `CACHE-TAINTED`/`LOSSY-SPEC` = shortcut, not lossy.

## Implication

- The leaderboard figures do NOT transfer to our 3070 Ti 8 GB or to the 4090: they are a reference for relative quality between engines, not for local speed.
- The real value is the harness: it can be run against `llamampere-qwen4` (:8200) and future engines to get honest sealed receipts, which fits the KB criterion (measure before promoting).
- Adoption caveat: very new repo; the methodology is solid but you have to verify your own receipts before trusting them.

## Related

- FIND-004 (baseline v2-plestream): the local engine that would be compared with truetok.
