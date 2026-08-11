require("conform").setup({
	formatters_by_ft = {
		javascript = { "prettierd" },
		json = { "prettierd" },
		html = { "prettierd" },
		css = { "prettierd" },
		lua = { "sylua" },
		go = { "gofumpt", "gofmt", stop_after_first = true },
	},
	format_on_save = {
		-- These options will be passed to conform.format()
		timeout_ms = 500,
		lsp_format = "fallback",
	},
})
