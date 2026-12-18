#!/usr/bin/env bash
# macOS + Windows features: traffic-light title bars, Quick Look, task manager.
# Run as your normal user (NOT with sudo):  bash ~/dotfiles/setup/03-macos-windows-features.sh
# It asks for your password when it needs it. Removes nothing; Plasma is untouched.
set -euo pipefail
[[ $EUID -ne 0 ]] || { echo "Run without sudo: bash $0"; exit 1; }

echo ">>> Installing hyprpm (plugin manager), Mission Center (task manager), Sushi (Quick Look)"
sudo pacman -S --needed hyprpm mission-center sushi cmake meson cpio

echo ">>> Building the hyprbars plugin (traffic-light buttons). This takes a few minutes."
hyprpm update
hyprpm add https://github.com/hyprwm/hyprland-plugins || true   # already added is fine
hyprpm enable hyprbars
hyprpm reload -n
hyprctl reload

echo ">>> Done. Windows now have red/yellow/green buttons."
echo "    After a Hyprland update, run 'hyprpm update' to rebuild the plugin."
