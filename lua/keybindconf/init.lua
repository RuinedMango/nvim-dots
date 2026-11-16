vim.g.mapleader = " "

local wk = require("which-key")

-- Grip layout: the hands rest on WASD (left) and IJKL (right), not on the home row.
--
-- Space is the leader because it is a thumb key. Either thumb reaches it without a
-- hand leaving its grip, so the leader itself costs nothing. The grip constrains the
-- letter after it, and that letter follows the hand that owns the work:
--
--   left hand (WASD)   opens things, moves you around   find, buffer, git, session,
--                                                       explorer, terminal, debug, AI
--   right hand (IJKL)  changes the code in front of you LSP, problems, marks, cursors
--
-- The letter is a mnemonic first: f find, b buffer, g git, p problems, l LSP, d debug,
-- m marks. Where the mnemonic letter also sits under a resting finger, it wins twice.
-- Shifted group keys are gone, F and T both broke the grip, so formatting moved to
-- <leader>lf and the terminal to <leader>tt. A group with one action fires on the
-- group key itself, which is why <leader>r renames and <leader>u opens the undo tree.
wk.add({
	{ "<leader>a", group = "AI (OpenCode)" },
	{ "<leader>b", group = "Buffer" },
	{ "<leader>d", group = "Debug" },
	{ "<leader>e", group = "Explorer" },
	{ "<leader>f", group = "Find" },
	{ "<leader>g", group = "Git" },
	{ "<leader>l", group = "LSP" },
	{ "<leader>m", group = "Marks & cursors" },
	{ "<leader>p", group = "Problems" },
	{ "<leader>s", group = "Session" },
	{ "<leader>t", group = "Terminal" },
	{ "<leader>z", group = "Time" },
	{ "<leader>j", group = "Java" },
	{ "<leader>c", group = "C#" },
})

require("keybindconf.defaults")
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
require("keybindconf.undo")

Utils.map("n", "<Esc>", "<Cmd>nohlsearch<CR>", "Clear search highlight")
