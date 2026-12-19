--!nonstrict
-- Apple menu: a macOS-style drop-down under the Apple logo in the menu bar.
-- Restart / Shut Down / Log Out ask for confirmation inside the menu, like macOS.

local HOME = noctalia.expandPath("~")

local function sh(cmd) return { "sh", "-c", cmd } end

local ITEMS = {
    { label = "About This PC",     argv = { HOME .. "/.local/bin/about-this-pc" } },
    { separator = true },
    { label = "System Settings…",  argv = { "noctalia", "msg", "settings-open" } },
    { label = "App Store…",        argv = sh("command -v cachyos-pi >/dev/null && exec cachyos-pi || exec octopi") },
    { separator = true },
    { label = "Force Quit…",       accel = "⌃⇧Esc", argv = { "missioncenter" } },
    { separator = true },
    { label = "Sleep",             argv = { "noctalia", "msg", "session", "lock_and_suspend" } },
    { label = "Restart…",          confirm = "Restart",   question = "Restart your computer now?",
                                   argv = { "noctalia", "msg", "session", "reboot" } },
    { label = "Shut Down…",        confirm = "Shut Down", question = "Shut down your computer now?",
                                   argv = { "noctalia", "msg", "session", "shutdown" } },
    { separator = true },
    { label = "Lock Screen",       accel = "Super L", argv = { "noctalia", "msg", "session", "lock" } },
    { label = "Log Out…",          confirm = "Log Out", question = "Log out now? Unsaved work may be lost.",
                                   argv = { "noctalia", "msg", "session", "logout" } },
}

local ROW_HEIGHT = 28
local ROW_PAD_H = 10

local selIndex = 0
local hoverIndex = nil
local confirming = nil   -- item waiting for confirmation
local pending = nil      -- argv to run once the panel has closed

local radiusScale = nil
local function radius(base)
    if radiusScale == nil then
        local ok, scale = pcall(noctalia.getSetting, "shell.corner_radius_scale")
        radiusScale = (ok and type(scale) == "number") and scale or false
    end
    if radiusScale then return math.floor(base * radiusScale) end
    return base
end

local render

local function activate(item)
    if item == nil or item.separator then return end
    if item.confirm ~= nil then
        confirming = item
        render()
        return
    end
    pending = item.argv
    panel.close()
end

local function row(item, index)
    if item.separator then
        return ui.separator({ thickness = 1, spacing = 3, color = "on_surface/0.12",
                              orientation = "horizontal" })
    end
    local lit = index == hoverIndex or index == selIndex
    local children = {
        ui.label({ text = item.label, color = lit and "on_primary" or "on_surface", maxLines = 1 }),
    }
    if item.accel ~= nil then
        table.insert(children, ui.box({ flexGrow = 1 }))
        table.insert(children, ui.label({ text = item.accel, fontSize = 12, maxLines = 1,
                                          color = lit and "on_primary/0.75" or "on_surface/0.45" }))
    end
    return ui.row({
        key = "apple-" .. index,
        height = ROW_HEIGHT,
        align = "center",
        paddingH = ROW_PAD_H,
        radius = radius(6),
        fill = lit and "primary" or nil,
        onClick = function() activate(item) end,
        onHover = function(state)
            if state == "true" then
                if hoverIndex ~= index then hoverIndex = index; render() end
            elseif hoverIndex == index then
                hoverIndex = nil; render()
            end
        end,
    }, children)
end

local function confirmView(item)
    return ui.column({ padding = 14, gap = 12 }, {
        ui.label({ text = item.question, color = "on_surface", fontWeight = "semibold",
                   maxWidth = 228 }),
        ui.row({ gap = 8 }, {
            ui.box({ flexGrow = 1 }),
            ui.button({ text = "Cancel", variant = "ghost", controlSize = "sm",
                        onClick = function() confirming = nil; render() end }),
            ui.button({ text = item.confirm, variant = "default", controlSize = "sm",
                        onClick = function() pending = item.argv; panel.close() end }),
        }),
    })
end

render = function()
    if confirming ~= nil then
        panel.render(confirmView(confirming))
        return
    end
    local rows = {}
    for index, item in ipairs(ITEMS) do
        table.insert(rows, row(item, index))
    end
    panel.render(ui.column({ padding = 6, gap = 1 }, rows))
end

local function step(dir)
    local i = selIndex
    repeat
        i = i + dir
    until i < 1 or i > #ITEMS or not ITEMS[i].separator
    if i >= 1 and i <= #ITEMS then selIndex = i end
    render()
end

function onKey(chord, pressed)
    if not pressed then return end
    if chord == "Escape" then
        if confirming ~= nil then confirming = nil; render() else panel.close() end
    elseif confirming ~= nil then
        if chord == "Return" then pending = confirming.argv; panel.close() end
    elseif chord == "Down" then step(1)
    elseif chord == "Up" then step(-1)
    elseif chord == "Return" then activate(ITEMS[selIndex])
    end
end

function onOpen(_context)
    selIndex = 0
    hoverIndex = nil
    confirming = nil
    pending = nil
    render()
end

function onClose()
    local argv = pending
    pending = nil
    confirming = nil
    hoverIndex = nil
    if argv ~= nil then
        noctalia.runAsync(argv, function(result)
            if result.exitCode ~= 0 then
                noctalia.log("apple-menu: command failed: " .. table.concat(argv, " "))
            end
        end)
    end
end
