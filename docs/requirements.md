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
| R03 | Documentation is English-only (no `language:` override). | accepted | ADR-001 |
| R04 | No scaffold placeholder survives in the documentation index prose. | enforced | ADR-001 |
| R05 | add_tip.sh derives the next FIND id from the documents and fails loudly when the index cannot be regenerated. | enforced | ADR-001 |
| R06 | Finding ids are unique across docs/findings. | enforced | ADR-001 |
