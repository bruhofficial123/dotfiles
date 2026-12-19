#!/usr/bin/env bash
# Extras people love from macOS/Windows (and what FlowOS bundles), the open-source way:
#   - Screen recording (Super+Alt+R)               -> wf-recorder
#   - Android apps (like Windows Subsystem for Android) -> Waydroid
#   - Windows apps/games in a click                -> Bottles (Flatpak)
#   - Time Machine / System Restore                -> Timeshift (rsync snapshots of the system, not /home)
# Run as your normal user (NOT with sudo):  bash ~/dotfiles/setup/05-extras.sh
# It asks for your password when it needs it. Removes nothing; Plasma is untouched.
set -euo pipefail
[[ $EUID -ne 0 ]] || { echo "Run without sudo: bash $0"; exit 1; }

echo ">>> Installing wf-recorder, Waydroid, Timeshift, wtype (menu-bar shortcut menus)"
sudo pacman -S --needed wf-recorder waydroid timeshift wtype

echo ">>> Installing Bottles (run Windows apps) from Flathub"
flatpak install -y flathub com.usebottles.bottles

echo ">>> Setting up Waydroid (downloads a ~1 GB Android image with Google Play Services)"
if [[ ! -d /var/lib/waydroid/images ]]; then
    sudo waydroid init -s GAPPS
fi
sudo systemctl enable --now waydroid-container.service

cat <<'MSG'

>>> Done.
  Screen recording : Super+Alt+R to start (drag a region or click a screen), again to stop -> ~/Videos/Recordings
  Android apps     : open "Waydroid" from the launcher. First run: sign in to Play Store; if it says the
                     device isn't certified, run `sudo waydroid shell` and follow https://docs.waydro.id/faq/google-play-certification
  Windows apps     : open Bottles, make a "Application" bottle, then "Run Executable" on a .exe
  Backups          : open Timeshift once, pick RSYNC, choose daily + boot snapshots (it skips /home by default).
                     Roll back a bad update from Timeshift, or from a live USB if the system won't boot.
MSG
