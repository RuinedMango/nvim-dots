require("deps")
require("utils")

local g = vim.g

require("gitconf")
require("oilconf")
require("atoneconf")
require("undodirconf")
require("harpoonconf")
require("surroundconf")
require("masonconf")
require("visualconf")
require("autopairconf")
require("leapconf")
require("multicursorconf")
require("renamerconf")
require("dapconf")
require("hotreloadconf")
require("notifyconf")
require("troubleconf")
require("termconf")
require("conformconf")
require("sessionconf")

local autoCommands = {
	open_folds = {
		{ "BufReadPost,FileReadPost", "*", "normal zR" },
	},
	hide_tabline = {
		{
			"BufEnter",
			"*",
			function()
				vim.opt.showtabline = 2
				if vim.bo.filetype == "oil" then
					vim.opt.showtabline = 1
					return
				end
				if vim.bo.filetype == "spaceport" then
					vim.opt.showtabline = 1
					return
				end
			end,
		},
	},
	spaceport_enter = {
		{
			"User",
			"SpaceportEnter",
			function()
				vim.opt.showtabline = 1
			end,
		},
	},
	spaceport_leave = {
		{
			"User",
			"SpaceportDonePre",
			function()
				vim.bo.buflisted = false
				local success, _ = pcall(vim.api.nvim_buf_delete, 1, { unload = false })
				if not success then
					return
				end
			end,
		},
	},
	treesitter_start = {
		{
			"FileType",
			"*",
			function()
				if vim.bo.filetype == "oil" then
					return
				end

				local success, _ = pcall(vim.treesitter.start)
				if not success then
					return
				end
				vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
				vim.wo[0][0].foldmethod = "expr"
				vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end,
		},
	},
	lsp_start = {
		{
			"LspAttach",
			"*",
			function(args)
				local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
				_ = client
			end,
		},
	},
}

Utils.nvim_create_augroups(autoCommands)

g.no_plugin_maps = true

vim.env.CC = "clang"
vim.env.CXX = "clang++"
vim.diagnostic.config({ virtual_lines = true, underline = true, update_in_insert = true, signs = true })
