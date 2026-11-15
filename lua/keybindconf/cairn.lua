local map = Utils.map
local cairn = require("cairn")

map("n", "<leader>ha", function()
	cairn.add_mark()
end, "Cairn add mark")
map("n", "<leader>hr", function()
	cairn.remove_current()
end, "Cairn remove mark")
map("n", "<leader>ho", function()
	cairn.open_picker()
end, "Open cairn")
