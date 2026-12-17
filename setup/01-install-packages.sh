#!/usr/bin/env bash
# Rice + apps package install. Run as:  sudo bash ~/rice-setup/01-install-packages.sh
# Does NOT remove Plasma or any package. pacman will show the list and ask before installing.
set -euo pipefail
[[ $EUID -eq 0 && -n "${SUDO_USER:-}" ]] || { echo "Run with: sudo bash $0"; exit 1; }
U="$SUDO_USER"

RICE=(noctalia uwsm xdg-desktop-portal-hyprland papirus-icon-theme starship bibata-cursor-theme
      grim slurp wl-clipboard hyprpicker qt6ct nwg-look adw-gtk-theme swash qview
      gnome-calculator gnome-text-editor xorg-xhost btop ffmpeg)
APPS=(heroic-games-launcher-bin)
PENTEST=(nmap wireshark-qt sqlmap john hashcat aircrack-ng nikto)

echo ">>> Full system upgrade + install (Arch does not support partial upgrades)"
pacman -Syu --needed "${RICE[@]}" "${APPS[@]}" "${PENTEST[@]}"

echo ">>> Let $U capture packets in Wireshark without root (wireshark group)"
usermod -aG wireshark "$U"

read -rp ">>> Add $U to the docker group so docker works without sudo? (root-equivalent access) [y/N] " a
if [[ ${a,,} == y ]]; then usermod -aG docker "$U"; echo "added to docker group"; fi

echo ">>> Make Spotify writable so Spicetify can patch it (per spicetify docs)"
if [[ -d /opt/spotify ]]; then chmod a+wr /opt/spotify; chmod -R a+wr /opt/spotify/Apps; fi

echo ">>> Done. Log out/in for group changes to apply."
