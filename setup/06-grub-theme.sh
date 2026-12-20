#!/usr/bin/env bash
# Restore the macOS-style GRUB boot menu: WhiteSur theme (vinceliuice/grub2-themes, GPL-3.0)
# with a native 1920x1200 background, from ~/dotfiles/system/grub.
# Only sets GRUB_THEME and GRUB_GFXMODE in /etc/default/grub (rest of the file is left alone;
# the full file from this machine is in system/grub/default-grub for reference).
# Keeps os-prober on, so Windows Boot Manager stays in the menu.
# Run as your normal user:  bash ~/dotfiles/setup/06-grub-theme.sh   (asks for your password)
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$R/system/grub/themes/whitesur"
DEST=/usr/share/grub/themes/whitesur
RES="${GRUB_RES:-1920x1200}"   # override: GRUB_RES=2560x1600 bash 06-grub-theme.sh

[[ -f $SRC/theme.txt ]] || { echo "Theme missing at $SRC"; exit 1; }
STAMP=$(date +%Y%m%d-%H%M%S)

sudo bash -s -- "$SRC" "$DEST" "$RES" "$STAMP" <<'ROOT'
set -euo pipefail
SRC=$1 DEST=$2 RES=$3 STAMP=$4
cp -a /etc/default/grub "/etc/default/grub.pre-whitesur.$STAMP"
cp -a /boot/grub/grub.cfg "/boot/grub/grub.cfg.pre-whitesur.$STAMP" 2>/dev/null || true
echo "Backups: /etc/default/grub.pre-whitesur.$STAMP"

rm -rf "$DEST"; mkdir -p "$DEST"
cp -r --no-preserve=ownership "$SRC/." "$DEST/"
rm -f "$DEST/LICENSE.grub2-themes"

set_var() {  # set_var NAME VALUE: replace the line if present, else append
  if grep -qE "^#?\s*$1=" /etc/default/grub; then
    sed -i -E "0,/^#?\s*$1=.*/s||$1=$2|" /etc/default/grub
  else
    echo "$1=$2" >> /etc/default/grub
  fi
}
set_var GRUB_THEME "\"$DEST/theme.txt\""
set_var GRUB_GFXMODE "$RES,auto"
grep -q "^GRUB_DISABLE_OS_PROBER=" /etc/default/grub || echo "GRUB_DISABLE_OS_PROBER=false" >> /etc/default/grub

grub-mkconfig -o /boot/grub/grub.cfg
grub-script-check /boot/grub/grub.cfg && echo "grub-script-check: OK"
grep -q "set theme=.*whitesur" /boot/grub/grub.cfg && echo "Theme: OK"
grep -E "^\s*menuentry '" /boot/grub/grub.cfg | sed -E "s/^\s*menuentry '([^']*)'.*/  entry: \1/"
echo "To undo: sudo cp /etc/default/grub.pre-whitesur.$STAMP /etc/default/grub && sudo grub-mkconfig -o /boot/grub/grub.cfg"
ROOT
echo "Done. Reboot to see the WhiteSur boot menu."
