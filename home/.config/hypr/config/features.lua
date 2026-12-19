-- "Best of macOS + Windows" features.
-- Only adds binds on keys that were free; CachyOS default binds are untouched.
-- Needs Noctalia plugins: omerfuyar/overview, fr4j4/hyprland-minimize

local mainMod  = "SUPER"
local noct     = "noctalia msg "
local overview = noct .. "panel-toggle omerfuyar/overview:center"
local minimize = noct .. "plugin fr4j4/hyprland-minimize:service all "

local function run(cmd)
    return function() hl.dispatch(hl.dsp.exec_cmd(cmd)) end
end

------------------------------
---- macOS: Mission Control ---
------------------------------
hl.bind(mainMod .. " + O",  hl.dsp.exec_cmd(overview))
hl.bind("XF86LaunchA",      hl.dsp.exec_cmd(overview))   -- Mission Control key, if the keyboard has one

------------------------------
---- macOS + Windows: minimize
------------------------------
hl.bind(mainMod .. " + M",             hl.dsp.exec_cmd(minimize .. "minimize"))      -- Cmd+M
hl.bind(mainMod .. " + SHIFT + M",     hl.dsp.exec_cmd(minimize .. "restore-last"))
hl.bind(mainMod .. " + CONTROL + M",   hl.dsp.exec_cmd(minimize .. "restore-all"))

------------------------------
---- Windows: snap layouts ----
------------------------------
-- SUPER+ALT+Left/Right = half, Up = maximize, Down = back to tiled
-- SUPER+ALT+U / I / J / K = top-left / top-right / bottom-left / bottom-right quarter
local GAP = 8

local function snap(fx, fy, fw, fh)
    return function()
        local w = hl.get_active_window()
        if not w then return end
        local m = w.monitor or hl.get_active_monitor()
        local scale = m.scale or 1
        local mw, mh = m.width / scale, m.height / scale
        if not w.floating then
            hl.dispatch(hl.dsp.window.float({ action = "enable" }))
        end
        local x = math.floor(m.x + mw * fx + GAP)
        local y = math.floor(m.y + mh * fy + GAP)
        local width  = math.floor(mw * fw - GAP * 2)
        local height = math.floor(mh * fh - GAP * 2)
        hl.dispatch(hl.dsp.window.resize({ x = width, y = height }))
        hl.dispatch(hl.dsp.window.move({ x = x, y = y }))
    end
end

hl.bind(mainMod .. " + ALT + Left",  snap(0,   0,   0.5, 1))
hl.bind(mainMod .. " + ALT + Right", snap(0.5, 0,   0.5, 1))
hl.bind(mainMod .. " + ALT + Up",    snap(0,   0,   1,   1))
hl.bind(mainMod .. " + ALT + Down",  hl.dsp.window.float({ action = "disable" }))
hl.bind(mainMod .. " + ALT + U",     snap(0,   0,   0.5, 0.5))
hl.bind(mainMod .. " + ALT + I",     snap(0.5, 0,   0.5, 0.5))
hl.bind(mainMod .. " + ALT + J",     snap(0,   0.5, 0.5, 0.5))
hl.bind(mainMod .. " + ALT + K",     snap(0.5, 0.5, 0.5, 0.5))

-- Floating windows snap to screen edges and to each other while dragging
hl.config({
    general = {
        snap = {
            enabled = true,
            window_gap = 12,
            monitor_gap = 12,
            respect_gaps = true,
        },
    },
})

