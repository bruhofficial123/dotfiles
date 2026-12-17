-- macOS 26 "Tahoe" extras (kept separate from the CachyOS preset files)
hl.config({
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        animate_manual_resizes = true,
        animate_mouse_windowdragging = false,
        focus_on_activate = true,
    },
    input = {
        touchpad = {
            natural_scroll = true,
            tap_to_click = true,
            clickfinger_behavior = true,
            scroll_factor = 0.8,
            disable_while_typing = true,
        },
    },
})
