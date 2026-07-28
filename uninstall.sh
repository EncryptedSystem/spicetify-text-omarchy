#!/usr/bin/env bash
# Uninstaller for spicetify-text-omarchy: removes the hook and the local text
# theme, and restores stock Spotify.

set -euo pipefail

HOOK_DIR="$HOME/.config/omarchy/hooks/theme-set.d"

rm -f "$HOOK_DIR/10-spotify-text.sh" "$HOOK_DIR/10-spotify-text.sh.sample"
rm -rf "$HOME/.config/spicetify/Themes/text"
rm -f "$HOME/.local/bin/spotify-text"

if command -v spicetify >/dev/null 2>&1; then
    spicetify config current_theme "" color_scheme "" > /dev/null 2>&1 || true
    spicetify restore > /dev/null 2>&1 || true
fi

echo "spicetify-text-omarchy removed; Spotify restored to stock."
if [ -f "$HOOK_DIR/10-spotify.sh.sample" ]; then
    echo "Note: a disabled spotify hook remains at $HOOK_DIR/10-spotify.sh.sample (rename to .sh to re-enable it)."
fi
