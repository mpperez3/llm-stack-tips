# Active context

<!-- Snapshot, not a diary. Rewritten. Maximum ~40 lines. -->

**Last updated**: 2026-12-15
**Current goal**: keep the LLM-stack knowledge base usable by agents and by its owner.
**Branch / version**: project `chore/code-ai-init` (code) + module `ai` (knowledge, mounted at `.agents/`)
**Knowledge ref**: branch `ai` (pushed to `origin/ai`; the sha is whatever `git -C .agents log -1` says, not a copy here)

## What we are on

- Knowledge base - four tips migrated from `tips/` to `docs/findings/` with the standard frontmatter.
- AI module - the knowledge tree lives in its own repository on branch `ai`.

## Recent decisions that constrain the work

- ADR-001: tips live as findings in the AI module; the index is generated.

## Blockers and risks

- None right now.

## Next concrete step

1. Add the next tip with `./add_tip.sh <slug> "<title>"`.
2. Fill its placeholders and commit with `code_ai_commit.py . --both`.

## Do not touch right now

- The measured numbers of FIND-001 and FIND-004: they are the baseline other tips compare to.
