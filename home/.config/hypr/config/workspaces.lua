-- Workspace rules wiki https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- 10 numbered workspaces, always present (persistent) so the bar always shows 1-10.
hl.workspace_rule({ workspace = "name:gaming", monitor = PRIMARY_MONITOR, default = false })
for i = 1, 10 do
    hl.workspace_rule({ workspace = tostring(i), monitor = MONITOR1, default = (i == 1), persistent = true })
end
