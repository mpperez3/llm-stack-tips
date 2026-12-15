---
decision_adr: [ADR-001]
read_when: "before adding a binding rule or a check to this project"
tags: [requirements, rules, decisions]
---

# Requirements

Living contract of the rules this project enforces. A rule with status `enforced` needs a
conformance test; `accepted` means the rule is agreed but no checker proves it yet.

| ID | Rule | Status | ADR |
| --- | --- | --- | --- |
| R01 | A tip is a finding under the documented catalogue, never a loose markdown file. | enforced | ADR-001 |
| R02 | The docs index is generated, never hand-edited. | enforced | ADR-001 |
| R03 | A document kept in Spanish declares `language: es` in its frontmatter. | accepted | ADR-001 |
| R04 | No measured number is written twice: one finding owns it, the rest link. | accepted | ADR-001 |
