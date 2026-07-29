# spicetify-text-omarchy

Make Spotify follow your [Omarchy](https://omarchy.org) theme, using the
[text](https://github.com/spicetify/spicetify-themes/tree/master/text) spicetify
theme (a minimal, spotify-tui-style look).

A single Omarchy `theme-set` hook regenerates the theme's color scheme from
the current theme's `colors.toml` every time you run
`omarchy theme set <name>` — Spotify just keeps matching.

## Requirements

- Omarchy 3 or 4 (any version updated since Jan 2026, when themes gained `colors.toml`)
- [spicetify](https://spicetify.app/docs/getting-started) set up for your Spotify install

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/EncryptedSystem/spicetify-text-omarchy/main/install.sh | bash
```

That's it. The installer drops one hook into
`~/.config/omarchy/hooks/theme-set.d/10-spotify-text.sh`, installs the
`spotify-text` command, downloads the text theme's `user.css`, and applies it
immediately.

## Toggle on/off

```sh
spotify-text disable   # stop syncing and restore stock Spotify
spotify-text enable    # re-theme with the current Omarchy theme
spotify-text status
```

Restart Spotify after toggling if it's running.

## Uninstall

```sh
spotify-text uninstall
```

(or `curl -fsSL https://raw.githubusercontent.com/EncryptedSystem/spicetify-text-omarchy/main/uninstall.sh | bash`)

## Notes

- **Don't install themes through the spicetify Marketplace app.** Marketplace
  pins `current_theme = marketplace` and re-injects its own CSS on every
  Spotify start, overriding local themes like this one. (Extensions and
  snippets from Marketplace are fine.)
- The hook only maps colors; all other text-theme options (font, spacing,
  image toggles) can be tweaked in `~/.config/spicetify/Themes/text/user.css`.
- If Spotify updates break theming, run `spicetify restore backup apply`, then
  re-run the hook (or `omarchy theme set` your current theme again).
- If the installer says `colors.toml not found`: run `omarchy-update`, then
  `omarchy theme set <your-theme>` once (regenerates the colors file), then
  install again.

## Credits

- [text](https://github.com/spicetify/spicetify-themes/tree/master/text) theme
  by darkthemer, part of [spicetify-themes](https://github.com/spicetify/spicetify-themes)
- Hook structure inspired by [thpm](https://github.com/OldJobobo/theme-hook-plugin-manager)'s
  bundled spotify plugin
