#!/usr/bin/env bash
# Installer for spicetify-text-omarchy.
# Usage: curl -fsSL https://raw.githubusercontent.com/EncryptedSystem/spicetify-text-omarchy/main/install.sh | bash

set -euo pipefail

REPO_RAW="${SPICETIFY_TEXT_OMARCHY_RAW:-https://raw.githubusercontent.com/EncryptedSystem/spicetify-text-omarchy/main}"
HOOK_DIR="$HOME/.config/omarchy/hooks/theme-set.d"
HOOK_FILE="$HOOK_DIR/10-spotify-text.sh"

info() { printf '\033[36m[INFO]\033[0m %s\n' "$1"; }
fail() { printf '\033[31m[ERROR]\033[0m %s\n' "$1" >&2; exit 1; }

# Omarchy >= 4 keeps the current theme in ~/.local/state, 3.x in ~/.config.
if [ -d "$HOME/.local/state/omarchy/current/theme" ]; then
    THEME_DIR="$HOME/.local/state/omarchy/current/theme"
else
    THEME_DIR="$HOME/.config/omarchy/current/theme"
fi
COLORS_FILE="$THEME_DIR/colors.toml"

# Themes set before Omarchy added colors.toml (Jan 2026) keep a frozen copy
# without it — regenerate it with Omarchy's own tool when available.
if [ ! -f "$COLORS_FILE" ]; then
    [ -d "$THEME_DIR" ] ||
        fail "Omarchy theme not found — is this an Omarchy system?"
    GEN="$(command -v omarchy-theme-colors-from-alacritty || true)"
    if [ -z "$GEN" ] && [ -x "$HOME/.local/share/omarchy/bin/omarchy-theme-colors-from-alacritty" ]; then
        GEN="$HOME/.local/share/omarchy/bin/omarchy-theme-colors-from-alacritty"
    fi
    if [ -n "$GEN" ] && [ -f "$THEME_DIR/alacritty.toml" ]; then
        "$GEN" "$THEME_DIR"
    fi
    if [ -f "$COLORS_FILE" ]; then
        info "Generated colors.toml from the current theme's alacritty.toml"
    else
        fail "colors.toml not found in $THEME_DIR — update Omarchy (omarchy-update), run 'omarchy theme set <your-theme>' once, then install again."
    fi
fi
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

mkdir -p "$HOME/.local/bin"
curl -fsSL -o "$HOME/.local/bin/spotify-text" "$REPO_RAW/spotify-text"
chmod +x "$HOME/.local/bin/spotify-text"
info "Installed command: ~/.local/bin/spotify-text"

info "Applying theme now..."
bash "$HOOK_FILE"

cat << 'EOF'

Done! Spotify now follows your Omarchy theme (reapplies on every `omarchy theme set`).

Toggle any time:
  spotify-text disable    # back to stock Spotify
  spotify-text enable     # re-theme
  spotify-text status
  spotify-text uninstall  # remove everything

Note: don't install themes through the spicetify Marketplace app — it pins
current_theme=marketplace and overrides local themes like this one.
EOF
