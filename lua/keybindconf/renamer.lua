local map = Utils.map

map("i", "<F2>", "<Cmd>lua require('renamer').rename()<CR>", "Renamer rename")
map("n", "<leader>rr", "<Cmd>lua require('renamer').rename()<CR>", "Renamer rename")
map("v", "<leader>rr", "<Cmd>lua require('renamer').rename()<CR>", "Renamer rename")
