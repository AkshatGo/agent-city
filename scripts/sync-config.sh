#!/usr/bin/env bash
# sync-config.sh — push/pull/diff the repo mirror against the live ~/.hermes.
#
# The repo's hermes-config/ + skills/ MIRROR the server's ~/.hermes (see README).
# This script keeps the mirror honest in both directions:
#
#   push   repo → VPS    deploy reviewed config/skill changes to the server
#   pull   VPS → repo    sync server-side edits back for review + commit
#   diff   dry run      show what WOULD change, in either direction
#
# Live state (sessions/, pending/, credentials, logs) NEVER syncs — only the
# version-controlled surfaces: config + gateways + mcp_servers + skills.
#
# Requirements on this machine: ssh, rsync.
# First use:  export AGENT_CITY_VPS=user@your-vps-ip
#
# Usage:
#   bash scripts/sync-config.sh push   # repo → VPS (deploys; review diff first!)
#   bash scripts/sync-config.sh pull   # VPS → repo (then review + commit)
#   bash scripts/sync-config.sh diff   # show both directions, change nothing

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REMOTE="${AGENT_CITY_VPS:?Set AGENT_CITY_VPS=user@host (export it or put it in .env)}"
HERMES_REMOTE_DIR="${HERMES_REMOTE_DIR:-.hermes}"   # relative to remote $HOME

MODE="${1:-diff}"
case "$MODE" in
    push|pull|diff) ;;
    *) echo "Usage: $0 {push|pull|diff}" >&2; exit 2 ;;
esac

command -v rsync >/dev/null 2>&1 || { echo "ERROR: rsync required" >&2; exit 1; }
command -v ssh    >/dev/null 2>&1 || { echo "ERROR: ssh required" >&2; exit 1; }

REMOTE_BASE="$REMOTE:$HERMES_REMOTE_DIR"
DRY=""
[[ "$MODE" == "diff" ]] && DRY="--dry-run"

# Only these repo surfaces sync. Nothing else leaves or enters the repo.
SRC_CONFIG="$REPO_ROOT/hermes-config/"
SRC_SKILLS="$REPO_ROOT/skills/"
DEST_CONFIG="$REMOTE_BASE/"
DEST_SKILLS="$REMOTE_BASE/skills/"

# Server-side exclusions: live state we must never overwrite or ingest.
# (Also mirrors .gitignore — secrets and session state stay put.)
EXCLUDES=(
    --exclude '.env' --exclude '.env.*'
    --exclude 'pending/' --exclude 'sessions/'
    --exclude 'credentials/' --exclude 'logs/'
    --exclude 'node_modules/' --exclude '*.key' --exclude '*.token'
)

run_push() {
    echo "── push: repo → VPS $([[ -n "$DRY" ]] && echo '(dry run)')"
    rsync -avz --itemize-changes $DRY "${EXCLUDES[@]}" \
        --exclude 'mcp_servers/README.md' \
        "$SRC_CONFIG" "$DEST_CONFIG"
    rsync -avz --itemize-changes $DRY "${EXCLUDES[@]}" \
        "$SRC_SKILLS" "$DEST_SKILLS"
}

run_pull() {
    echo "── pull: VPS → repo $([[ -n "$DRY" ]] && echo '(dry run)')"
    rsync -avz --itemize-changes $DRY "${EXCLUDES[@]}" \
        --exclude 'mcp_servers/README.md' \
        "$REMOTE:$HERMES_REMOTE_DIR/" "$SRC_CONFIG"
    rsync -avz --itemize-changes $DRY "${EXCLUDES[@]}" \
        "$REMOTE:$HERMES_REMOTE_DIR/skills/" "$SRC_SKILLS"
}

# `diff` shows both directions; push/pull run one.
case "$MODE" in
    diff) run_push; echo; run_pull ;;
    push) run_push ;;
    pull) run_pull ;;
esac

cat <<'EOF'

next steps:
  diff → review the itemized changes, then push or pull deliberately
  push → run `hermes doctor` on the VPS to confirm config is valid
  pull → review changes in git, commit with a message naming what changed
EOF
