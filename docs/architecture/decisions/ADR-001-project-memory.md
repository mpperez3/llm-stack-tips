---
id: ADR-001
title: Tips live as findings in the AI module
date: 2026-12-15
status: accepted
superseded_by: null
enforced_by: null
modules: [docs, memory]
deciders: [Martín Pérez Pérez]
read_when: "Read when you are about to add, move or restructure a tip entry"
tags: [memory, docs, decisions, findings]
---

# ADR-001: Tips live as findings in the AI module

## Context

The repository started as a flat `tips/` directory plus a root `INDEX.md`, maintained by `add_tip.sh`.
That shape keeps documentation outside the project-memory catalogue, has no retrieval keys
(`read_when`, `tags`), and mixes generated index rows with knowledge in the same commit.

## Decision

Each tip is one finding `docs/findings/<slug>.md` with the standard frontmatter (`id`, `date`,
`confidence`, `scope`, `read_when`, `tags`) and the sections Claim / Method / Evidence /
Implication; the index `docs/README.md` is generated from it. The knowledge tree is mounted at
`.agents/` as a git worktree of the knowledge repository on branch `ai`, and the project
repository keeps only code and the `AGENTS.md` pointer.

## Alternatives considered

- Keep `tips/` and `INDEX.md` as they were: rejected because the layout gate flags every document
  outside the catalogue and the index drifts from the files.
- Move the tips to `docs/systems/`: rejected because a tip is a measured finding (claim, method,
  evidence, implication), not a description of a system.
- Keep the knowledge in the code branch: rejected because documentation and code age at different
  rhythms and one history per concern is easier to review.

## Consequence

- Adding a tip means writing a finding and regenerating the index; `add_tip.sh` does both.
- The knowledge is read from `.agents/docs/`, never from the code branch.
- Documentation is English-only: the pre-commit hook rejects any other language
  (`check_language.py --strict`).

## How an agent verifies it

- `python3 ~/.hermes/scripts/code_ai_split.py . --check` passes.
- No `*.md` outside `docs/`, `.memory-bank/`, `.code-ai/` and `.github/`.
- `docs/README.md` lists every finding.
