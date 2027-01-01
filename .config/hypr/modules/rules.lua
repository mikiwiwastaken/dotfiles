hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },

	suppress_event = "maximize",
})

hl.window_rule({
	name = "fix-xwayland-drags",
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

hl.window_rule({
	match = { class = "kitty" },
	opacity = "0.92 override 0.92 override 1.0 override",
})

hl.layer_rule({
    match = { namespace = "^quickshell-.*" },
    no_anim = true,
})

hl.layer_rule({
    match = { namespace = "^quickshell-power" },
    blur = true,
})

hl.layer_rule({
	match = { namespace = "^(hyprpicker|selection)$" },
	no_anim = true,
})
