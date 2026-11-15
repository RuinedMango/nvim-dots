local map = Utils.map

map("n", "<leader>ff", "<Cmd>FzfLua files<CR>", "Find files (<C-p>)")
map("n", "<leader>fg", "<Cmd>FzfLua grep_project<CR>", "Grep (fuzzy) (g/)")
map("n", "<leader>fG", "<Cmd>FzfLua live_grep<CR>", "Live grep (regex)")
map("n", "<leader>fb", "<Cmd>FzfLua buffers<CR>", "Find buffers (gb)")
map("n", "<leader>fr", "<Cmd>FzfLua oldfiles<CR>", "Recent files")
map("n", "<leader>fh", "<Cmd>FzfLua helptags<CR>", "Help")
map("n", "<leader>fc", "<Cmd>FzfLua commands<CR>", "Commands")
map("n", "<leader>fk", "<Cmd>FzfLua keymaps<CR>", "Keymaps")

-- The three you reach for most, without leaving home row or hitting the leader.
map("n", "<C-p>", "<Cmd>FzfLua files<CR>", "Find files")
map("n", "gb", "<Cmd>FzfLua buffers<CR>", "Find buffers")
map("n", "g/", "<Cmd>FzfLua grep_project<CR>", "Grep (fuzzy)")