------------------------------
---- Screenshots -------------
------------------------------
-- macOS: SUPER+SHIFT+3 full screen, SUPER+SHIFT+4 region, SUPER+SHIFT+5 annotate (snipping tool)
-- (SUPER+SHIFT+S stays the CachyOS scratchpad bind)
local function code(d) return "code:" .. (9 + d) end
hl.bind(mainMod .. " + SHIFT + " .. code(3), hl.dsp.exec_cmd(noct .. "screenshot-fullscreen"))
hl.bind(mainMod .. " + SHIFT + " .. code(4), hl.dsp.exec_cmd(noct .. "screenshot-region"))
hl.bind(mainMod .. " + SHIFT + " .. code(5), hl.dsp.exec_cmd(noct .. "screenshot-annotate"))
-- Text from screen (macOS Live Text / PowerToys Text Extractor): drag a box, text goes to the clipboard
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/textgrab"))
-- Screen recording (Windows Win+Alt+R): press to pick a region or click a screen, press again to stop
hl.bind(mainMod .. " + ALT + R",   hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/screenrec"))

------------------------------
---- macOS trackpad ----------
------------------------------
hl.config({
    input = {
        touchpad = {
            tap_and_drag = true,
            drag_lock = 1,   -- lift a finger mid-drag without dropping the window
        },
    },
    gestures = {
        workspace_swipe_cancel_ratio = 0.15,
        workspace_swipe_min_speed_to_force = 15,
    },
})
-- 3 fingers left/right: switch desktop   3 fingers up: Mission Control
-- 3 fingers down: minimize               4-finger pinch in: Launchpad
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "up",         action = run(overview) })
hl.gesture({ fingers = 3, direction = "down",       action = run(minimize .. "minimize") })
hl.gesture({ fingers = 4, direction = "pinchin",    action = run(noct .. "panel-toggle launcher") })
-- The old 3-finger actions moved to 4 fingers
hl.gesture({ fingers = 4, direction = "down",       action = "close" })
hl.gesture({ fingers = 4, direction = "up",         action = "fullscreen" })
hl.gesture({ fingers = 4, direction = "left",       action = "float" })

------------------------------
---- macOS: full screen gets its own desktop
------------------------------
-- When a window goes true full screen (Super+F, F11, 4-finger swipe up, green button),
-- it moves to the next empty desktop, so a 3-finger swipe goes between it and your desktop.
-- Leaving full screen sends it back to the desktop it came from.
-- Super+D (maximize) is unchanged and stays on the same desktop.
local fsOrigin = {}   -- window address -> workspace id it came from
local fsBusy = false

hl.on("window.fullscreen", function(w)
    if fsBusy then return end
    w = w or hl.get_active_window()
    if not w or not w.workspace or w.workspace.special then return end
    local ws = w.workspace
    if w.fullscreen == 2 then
        if fsOrigin[w.address] or ws.name == "gaming" or (ws.windows or 0) <= 1 then return end
        fsOrigin[w.address] = ws.id
        fsBusy = true
        hl.dispatch(hl.dsp.window.move({ workspace = "emptynm", window = "address:" .. w.address }))
        fsBusy = false
    elseif fsOrigin[w.address] then
        local back = fsOrigin[w.address]
        fsOrigin[w.address] = nil
        fsBusy = true
        hl.dispatch(hl.dsp.window.move({ workspace = back, window = "address:" .. w.address }))
        fsBusy = false
    end
end)

hl.on("window.destroy", function(w)
    if w then fsOrigin[w.address] = nil end
end)

