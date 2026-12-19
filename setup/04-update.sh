#!/usr/bin/env bash
# Full system update for the rice. Run as your normal user (NOT sudo):
#   bash ~/dotfiles/setup/04-update.sh
# Updates repo + AUR packages and flatpaks, rebuilds Hyprland plugins,
# re-applies Spicetify, and tells you if a reboot is needed.
set -uo pipefail
[[ $EUID -ne 0 ]] || { echo "Run without sudo: bash $0"; exit 1; }

kernel_before=$(pacman -Q linux-cachyos 2>/dev/null)
hypr_before=$(pacman -Q hyprland 2>/dev/null)

echo ">>> Updating repo + AUR packages"
paru -Syu || { echo "!!! Package update failed: fix the error above, then rerun."; exit 1; }

echo ">>> Updating flatpaks (Sober etc.)"
flatpak update -y || echo "!!! flatpak update failed"

if [[ "$(pacman -Q hyprland 2>/dev/null)" != "$hypr_before" ]] && command -v hyprpm >/dev/null; then
  echo ">>> Hyprland changed: rebuilding plugins (hyprbars traffic lights)"
  hyprpm update || echo "!!! hyprpm update failed; traffic lights may be missing until it succeeds"
fi

echo ">>> Updating Noctalia plugins and re-applying the rice's Global Menu tweaks"
noctalia msg plugins update community >/dev/null 2>&1 || true
"$HOME/.local/bin/rice-patch-plugins"

if command -v spicetify >/dev/null; then
  echo ">>> Re-applying Spicetify (Spotify updates undo it)"
  spicetify backup apply || spicetify restore backup apply || echo "!!! spicetify failed"
fi

echo ">>> Cleaning package cache (keeps last 2 versions)"
command -v paccache >/dev/null && sudo paccache -rk2

echo
if [[ "$(pacman -Q linux-cachyos 2>/dev/null)" != "$kernel_before" ]]; then
  echo "*** Kernel updated: REBOOT needed."
else
  echo "Done. No kernel update; log out/in if Hyprland or Noctalia updated."
fi
