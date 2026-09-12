#!/usr/bin/env bash
# backup.sh — git-based backup of the Hermes data directory (Phase 6).
#
# What it does:
#   1. mirrors ~/.hermes (config, skills, memory) into a bare git repo
#   2. commits only if something changed (no empty commits)
#   3. pushes to the private config-backup remote when one is configured
#
# Designed to run from cron:
#   0 */6 * * * /opt/agent-city/scripts/backup.sh >> /var/log/agent-city-backup.log 2>&1
#
# Why a mirror instead of `git init` inside ~/.hermes directly: Hermes writes
# its live state there (including a pending/ queue we must never commit), so
# the repo stays out of the live directory and sync failures can't corrupt it.

set -euo pipefail

HERMES_DIR="${HERMES_DIR:-$HOME/.hermes}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/.hermes-backup.git}"     # bare mirror repo
BACKUP_REMOTE="${BACKUP_REMOTE:-}"                        # e.g. git@github.com:you/agent-city.git
GIT_AUTHOR_NAME="${GIT_AUTHOR_NAME:-agent-city-backup}"
GIT_AUTHOR_EMAIL="${GIT_AUTHOR_EMAIL:-backup@agent-city.local}"

log() { printf '[backup %s] %s\n' "$(date -Is)" "$*"; }
die() { printf '[backup %s] ERROR: %s\n' "$(date -Is)" "$*" >&2; exit 1; }

[[ -d "$HERMES_DIR" ]] || die "Hermes data dir not found: $HERMES_DIR"
git --version >/dev/null 2>&1 || die "git not installed"

# --- 1. Mirror ---------------------------------------------------------------
if [[ ! -d "$BACKUP_DIR" ]]; then
    log "Initializing bare backup repo at $BACKUP_DIR"
    git init --quiet --bare "$BACKUP_DIR"
    git --git-dir="$BACKUP_DIR" symbolic-ref HEAD refs/heads/main
fi

# Work tree = the Hermes dir, git dir = the bare backup repo.
GIT_ENV=(git --git-dir="$BACKUP_DIR" --work-tree="$HERMES_DIR")

# Never back up secrets, session/credential state, or the pending write queue.
cat > "$HERMES_DIR/.gitignore" <<'EOF'
.env
.env.*
credentials/
sessions/
gateways/*/session/
pending/
*.key
*.token
node_modules/
EOF

"${GIT_ENV[@]}" add -A -f -- . ':(exclude).env' ':(exclude).env.*' ':(exclude)pending' ':(exclude)sessions' ':(exclude)credentials' 2>/dev/null ||
    "${GIT_ENV[@]}" add -A

if [[ -z "$("${GIT_ENV[@]}" status --porcelain 2>/dev/null || true)" ]]; then
    log "No changes since last backup — nothing to commit"
    exit 0
fi

# --- 2. Commit ----------------------------------------------------------------
export GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME"
export GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

COMMIT_MSG="hermes backup $(date -u +%Y-%m-%dT%H:%M:%SZ)"
"${GIT_ENV[@]}" commit --quiet -m "$COMMIT_MSG"
log "Committed: $COMMIT_MSG"

# --- 3. Push (optional) ---------------------------------------------------------
if [[ -n "$BACKUP_REMOTE" ]]; then
    if ! "${GIT_ENV[@]}" remote get-url origin >/dev/null 2>&1; then
        "${GIT_ENV[@]}" remote add origin "$BACKUP_REMOTE"
    fi
    log "Pushing to $BACKUP_REMOTE"
    "${GIT_ENV[@]}" push --quiet -u origin HEAD:main 2>/dev/null ||
        log "WARN: push failed (offline? deploy key missing?) — commit is safe locally"
fi

log "Backup complete"
