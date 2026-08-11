local config_dir = vim.fn.stdpath("config") .. "/"
local lua_dir = config_dir .. "lua/"

require("hot-reload").setup({
	reload_files = {
		lua_dir .. "deps.lua",
		lua_dir .. "hotreloadconf/init.lua",
		lua_dir .. "visualconf/init.lua",
		lua_dir .. "visualconf/lualine/init.lua",
		lua_dir .. "visualconf/bufferline/init.lua",
		lua_dir .. "visualconf/cmp/init.lua",
		lua_dir .. "notifyconf/init.lua",
		lua_dir .. "atoneconf/init.lua",
		lua_dir .. "autopairconf/init.lua",
		lua_dir .. "dapconf/init.lua",
		lua_dir .. "gitconf/init.lua",
		lua_dir .. "harpoonconf/init.lua",
		lua_dir .. "leapconf/init.lua",
		lua_dir .. "masonconf/init.lua",
		lua_dir .. "multicursorconf/init.lua",
		lua_dir .. "oilconf/init.lua",
		lua_dir .. "renamerconf/init.lua",
		lua_dir .. "surroundconf/init.lua",
		lua_dir .. "undodirconf/init.lua",
		lua_dir .. "troubleconf/init.lua",
		lua_dir .. "termconf/init.lua",
		lua_dir .. "conformconf/init.lua",
		lua_dir .. "sessionconf/init.lua",
	},
	reload_callback = function()
		vim.cmd("source %")
		vim.cmd(":silent! colorscheme moonfly")
		vim.cmd(":silent! doautocmd ColorScheme")
	end,
})
