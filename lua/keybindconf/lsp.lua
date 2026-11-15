local map = Utils.map

local function fzf(name)
	return function()
		require("fzf-lua")[name]()
	end
end

-- Buffer-local: only where a server is attached.
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("LspKeymaps", { clear = true }),
	callback = function(event)
		local opts = { buffer = event.buf }

		map("n", "<leader>ld", vim.lsp.buf.definition, "Go to definition", opts)
		map("n", "<leader>lr", fzf("lsp_references"), "References", opts)
		map("n", "<leader>lh", vim.lsp.buf.hover, "Hover documentation", opts)
		map("n", "<leader>li", fzf("lsp_implementations"), "Implementation", opts)
		map("n", "<leader>lt", fzf("lsp_typedefs"), "Type definition", opts)
		map("n", "<leader>la", fzf("lsp_code_actions"), "Code action", opts)
		map("n", "<leader>ln", vim.lsp.buf.rename, "Rename", opts)
		map("n", "<leader>ls", fzf("lsp_document_symbols"), "Document symbols", opts)
		map("n", "<leader>lS", fzf("lsp_workspace_symbols"), "Workspace symbols", opts)
	end,
})

local diagnostics = require("diagnosticconf")

-- Global: diagnostics exist without a server.
map("n", "<leader>lx", fzf("diagnostics_document"), "Buffer diagnostics")
map("n", "<leader>lX", fzf("diagnostics_workspace"), "Workspace diagnostics")
map("n", "<leader>lv", diagnostics.toggle_virtual_lines, "Toggle diagnostic lines")
