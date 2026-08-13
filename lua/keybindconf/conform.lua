local map = Utils.map

map("n", "<leader>Ff", function()
	require("conform").format({
		async = true,
		lsp_fallback = true,
	})
end, "Format")
