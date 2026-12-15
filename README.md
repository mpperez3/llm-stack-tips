# LLM Stack Tips — knowledge base

Tips, benchmarks and decisions about the local LLM inference stack (local RTX 3070 Ti 8 GB GPU +
30 GB RAM, poly-nas). One entry per tip, with measured evidence and a verified source.

The entries are kept in Spanish (`language: es` declared in their frontmatter): they are the
owner's working notes about his own machines.

## How to use / maintain

- Each entry is one finding: `.agents/docs/findings/<slug>.md` with frontmatter (`id`, `date`,
  `confidence`, `scope`, `read_when`, `tags`) and the sections Claim / Method / Evidence /
  Implication (in Spanish: Afirmación / Método / Evidencia / Implicación).
- To add a tip: `./add_tip.sh <slug> "<title>"` — it scaffolds the finding, regenerates
  `.agents/docs/README.md` and commits. Fill the placeholders, then commit again.
- What was measured on this machine is `estado: aplicado` with numbers; external material is
  `estado: referencia` with its source.
- Index: `.agents/docs/README.md` (generated, never typed by hand).

## Repository layout

The knowledge is not in this branch. It lives in the AI module: `.agents/` is a git worktree of
the knowledge repository, mounted on the project's orphan branch `ai`. This branch (`main`) tracks
only the tooling (`add_tip.sh`), the `AGENTS.md` pointer and the README.

```
llm-stack-tips/
├── add_tip.sh          # the only script
├── AGENTS.md           # pointer for agents
├── README.md           # this file
└── .agents/            # worktree → knowledge repo, branch ai
    ├── AGENTS.md       # the real instructions
    ├── docs/           # findings, ADRs, index
    └── .memory-bank/   # live state
```

## How the two histories work

One work tree, two repositories: a commit lands in the repository that owns the path. Never
`cd` into `.agents/`; use one command:

```
python3 ~/.hermes/scripts/code_ai_commit.py . --both --message "tip NNN: <title>"   # add --push
```

`code_ai_split.py . --check` verifies the layout at any time.
