-- macOS-style animations: spring window pop-ins, smooth workspace slide.
-- Docs: https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })
hl.curve("macSlide",       { type = "bezier", points = { {0.32, 0.72}, {0, 1}       } }) -- Apple "ease-out" feel

-- Springs: slight overshoot like macOS window open
hl.curve("macPop",         { type = "spring", mass = 1, stiffness = 280, dampening = 22 })
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 500, dampening = 35 })

hl.animation({ leaf = "global",              enabled = true, speed = 3, bezier = "quick" })
hl.animation({ leaf = "windowsIn",           enabled = true, speed = 4, spring = "macPop", style = "popin 85%" })
hl.animation({ leaf = "windowsOut",          enabled = true, speed = 3, bezier = "easeOutQuint", style = "popin 85%" })
hl.animation({ leaf = "windowsMove",         enabled = true, speed = 4, spring = "easy", style = "slide" })
hl.animation({ leaf = "fade",                enabled = true, speed = 3, bezier = "quick" })
hl.animation({ leaf = "workspaces",          enabled = true, speed = 5, bezier = "macSlide", style = "slide" })
hl.animation({ leaf = "specialWorkspaceIn",  enabled = true, speed = 3, bezier = "macSlide", style = "slidevert" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 3, bezier = "macSlide", style = "slidevert" })
