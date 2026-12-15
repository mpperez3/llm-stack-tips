# Gotchas

Only things that cost time or an incident. If the fix is in the code, this is the index.

## The knowledge is not in this branch

- **Symptom**: `ls docs/` in the project checkout shows nothing, or `git log -- docs` looks like the documentation was deleted.
- **Root cause**: `docs/`, `.memory-bank/` and `.code-ai/` were moved into the AI module; `.agents/` is a worktree of the knowledge repo on branch `ai`.
- **Fix**: read and commit them through `.agents/` or, better, with `code_ai_commit.py . --both`.
- **Where**: `.agents/` (worktree), `.git/info/exclude`
- **Careful**: do not re-create `docs/` in the code branch: the split check then reports two homes for the same knowledge.
