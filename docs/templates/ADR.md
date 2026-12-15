---
id: ADR-001
title: <imperative title, one sentence>
date: YYYY-MM-DD
status: proposed          # proposed | accepted | superseded | rejected | promoted_to_tooling
superseded_by: null       # required when status: superseded → ADR-NNN
enforced_by: null        # required when status: promoted_to_tooling → the script/check that enforces it
modules: [<module>]       # answers "which decisions affect this?"
deciders: [<who>]
read_when: "<the moment this decision must be read>"
tags: [<2-5 keywords>]
---

# ADR-001: <imperative title>

## Context

<What situation forced the decision: constraints, deadlines, real data, architecturally significant requirements. Facts, not adjectives.>

## Decision

<What we chose. One or two sentences, imperative and verifiable.>

## Alternatives considered

- <Alternative A> — rejected because <concrete reason>
- <Alternative B> — rejected because <concrete reason>

## Consequence

<What we live with: cost, limit, accepted debt, what stops being possible, what must be revisited if X changes.>

## How an agent verifies it

- <A concrete rule checkable in review: "no HTTP clients outside src/api/client.ts">
