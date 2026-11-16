local map = Utils.map

-- Marks and cursors share one group: both are "put a marker somewhere and act on
-- all the markers later".
map("n", "<A-m>", "<Cmd>MCunderCursor<CR>", "MultiCursor start")
map("n", "<leader>ms", "<Cmd>MCunderCursor<CR>", "MultiCursor start")
map("n", "<leader>mx", "<Cmd>MCclear<CR>", "MultiCursor clear")
