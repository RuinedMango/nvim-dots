require("atone").setup({
	layout = {
		direction = "left",
		width = 0.25,
	},
	diff_cur_node = {
		enabled = true,
		split_percent = 0.3,

		width = "adaptive",
		treesitter = true,
		inline_diff = true,
	},
	auto_attach = {
		enabled = true,
		excluded_ft = { "oil", "spaceport" },
	},
	keymaps = {
		tree = {
			quit = { "<C-c>", "q" },
			next_node = "j",
			pre_node = "k",
			jump_to_G = "G",
			jump_to_gg = "gg",
			undo_to = "<CR>",
			help = { "?", "g?" },
		},
		auto_diff = {
			quit = { "<C-c>", "q" },
			help = { "?", "g?" },
		},
		help = {
			quit_help = { "<C-c>", "q" },
		},
	},
	ui = {
		border = vim.o.winborder,
		compact = false,
	},
})