------------------------------
---- Traffic lights (hyprbars)
------------------------------
-- Only active once the hyprbars plugin is installed (setup/03-macos-windows-features.sh)
if hl.plugin and hl.plugin.hyprbars then
    hl.config({
        plugin = {
            hyprbars = {
                bar_height = 30,
                bar_color = "rgba(1e1e2080)",
                bar_blur = true,
                bar_title_enabled = true,
                bar_text_font = "Inter",
                bar_text_size = 11,
                bar_text_align = "center",
                bar_buttons_alignment = "left",
                bar_part_of_window = true,
                bar_precedence_over_border = true,
                bar_padding = 12,
                bar_button_padding = 8,
                on_double_click = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
            },
        },
    })
    -- Added right-to-left visually is not needed: with left alignment they appear in call order
    hl.plugin.hyprbars.add_button({
        bg_color = "rgb(ff5f57)", fg_color = "rgb(4d0000)", size = 13, icon = "",
        action = "hyprctl dispatch 'hl.dsp.window.close()'",
    })
    hl.plugin.hyprbars.add_button({
        bg_color = "rgb(febc2e)", fg_color = "rgb(5a3e00)", size = 13, icon = "",
        action = minimize .. "minimize",
    })
    hl.plugin.hyprbars.add_button({
        bg_color = "rgb(28c840)", fg_color = "rgb(004d00)", size = 13, icon = "",
        action = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
    })

    -- One title bar per window: GTK apps (Wayland) and Chromium/Electron apps draw their own
    -- title bar with buttons, so hyprbars would stack a second one on top. They get tagged "csd"
    -- when they open, and hyprbars skips tagged windows. Qt/KDE apps, kitty, mpv keep the bar.
    -- Apps that ask the compositor for a title bar, so they keep hyprbars' traffic lights:
    -- VS Code (window.titleBarStyle = native) and GTK apps without a header bar.
    -- (On Wayland GTK ignores GTK_CSD, so these can't be told apart from header-bar GTK apps
    -- automatically.) Add an app's class here if it opens with no title bar at all.
    local keepBar = {}
    for _, c in ipairs({
        "com.microsoft.VSCode", "code", "Code",
        "nwg-look", "nm-connection-editor", "org.pulseaudio.pavucontrol", "pavucontrol",
        "blueman-manager", "blueman-adapters", "gparted", "GParted", "virt-manager", "gimp", "Gimp",
        "org.inkscape.Inkscape", "Inkscape", "lxappearance", "qt5ct", "xfce4-terminal",
        "galculator", "yad",
    }) do keepBar[c] = true end

    local function drawsOwnTitlebar(w)
        if keepBar[w.class] or keepBar[w.initial_class] then return false end
        local f = w.pid and io.open("/proc/" .. w.pid .. "/maps", "r")
        if not f then return false end
        local maps = f:read("a")
        f:close()
        local has = function(s) return maps:find(s, 1, true) ~= nil end
        -- Chromium/Electron apps usually ask for a compositor title bar; the ones that draw
        -- their own are matched by class in the rule below instead
        if has("icudtl.dat") or has("libcef") then return false end
        local qt = has("libQt6Gui") or has("libQt5Gui")                        -- Qt apps may load GTK for theming
        return has("libgtk") and not qt and not w.xwayland
    end

    local function hasCsdTag(w)
        local t = w.tags
        if type(t) == "table" then
            for _, v in ipairs(t) do if v == "csd" then return true end end
            return false
        end
        return type(t) == "string" and (" " .. t .. " "):find("[%s,]csd[%s,]") ~= nil
    end

    local function tagCsd(w)
        if not (w and w.address) then return end
        local own = drawsOwnTitlebar(w)
        if own and not hasCsdTag(w) then
            hl.dispatch(hl.dsp.window.tag({ tag = "+csd", window = "address:" .. w.address }))
        elseif not own and hasCsdTag(w) then
            hl.dispatch(hl.dsp.window.tag({ tag = "-csd", window = "address:" .. w.address }))
        end
    end

    hl.window_rule({ name = "csd-no-hyprbar", match = { tag = "csd" }, ["hyprbars:no_bar"] = true })
    -- Chromium-based apps that draw their own title bar with buttons (browsers, Chrome web apps,
    -- Claude desktop, Steam, Obsidian). Electron apps NOT listed here get the traffic lights.
    hl.window_rule({
        name  = "csd-no-hyprbar-known",
        match = { class = "^(google-chrome|Google-chrome|chromium|brave-browser|microsoft-edge|vivaldi-stable|chrome-.*|com\\.anthropic\\.Claude|Claude|steam|obsidian)$" },
        ["hyprbars:no_bar"] = true,
    })
    hl.on("window.open_early", tagCsd)   -- before the window is shown, so no bar flashes in
    hl.on("window.open", tagCsd)         -- fallback
    for _, w in ipairs(hl.get_windows() or {}) do tagCsd(w) end   -- windows already open on reload
end
