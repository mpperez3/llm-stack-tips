# Decision log

Only ADRs with status **accepted** are binding. The `modules` field answers "which decisions affect this module?" with a `grep`.

| ID | Title | Status | Date | Modules |
| --- | --- | --- | --- | --- |
| ADR-001 | Tips live as findings in the AI module | accepted | 2026-12-15 | docs, memory |

Rules:
- One decision per file, named by **topic** (`ADR-002-sqlite-vs-postgres.md`), never by date.
- When superseding: set `status: superseded` plus `superseded_by: ADR-NNN`, and **do not delete** the old one.
- Every new decision ships in the same PR that applies it.
- Validate the set with `check_doc_schema.py` (CI or pre-commit).
