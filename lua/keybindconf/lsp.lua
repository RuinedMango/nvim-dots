local map = Utils.map

-- Buffer-local: only where a server is attached.
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("LspKeymaps", { clear = true }),
	callback = function(event)
		local opts = { buffer = event.buf }

		map("n", "<leader>ld", vim.lsp.buf.definition, "Go to definition", opts)
		map("n", "<leader>lr", vim.lsp.buf.references, "References", opts)
		map("n", "<leader>lh", vim.lsp.buf.hover, "Hover documentation", opts)
		map("n", "<leader>li", vim.lsp.buf.implementation, "Implementation", opts)
		map("n", "<leader>lt", vim.lsp.buf.type_definition, "Type definition", opts)
		map("n", "<leader>la", vim.lsp.buf.code_action, "Code action", opts)
		map("n", "<leader>ln", vim.lsp.buf.rename, "Rename", opts)
	end,
})

local diagnostics = require("diagnosticconf")

-- Global: diagnostics exist without a server.
map("n", "<leader>lv", diagnostics.toggle_virtual_lines, "Toggle diagnostic lines")
