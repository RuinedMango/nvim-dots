local map = Utils.map
local cairn = require("cairn")

map("n", "<leader>ma", function()
	cairn.add_mark()
end, "Add mark")
map("n", "<leader>mr", function()
	cairn.remove_current()
end, "Remove mark")
map("n", "<leader>mo", function()
	cairn.open_picker()
end, "Open marks")
