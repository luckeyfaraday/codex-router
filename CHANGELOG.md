# Changelog

All notable changes to codex-router are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow [SemVer](https://semver.org/).

## [0.1.0] - 2026-07-08

### Added

- `/codex` skill: supervised-delegation protocol for Claude Code — brief, launch, monitor,
  review, verify, resume, parallel offloads via git worktrees.
- `run-codex.sh` wrapper around `codex exec`: safe defaults (GPT-5.5, high reasoning
  effort, `workspace-write` sandbox, network off), auditable run directories (prompt,
  JSONL events, final message, session id), `--resume <id|last>` support.
- Plugin + marketplace manifests for one-command install via
  `/plugin marketplace add luckeyfaraday/codex-router`.
