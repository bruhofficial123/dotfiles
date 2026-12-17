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

## Restore
    git clone https://github.com/bruhofficial123/dotfiles ~/dotfiles && bash ~/dotfiles/install.sh

## Save changes
    ~/dotfiles/sync.sh && cd ~/dotfiles && git add -A && git commit -m "update rice" && git push

Keybinds are the CachyOS defaults: workspaces = Super+Alt+1..0, launcher = Super+Space, settings = Super+Z.
