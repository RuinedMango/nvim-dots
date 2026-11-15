local map = Utils.map

local function ask(default)
	return function()
		require("opencode").ask(default)
	end
end

local function toggle()
	require("opencodeconf").toggle()
end

map({ "n", "x" }, "<leader>aa", ask("@this: "), "Ask OpenCode")
map({ "n", "x" }, "<leader>as", function()
	require("opencode").select()
end, "OpenCode prompts and commands")
map({ "n", "x" }, "<leader>ad", ask("@diagnostics: "), "Explain diagnostics")
map({ "n", "x" }, "<leader>aq", ask("@quickfix: "), "Ask about quickfix")
map("n", "<leader>at", toggle, "Toggle OpenCode (<C-.>)")
map("n", "<C-.>", toggle, "Toggle OpenCode")
map("n", "<leader>am", "<Cmd>Minuet virtualtext toggle<CR>", "Toggle AI completion (<A-a> accept)")

-- Sending a range as an operator keeps dot repeat working, unlike a visual map.
map({ "n", "x" }, "go", function()
	return require("opencode").operator("@this")
end, "Send range to OpenCode", { expr = true })
map("n", "goo", function()
	return require("opencode").operator("@this") .. "_"
end, "Send line to OpenCode", { expr = true })
