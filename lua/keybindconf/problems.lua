local map = Utils.map

-- fzf-lua is loaded after the keymaps are built, so resolve it on first use.
local function picker(name)
	return function()
		require("fzf-lua")[name]()
	end
end

-- Only the four that have no other key. Symbols, references and implementations
-- live on <leader>ls, grr and gri, and buffer diagnostics on gl.
map("n", "<leader>xx", picker("diagnostics_workspace"), "Workspace diagnostics")
map("n", "<leader>xq", picker("quickfix"), "Quickfix")
map("n", "<leader>xl", picker("loclist"), "Location list")
map("n", "<leader>xt", function()
	-- todo-comments only builds its search pattern after startup finishes.
	local config = require("todo-comments.config")
	if not config.loaded then
		config._setup()
	end
	require("todo-comments.fzf").todo()
end, "Todos")
