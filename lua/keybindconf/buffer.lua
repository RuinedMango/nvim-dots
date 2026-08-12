local map = Utils.map

-- Move to previous/next
map("n", "<A-,>", "<Cmd>BufferLineCyclePrev<CR>", "Previous buffer")
map("n", "<A-.>", "<Cmd>BufferLineCycleNext<CR>", "Next buffer")

-- Re-order to previous/next
map("n", "<A-<>", "<Cmd>BufferLineMovePrev<CR>", "Move buffer back")
map("n", "<A->>", "<Cmd>BufferLineMoveNext<CR>", "Move buffer forward")

-- Goto buffer in position...
for i = 1, 9 do
	map("n", "<A-" .. i .. ">", "<Cmd>BufferLineGoToBuffer " .. i .. "<CR>", "Go to buffer " .. i)
end
map("n", "<A-0>", "<Cmd>BufferLineGoToBuffer -1<CR>", "Go to last buffer")

-- Pin/unpin buffer
map("n", "<A-p>", "<Cmd>BufferLineTogglePin<CR>", "Pin buffer")

map("n", "<A-c>", "<Cmd>bdelete<CR>", "Delete buffer")

-- Magic buffer-picking mode
map("n", "<leader>bp", "<Cmd>BufferLinePick<CR>", "Pick buffer")
-- Sort automatically by...
map("n", "<leader>bt", "<Cmd>BufferLineSortByTabs<CR>", "Sort buffers by tab")
map("n", "<leader>bd", "<Cmd>BufferLineSortByDirectory<CR>", "Sort buffers by directory")
map("n", "<leader>bw", "<Cmd>BufferLineSortByExtension<CR>", "Sort buffers by extension")
