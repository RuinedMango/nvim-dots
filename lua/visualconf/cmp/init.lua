local cmp = require("blink.cmp")
cmp.build():pwait()
cmp.setup({
	keymap = {
		preset = "default",

		["<C-space>"] = {
			"show",
			"show_documentation",
			"hide_documentation",
		},

		["<C-e>"] = {
			"hide",
		},

		["<CR>"] = {
			"accept",
			"fallback",
		},

		["<Tab>"] = {
			"select_next",
			"snippet_forward",
			"fallback",
		},

		["<S-Tab>"] = {
			"select_prev",
			"snippet_backward",
			"fallback",
		},
	},
	completion = {
		accept = {
			auto_brackets = {
				enabled = true,
			},
		},

		-- Minuet draws the inline suggestion now, so a second ghost from the menu
		-- would sit on top of it.
		ghost_text = { enabled = false },

		menu = {
			border = nil,
		},

		documentation = {
			auto_show = true,
			window = {
				border = nil,
			},
		},
		list = { selection = { preselect = true, auto_insert = false } },
	},
	sources = {
		default = {
			"lsp",
			"path",
			"buffer",
			"snippets",
		},
	},
	cmdline = {
		enabled = true,
	},
	signature = {
		enabled = true,
		trigger = {
			show_on_keyword = true,
		},
		window = {
			border = nil,
		},
	},
})
