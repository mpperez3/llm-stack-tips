---
doc_kind: how-to          # tutorial | how-to | reference | explanation (K-099)
read_when: "<the moment this flow must be read>"
tags: [<2-5 keywords>]
last_reviewed: YYYY-MM-DD
---

# Flow: <name>

**Trigger**: <what starts the flow>
**Systems involved**: <a>, <b>, <c>

## Steps

1. <Step> — system: <a>, state: <...>
2. <Step> — system: <b>
3. <Step>

## State and transitions

| State | Enters from | Leaves to |
| --- | --- | --- |

## Errors and retries

- <What fails, what is retried, what is idempotent and what is not.>

## Verification

- <How you check the flow finished well (log, database record, event).>

## Source map

- `<path>` — <role in the flow>

## Related decisions

- ADR-<NNN>
