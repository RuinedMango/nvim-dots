local map = Utils.map

-- Splits are the one place a mouse still beats `<C-w>h`, so put them on the
-- usual Ctrl-hjkl keys. Ctrl-l keeps its redraw job when there is no window
-- to the right.
local function go(dir)
	local before = vim.fn.winnr()
	vim.cmd("wincmd " .. dir)
	return vim.fn.winnr() ~= before
end

map("n", "<C-h>", function()
	go("h")
end, "Window left")
map("n", "<C-j>", function()
	go("j")
end, "Window down")
map("n", "<C-k>", function()
	go("k")
end, "Window up")
map("n", "<C-l>", function()
	if not go("l") then
		vim.cmd("nohlsearch | diffupdate | redraw")
	end
end, "Window right")
