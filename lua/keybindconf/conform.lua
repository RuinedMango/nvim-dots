local map = Utils.map

-- Formatting is a language tool, so it sits under l next to the other LSP keys
-- instead of on its own shifted group.
map("n", "<leader>lf", function()
	require("conform").format({
		async = true,
		lsp_format = "fallback",
	})
end, "Format")
