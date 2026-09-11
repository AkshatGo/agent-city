#!/usr/bin/env bash
# install.sh — pinned, verified Hermes install for the Agent City VPS.
#
# The roadmap says: prefer a pinned/verified install over a blind
# `curl | bash` from a moving branch. So this script:
#   1. verifies prerequisites (Debian 12 / Ubuntu 24.04, arch, network)
#   2. installs pinned Python 3.10+ and Node.js v22
#   3. downloads the Hermes installer to disk, verifies its checksum
#   4. runs it
#   5. runs `hermes doctor` at the end so Phase 1 ends healthy
#
# Usage: bash scripts/install.sh

set -euo pipefail

# --- Config (edit these when pinning; keep in sync with docs/roadmap.md) -----
HERMES_INSTALLER_URL="${HERMES_INSTALLER_URL:-https://example.invalid/hermes-install.sh}"
HERMES_INSTALLER_SHA256="${HERMES_INSTALLER_SHA256:-}"   # required; see below
NODE_MAJOR="22"
PYTHON_MIN="3.10"
# -----------------------------------------------------------------------------

log() { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
die() { printf '\033[1;31mERROR:\033[0m %s\n' "$*" >&2; exit 1; }

# 1. Prerequisites -------------------------------------------------------------
log "Checking OS and prerequisites"

if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    case "${ID:-}${VERSION_ID:-}" in
        debian12|ubuntu"24.04") log "Supported OS found: ${PRETTY_NAME:-unknown}" ;;
        *) die "Unsupported OS: ${PRETTY_NAME:-unknown}. Use Debian 12 or Ubuntu 24.04." ;;
    esac
else
    die "Cannot read /etc/os-release — is this a Debian/Ubuntu VPS?"
fi

ARCH="$(uname -m)"
case "$ARCH" in
    x86_64|aarch64) log "Architecture: $ARCH" ;;
    *) die "Unsupported architecture: $ARCH" ;;
esac

command -v curl >/dev/null 2>&1 || die "curl missing — apt install curl first"
command -v git  >/dev/null 2>&1 || die "git missing — apt install git first"

log "Checking outbound network access"
curl -fsSI --max-time 10 "$HERMES_INSTALLER_URL" >/dev/null ||
    die "Cannot reach $HERMES_INSTALLER_URL — check the VPS firewall allows outbound HTTPS."

# 2. Python 3.10+ --------------------------------------------------------------
need_python=true
if command -v python3 >/dev/null 2>&1; then
    if python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)'; then
        log "Python OK: $(python3 --version)"
        need_python=false
    fi
fi
if [[ "$need_python" == true ]]; then
    log "Installing Python 3"
    apt-get update -qq && apt-get install -y -qq python3 python3-venv python3-pip
fi

# 3. Node.js v22 ----------------------------------------------------------------
need_node=true
if command -v node >/dev/null 2>&1; then
    NODE_CURRENT="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"
    if [[ "${NODE_CURRENT:-0}" -eq "$NODE_MAJOR" ]]; then
        log "Node OK: $(node --version)"
        need_node=false
    fi
fi
if [[ "$need_node" == true ]]; then
    log "Installing Node.js v$NODE_MAJOR (NodeSource, pinned major)"
    curl -fsSL "https://deb.nodesource.com/setup_${NODE_MAJOR}.x" -o /tmp/nodesource_setup.sh
    bash /tmp/nodesource_setup.sh
    apt-get install -y -qq nodejs
fi

# 4. Download + verify the Hermes installer --------------------------------------
log "Fetching Hermes installer to disk (no blind curl|bash)"

if [[ -z "$HERMES_INSTALLER_SHA256" ]]; then
    die "HERMES_INSTALLER_SHA256 is empty.
Pin it: set it in this script (or the environment) to the SHA-256 of the
installer at HERMES_INSTALLER_URL. Verify it against the project's published
checksum/signature, then re-run."
fi

TMP_INSTALLER="$(mktemp /tmp/hermes-install.XXXXXX.sh)"
trap 'rm -f "$TMP_INSTALLER"' EXIT

curl -fsSL --max-time 60 "$HERMES_INSTALLER_URL" -o "$TMP_INSTALLER"

ACTUAL_SHA="$(sha256sum "$TMP_INSTALLER" | awk '{print $1}')"
if [[ "$ACTUAL_SHA" != "$HERMES_INSTALLER_SHA256" ]]; then
    die "Installer checksum mismatch!
  expected: $HERMES_INSTALLER_SHA256
  actual:   $ACTUAL_SHA
Do NOT run it. Re-pin against the project's published checksum."
fi
log "Installer checksum verified"

# 5. Run it ------------------------------------------------------------------------
log "Running verified Hermes installer"
bash "$TMP_INSTALLER"

# 6. Post-install health -------------------------------------------------------------
log "Running hermes doctor"
if command -v hermes >/dev/null 2>&1; then
    hermes doctor || die "hermes doctor failed — fix before continuing to Phase 2"
    log "Install healthy. Next: 'hermes setup' to register your LLM provider(s)."
else
    die "hermes not on PATH after install — check installer output"
fi
