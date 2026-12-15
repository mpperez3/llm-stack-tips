#!/usr/bin/env bash
# add_tip.sh <slug> "<título>" — scaffolds a tip, updates INDEX.md, commits and pushes.
# Uso: ./add_tip.sh engram-q8-0 "Usar tabla engram Q8_0"
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
SLUG="${1:?falta slug}"; TITLE="${2:?falta título}"
N=$(ls "$REPO/tips" 2>/dev/null | grep -oE '^[0-9]+' | sort -n | tail -1 || echo 0)
NUM=$(printf "%03d" $((N + 1)))
FECHA=$(date +%F)
cat > "$REPO/tips/$NUM-$SLUG.md" <<EOF
---
fecha: $FECHA
fuente: (completar: URL o medición propia)
estado: referencia
tags: []
---

# Tip $NUM: $TITLE

## Qué se probó

(completar)

## Qué se midió

(completar: cifras de bench_lever.py u otra medición)

## Veredicto

(completar: promover / descartar / referencia)
EOF
# actualizar INDEX.md
ROW="| $NUM | $TITLE | referencia | $FECHA |"
if grep -q "^| $NUM |" "$REPO/INDEX.md"; then
  sed -i "s|^| $NUM |.*|$ROW|" "$REPO/INDEX.md"
else
  echo "$ROW" >> "$REPO/INDEX.md"
fi
cd "$REPO"
git add -A
git -c user.name="Hermes Agent" -c user.email="hermes@localhost" commit -m "tip $NUM: $TITLE" >/dev/null
git push -q origin main 2>/dev/null || echo "AVISO: commit local OK, push falló (reintentar después)"
echo "OK: tips/$NUM-$SLUG.md (+INDEX), commit y push."