local group = vim.api.nvim_create_augroup("LspLenses", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
	group = group,
	callback = function(event)
		local bufnr = event.buf
		vim.lsp.codelens.enable(true, { bufnr = bufnr })
		vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
		Utils.map("n", "<leader>lc", vim.lsp.codelens.run, "Run code lens", { buffer = bufnr })
	end,
})

Utils.map("n", "<leader>lC", function()
	vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, "Toggle code lenses")

Utils.map("n", "<leader>lI", function()
	vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, "Toggle inlay hints")
