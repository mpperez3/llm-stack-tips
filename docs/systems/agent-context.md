---
last_reviewed: 2026-12-15
read_when: "before changing how the knowledge is organized, validated or committed"
tags: [agent-context, memory, gate, split]
---

# Agent context

How an agent finds, trusts and updates the knowledge of this project.

## Source map

- `AGENTS.md` (project root) - five-line pointer; the only tracked markdown in the code branch.
- `.agents/AGENTS.md` - the real instructions: commands, architecture, conventions, forbidden actions.
- `.agents/docs/README.md` - generated index of every document, one line each.
- `.agents/docs/findings/` - the knowledge entries (`FIND-NNN`).
- `.agents/docs/architecture/decisions/` - ADRs.
- `.agents/docs/requirements.md` - the living rule contract.
- `.agents/.memory-bank/` - live state (active context, progress, gotchas, learnings).
- `.agents/.code-ai/state.json` - standard version, library commit, adoption outcomes.
- `scripts/tests_reglas.py` - conformance tests for the rules in the requirements contract.

## How the two histories work

- `.agents/` is a git worktree of the knowledge repository (branch `ai`), excluded through
  `.git/info/exclude`.
- The gate that validates documentation is installed in the module's git directory, so a
  human's commit in the code repository never runs agent tooling.
- One command commits both sides: `code_ai_commit.py . --both --message "..."`.

## Verification

- `code_ai_split.py . --check` - layout invariants.
- `code_ai_precommit.py .` - index, layout, state, decisions, values, content loss, code refs, portability.
- `scripts/tests_reglas.py .` - R01 (no loose markdown) and R02 (index generated).
- `code_ai_probe.py .` - orientation probe (21 points).
