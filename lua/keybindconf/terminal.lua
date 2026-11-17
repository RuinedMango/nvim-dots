local map = Utils.map

map("n", "<leader>Tt", "<Cmd>ToggleTerm<CR>", "Toggle terminal")
map("n", "<leader>Tf", "<Cmd>ToggleTerm direction=float<CR>", "Floating terminal")

-- Ctrl-\ Ctrl-n is two awkward chords, and plain Esc has to stay free because
-- the programs in here need it (fzf cancels with it, the OpenCode TUI closes
-- dialogs with it). One Alt chord leaves terminal mode and keeps Esc honest.
map("t", "<A-x>", [[<C-\><C-n>]], "Leave terminal mode")
