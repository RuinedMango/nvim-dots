local map = Utils.map

map("n", "<leader>ff", "<Cmd>FzfLua files<CR>", "Find files")
map("n", "<leader>fg", "<Cmd>FzfLua live_grep<CR>", "Live grep")
map("n", "<leader>fb", "<Cmd>FzfLua buffers<CR>", "Find buffers")
map("n", "<leader>fr", "<Cmd>FzfLua oldfiles<CR>", "Recent files")
map("n", "<leader>fh", "<Cmd>FzfLua helptags<CR>", "Help")
map("n", "<leader>fc", "<Cmd>FzfLua commands<CR>", "Commands")
map("n", "<leader>fk", "<Cmd>FzfLua keymaps<CR>", "Keymaps")
