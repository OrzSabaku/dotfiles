hl.config({
	general = { gaps_in = 3, gaps_out = 6, border_size = 2 },
	decoration = { rounding = 0 },
})

-- Keep the quick console's own margins and the focus border on both monitors.
hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_in = 0, gaps_out = 0 })

-- Leave the bar and dock free to use their own blur settings.
o.window(".*", { no_blur = true })
o.window({ tag = "transparent-window" }, { opacity = "1 1" })

-- Fade without zooming, keeping motion for navigation and rearrangement.
hl.animation({ leaf = "windowsIn", enabled = false })
hl.animation({ leaf = "windowsOut", enabled = false })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1, bezier = "linear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1, bezier = "linear" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 1.5, bezier = "easeOutQuint" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.5, bezier = "easeOutQuint", style = "slide" })
