#!/usr/bin/env bash
# Restore the macOS-26-style Hyprland + Noctalia rice on a fresh CachyOS (keeps Plasma).
# Usage: bash install.sh          (asks for sudo for packages)
set -euo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
[[ $EUID -ne 0 ]] || { echo "Run as your user, not root"; exit 1; }
mapfile -t PKGS < <(grep -vE '^\s*(#|$)' "$R/packages.txt")
sudo pacman -Syu --needed "${PKGS[@]}"
command -v paru >/dev/null && paru -S --needed spicetify-cli || true
BK="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$BK"
cd "$R/home"
find . -type f | while read -r f; do
  t="$HOME/${f#./}"
  [[ -e $t ]] && { mkdir -p "$BK/$(dirname "${f#./}")"; cp -a "$t" "$BK/${f#./}"; }
  mkdir -p "$(dirname "$t")"; cp -a "$f" "$t"
done
sed -i "s|__HOME__/|$HOME/|g" "$HOME/.config/qt6ct/qt6ct.conf"
for d in gtk-3.0 gtk-4.0; do grep -qs macos-buttons "$HOME/.config/$d/gtk.css" || printf '\n@import url("macos-buttons.css");\n' >> "$HOME/.config/$d/gtk.css"; done
chmod +x "$HOME/.local/bin/livewall" "$HOME/.local/bin/textgrab" "$HOME/.local/bin/screenrec"; fc-cache -f >/dev/null
chmod +x "$HOME/.local/bin/about-this-pc" "$HOME/.local/bin/rice-patch-plugins"
# Noctalia plugins (need a running Noctalia, i.e. run this from inside the Hyprland session;
# otherwise run these lines after the first login)
if command -v noctalia >/dev/null && noctalia msg plugins list >/dev/null 2>&1; then
  noctalia msg plugins source add rice path "$R/noctalia-plugins" || true
  for p in omerfuyar/overview fr4j4/hyprland-minimize amancode22/global-menu rice/apple-menu; do
    noctalia msg plugins enable "$p" || true
  done
  sleep 15; "$HOME/.local/bin/rice-patch-plugins"
fi
echo "Done. Old files backed up to $BK. Log out and pick 'Hyprland (uwsm-managed)'."
