#!/usr/bin/env bash
# Run as your normal user (NOT sudo):  bash ~/rice-setup/02-spicetify.sh
# Prerequisite: open Spotify once and log in, then close it.
set -euo pipefail
[[ $EUID -ne 0 ]] || { echo "Do not run as root"; exit 1; }
[[ -f ~/.config/spotify/prefs ]] || { echo "Open Spotify once, log in, close it, then rerun."; exit 1; }
paru -S --needed spicetify-cli
spicetify config spotify_path /opt/spotify prefs_path "$HOME/.config/spotify/prefs"
spicetify backup apply
echo "Spicetify applied. After Spotify updates run: spicetify backup apply"
