local map = Utils.map
local cairn = require("cairn")

map("n", "<leader>ca", function()
	cairn.add_mark()
end, "Cairn add mark")
map("n", "<leader>cr", function()
	cairn.remove_current()
end, "Cairn remove mark")
map("n", "<leader>co", function()
	cairn.open_picker()
end, "Open cairn")
