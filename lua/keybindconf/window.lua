local map = Utils.map

-- Splits are the one place a mouse still beats `<C-w>h`, so movement sits on
-- the usual Ctrl-hjkl keys. Ctrl-l keeps its redraw job when there is no window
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

-- Resizing belongs on the other hand. Alt is already the one chord modifier in
-- this config (bufferline, multicursor), so the same four letters grow and
-- shrink the current window without a prefix, and holding the key keeps going.
local function size(command)
	return function()
		if #vim.api.nvim_tabpage_list_wins(0) < 2 then
			return
		end
		vim.cmd(command)
	end
end

map("n", "<A-h>", size("vertical resize -4"), "Narrower")
map("n", "<A-l>", size("vertical resize +4"), "Wider")
map("n", "<A-j>", size("resize +3"), "Taller")
map("n", "<A-k>", size("resize -3"), "Shorter")
map("n", "<A-=>", size("wincmd ="), "Even out splits")
map("n", "<A-o>", function()
	vim.cmd("only")
end, "Keep only this window")
