#!/usr/bin/env bash
# Installer for spicetify-text-omarchy.
# Usage: curl -fsSL https://raw.githubusercontent.com/EncryptedSystem/spicetify-text-omarchy/main/install.sh | bash

set -euo pipefail

REPO_RAW="${SPICETIFY_TEXT_OMARCHY_RAW:-https://raw.githubusercontent.com/EncryptedSystem/spicetify-text-omarchy/main}"
HOOK_DIR="$HOME/.config/omarchy/hooks/theme-set.d"
HOOK_FILE="$HOOK_DIR/10-spotify-text.sh"

info() { printf '\033[36m[INFO]\033[0m %s\n' "$1"; }
fail() { printf '\033[31m[ERROR]\033[0m %s\n' "$1" >&2; exit 1; }

[ -f "$HOME/.config/omarchy/current/theme/colors.toml" ] ||
    fail "Omarchy theme colors not found — is this an Omarchy system?"
command -v spicetify >/dev/null 2>&1 ||
    fail "spicetify not installed. See https://spicetify.app/docs/getting-started"

mkdir -p "$HOOK_DIR"

# The bundled thpm spotify plugin also sets current_theme on every theme
# change; both enabled at once would fight over the config.
if [ -f "$HOOK_DIR/10-spotify.sh" ]; then
    mv "$HOOK_DIR/10-spotify.sh" "$HOOK_DIR/10-spotify.sh.sample"
    info "Disabled conflicting thpm 'spotify' plugin (renamed to 10-spotify.sh.sample)"
fi

curl -fsSL -o "$HOOK_FILE" "$REPO_RAW/10-spotify-text.sh"
chmod +x "$HOOK_FILE"
info "Installed hook: $HOOK_FILE"

info "Applying theme now..."
bash "$HOOK_FILE"

cat << 'EOF'

Done! Spotify now follows your Omarchy theme (reapplies on every `omarchy theme set`).

Toggle:
  thpm disable spotify-text   # or: mv 10-spotify-text.sh{,.sample} in the hooks dir
  thpm enable spotify-text
  (after disabling, run `spicetify restore backup apply` to untheme Spotify)

Note: don't install themes through the spicetify Marketplace app — it pins
current_theme=marketplace and overrides local themes like this one.
EOF
