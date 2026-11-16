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

-- Resizing used to be `<C-w>` plus a shifted key. Alt sits under either thumb, so the
-- whole resize set now lives on Alt-hjkl and pushes the edge in the direction pressed.
local function resize(axis, delta)
	return function()
		if #vim.api.nvim_tabpage_list_wins(0) < 2 then
			return
		end
		local cmd = axis == "width" and "vertical resize " or "resize "
		vim.cmd(cmd .. (delta > 0 and "+" or "-") .. math.abs(delta))
	end
end

map("n", "<A-h>", resize("width", -2), "Narrower")
map("n", "<A-l>", resize("width", 2), "Wider")
map("n", "<A-j>", resize("height", 2), "Taller")
map("n", "<A-k>", resize("height", -2), "Shorter")
