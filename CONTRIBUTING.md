# Contributing to codex-router

Thanks for your interest! This is a small, focused project — a Claude Code skill plus a
bash wrapper — so contributing is straightforward.

## Repo layout

```
.claude-plugin/          plugin + marketplace manifests
skills/codex/SKILL.md    the skill: the delegation protocol Claude follows
skills/codex/scripts/    run-codex.sh — wrapper around `codex exec`
```

## Ground rules

- **Safe defaults are non-negotiable.** The wrapper must default to a workspace-scoped
  sandbox with network off, and must never enable `danger-full-access` or auto-commit on
  behalf of the worker.
- **Claude reviews, always.** Changes to SKILL.md must preserve the review/verify step —
  no fire-and-forget delegation.
- Keep `run-codex.sh` POSIX-leaning bash, `set -euo pipefail`, no dependencies beyond
  coreutils and the `codex` CLI.

## Testing a change

1. `bash -n skills/codex/scripts/run-codex.sh` (syntax)
2. Smoke test against a scratch directory:
   ```bash
   skills/codex/scripts/run-codex.sh -C /tmp/scratch -e low -l smoke - <<'EOF'
   Create hello.txt containing "hi". Do nothing else.
   EOF
   ```
3. Test the resume path with `--resume last`.
4. For SKILL.md changes, load the skill in a real Claude Code session and offload a small
   task end-to-end.

## Submitting

Open a PR with a clear description of the behavior change. For anything user-visible,
update README.md and add a line to CHANGELOG.md under "Unreleased".
