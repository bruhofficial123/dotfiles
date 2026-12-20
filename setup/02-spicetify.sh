#!/usr/bin/env bash
# Spotify theming: spicetify + Comfy theme (Mono color scheme, matches the monochrome Tahoe rice).
# Run as your normal user (NOT sudo):  bash ~/dotfiles/setup/02-spicetify.sh
# Prerequisite: open Spotify once (log in), then close it.
# Comfy's stock theme.js loads its script from the web on every Spotify start; here it is pinned
# to a reviewed commit and the script is inlined, so nothing remote runs.
set -euo pipefail
[[ $EUID -ne 0 ]] || { echo "Do not run as root"; exit 1; }
[[ -f ~/.config/spotify/prefs ]] || { echo "Open Spotify once, log in, close it, then rerun."; exit 1; }
pgrep -x spotify >/dev/null && { echo "Close Spotify first."; exit 1; }

COMFY_COMMIT=0fd1d38   # Comfy-Themes/Spicetify, reviewed 2026-12-20
SCHEME="${SCHEME:-Mono}"

command -v spicetify >/dev/null || paru -S --needed spicetify-cli
SD="$HOME/.config/spicetify"; mkdir -p "$SD/Themes"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
git clone -q https://github.com/Comfy-Themes/Spicetify.git "$tmp/comfy"
git -C "$tmp/comfy" checkout -q "$COMFY_COMMIT"
rm -rf "$SD/Themes/Comfy"; cp -r "$tmp/comfy/Comfy" "$SD/Themes/Comfy"; cp "$tmp/comfy/LICENCE" "$SD/Themes/Comfy/"
cp "$SD/Themes/Comfy/theme.script.js" "$SD/Themes/Comfy/theme.js"   # pin: no remote script

spicetify config spotify_path /opt/spotify prefs_path "$HOME/.config/spotify/prefs" \
  current_theme Comfy color_scheme "$SCHEME" inject_css 1 replace_colors 1 overwrite_assets 1 inject_theme_js 1
spicetify backup apply
echo "Spicetify + Comfy ($SCHEME) applied. After Spotify updates run: spicetify backup apply"
echo "Other schemes: SCHEME=Deep bash $0   (list: grep '^\[' $SD/Themes/Comfy/color.ini)"
