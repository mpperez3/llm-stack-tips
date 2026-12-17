# Operational learnings

Distilled from findings and incidents: short rules that change how work is done here.
(The method and evidence live in `docs/findings/`; here only the rule.)

## Format

`- [2026-12-15] Rule in the imperative, with the reason on the same line. · hits: N`

## Learnings

- [2026-12-15] Write documentation in English: the pre-commit hook rejects non-English text (`check_language.py --strict`). · hits: 1
- [2026-12-15] Write a measured number once, in its finding, and link it from everywhere else: two copies drift and the repo ends up with two truths. · hits: 1
