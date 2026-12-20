# macOS 26 "Tahoe"-style CachyOS rice

Hyprland (Lua config) + Noctalia 5.8, built on CachyOS's `cachyos-hypr-noctalia` preset.
Plasma stays installed as a fallback session.

- Transparent auto-hiding menu bar, monochrome icons, hover-expand stats group, 10 numbered workspaces
- Liquid-Glass dock: auto-hide + magnification
- Spring pop-in windows, workspace slide, squircle corners, soft shadows, light blur (iGPU-friendly)
- Colors generated from the wallpaper (Noctalia `theme.source = "wallpaper"`)
- Inter UI font, JetBrains Mono Nerd Font for code, Papirus-Dark icons, Bibata-Modern-Classic cursor
- kitty with cursor trail, Starship "pure" prompt, fastfetch
- `livewall <video>` / `livewall off`: mpvpaper live wallpaper whose colors drive the theme; it resumes after login (`livewall restore` in autostart), `off` returns to the static wallpaper

### macOS + Windows extras (`config/features.lua`)
- Mission Control: Super+O or 3-finger swipe up (Noctalia plugin `omerfuyar/overview`)
- Minimize: Super+M / 3-finger swipe down, restore Super+Shift+M, restore all Super+Ctrl+M (`fr4j4/hyprland-minimize`)
- Snap layouts: Super+Alt+arrows (halves/maximize), Super+Alt+U/I/J/K (quarters)
- Screenshots: Super+Shift+3 full, 4 region, 5 annotate
- Full screen (Super+F / F11 / 4-finger up) moves the app to its own desktop, like macOS; it goes back when you leave full screen
- Trackpad: 3-finger left/right switches desktops, 4-finger pinch opens the launcher; 4 fingers up/down/left = fullscreen/close/float
- Traffic-light title bars (hyprbars), Mission Center, Quick Look (Sushi): `bash setup/03-macos-windows-features.sh`
- Menu bar like Tahoe: Apple menu (About This PC, System Settings, App Store, Force Quit, Sleep/Restart/Shut Down with confirm, Lock, Log Out; `noctalia-plugins/apple-menu`), bold app name + the app's real File/Edit/View menus (Global Menu plugin), desktop dots, Spotlight and Control Center icons, click the clock for Notification Center
- Desktops behave like macOS Spaces (only the ones in use exist); Mission Control says "Desktop N"
- Frosted glass everywhere: menus, Control Center, Spotlight and the dock blur what's behind them
- One title bar per window: GTK and Chromium/Electron apps keep their own bar (no hyprbars on top); GTK buttons are macOS traffic lights on the left (`~/.config/gtk-*/macos-buttons.css`)
- Text from screen (Live Text / PowerToys Text Extractor): Super+Shift+T, drag a box, text is copied
- Screen recording: Super+Alt+R to start/stop, saved in ~/Videos/Recordings
- Clipboard history Super+V, emoji Super+period, color picker Super+P, task manager Ctrl+Shift+Esc, Quick Look in Dolphin's right-click menu
- Android apps (Waydroid), Windows apps (Bottles), Time Machine-style backups (Timeshift): `bash setup/05-extras.sh`

## Restore
Wallpapers are not in this repo. `bash setup/08-wallpapers.sh` downloads the space set (NASA/ESA, CC BY 4.0);
the static default in `noctalia/config.toml` is `Bubble-Nebula-Hubble.jpg`. Colors follow whatever wallpaper is set.

    git clone https://github.com/bruhofficial123/dotfiles ~/dotfiles && bash ~/dotfiles/install.sh

After the first login, enable the Noctalia plugins (install.sh does this when run inside Hyprland):

    noctalia msg plugins source add rice path ~/dotfiles/noctalia-plugins
    for p in omerfuyar/overview fr4j4/hyprland-minimize amancode22/global-menu rice/apple-menu; do noctalia msg plugins enable $p; done
    ~/.local/bin/rice-patch-plugins

### Boot menu (GRUB)
WhiteSur theme from [vinceliuice/grub2-themes](https://github.com/vinceliuice/grub2-themes) (GPL-3.0) with a native 1920x1200
background, in `system/grub/` (`default-grub` = this machine's `/etc/default/grub`). Windows + CachyOS entries via os-prober.

    bash ~/dotfiles/setup/06-grub-theme.sh   # backs up /etc/default/grub, sets GRUB_THEME + GRUB_GFXMODE, runs grub-mkconfig

Boot splash: Plymouth theme `tahoe` (white CachyOS logo + small spinner on black, `system/plymouth/tahoe`).

    bash ~/dotfiles/setup/07-plymouth.sh     # backs up, sets the theme, rebuilds linux-cachyos initramfs (--all: every kernel)

Spotify: spicetify + Comfy theme, Mono scheme, script pinned locally: `bash setup/02-spicetify.sh` (log into Spotify first)

## Update everything
    bash ~/dotfiles/setup/04-update.sh   # packages, AUR, flatpaks, hyprbars rebuild, Spicetify, reboot check

## Save changes
    ~/dotfiles/sync.sh && cd ~/dotfiles && git add -A && git commit -m "update rice" && git push

Keybinds are the CachyOS defaults: workspaces = Super+Alt+1..0, launcher = Super+Space, settings = Super+Z.
