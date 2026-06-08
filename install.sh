#!/usr/bin/env bash
# hermes-export-md installer
#
# Installs (or updates) the hermes-export-md CLI and Hermes skill.
# Idempotent — re-run any time to pull the latest version.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/ikaros-labs/hermes-export-md/main/install.sh | bash
#
# Or with options:
#   curl -fsSL .../install.sh | bash -s -- --no-skill   # CLI only, skip skill
#   curl -fsSL .../install.sh | bash -s -- --prefix ~/bin

set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/ikaros-labs/hermes-export-md/main"
PREFIX="${HOME}/.local/bin"
INSTALL_SKILL=true

while [[ $# -gt 0 ]]; do
  case "$1" in
    --prefix) PREFIX="$2"; shift 2 ;;
    --no-skill) INSTALL_SKILL=false; shift ;;
    -h|--help)
      echo "Usage: install.sh [--prefix DIR] [--no-skill]"
      exit 0
      ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

say() { printf "\033[1;36m==>\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m!!\033[0m %s\n" "$*" >&2; }
die() { printf "\033[1;31mxx\033[0m %s\n" "$*" >&2; exit 1; }

# --- preflight ---
command -v python3 >/dev/null 2>&1 || die "python3 not found on PATH"
command -v curl >/dev/null 2>&1 || die "curl not found on PATH"

mkdir -p "$PREFIX"

case ":$PATH:" in
  *":$PREFIX:"*) ;;
  *) warn "$PREFIX is not on your \$PATH. Add this to your shell rc:"
     warn "    export PATH=\"$PREFIX:\$PATH\""
     ;;
esac

# --- install CLI ---
TARGET="$PREFIX/hermes-export-md"
say "Fetching hermes-export-md → $TARGET"
curl -fsSL "$REPO_RAW/hermes-export-md" -o "$TARGET"
chmod +x "$TARGET"
say "Installed: $($TARGET --version 2>/dev/null || echo "$TARGET")"

# --- install skill (optional) ---
if [[ "$INSTALL_SKILL" == "true" ]]; then
  if command -v hermes >/dev/null 2>&1; then
    say "Installing Hermes skill"
    hermes skills install "$REPO_RAW/SKILL.md" || warn "Skill install failed — you can retry manually:  hermes skills install $REPO_RAW/SKILL.md"
  else
    warn "hermes CLI not found — skipping skill install."
    warn "Install the skill later with:  hermes skills install $REPO_RAW/SKILL.md"
  fi
fi

# --- done ---
echo
say "Done. Try:"
echo "    hermes sessions list"
echo "    hermes-export-md <session-id>"
echo
say "To update later, re-run this installer."
