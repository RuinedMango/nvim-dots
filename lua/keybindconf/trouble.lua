local map = Utils.map

local function trouble(cmd)
	return function()
		vim.cmd("Trouble " .. cmd)
	end
end

map("n", "<leader>xx", trouble("diagnostics toggle"), "Diagnostics")
map("n", "<leader>xX", trouble("diagnostics toggle filter.buf=0"), "Buffer diagnostics")
map("n", "<leader>xq", trouble("qflist toggle"), "Quickfix")
map("n", "<leader>xl", trouble("loclist toggle"), "Location list")
map("n", "<leader>xs", trouble("symbols toggle focus=false"), "Symbols")
map("n", "<leader>xr", trouble("lsp_references toggle"), "References")
map("n", "<leader>xi", trouble("lsp_implementations toggle"), "Implementations")
map("n", "<leader>xt", trouble("todo toggle"), "Todos")
