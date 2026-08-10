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

		menu = {
			border = "rounded",
		},

		documentation = {
			auto_show = true,
			window = {
				border = "rounded",
			},
		},
	},

	sources = {
		default = {
			"lsp",
			"path",
			"buffer",
		},
	},

	signature = {
		enabled = true,
	},
})
