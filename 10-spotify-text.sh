#!/usr/bin/env bash
# spicetify-text-omarchy — Omarchy theme-set hook that applies the spicetify
# "text" theme (https://github.com/spicetify/spicetify-themes/tree/master/text)
# using the colors of the current Omarchy theme.
#
# Self-contained: reads the current Omarchy theme's colors.toml directly,
# no thpm required (but toggleable with `thpm enable/disable spotify-text`).

set -u

# Omarchy >= 4 keeps the current theme in ~/.local/state, 3.x in ~/.config.
if [ -f "$HOME/.local/state/omarchy/current/theme/colors.toml" ]; then
    COLORS_FILE="$HOME/.local/state/omarchy/current/theme/colors.toml"
else
    COLORS_FILE="$HOME/.config/omarchy/current/theme/colors.toml"
fi
THEME_DIR="$HOME/.config/spicetify/Themes/text"
USER_CSS_URL="https://raw.githubusercontent.com/spicetify/spicetify-themes/master/text/user.css"

success() { printf '\033[32m[SUCCESS]\033[0m %s\n' "$1"; }
skipped() { printf '\033[33m[SKIPPED]\033[0m %s\n' "$1"; exit 0; }

command -v spicetify >/dev/null 2>&1 || skipped "Spotify: spicetify not installed"
[ -f "$COLORS_FILE" ] || skipped "Spotify: $COLORS_FILE not found"

# Read a color from colors.toml: `key = "#RRGGBB"` -> RRGGBB
color() {
    awk -F'=' -v key="$1" '
        { gsub(/^[ \t]+|[ \t]+$/, "", $1) }
        $1 == key {
            gsub(/[" #\t]/, "", $2)
            print $2
            exit
        }
    ' "$COLORS_FILE"
}

background=$(color background)
foreground=$(color foreground)
accent=$(color accent)
black=$(color color0)
red=$(color color1)
blue=$(color color4)
magenta=$(color color5)
white=$(color color7)
bright_black=$(color color8)

[ -n "$accent" ] || accent=$magenta
if [ -z "$background" ] || [ -z "$foreground" ] || [ -z "$accent" ]; then
    skipped "Spotify: could not read colors from $COLORS_FILE"
fi

mkdir -p "$THEME_DIR"

if [ ! -f "$THEME_DIR/user.css" ]; then
    curl -fsSL -o "$THEME_DIR/user.css" "$USER_CSS_URL" ||
        skipped "Spotify: failed to download text theme user.css"
fi

cat > "$THEME_DIR/color.ini" << EOF
[omarchy]
accent             = ${accent}
accent-active      = ${accent}
accent-inactive    = ${background}
banner             = ${accent}
border-active      = ${accent}
border-inactive    = ${black}
header             = ${bright_black}
highlight          = ${black}
main               = ${background}
notification       = ${blue}
notification-error = ${red}
subtext            = ${white}
text               = ${foreground}
EOF

spicetify config current_theme text > /dev/null
spicetify config color_scheme omarchy > /dev/null

if pgrep -x "spotify" > /dev/null 2>&1; then
    spicetify apply > /dev/null 2>&1 &
else
    # `spicetify apply` launches Spotify; kill it once it appears so applying
    # a theme doesn't leave a Spotify window open.
    setsid bash -c '
        spicetify apply > /dev/null 2>&1 &

        for i in {1..250}; do
            if pgrep -x "spotify" > /dev/null 2>&1; then
                sleep 0.2
                killall -9 spotify > /dev/null 2>&1
                exit 0
            fi
            sleep 0.1
        done
    ' > /dev/null 2>&1 < /dev/null &
fi

success "Spotify text theme updated!"
exit 0
