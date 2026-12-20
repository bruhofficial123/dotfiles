-- Workspace rules wiki https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- Desktops 1-10 like macOS Spaces: a desktop exists only while it has windows (or is open),
-- so Mission Control and the menu-bar dots show just the ones in use. Super+Alt+N still makes N.
hl.workspace_rule({ workspace = "name:gaming", monitor = PRIMARY_MONITOR, default = false })
for i = 1, 10 do
    hl.workspace_rule({ workspace = tostring(i), monitor = MONITOR1, default = (i == 1) })
end

-- Single window (or maximized) fills the whole screen: no gaps, square corners.
-- With 2+ tiled windows the normal small gaps come back.
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0, no_rounding = true, no_shadow = true })
hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0, no_rounding = true, no_shadow = true })
