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

		ghost_text = { enabled = true },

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
		trigger = { prefetch_on_insert = false },
	},
	sources = {
		default = {
			"minuet",
			"lsp",
			"path",
			"buffer",
			"snippets",
		},
		providers = {
			minuet = {
				name = "minuet",
				module = "minuet.blink",
				async = true,
				-- Minuet's request timeout is 2500ms, so leave blink a little room.
				timeout_ms = 3000,
				score_offset = 50,
			},
		},
	},
	cmdline = {
		enabled = true,
		-- Code suggestions in the `:` line are noise, so minuet stays out here.
		sources = { default = { "buffer", "path", "cmdline" } },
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
