#!/usr/bin/env bash
# Copy the live rice configs from $HOME into this repo. Run, then: git add -A && git commit && git push
set -euo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
c() { mkdir -p "$R/home/$(dirname "$1")"; cp -a "$HOME/$1" "$R/home/$1"; }
rm -rf "$R/home"
c .config/hypr
c .config/noctalia/config.toml
c .config/kitty/kitty.conf
c .config/uwsm/env
c .config/qt6ct/qt6ct.conf
c .config/fastfetch/config.jsonc
c .config/fontconfig/fonts.conf
c .config/starship.toml
c .config/chrome-flags.conf
c .config/fish/config.fish
c .config/gtk-3.0/macos-buttons.css
c .config/gtk-4.0/macos-buttons.css
c .config/xdg-desktop-portal 2>/dev/null || true
c .config/Code/User/settings.json
c .local/bin/livewall
c .local/bin/textgrab
c .local/bin/screenrec
c .local/bin/about-this-pc
c .local/bin/rice-patch-plugins
c .config/ghostty/config.ghostty
c .local/share/kio/servicemenus/quicklook.desktop
c Pictures/Wallpapers/Tahoe-Glass-Dark.png
# make home-dir paths portable
sed -i "s|$HOME/|__HOME__/|g" "$R/home/.config/qt6ct/qt6ct.conf"
# GRUB boot menu (WhiteSur theme + /etc/default/grub), restored by setup/06-grub-theme.sh
if [[ -f /usr/share/grub/themes/whitesur/theme.txt ]]; then
  mkdir -p "$R/system/grub/themes"
  cp /etc/default/grub "$R/system/grub/default-grub"
  rsync -a --delete --exclude LICENSE.grub2-themes /usr/share/grub/themes/whitesur/ "$R/system/grub/themes/whitesur/" 2>/dev/null \
    || cp -r /usr/share/grub/themes/whitesur/. "$R/system/grub/themes/whitesur/"
fi
echo "synced into $R/home and $R/system"
