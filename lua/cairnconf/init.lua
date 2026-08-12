local cairn = require("cairn")

cairn.setup({
	data_dir = vim.fn.stdpath("data") .. "/cairn",

	-- Use git root as workspace key; falls back to cwd when not in a git repo
	use_git_root = true,

	-- When true, marks update to the current cursor position on every BufLeave,
	-- making them behave as persistent "last location" entries rather than fixed
	-- anchors. Defaults to false (marks stay where you set them).
	track_cursor = false,

	ui = {
		-- Terminal width (columns) below which the preview pane is hidden
		min_width_for_preview = 120,

		-- Show only the filename in the picker list; set false for full relative path
		short_path = true,

		-- Keymaps active inside the picker
		keymaps = {
			open_split = "<C-s>", -- open mark in horizontal split
			open_vsplit = "<C-v>", -- open mark in vertical split
			open_tab = "<C-t>", -- open mark in new tab
			delete = "<C-d>", -- delete selected mark
			move_down = "<C-j>", -- move selected mark down
			move_up = "<C-k>", -- move selected mark up
		},
	},

	-- Global keymaps (set to "" to disable any of them)
	keymaps = {
		add = "", -- add or update mark at cursor
		remove = "", -- remove mark for current file
		picker = "", -- open picker
		index_prefix = "", -- prefix for <leader>1–9 jumps
	},
})
