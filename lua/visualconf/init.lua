local cmd = vim.cmd

vim.opt.termguicolors = true

cmd.colorscheme("tokyonight-night")
if vim.g.neovide then
	vim.o.guifont = "ShureTechMono Nerd Font:h14"
	vim.g.neovide_cursor_vfx_mode = "railgun"
	vim.g.neovide_fullscreen = false
	vim.g.neovide_normal_opacity = 1
end

vim.o.winborder = "rounded"

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.wrap = false
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.numberwidth = 5
vim.opt.expandtab = false
vim.opt.ignorecase = false
vim.opt.smartcase = false
vim.opt.scrolloff = 5
vim.opt.sidescrolloff = 8
vim.opt.updatetime = 300
vim.opt.timeoutlen = 300

-- No mouse: every action here has a key, and clicks only move the cursor by
-- accident. Terminal text selection in kitty still works, that is not Neovim.
vim.opt.mouse = ""

-- Relative numbers within three lines of the cursor, absolute numbers past that.
-- 'relativenumber' stays on only so the column repaints when the cursor moves.
local function number_column()
	if vim.v.virtnum ~= 0 then
		return ""
	end

	local distance = math.abs(vim.v.relnum)
	local value = (distance > 0 and distance <= 3) and distance or vim.v.lnum

	return string.format("%" .. vim.wo.numberwidth .. "d ", value)
end

_G.HybridNumberColumn = number_column
vim.wo.statuscolumn = "%s%=%{v:lua.HybridNumberColumn()}"

-- Only enable the clipboard when a provider exists.
local ok, clipboard_provider = pcall(vim.fn["provider#clipboard#Executable"])
if ok and clipboard_provider ~= "" then
	vim.opt.clipboard = "unnamedplus"
end

-- Folds are off on purpose.
vim.opt.foldenable = false

require("scratch").setup({
	title = "Scratch",
	border = vim.o.winborder,
	width = 0.6,
	height = 0.6,

	local_notes = false,

	global_notes = true,

	local_notes_file = ".scratch.md",

	close_on_leave = true,

	win_opts = {
		wrap = false,
		linebreak = true,
	},
})

require("which-key").setup({})

require("todo-comments").setup({})

require("spaceport").setup({

	replaceDirs = {},

	replaceHome = true,

	projectEntry = "RestoreOrOil",

	lastViewTime = "later",

	maxRecentFiles = 0,

	sections = {
		"_global_remaps",
		{
			"name",
			config = {
				style = "lite",
				gradient = {
					{ start = "#ff00ff", stop = "#990000", dir = "left" },
				},
			},
		},
		"remaps",
		"recents",
	},

	icons = true,

	shortcuts = {
		{ "f", ".config/nvim" },
	},

	debug = false,

	logPath = vim.fn.stdpath("log") .. "/spaceport.log",
	logPreserveHours = 24,
})

require("nvim-web-devicons").setup({
	override = {
		zsh = {
			icon = "",
			color = "#428850",
			cterm_color = "65",
			name = "Zsh",
		},
	},
	color_icons = true,
	default = true,
	strict = true,
	variant = "dark",
	blend = 0,
	override_by_filename = {
		[".gitignore"] = {
			icon = "",
			color = "#f1502f",
			name = "Gitignore",
		},
	},
	override_by_extension = {
		["log"] = {
			icon = "",
			color = "#81e043",
			name = "Log",
		},
	},
	override_by_operating_system = {
		["apple"] = {
			icon = "",
			color = "#A2AAAD",
			cterm_color = "248",
			name = "Apple",
		},
	},
})

require("visualconf.lualine")
require("visualconf.bufferline")
require("visualconf.cmp")
