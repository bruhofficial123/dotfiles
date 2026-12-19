-- Workspace rules wiki https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- Desktops 1-10 like macOS Spaces: a desktop exists only while it has windows (or is open),
-- so Mission Control and the menu-bar dots show just the ones in use. Super+Alt+N still makes N.
hl.workspace_rule({ workspace = "name:gaming", monitor = PRIMARY_MONITOR, default = false })
for i = 1, 10 do
    hl.workspace_rule({ workspace = tostring(i), monitor = MONITOR1, default = (i == 1) })
end
