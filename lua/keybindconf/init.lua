vim.g.mapleader = " "

local wk = require("which-key")

wk.add({
	{ "<leader>a", group = "OpenCode" },
	{ "<leader>b", group = "Buffer" },
	{ "<leader>t", group = "Time" },
	{ "<leader>g", group = "Git" },
	{ "<leader>h", group = "Marks" },
	{ "<leader>m", group = "MultiCursor" },
	{ "<leader>f", group = "Find" },
	{ "<leader>o", group = "Directory" },
	{ "<leader>r", group = "Rename" },
	{ "<leader>l", group = "LSP" },
	{ "<leader>d", group = "DAP" },
	{ "<leader>F", group = "Code formatting" },
	{ "<leader>s", group = "Scratch" },
	{ "<leader>T", group = "Terminal" },
	{ "<leader>j", group = "Java" },
	{ "<leader>c", group = "C#" },
	{ "<leader>x", group = "Problems" },
	{ "<leader>q", group = "Session" },
	{ "<leader>y", group = "Media" },
})

require("keybindconf.buffer")
require("keybindconf.window")
require("keybindconf.time")
require("keybindconf.git")
require("keybindconf.cairn")
require("keybindconf.multicursor")
require("keybindconf.fzf")
require("keybindconf.oil")
require("keybindconf.renamer")
require("keybindconf.lsp")
require("keybindconf.dap")
require("keybindconf.problems")
require("keybindconf.conform")
require("keybindconf.scratch")
require("keybindconf.terminal")
require("keybindconf.opencode")
require("keybindconf.session")
require("keybindconf.media")
require("keybindconf.undo")

Utils.map("n", "<Esc>", "<Cmd>nohlsearch<CR>", "Clear search highlight")
