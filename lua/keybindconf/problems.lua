local map = Utils.map

-- fzf-lua is loaded after the keymaps are built, so resolve it on first use.
local function picker(name)
	return function()
		require("fzf-lua")[name]()
	end
end

map("n", "<leader>pp", picker("diagnostics_workspace"), "Project diagnostics")
map("n", "<leader>pb", picker("diagnostics_document"), "Buffer diagnostics")
map("n", "<leader>pd", vim.diagnostic.open_float, "Line diagnostics")
map("n", "<leader>pq", picker("quickfix"), "Quickfix")
map("n", "<leader>pl", picker("loclist"), "Location list")
map("n", "<leader>pt", function()
	-- todo-comments only builds its search pattern after startup finishes.
	local config = require("todo-comments.config")
	if not config.loaded then
		config._setup()
	end
	require("todo-comments.fzf").todo()
end, "Todos")
