-- multicursors.nvim builds its layers on top of hydra, so these are the global
-- defaults every multicursor layer inherits. Must run before multicursors.
require("hydra").setup({
	hint = {
		position = { "bottom" },
		float_opts = {
			border = "rounded",
		},
	},
})

require("multicursors").setup({
	hint_config = {
		float_opts = {
			border = "rounded",
		},
		position = "bottom-right",
	},
	generate_hints = {
		normal = true,
		insert = true,
		extend = true,
		config = {
			column_count = 1,
		},
	},
})
