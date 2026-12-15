---
doc_kind: explanation     # tutorial | how-to | reference | explanation (K-099)
read_when: "<the moment this system must be read>"
tags: [<2-5 keywords>]
last_reviewed: YYYY-MM-DD
---

# System: <name>

**Responsibility**: <one sentence. If it does not fit in one sentence, it is two systems.>

## How it works

<Explanation at a useful level of abstraction: what it does, what it does not, where it starts and ends.>

## Data model

<Entities, where they are persisted, invariants that must remain true.>

## Entry points

- `<path>` — <what enters here>

## Invariants

- <Something that must always be true and that a careless change would break.>

## Failure modes and debugging

- <Symptom> → <probable cause> → <how to check>

## Source map

- `src/.../architecture.ts` — <why it matters>
- `src/.../handlers.ts`
- `tests/.../x.test.ts`

<!-- Keep this under 200 lines. If it grows, split by topic and link. -->
