#!/usr/bin/env bash
# run-codex.sh — launch a non-interactive Codex run with logging and resume support.
#
# GPT-5.6 model IDs: gpt-5.6-sol (most capable), gpt-5.6-terra (balanced,
# default), and gpt-5.6-luna (fastest/lowest cost). Any model ID accepted by
# the installed Codex CLI may be passed with -m or CODEX_ROUTER_MODEL.
#
# Usage:
#   run-codex.sh [-C dir] [-m model] [-e effort] [-s sandbox] [--network]
#                [--resume <session-id|last>] [-l label] <prompt | ->
#
# The prompt is a single argument, or "-" to read it from stdin (preferred for
# multi-line briefs). Prints RUN_DIR=<dir> on stdout; artifacts land there:
#   prompt.md  events.jsonl  last_message.txt  stderr.log  session_id
set -euo pipefail

MODEL="${CODEX_ROUTER_MODEL:-gpt-5.6-terra}"
EFFORT="${CODEX_ROUTER_EFFORT:-high}"
SANDBOX="${CODEX_ROUTER_SANDBOX:-workspace-write}"
WORKDIR="$PWD"
NETWORK=0
RESUME=""
LABEL="run"

usage() { sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    -C|--cd)      WORKDIR="$2"; shift 2 ;;
    -m|--model)   MODEL="$2"; shift 2 ;;
    -e|--effort)  EFFORT="$2"; shift 2 ;;
    -s|--sandbox) SANDBOX="$2"; shift 2 ;;
    --network)    NETWORK=1; shift ;;
    --resume)     RESUME="$2"; shift 2 ;;
    -l|--label)   LABEL="$2"; shift 2 ;;
    -h|--help)    usage; exit 0 ;;
    --)           shift; break ;;
    -)            break ;;
    -*)           echo "run-codex.sh: unknown flag: $1" >&2; usage >&2; exit 2 ;;
    *)            break ;;
  esac
done

[[ $# -ge 1 ]] || { echo "run-codex.sh: missing prompt (use '-' for stdin)" >&2; exit 2; }
command -v codex >/dev/null || { echo "run-codex.sh: codex CLI not found — npm install -g @openai/codex" >&2; exit 127; }

RUNS_ROOT="${CODEX_ROUTER_RUNS:-${TMPDIR:-/tmp}/codex-router}"
RUN_DIR="$RUNS_ROOT/$(date +%Y%m%d-%H%M%S)-${LABEL}-$$"
mkdir -p "$RUN_DIR"

if [[ "$1" == "-" ]]; then cat > "$RUN_DIR/prompt.md"; else printf '%s\n' "$1" > "$RUN_DIR/prompt.md"; fi
[[ -s "$RUN_DIR/prompt.md" ]] || { echo "run-codex.sh: empty prompt" >&2; exit 2; }

args=(exec
  --skip-git-repo-check
  -C "$WORKDIR"
  --sandbox "$SANDBOX"
  -m "$MODEL"
  -c "model_reasoning_effort=\"$EFFORT\""
  -c 'approval_policy="never"'
  --json
  -o "$RUN_DIR/last_message.txt"
  --color never
)
[[ $NETWORK -eq 1 ]] && args+=(-c 'sandbox_workspace_write.network_access=true')

if [[ -n "$RESUME" ]]; then
  if [[ "$RESUME" == "last" ]]; then args+=(resume --last); else args+=(resume "$RESUME"); fi
fi
args+=(-)

echo "RUN_DIR=$RUN_DIR"
echo "model=$MODEL effort=$EFFORT sandbox=$SANDBOX network=$NETWORK workdir=$WORKDIR${RESUME:+ resume=$RESUME}"

set +e
codex "${args[@]}" < "$RUN_DIR/prompt.md" > "$RUN_DIR/events.jsonl" 2> "$RUN_DIR/stderr.log"
status=$?
set -e

# Extract the session id (event names vary across codex versions).
grep -m1 -oE '"(session_id|thread_id|conversation_id)"[[:space:]]*:[[:space:]]*"[^"]+"' \
  "$RUN_DIR/events.jsonl" 2>/dev/null | sed 's/.*:[[:space:]]*"//; s/"$//' > "$RUN_DIR/session_id" || true

echo "exit_code=$status"
echo "session_id=$(cat "$RUN_DIR/session_id" 2>/dev/null || echo unknown)"
if [[ -s "$RUN_DIR/last_message.txt" ]]; then
  echo "--- last message ---"
  cat "$RUN_DIR/last_message.txt"
else
  echo "--- no final message; stderr tail ---"
  tail -20 "$RUN_DIR/stderr.log" || true
fi
exit "$status"
