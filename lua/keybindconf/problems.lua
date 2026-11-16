local map = Utils.map

-- fzf-lua is loaded after the keymaps are built, so resolve it on first use.
local function picker(name)
	return function()
		require("fzf-lua")[name]()
	end
end

map("n", "<leader>xx", picker("diagnostics_workspace"), "Workspace diagnostics")
map("n", "<leader>xX", picker("diagnostics_document"), "Buffer diagnostics")
map("n", "<leader>xq", picker("quickfix"), "Quickfix")
map("n", "<leader>xl", picker("loclist"), "Location list")
map("n", "<leader>xs", picker("lsp_document_symbols"), "Symbols")
map("n", "<leader>xr", picker("lsp_references"), "References")
map("n", "<leader>xi", picker("lsp_implementations"), "Implementations")
map("n", "<leader>xt", function()
	-- todo-comments only builds its search pattern after startup finishes.
	local config = require("todo-comments.config")
	if not config.loaded then
		config._setup()
	end
	require("todo-comments.fzf").todo()
end, "Todos")
