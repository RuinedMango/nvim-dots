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

-- Buffer local, because the same Alt keys resize ordinary windows and a
-- terminal split has less use for that than for its own output.
vim.api.nvim_create_autocmd("TermOpen", {
	callback = function(event)
		for _, entry in ipairs(scrollback) do
			map("n", entry[1], entry[2], entry[3], { buffer = event.buf })
		end
		map("n", "<A-x>", "<Cmd>startinsert<CR>", "Resume the terminal", { buffer = event.buf })
	end,
})
