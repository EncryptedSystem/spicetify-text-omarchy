# spicetify-text-omarchy

Make Spotify follow your [Omarchy](https://omarchy.org) theme, using the
[text](https://github.com/spicetify/spicetify-themes/tree/master/text) spicetify
theme (a minimal, spotify-tui-style look).

A single Omarchy `theme-set` hook regenerates the theme's color scheme from
`~/.config/omarchy/current/theme/colors.toml` every time you run
`omarchy theme set <name>` — Spotify just keeps matching.

## Requirements

- Omarchy (any install — [thpm](https://github.com/OldJobobo/theme-hook-plugin-manager) is optional)
- [spicetify](https://spicetify.app/docs/getting-started) set up for your Spotify install

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/EncryptedSystem/spicetify-text-omarchy/main/install.sh | bash
```

That's it. The installer drops one hook into
`~/.config/omarchy/hooks/theme-set.d/10-spotify-text.sh`, downloads the text
theme's `user.css`, and applies it immediately.

If the thpm bundled `spotify` plugin is enabled, the installer disables it —
both would fight over spicetify's `current_theme`.

## Toggle on/off

With thpm:

```sh
thpm disable spotify-text
thpm enable spotify-text
```

Without thpm (same effect):

```sh
mv ~/.config/omarchy/hooks/theme-set.d/10-spotify-text.sh{,.sample}   # off
mv ~/.config/omarchy/hooks/theme-set.d/10-spotify-text.sh{.sample,}  # on
```

Disabling stops future theme syncs; to also untheme Spotify right away:

```sh
spicetify restore
```

(Don't use `spicetify restore backup apply` here — that chain re-applies the
theme at the end. It's for refreshing after Spotify updates, not untheming.)

## Uninstall

```sh
curl -fsSL https://raw.githubusercontent.com/EncryptedSystem/spicetify-text-omarchy/main/uninstall.sh | bash
```

## Notes

- **Don't install themes through the spicetify Marketplace app.** Marketplace
  pins `current_theme = marketplace` and re-injects its own CSS on every
  Spotify start, overriding local themes like this one. (Extensions and
  snippets from Marketplace are fine.)
- The hook only maps colors; all other text-theme options (font, spacing,
  image toggles) can be tweaked in `~/.config/spicetify/Themes/text/user.css`.
- If Spotify updates break theming, run `spicetify restore backup apply`, then
  re-run the hook (or `omarchy theme set` your current theme again).

## Credits

- [text](https://github.com/spicetify/spicetify-themes/tree/master/text) theme
  by darkthemer, part of [spicetify-themes](https://github.com/spicetify/spicetify-themes)
- Hook structure inspired by [thpm](https://github.com/OldJobobo/theme-hook-plugin-manager)'s
  bundled spotify plugin
