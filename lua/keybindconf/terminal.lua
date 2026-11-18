local map = Utils.map

map("n", "<leader>Tt", "<Cmd>ToggleTerm<CR>", "Toggle terminal")
map("n", "<leader>Tf", "<Cmd>ToggleTerm direction=float<CR>", "Floating terminal")

-- Ctrl-\ Ctrl-n is two awkward chords, and plain Esc has to stay free because
-- the programs in here need it (fzf cancels with it, the OpenCode TUI closes
-- dialogs with it). One Alt chord leaves terminal mode and keeps Esc honest.
map("t", "<A-x>", [[<C-\><C-n>]], "Leave terminal mode")

-- Scrolling cannot happen from terminal mode: Neovim refuses `:normal` there
-- ("Can't re-enter normal mode from terminal mode"), and every trip back into
-- terminal mode snaps the view to the live cursor. So these leave terminal mode
-- on the first press and stay in it, and Alt-x comes back. Once out, plain
-- motions, search and yank all work on the scrollback as well. The four keys
-- sit on one row: j and k a line, h and l half a page.
local scrollback = {
	{ "<A-k>", "<C-y>", "Scroll up a line" },
	{ "<A-j>", "<C-e>", "Scroll down a line" },
	{ "<A-h>", "<C-u>", "Scroll up half a page" },
	{ "<A-l>", "<C-d>", "Scroll down half a page" },
	{ "<A-g>", "gg", "Scroll to the start" },
	{ "<A-G>", "G", "Scroll to the end" },
}

for _, entry in ipairs(scrollback) do
	map("t", entry[1], [[<C-\><C-n>]] .. entry[2], entry[3])
end

-- Scrolling takes Alt-hjkl in here, so resizing moves up to the shifted row.
-- Lowercase reads the scrollback, uppercase moves the border, and the steps
-- match the window bindings in keybindconf.window.
local function resized(command)
	return function()
		if #vim.api.nvim_tabpage_list_wins(0) < 2 then
			return
		end
		vim.cmd(command)
	end
end

local resizes = {
	{ "<A-H>", resized("vertical resize -4"), "Narrower" },
	{ "<A-L>", resized("vertical resize +4"), "Wider" },
	{ "<A-J>", resized("resize +3"), "Taller" },
	{ "<A-K>", resized("resize -3"), "Shorter" },
	{ "<A-=>", resized("wincmd ="), "Even out splits" },
}

for _, entry in ipairs(resizes) do
	map("t", entry[1], entry[2], entry[3])
end

-- Buffer local, so the scroll and resize keys keep working after Alt-x leaves
-- terminal mode.
vim.api.nvim_create_autocmd("TermOpen", {
	callback = function(event)
		for _, entry in ipairs(scrollback) do
			map("n", entry[1], entry[2], entry[3], { buffer = event.buf })
		end
		for _, entry in ipairs(resizes) do
			map("n", entry[1], entry[2], entry[3], { buffer = event.buf })
		end
		map("n", "<A-x>", "<Cmd>startinsert<CR>", "Resume the terminal", { buffer = event.buf })
	end,
})
