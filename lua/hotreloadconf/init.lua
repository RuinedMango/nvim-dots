local config_dir = vim.fn.stdpath("config") .. "/"
local lua_dir = config_dir .. "lua/"

-- Collect the files to reload instead of maintaining the list by hand.
local function reload_files()
	local files = { lua_dir .. "deps.lua", lua_dir .. "utils.lua" }

	vim.list_extend(files, vim.fn.glob(lua_dir .. "*/init.lua", false, true))
	vim.list_extend(files, vim.fn.glob(lua_dir .. "visualconf/*/init.lua", false, true))

	for _, dir in ipairs({ "keybindconf", "lspconf" }) do
		for _, file in ipairs(vim.fn.glob(lua_dir .. dir .. "/*.lua", false, true)) do
			if not file:match("/init%.lua$") then
				files[#files + 1] = file
			end
		end
	end

	return files
end

require("hot-reload").setup({
	reload_files = reload_files(),
	reload_callback = function()
		vim.cmd("source %")
		vim.cmd(":silent! colorscheme tokyonight-night")
		vim.cmd(":silent! doautocmd ColorScheme")
	end,
})
