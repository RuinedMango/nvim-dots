vim.g.mapleader = " "

local wk = require("which-key")

wk.add({
	{ "<leader>b", group = "Buffer" },
	{ "<leader>t", group = "Time" },
	{ "<leader>g", group = "Git" },
	{ "<leader>c", group = "Cairn" },
	{ "<leader>m", group = "MultiCursor" },
})

require("keybindconf.buffer")
require("keybindconf.time")
require("keybindconf.git")
require("keybindconf.cairn")
require("keybindconf.multicursor")
