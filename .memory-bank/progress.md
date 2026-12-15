# Progress

Rule: **nothing is marked done without evidence** (command + output, file, link, date).

## Done

- [x] Project memory scaffolded (2026-12-15). Evidence: `scaffold_kb.py . --name llm-stack-tips` → AGENTS.md, docs/, .memory-bank/ created.
- [x] Four tips migrated from `tips/NNN-*.md` to `docs/findings/*.md` (2026-12-15). Evidence: `git rm tips/*.md INDEX.md`; files present under `docs/findings/`.
- [x] Knowledge split into the AI module `.agents/` on branch `ai` (2026-12-15). Evidence: `code_ai_split.py . --check`.
- [x] Conformance tests for R01-R02 added (2026-12-15). Evidence: `python3 scripts/tests_reglas.py .` → `R01: ok` / `R02: ok`; `pre-commit run --all-files` → all hooks Passed.
- [x] Gate and probe green on the knowledge (2026-12-15). Evidence: `code_ai_precommit.py .` → every step ok; `code_ai_probe.py .` → 21/21; `scripts/tests_reglas.py .` → R01, R02, R04, R05 ok.

## In flight

- [ ] Fill the remaining scaffold placeholders (constitution, glossary).

## Pending

- [ ] Add new tips as they are learned. Owner: Martín.

## Dropped

- ~~Keeping `tips/` + `INDEX.md`~~ (2026-12-15) — reason: outside the catalogue and the index drifted; see ADR-001.
