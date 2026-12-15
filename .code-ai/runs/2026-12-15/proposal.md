# Proposal - 2026-12-15

## What

Initialize the project memory of `llm-stack-tips` with the code-ai standard 3.9: scaffold, migrate the
four tips to findings, split the knowledge into the AI module (`.agents/`, branch `ai`), link the
project, close the gate and run the blind audit.

## Why

The repository kept its knowledge as loose markdown (`tips/`, `INDEX.md`) with no retrieval keys and
no validation. A new agent had to reconstruct the context every session.

## Scope

- Project side: `AGENTS.md` pointer, `README.md`, `add_tip.sh`, `scripts/tests_reglas.py`, `.pre-commit-config.yaml`.
- Knowledge side (`.agents/`): `AGENTS.md`, `docs/`, `.memory-bank/`, `.code-ai/state.json`.
- Not touched: the tip bodies' measured numbers (they are the baseline).

## Outcome

- Gate `code_ai_precommit.py .` green; probe 21/21; blind audit 9/9.
- Adoption ledger: K-001 adopted, the rest pending review in the next maintenance run.
