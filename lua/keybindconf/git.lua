local map = Utils.map

map("n", "<leader>gg", "<Cmd>Git<CR>", "Git status")
map("n", "<leader>ga", "<Cmd>Git add .<CR>", "Git add .")
map("n", "<leader>gc", "<Cmd>Git commit<CR>", "Git commit")
map("n", "<leader>gP", "<Cmd>Git push<CR>", "Git push")
map("n", "<leader>gF", "<Cmd>Git fetch<CR>", "Git fetch")
map("n", "<leader>gb", "<Cmd>Gitsigns toggle_current_line_blame<CR>", "Show git blame")
