-- Look and feel: macOS Ventura style. No borders, small gaps, rounded, light blur (weak iGPU friendly)

hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 8,
        border_size = 0,
        extend_border_grab_area = 10,
        resize_on_border = true,
        col = {
            active_border = CACHYGRAY,
            inactive_border = CACHYGRAY,
        },
    },
    group = {
        col = {
            border_active = CACHYLBLUE,
            border_inactive = CACHYGRAY,
            border_locked_active = CACHYDBLUE,
            border_locked_inactive = CACHYGRAY,
        },
        groupbar = {
            col = {
                active = CACHYLGREEN,
                inactive = CACHYGRAY,
                locked_active = CACHYDBLUE,
                locked_inactive = CACHYGRAY,
            },
        },
    },
    decoration = {
        dim_special = 0.3,
        rounding = 16,
        rounding_power = 3.0,   -- >2 = squircle (Apple-style continuous corners)
        active_opacity = 1.0,
        inactive_opacity = 1.0, -- macOS doesn't fade inactive windows
        fullscreen_opacity = 1,
        shadow = {
            enabled = true,
            range = 30,
            render_power = 4,
            offset = "0 8",
            color = "rgba(00000066)",
            color_inactive = "rgba(00000033)",
        },
        blur = {
            enabled = true,
            size = 7,
            passes = 3,          -- frosted like macOS menus; Arc iGPU (Core Ultra 7) handles it
            vibrancy = 0.20,     -- "Liquid Glass" color pop
            contrast = 0.95,
            brightness = 0.85,   -- slightly darker glass keeps text readable over busy windows
            noise = 0.01,
            new_optimizations = true,
            xray = true,         -- blur only the wallpaper behind windows (cheaper)
            special = false,
        },
    },
})
