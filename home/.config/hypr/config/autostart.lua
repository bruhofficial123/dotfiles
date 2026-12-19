-- Auto-start config
-- if you dont use UWSM add your auto start programs here, otherwise use XDG autostart https://wiki.archlinux.org/title/XDG_Autostart

hl.on("hyprland.start", function ()
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    hl.exec_cmd("noctalia")
    -- Re-apply rice tweaks to the Global Menu plugin (white app name, floating popup)
    hl.exec_cmd("sh -c 'sleep 6; $HOME/.local/bin/rice-patch-plugins'")
    -- Load hyprpm plugins (hyprbars traffic lights), then re-read config so their settings apply
    hl.exec_cmd("sh -c 'command -v hyprpm >/dev/null && hyprpm reload -n && hyprctl reload'")
    hl.exec_cmd("xhost +SI:localuser:root")
    -- Rice theming for GTK apps (icons, cursor, font, dark mode)
    hl.exec_cmd("gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark'")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Classic'")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size 24")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface font-name 'Inter 10'")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface document-font-name 'Inter 10'")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 10'")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark'")
    hl.exec_cmd("gsettings set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'")
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 24")
end)
