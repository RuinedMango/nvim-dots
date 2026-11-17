require("deps")
require("utils")
require("diagnosticconf")

local g = vim.g

require("keybindconf")
require("treesitterconf")
require("visualconf")
require("fzfconf")
require("gitconf")
require("oilconf")
require("atoneconf")
require("undodirconf")
require("cairnconf")
require("surroundconf")
require("masonconf")
require("lspconf")
require("autopairconf")
require("leapconf")
require("multicursorconf")
require("hardtimeconf")
require("renamerconf")
require("dapconf")
require("hotreloadconf")
require("notifyconf")
require("termconf")
require("opencodeconf")
require("minuetconf")
require("conformconf")
require("ideconf")
require("sessionconf")
require("mediaconf")
require("pomoconf")

local autoCommands = {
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
				local buf = vim.api.nvim_get_current_buf()
				-- Only close the dashboard; this fires for real files too.
				if vim.bo[buf].filetype ~= "spaceport" then
					return
				end
				vim.bo[buf].buflisted = false
				pcall(vim.api.nvim_buf_delete, buf, { unload = false })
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
				vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end,
		},
	},
}

Utils.create_augroups(autoCommands)

g.no_plugin_maps = true

if vim.fn.executable("clang") == 1 and vim.fn.executable("clang++") == 1 then
	vim.env.CC = "clang"
	vim.env.CXX = "clang++"
end
