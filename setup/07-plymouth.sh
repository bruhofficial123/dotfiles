#!/usr/bin/env bash
# Minimal macOS-style boot splash: Plymouth theme "tahoe" (white CachyOS logo + small spinner on black).
# CachyOS already ships Plymouth wired up (mkinitcpio `plymouth` hook + `splash` on the kernel cmdline);
# this only installs the theme, selects it, and rebuilds the initramfs.
#
#   bash ~/dotfiles/setup/07-plymouth.sh          rebuild ONLY linux-cachyos (LTS keeps its old,
#                                                 known-good initramfs as a boot escape hatch)
#   bash ~/dotfiles/setup/07-plymouth.sh --all    rebuild every kernel (after a good boot)
#
# Backups: /etc/mkinitcpio.conf, /etc/default/grub, /etc/plymouth/plymouthd.conf and the current
# initramfs images get a .pre-tahoe-<time> copy. Any failed check restores them automatically.
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$R/system/plymouth/tahoe"
ALL=0; [[ ${1:-} == --all ]] && ALL=1
[[ -f $SRC/tahoe.plymouth ]] || { echo "theme missing at $SRC"; exit 1; }

sudo bash -s -- "$SRC" "$ALL" <<'ROOT'
set -euo pipefail
SRC=$1 ALL=$2 STAMP=$(date +%Y%m%d-%H%M%S)
DEST=/usr/share/plymouth/themes/tahoe
CONF=/etc/plymouth/plymouthd.conf
if [[ $ALL == 1 ]]; then PRESETS=(/etc/mkinitcpio.d/*.preset); else PRESETS=(/etc/mkinitcpio.d/linux-cachyos.preset); fi

echo "== Pre-checks"
grep -qE '^HOOKS=.*\bplymouth\b' /etc/mkinitcpio.conf || { echo "plymouth hook missing from mkinitcpio.conf, refusing"; exit 1; }
grep -qE '^GRUB_CMDLINE_LINUX_DEFAULT=.*\bsplash\b' /etc/default/grub || { echo "'splash' missing from GRUB cmdline, refusing"; exit 1; }
echo "   plymouth hook: present   splash: present"

echo "== Backups (.pre-tahoe-$STAMP)"
for f in /etc/mkinitcpio.conf /etc/default/grub "$CONF"; do cp -a "$f" "$f.pre-tahoe-$STAMP"; echo "   $f"; done
IMGS=()
for p in "${PRESETS[@]}"; do
  img=$(sed -n 's/^default_image="\(.*\)"/\1/p' "$p"); IMGS+=("$img")
  cp -a "$img" "$img.pre-tahoe-$STAMP"; echo "   $img"
done

rollback() {
  echo "!! FAILED: rolling back"
  cp -a "$CONF.pre-tahoe-$STAMP" "$CONF"
  for img in "${IMGS[@]}"; do cp -a "$img.pre-tahoe-$STAMP" "$img"; done
  echo "!! Restored plymouthd.conf and initramfs images. Boot is unchanged."
  exit 1
}
trap rollback ERR

echo "== Install theme -> $DEST"
rm -rf "$DEST"; mkdir -p "$DEST"; cp -r --no-preserve=ownership "$SRC/." "$DEST/"; chmod -R a+rX "$DEST"
plymouth-set-default-theme tahoe
grep -E '^(Theme|UseSimpledrm)=' "$CONF" | sed 's/^/   /'

echo "== Rebuild initramfs"
for p in "${PRESETS[@]}"; do mkinitcpio -p "$(basename "$p" .preset)" 2>&1 | grep -E '==>|ERROR|WARNING: .*plymouth' | sed "s/^/   /"; done

echo "== Verify"
for img in "${IMGS[@]}"; do
  c=$(lsinitcpio "$img")
  grep -q 'usr/share/plymouth/themes/tahoe/tahoe.plymouth' <<<"$c"
  grep -q 'usr/share/plymouth/themes/tahoe/watermark.png' <<<"$c"
  grep -qE 'usr/(bin|lib)/plymouthd' <<<"$c"
  echo "   $img: plymouth + tahoe theme inside ($(du -h "$img" | cut -f1))"
done
trap - ERR
echo "== OK. Untouched: grub.cfg, mkinitcpio.conf, kernel cmdline$([[ $ALL == 0 ]] && echo ', LTS initramfs (escape hatch)')"
echo "   Undo: sudo cp $CONF.pre-tahoe-$STAMP $CONF && sudo mkinitcpio -P"
ROOT
