local map = Utils.map

-- One chord, no second key: rename is common enough to fire on the group key.
map("i", "<F2>", "<Cmd>lua require('renamer').rename()<CR>", "Renamer rename")
map({ "n", "v" }, "<leader>r", "<Cmd>lua require('renamer').rename()<CR>", "Renamer rename")
