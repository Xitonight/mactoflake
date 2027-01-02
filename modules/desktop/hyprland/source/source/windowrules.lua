-- Float
hl.window_rule({ match = { class = "Bitwarden" }, float = true })
hl.window_rule({ match = { class = "com.gabm.satty" }, float = true })

-- Center floating (not xwayland popups)
hl.window_rule({ match = { xwayland = false, float = true }, center = true })

-- Float, resize and center specific apps
hl.window_rule({
	match = { class = "kitty-floating" },
	float = true,
	size = { "monitor_w*0.6", "monitor_h*0.7" },
	center = true,
})
hl.window_rule({
	match = { class = "kitty-gazelle" },
	float = true,
	size = { "monitor_w*0.7", "monitor_h*0.7" },
	center = true,
})
hl.window_rule({
	match = { class = "kitty-btop" },
	float = true,
	size = { "monitor_w*0.6", "monitor_h*0.7" },
	center = true,
})
hl.window_rule({
	match = { class = "kitty-wiremix" },
	float = true,
	size = { "monitor_w*0.5", "monitor_h*0.6" },
	center = true,
})
hl.window_rule({
	match = { class = "kitty-nvim" },
	float = true,
	size = { "monitor_w*0.7", "monitor_h*0.75" },
	center = true,
})
hl.window_rule({
	match = { class = "kitty-yazi" },
	float = true,
	size = { "monitor_w*0.6", "monitor_h*0.7" },
	center = true,
})
hl.window_rule({
	match = { class = "file_chooser" },
	float = true,
	size = { "monitor_w*0.6", "monitor_h*0.7" },
	center = true,
})
hl.window_rule({
	match = { class = "nwg-look" },
	float = true,
	size = { "monitor_w*0.5", "monitor_h*0.6" },
	center = true,
})
hl.window_rule({
	match = { class = "blueman-manager" },
	float = true,
	size = { "monitor_w*0.5", "monitor_h*0.6" },
	center = true,
})
hl.window_rule({
	match = { class = "one.alynx.showmethekey" },
	float = true,
	move = { "monitor_w - monitor_w * 0.3 - monitor_w * 0.02", "monitor_h - monitor_h * 0.1 - monitor_h * 0.02" },
	size = { "monitor_w*0.3", "monitor_h*0.1" },
	border_size = 0,
	pin = true,
})

-- Workspace rules
hl.workspace_rule({ workspace = "special:telegram", persistent = true })
hl.workspace_rule({ workspace = "special:obsidian", persistent = true })

if hostname == "mactopad" then
	hl.workspace_rule({ workspace = "1", monitor = "HDMI-A-1", default = true })
	hl.workspace_rule({ workspace = "2", monitor = "DP-1", default = true })
	hl.workspace_rule({ workspace = "3", monitor = "eDP-1", default = true })
end

if hostname == "mactone" then
	hl.workspace_rule({ workspace = "1", monitor = "HDMI-A-2", default = true })
	hl.workspace_rule({ workspace = "2", monitor = "HDMI-A-2", default = true })
	hl.workspace_rule({ workspace = "3", monitor = "HDMI-A-1", default = true })
end

-- Layer rules
hl.layer_rule({
	match = { namespace = "selection" },
	no_anim = true,
})

-- Useful rules
hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
})
hl.window_rule({ match = { fullscreen = true }, idle_inhibit = "always" })
