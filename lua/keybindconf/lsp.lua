local map = Utils.map

map("n", "<leader>ld", vim.lsp.buf.definition, "Go to definition")
map("n", "<leader>lr", vim.lsp.buf.references, "References")
map("n", "<leader>lh", vim.lsp.buf.hover, "Hover documentation")
map("n", "<leader>li", vim.lsp.buf.implementation, "Implementation")
map("n", "<leader>lt", vim.lsp.buf.type_definition, "Type definition")
map("n", "<leader>la", vim.lsp.buf.code_action, "Code action")
map("n", "<leader>ln", vim.lsp.buf.rename, "Rename")
