# Progress

Rule: **nothing is marked done without evidence** (command + output, file, link, date).

## Done

- [x] Project memory scaffolded (2026-12-15). Evidence: `scaffold_kb.py . --name llm-stack-tips` → AGENTS.md, docs/, .memory-bank/ created.
- [x] Four tips migrated from `tips/NNN-*.md` to `docs/findings/*.md` (2026-12-15). Evidence: `git rm tips/*.md INDEX.md`; files present under `docs/findings/`.
- [x] Knowledge split into the AI module `.agents/` on branch `ai` (2026-12-15). Evidence: `code_ai_split.py . --check`.
- [x] Conformance tests for R01-R02 added (2026-12-15). Evidence: `python3 scripts/tests_reglas.py .` → `R01: ok` / `R02: ok`; `pre-commit run --all-files` → all hooks Passed.
- [x] Gate and probe green on the knowledge (2026-12-15). Evidence: `code_ai_precommit.py .` → every step ok; `code_ai_probe.py .` → 21/21; `scripts/tests_reglas.py .` → R01, R02, R04, R05 ok.
- [x] poly-nas CPU/fan tuning applied and persistent (2026-12-18). Evidence: `systemctl is-active poly-nas-tuning` → active, NRestarts=0, is-enabled; read-back: no_turbo=0, EPP=performance, PL1=65000000 uW, undervolt core -49.8 mV, pwm 80 idle → 150 under load; stress-ng 60 s → 0 MCE, 0 failures. Measured: PL1 125 W worse than 65 W (cooler-bound, 97 C peak); fan curve via PECI with hysteresis on nct6775 channels 1/2/4.
- [x] AdaHermes batch 2026-12-25 recorded (2026-12-25). Evidence: A2A `message/send` blocking → TASK_STATE_COMPLETED (~90 s); 10 new tips + 5 "already delivered" items absent from the KB (literal searches on `max-model-len`, `enforce-eager`, `kv-cache-dtype`, `max-num-seqs`, `prefix-caching`, `ssl-cert-file`, `tensor-parallel`, `NVLink`, `ulimit`, `no-mmap`, `worker-pp`, `FP16` → no hits). Recorded in `docs/references/adahermes-tips-2026-12-15.md` § "Batch 2026-12-25" (#35–#49), state `reference`.

## In flight

- [ ] Fill the remaining scaffold placeholders (constitution, glossary).

## Pending

- [ ] Add new tips as they are learned. Owner: Martín.

## Dropped

- ~~Keeping `tips/` + `INDEX.md`~~ (2026-12-15) — reason: outside the catalogue and the index drifted; see ADR-001.
