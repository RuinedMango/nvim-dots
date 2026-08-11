local cmd = vim.cmd
local map = vim.api.nvim_set_keymap

vim.opt.termguicolors = true

cmd.colorscheme("tokyonight-night")
if vim.g.neovide then
	vim.o.guifont = "ShureTechMono Nerd Font:h14" -- text below applies for VimScript
	vim.g.neovide_cursor_vfx_mode = "railgun"
	vim.g.neovide_fullscreen = true
	vim.g.neovide_normal_opacity = 0.8
end

vim.o.winborder = "rounded"

vim.g.barbar_auto_setup = false

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.wrap = false
vim.opt.number = true

vim.opt.foldenable = false

require("which-key").setup({})

require("todo-comments").setup({})

require("spaceport").setup({

	-- This prevents the same directory from being repeated multiple times in the recents section
	-- For example, I have replaceDirs set to { {"~/projects", "_" } } so that ~/projects is not repeated a ton
	-- Note every element is applied to the directory in order,
	--   so if you have { {"~/projects", "_"} } and you also want to replace
	--   ~/projects/foo with @, then you would need
	--   { {"~/projects/foo", "@"}, {"~/projects", "_"} }
	--   or { {"~/projects", "_"}, {"_/foo", "@"} }
	replaceDirs = {},

	-- turn /home/user/ into ~/ (also works on windows for C:\Users\user\)
	replaceHome = true,

	-- What to do when entering a directory, personally I use "Oil .", but Ex is preinstalled with neovim
	projectEntry = "RestoreOrOil",

	-- The farthest back in time that directories should be shown
	-- I personally use "yesterday" so that there aren't millions of directories on the screen.
	-- the possible values are: "pin", "today", "yesterday", "pastWeek", "pastMonth", and "later"
	lastViewTime = "later",

	-- The maximum number of directories to show in the recents section (0 means show all of them)
	maxRecentFiles = 0,

	-- The sections to show on the screen (see `Customization` for more info)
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

	-- toggle or set file and directory icons.
	--  For example, the following can be used to set different icons `{ file = " ", dir = " ", remaps = " ", pinned = " ", today = " ", yesterday = " ", week = " ", month = " ", long = " ", news = "󱀄 " }`
	icons = true,

	-- For true speed, it has the type string[][],
	--  each element of the shortcuts array contains two strings, the first is the key, the second is a match string to a directory
	--   for example, I have ~/.config/nvim as shortcut f, so I can type `f` to go to my neovim dotfiles, this is set with { { "f", ".config/nvim" } }
	shortcuts = {
		{ "f", ".config/nvim" },
	},

	--- Set to true to have more verbose logging
	debug = false,

	-- The path to the log file
	logPath = vim.fn.stdpath("log") .. "/spaceport.log",
	-- How many hours to preserve each log entry for
	logPreserveHours = 24,
})

require("nvim-web-devicons").setup({
	-- your personal icons can go here (to override)
	-- you can specify color or cterm_color instead of specifying both of them
	-- DevIcon will be appended to `name`
	override = {
		zsh = {
			icon = "",
			color = "#428850",
			cterm_color = "65",
			name = "Zsh",
		},
	},
	-- globally enable different highlight colors per icon (default to true)
	-- if set to false all icons will have the default icon's color
	color_icons = true,
	-- globally enable default icons (default to false)
	-- will get overriden by `get_icons` option
	default = true,
	-- globally enable "strict" selection of icons - icon will be looked up in
	-- different tables, first by filename, and if not found by extension; this
	-- prevents cases when file doesn't have any extension but still gets some icon
	-- because its name happened to match some extension (default to false)
	strict = true,
	-- set the light or dark variant manually, instead of relying on `background`
	-- (default to nil)
	variant = "light|dark",
	-- override blend value for all highlight groups :h highlight-blend.
	-- setting this value to `0` will make all icons opaque. in practice this means
	-- that icons width will not be affected by pumblend option (see issue #608)
	-- (default to nil)
	blend = 0,
	-- same as `override` but specifically for overrides by filename
	-- takes effect when `strict` is true
	override_by_filename = {
		[".gitignore"] = {
			icon = "",
			color = "#f1502f",
			name = "Gitignore",
		},
	},
	-- same as `override` but specifically for overrides by extension
	-- takes effect when `strict` is true
	override_by_extension = {
		["log"] = {
			icon = "",
			color = "#81e043",
			name = "Log",
		},
	},
	-- same as `override` but specifically for operating system
	-- takes effect when `strict` is true
	override_by_operating_system = {
		["apple"] = {
			icon = "",
			color = "#A2AAAD",
			cterm_color = "248",
			name = "Apple",
		},
	},
})

local opts = { noremap = true, silent = true }
-- Move to previous/next
map("n", "<A-,>", "<Cmd>BufferPrevious<CR>", opts)
map("n", "<A-.>", "<Cmd>BufferNext<CR>", opts)

-- Re-order to previous/next
map("n", "<A-<>", "<Cmd>BufferMovePrevious<CR>", opts)
map("n", "<A->>", "<Cmd>BufferMoveNext<CR>", opts)

-- Goto buffer in position...
map("n", "<A-1>", "<Cmd>BufferGoto 1<CR>", opts)
map("n", "<A-2>", "<Cmd>BufferGoto 2<CR>", opts)
map("n", "<A-3>", "<Cmd>BufferGoto 3<CR>", opts)
map("n", "<A-4>", "<Cmd>BufferGoto 4<CR>", opts)
map("n", "<A-5>", "<Cmd>BufferGoto 5<CR>", opts)
map("n", "<A-6>", "<Cmd>BufferGoto 6<CR>", opts)
map("n", "<A-7>", "<Cmd>BufferGoto 7<CR>", opts)
map("n", "<A-8>", "<Cmd>BufferGoto 8<CR>", opts)
map("n", "<A-9>", "<Cmd>BufferGoto 9<CR>", opts)
map("n", "<A-0>", "<Cmd>BufferLast<CR>", opts)

-- Pin/unpin buffer
map("n", "<A-p>", "<Cmd>BufferPin<CR>", opts)

-- Goto pinned/unpinned buffer
--                 :BufferGotoPinned
--                 :BufferGotoUnpinned

-- Close buffer
map("n", "<A-c>", "<Cmd>BufferClose<CR>", opts)

-- Wipeout buffer
--                 :BufferWipeout

-- Close commands
--                 :BufferCloseAllButCurrent
--                 :BufferCloseAllButPinned
--                 :BufferCloseAllButCurrentOrPinned
--                 :BufferCloseBuffersLeft
--                 :BufferCloseBuffersRight

-- Magic buffer-picking mode
map("n", "<C-p>", "<Cmd>BufferPick<CR>", opts)
map("n", "<C-s-p>", "<Cmd>BufferPickDelete<CR>", opts)

-- Sort automatically by...
map("n", "<Space>bb", "<Cmd>BufferOrderByBufferNumber<CR>", opts)
map("n", "<Space>bn", "<Cmd>BufferOrderByName<CR>", opts)
map("n", "<Space>bd", "<Cmd>BufferOrderByDirectory<CR>", opts)
map("n", "<Space>bl", "<Cmd>BufferOrderByLanguage<CR>", opts)
map("n", "<Space>bw", "<Cmd>BufferOrderByWindowNumber<CR>", opts)

require("visualconf.lualine")
require("visualconf.bufferline")
require("visualconf.cmp")
