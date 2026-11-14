local map = Utils.map

map("n", "<leader>Ff", function()
	require("conform").format({
		async = true,
		lsp_format = "fallback",
	})
end, "Format")
