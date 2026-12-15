---
read_when: "before amending a principle or a quality gate of this project"
tags: [constitution, principles, governance]
---

# Project constitution

Version: 1.0.0 · Ratified: 2026-12-15

## Principles

1. **No claim without a source** — every technical statement is verifiable: command, path or link.
   - A number that was not measured here is marked `estado: referencia` and carries its URL.
2. **One fact, one home** — a datum lives in exactly one document; the rest link to it.
   - The index is generated, never typed.

## Cross-cutting constraints

- Security: no credentials, tokens or private keys in the repository or in the memory files.
- Performance: the measured baselines (FIND-001, FIND-004) are the only comparison point.
- Dependencies: this repo holds text and one bash script; no new dependency without an ADR.

## Quality gates

Every change must pass: `code_ai_precommit.py .`, `check_doc_schema.py .` and
`code_ai_split.py . --check`.

## Governance

- Amendment: requires an ADR plus an impact report (which principle, why, which templates were reviewed).
- Accepted ADRs may not contradict the constitution; if they do, the constitution is amended first.

## Impact report

| Version | Change | Principles affected | Templates reviewed |
| --- | --- | --- | --- |
| 1.0.0 | Initial ratification with the code-ai-init scaffold. | all | ADR, finding |
