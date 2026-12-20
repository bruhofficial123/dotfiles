#!/usr/bin/env bash
# Download the rice's space wallpapers (1920x1200, NASA/ESA/CSA, CC BY 4.0) into ~/Pictures/Wallpapers.
# Images are not stored in the repo. Static default (noctalia/config.toml): Bubble-Nebula-Hubble.jpg
set -euo pipefail
W="$HOME/Pictures/Wallpapers"; mkdir -p "$W"
get() { [[ -f $W/$2 ]] || curl -fL --progress-bar -o "$W/$2" "$1"; }
get https://cdn.esahubble.org/archives/images/wallpaper4/heic1608a.jpg Bubble-Nebula-Hubble.jpg
get https://cdn.esahubble.org/archives/images/wallpaper4/heic0506a.jpg Whirlpool-Galaxy-Hubble.jpg
get https://cdn.esawebb.org/archives/images/wallpaper4/weic2214a.jpg   Neptune-Webb.jpg
get https://cdn.esawebb.org/archives/images/wallpaper4/weic2208a.jpg   Stephans-Quintet-Webb.jpg
get https://cdn.esawebb.org/archives/images/wallpaper4/weic2205a.jpg   Cosmic-Cliffs-Webb.jpg
cat > "$W/CREDITS.txt" <<'EOF'
Wallpapers (1920x1200), CC BY 4.0:
Bubble-Nebula-Hubble.jpg     NASA, ESA, Hubble Heritage Team (STScI/AURA)   esahubble.org/images/heic1608a
Whirlpool-Galaxy-Hubble.jpg  NASA, ESA, S. Beckwith (STScI), Hubble Heritage Team   esahubble.org/images/heic0506a
Neptune-Webb.jpg             NASA, ESA, CSA, STScI   esawebb.org/images/weic2214a
Stephans-Quintet-Webb.jpg    NASA, ESA, CSA, STScI   esawebb.org/images/weic2208a
Cosmic-Cliffs-Webb.jpg       NASA, ESA, CSA, STScI   esawebb.org/images/weic2205a
EOF
echo "Wallpapers in $W"
echo "Live wallpaper: put a video in ~/Videos/LiveWallpapers and run: livewall <video>"
