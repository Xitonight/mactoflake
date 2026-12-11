hl.env("GTK_THEME", "adw-gtk3-dark")
hl.env("EDITOR", "nvim")
hl.env("VISUAL", "nvim")
hl.on("hyprland.start", function()
	hl.exec_cmd("hyprctl setcursor 'Bibata-Modern-Classic' 24")
end)

local c = require("source/colors")

hl.config({
	dwindle = {
		preserve_split = true,
	},
	master = {
		new_status = "master",
	},
	general = {
		col = {
			active_border = c.primary,
			inactive_border = c.outline_variant,
		},
		border_size = 3,
		layout = "dwindle",
		gaps_in = 4,
		gaps_out = 16,
	},
	decoration = {
		blur = {
			enabled = false,
		},

		dim_strength = 0.05,
		dim_inactive = true,
		dim_special = 0.3,

		rounding = 16,
		shadow = {
			enabled = false,
		},
	},
})
