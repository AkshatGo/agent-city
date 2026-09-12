#!/usr/bin/env bash
# install.sh — pinned, verified Hermes Agent install for the Agent City VPS.
#
# The roadmap says: prefer a pinned/verified install over a blind `curl | bash`.
# So this script:
#   1. checks prerequisites (git, curl, xz-utils — per Hermes docs; the
#      official installer handles Python/Node/ripgrep/ffmpeg itself)
#   2. downloads the OFFICIAL installer to disk (never pipes it blind)
#   3. verifies its SHA-256 against the pin below
#   4. runs it, passing through any extra args (e.g. --skip-browser)
#   5. finishes with `hermes doctor` so Phase 1 ends healthy
#
# Usage:
#   bash scripts/install.sh                  # standard install
#   bash scripts/install.sh --skip-browser   # headless, no browser automation
#
# Re-pinning after a Hermes release (the upstream installer DOES change):
#   1. curl -fsSL "$HERMES_INSTALLER_URL" -o /tmp/hermes-install.sh
#   2. REVIEW it (it's ~4k lines of bash — skim the network calls at minimum)
#   3. sha256sum /tmp/hermes-install.sh  →  update HERMES_INSTALLER_SHA256
#      and PINNED_DATE below, commit, then run this script.

set -euo pipefail

# --- Pin (verified 2026-09-12 against hermes-agent.nousresearch.com) ---------
HERMES_INSTALLER_URL="${HERMES_INSTALLER_URL:-https://hermes-agent.nousresearch.com/install.sh}"
HERMES_INSTALLER_SHA256="${HERMES_INSTALLER_SHA256:-38547c22f4dd2224ba68a13bc3479309abb17e295b2a2ef79c2d1b8293bd822e}"
PINNED_DATE="${PINNED_DATE:-2026-09-12}"
# -----------------------------------------------------------------------------

log() { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
die() { printf '\033[1;31mERROR:\033[0m %s\n' "$*" >&2; exit 1; }

# 1. OS + prerequisites --------------------------------------------------------
log "Checking OS and prerequisites"

if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    case "${ID:-}-${VERSION_ID:-}" in
        debian-12|ubuntu-24.04)
            log "Supported OS: ${PRETTY_NAME:-unknown}" ;;
        *)
            log "WARN: ${PRETTY_NAME:-unknown} is outside the tested set" \
                "(Debian 12 / Ubuntu 24.04). Hermes itself supports more" \
                "distros — continuing, but Agent City is only validated here." ;;
    esac
else
    die "Cannot read /etc/os-release — is this a Debian/Ubuntu VPS?"
fi

SUDO=""
if [[ "$(id -u)" -ne 0 ]]; then
    command -v sudo >/dev/null 2>&1 && SUDO="sudo"
fi

for pkg_cmd in "git:git" "curl:curl" "xz:xz-utils"; do
    cmd="${pkg_cmd%%:*}"; pkg="${pkg_cmd##*:}"
    if ! command -v "$cmd" >/dev/null 2>&1; then
        log "Installing missing prerequisite: $pkg"
        $SUDO apt-get update -qq && $SUDO apt-get install -y -qq "$pkg"
    fi
done
log "Prerequisites OK (git, curl, xz-utils)"

# 2. Download + verify ----------------------------------------------------------
log "Fetching Hermes installer to disk (pin from $PINNED_DATE)"
TMP_INSTALLER="$(mktemp /tmp/hermes-install.XXXXXX.sh)"
trap 'rm -f "$TMP_INSTALLER"' EXIT

curl -fsSL --max-time 60 "$HERMES_INSTALLER_URL" -o "$TMP_INSTALLER"

ACTUAL_SHA="$(sha256sum "$TMP_INSTALLER" | awk '{print $1}')"
if [[ "$ACTUAL_SHA" != "$HERMES_INSTALLER_SHA256" ]]; then
    die "Installer checksum MISMATCH — do NOT run it.
  pinned ($PINNED_DATE): $HERMES_INSTALLER_SHA256
  actual:               $ACTUAL_SHA
Either upstream changed the installer (re-pin: see header of this script)
or something is very wrong. Never disable this check to 'just get it done'."
fi
log "Checksum verified: ${ACTUAL_SHA:0:12}…"

# 3. Run -------------------------------------------------------------------------
log "Running verified installer (args: $*)"
bash "$TMP_INSTALLER" "$@"

# 4. Post-install health ----------------------------------------------------------
export PATH="$HOME/.local/bin:$PATH"   # per-user installer layout
log "Running hermes doctor"
if command -v hermes >/dev/null 2>&1; then
    hermes doctor || die "hermes doctor failed — fix before continuing to Phase 2"
    log "Install healthy."
    log "Next steps (roadmap Phase 1):"
    log "  1. hermes model          # register OpenRouter (OPENROUTER_API_KEY)"
    log "  2. hermes setup          # or the full wizard"
    log "  3. Commit secrets-stripped ~/.hermes/config.yaml back to this repo"
else
    die "hermes not on PATH after install — check installer output above"
fi
