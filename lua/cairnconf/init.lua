local cairn = require("cairn")

cairn.setup({
	data_dir = vim.fn.stdpath("data") .. "/cairn",

	use_git_root = true,

	track_cursor = false,

	ui = {
		min_width_for_preview = 120,

		short_path = true,

		keymaps = {
			open_split = "<C-s>",
			open_vsplit = "<C-v>",
			open_tab = "<C-t>",
			delete = "<C-d>",
			move_down = "<C-j>",
			move_up = "<C-k>",
		},
	},

	keymaps = {
		add = "",
		remove = "",
		picker = "",
		index_prefix = "",
	},
})
