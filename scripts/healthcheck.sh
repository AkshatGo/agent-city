#!/usr/bin/env bash
# healthcheck.sh — confirms gateways + MCP servers are alive (Phase 6).
#
# Checks:
#   1. hermes binary present and responsive
#   2. WhatsApp gateway process alive
#   3. WhatsApp gateway HTTP endpoint responding (if configured)
#   4. MCP server config valid and (optionally) endpoints reachable
#
# Exit codes: 0 = healthy, 1 = something is down.
# Cron example (alerts via any webhook/command you like):
#   */15 * * * * /opt/agent-city/scripts/healthcheck.sh || \
#     curl -fsS -m 5 -X POST -H 'Content-Type: text/plain' \
#       --data "agent-city healthcheck FAILED on $(hostname)" "$ALERT_WEBHOOK_URL"

set -uo pipefail

HERMES_DIR="${HERMES_DIR:-$HOME/.hermes}"
HERMES_HTTP_URL="${HERMES_HTTP_URL:-http://127.0.0.1:8787/health}"   # adjust to your setup
ALERT_WEBHOOK_URL="${ALERT_WEBHOOK_URL:-}"

failures=()

log() { printf '[healthcheck %s] %s\n' "$(date -Is)" "$*"; }
fail() { failures+=("$1"); log "FAIL: $1"; }
ok()   { log "OK: $1"; }

# --- 1. Hermes binary -----------------------------------------------------------
if command -v hermes >/dev/null 2>&1; then
    ok "hermes binary on PATH"
    if hermes doctor >/dev/null 2>&1; then
        ok "hermes doctor passes"
    else
        fail "hermes doctor reports problems"
    fi
else
    fail "hermes binary not found on PATH"
fi

# --- 2. WhatsApp gateway process -------------------------------------------------
if pgrep -f "hermes.*gateway" >/dev/null 2>&1; then
    ok "WhatsApp gateway process running"
else
    fail "WhatsApp gateway process not running"
fi

# --- 3. Hermes HTTP endpoint ------------------------------------------------------
HTTP_CODE="$(curl -fsS -m 5 -o /dev/null -w '%{http_code}' "$HERMES_HTTP_URL" 2>/dev/null || echo 000)"
if [[ "$HTTP_CODE" == "200" ]]; then
    ok "Hermes HTTP health endpoint returned 200"
else
    fail "Hermes HTTP endpoint not healthy (HTTP $HTTP_CODE) at $HERMES_HTTP_URL"
fi

# --- 4. MCP server config ----------------------------------------------------------
MCP_DIR="$HERMES_DIR/mcp_servers"
if [[ -d "$MCP_DIR" ]]; then
    for f in "$MCP_DIR"/*.yaml; do
        [[ -e "$f" ]] || continue
        if grep -qiE 'provider:|command:' "$f"; then
            ok "MCP config present: $(basename "$f")"
        else
            fail "MCP config looks malformed: $(basename "$f")"
        fi
    done
else
    fail "MCP server config dir missing: $MCP_DIR"
fi

# --- Result ---------------------------------------------------------------------------
if [[ "${#failures[@]}" -gt 0 ]]; then
    log "HEALTHCHECK FAILED — ${#failures[@]} problem(s):"
    for f in "${failures[@]}"; do log "  - $f"; done
    # If you sourced a webhook URL, send the alert now (cron line above shows an
    # alternative using curl directly).
    if [[ -n "$ALERT_WEBHOOK_URL" ]]; then
        curl -fsS -m 5 -X POST -H 'Content-Type: text/plain' \
            --data "agent-city healthcheck FAILED on $(hostname): ${failures[*]}" \
            "$ALERT_WEBHOOK_URL" >/dev/null 2>&1 || log "WARN: alert webhook unreachable"
    fi
    exit 1
fi

log "HEALTHCHECK PASSED — all components alive"
exit 0
