#!/usr/bin/env bash
# add_tip.sh <slug> "<title>" - scaffolds a finding, regenerates the index, commits both histories.
# Usage: ./add_tip.sh engram-q8-0 "Use the engram Q8_0 table"
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
SLUG="${1:?missing slug}"; TITLE="${2:?missing title}"
# The knowledge lives in the AI module when the split is done, else in the project.
if [ -d "$REPO/.agents/docs" ]; then KB="$REPO/.agents"; else KB="$REPO"; fi
FIND="$KB/docs/findings"
mkdir -p "$FIND"
N=$(grep -h '^id: FIND-' "$FIND"/*.md 2>/dev/null | grep -oE '[0-9]+' | sort -n | tail -1 || true)
N=${N:-0}
NUM=$(printf "%03d" $((10#$N + 1)))
ID="FIND-$NUM"
DATE=$(date +%F)
FILE="$FIND/$SLUG.md"
if [ -e "$FILE" ]; then echo "ERROR: $FILE already exists" >&2; exit 1; fi
cat > "$FILE" <<EOF
---
id: $ID
doc_kind: reference
date: $DATE
confidence: medium
scope: (repo | dataset | provider | version)
read_when: "(the moment this finding must be read)"
tags: []
---

# Finding: $TITLE

- **Author**: (who established it)
- **Scope**: (where exactly it applies)
- **Estado**: referencia
- **Fuente**: (URL or own measurement)

## Afirmación

(what we know now and did not before, one sentence)

## Método

(how it was established: experiment, query, primary source, repetitions)

## Evidencia

- (command) -> (result)

## Implicación

(what changes in the work from now on)
EOF
if ! python3 "$HOME/.hermes/scripts/code_ai_index.py" "$REPO" --write; then
  echo "ERROR: no se pudo regenerar el índice; no sigas con el commit" >&2
  exit 1
fi
if [ -x "$HOME/.hermes/scripts/code_ai_commit.py" ] || [ -f "$HOME/.hermes/scripts/code_ai_commit.py" ]; then
  python3 "$HOME/.hermes/scripts/code_ai_commit.py" "$REPO" --both --message "tip $NUM: $TITLE"
else
  echo "NOTE: no code_ai_commit.py found; commit manually."
fi
echo "OK: $FILE (+ index). Push with: code_ai_commit.py . --both --push --message ..."
