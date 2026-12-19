# macOS 26 "Tahoe"-style CachyOS rice

Hyprland (Lua config) + Noctalia 5.8, built on CachyOS's `cachyos-hypr-noctalia` preset.
Plasma stays installed as a fallback session.

- Transparent auto-hiding menu bar, monochrome icons, hover-expand stats group, 10 numbered workspaces
- Liquid-Glass dock: auto-hide + magnification
- Spring pop-in windows, workspace slide, squircle corners, soft shadows, light blur (iGPU-friendly)
- Colors generated from the wallpaper (Noctalia `theme.source = "wallpaper"`)
- Inter UI font, JetBrains Mono Nerd Font for code, Papirus-Dark icons, Bibata-Modern-Classic cursor
- kitty with cursor trail, Starship "pure" prompt, fastfetch
- `livewall <video>` / `livewall off`: mpvpaper live wallpaper whose colors drive the theme

### macOS + Windows extras (`config/features.lua`)
- Mission Control: Super+O or 3-finger swipe up (Noctalia plugin `omerfuyar/overview`)
- Minimize: Super+M / 3-finger swipe down, restore Super+Shift+M, restore all Super+Ctrl+M (`fr4j4/hyprland-minimize`)
- Snap layouts: Super+Alt+arrows (halves/maximize), Super+Alt+U/I/J/K (quarters)
- Screenshots: Super+Shift+3 full, 4 region, 5 annotate
- Full screen (Super+F / F11 / 4-finger up) moves the app to its own desktop, like macOS; it goes back when you leave full screen
- Trackpad: 3-finger left/right switches desktops, 4-finger pinch opens the launcher; 4 fingers up/down/left = fullscreen/close/float
- Traffic-light title bars (hyprbars), Mission Center, Quick Look (Sushi): `bash setup/03-macos-windows-features.sh`
- One title bar per window: GTK and Chromium/Electron apps keep their own bar (no hyprbars on top); GTK buttons are macOS traffic lights on the left (`~/.config/gtk-*/macos-buttons.css`)
- Text from screen (Live Text / PowerToys Text Extractor): Super+Shift+T, drag a box, text is copied
- Screen recording: Super+Alt+R to start/stop, saved in ~/Videos/Recordings
- Clipboard history Super+V, emoji Super+period, color picker Super+P, task manager Ctrl+Shift+Esc, Quick Look in Dolphin's right-click menu
- Android apps (Waydroid), Windows apps (Bottles), Time Machine-style backups (Timeshift): `bash setup/05-extras.sh`

## Restore
    git clone https://github.com/bruhofficial123/dotfiles ~/dotfiles && bash ~/dotfiles/install.sh

After the first login, enable the Noctalia plugins:

    noctalia msg plugins enable omerfuyar/overview
    noctalia msg plugins enable fr4j4/hyprland-minimize

## Update everything
    bash ~/dotfiles/setup/04-update.sh   # packages, AUR, flatpaks, hyprbars rebuild, Spicetify, reboot check

## Save changes
    ~/dotfiles/sync.sh && cd ~/dotfiles && git add -A && git commit -m "update rice" && git push

Keybinds are the CachyOS defaults: workspaces = Super+Alt+1..0, launcher = Super+Space, settings = Super+Z.
