#!/usr/bin/env python3
"""Conformance tests for the rules in docs/requirements.md.

Each case carries its Rnn label on a line the decision checker can read.
Run: python3 scripts/tests_reglas.py [project-root]
"""
import sys
from pathlib import Path

CATALOGUE = {"docs", ".memory-bank", ".code-ai", ".github", ".agents", ".git"}
ALLOWED_ROOT_MD = {"README.md", "AGENTS.md"}


def project_root() -> Path:
    if len(sys.argv) > 1:
        root = Path(sys.argv[1]).resolve()
    else:
        root = Path(__file__).resolve().parents[1]
    # The knowledge may live in the AI module (.agents/); the layout decides.
    return root / ".agents" if (root / ".agents" / "docs").is_dir() else root


def r01_no_loose_markdown(root: Path) -> list[str]:
    # R01: no hay markdown suelto fuera del catálogo documentado
    bad = []
    for p in root.rglob("*.md"):
        rel = p.relative_to(root)
        if rel.parts[0] in CATALOGUE or (len(rel.parts) == 1 and rel.name in ALLOWED_ROOT_MD):
            continue
        bad.append(str(rel))
    return bad


def r02_index_is_generated(root: Path) -> list[str]:
    # R02: el índice docs/README.md se genera, no se edita a mano
    index = root / "docs" / "README.md"
    if not index.is_file():
        return ["docs/README.md missing"]
    text = index.read_text(encoding="utf-8")
    problems = []
    if "<!-- index:start -->" not in text or "<!-- index:end -->" not in text:
        problems.append("docs/README.md lacks the generated index markers")
    for f in sorted((root / "docs").rglob("*.md")):
        if f.name == "README.md":
            continue
        if "templates" in f.parts:
            continue
        rel = f.relative_to(root)
        if str(rel) not in text:
            problems.append(f"{rel} not listed in docs/README.md")
    return problems


def r04_index_has_no_scaffold_leftovers(root: Path) -> list[str]:
    # R04: no scaffold placeholder survives in the docs index prose
    index = root / "docs" / "README.md"
    if not index.is_file():
        return ["docs/README.md missing"]
    text = index.read_text(encoding="utf-8")
    problems = []
    for n, line in enumerate(text.splitlines(), 1):
        if "<area" in line or "<flow" in line or "Missing `read_when`" in line:
            problems.append(f"line {n}: {line.strip()[:60]}")
    return problems


def r05_add_tip_uses_document_ids(root: Path) -> list[str]:
    # R05: add_tip.sh derives the FIND id from the documents; index regeneration cannot fail silently
    project = root.parent if root.name == ".agents" else root
    script = (project / "add_tip.sh").read_text(encoding="utf-8")
    problems = []
    if "grep -h '^id: FIND-'" not in script:
        problems.append("add_tip.sh does not read the ids from the documents")
    if 'code_ai_index.py" "$REPO" >/dev/null 2>&1 || true' in script:
        problems.append("add_tip.sh silences a failed index regeneration")
    return problems


def r06_unique_finding_ids(root: Path) -> list[str]:
    # R06: finding ids are unique across docs/findings
    import collections, re
    ids = []
    for f in sorted((root / "docs" / "findings").glob("*.md")):
        m = re.search(r"(?m)^id:\s*(\S+)", f.read_text(encoding="utf-8")[:400])
        if m:
            ids.append(m.group(1))
    dup = [i for i, n in collections.Counter(ids).items() if n > 1]
    return [f"duplicate id {i}" for i in sorted(dup)]


def main() -> int:
    root = project_root()
    problems = []
    for name, fn in (("R01", r01_no_loose_markdown), ("R02", r02_index_is_generated),
                     ("R04", r04_index_has_no_scaffold_leftovers),
                     ("R05", r05_add_tip_uses_document_ids),
                     ("R06", r06_unique_finding_ids)):
        found = fn(root)
        problems += [f"{name}: {p}" for p in found]
        print(f"{name}: {'ok' if not found else 'FAIL ' + ', '.join(found)}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
