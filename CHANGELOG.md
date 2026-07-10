# Changelog

All notable changes to codex-router are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow [SemVer](https://semver.org/).

## [0.2.0] - 2026-07-10

### Changed

- Route Codex work by default to GPT-5.6 Terra, with Claude selecting GPT-5.6 Sol for difficult
  tasks and GPT-5.6 Luna for bounded high-throughput tasks.
- Preserve explicit model selections and `CODEX_ROUTER_MODEL`; pass any account-available Codex
  model ID through the wrapper without an allowlist.

## [0.1.0] - 2026-07-08

### Added

- `/codex` skill: supervised-delegation protocol for Claude Code — brief, launch, monitor,
  review, verify, resume, parallel offloads via git worktrees.
- `run-codex.sh` wrapper around `codex exec`: safe defaults (GPT-5.5, high reasoning
  effort, `workspace-write` sandbox, network off), auditable run directories (prompt,
  JSONL events, final message, session id), `--resume <id|last>` support.
- Plugin + marketplace manifests for one-command install via
  `/plugin marketplace add luckeyfaraday/codex-router`.
