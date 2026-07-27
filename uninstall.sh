#!/usr/bin/env bash
# Uninstaller for spicetify-text-omarchy: removes the hook and the local text
# theme, and restores stock Spotify.

set -euo pipefail

HOOK_DIR="$HOME/.config/omarchy/hooks/theme-set.d"

rm -f "$HOOK_DIR/10-spotify-text.sh" "$HOOK_DIR/10-spotify-text.sh.sample"
rm -rf "$HOME/.config/spicetify/Themes/text"

if command -v spicetify >/dev/null 2>&1; then
    spicetify config current_theme "" color_scheme "" > /dev/null 2>&1 || true
    spicetify restore backup apply > /dev/null 2>&1 || true
fi

echo "spicetify-text-omarchy removed; Spotify restored to stock."
echo "If you disabled thpm's bundled spotify plugin, re-enable it with: thpm enable spotify"
