local map = Utils.map

-- s is the everyday leap, but some filetypes and plugins take it for themselves.
-- Alt-s is free in every buffer and under a thumb from either grip, so it is the one
-- chord that always works. Alt-s is also the insert mode version: leap runs, then
-- insert resumes at wherever you landed.
map({ "n", "x", "o" }, "s", "<Plug>(leap)", "Leap")
map({ "n", "x", "o" }, "<A-s>", "<Plug>(leap)", "Leap from anywhere")
map("n", "S", "<Plug>(leap-from-window)", "Leap across windows")
map("i", "<A-s>", function()
	vim.cmd("stopinsert")
	pcall(require("leap").leap, {})
	-- A plain startinsert here is swallowed by the insert mode mapping, so it has to
	-- wait for the mapping to finish.
	vim.schedule(function()
		vim.cmd("startinsert")
	end)
end, "Leap and keep inserting")

map({ "n", "o" }, "gs", "<Plug>(leap-visit)", "Visit: act there, come back")
map({ "n", "o" }, "gS", "<Plug>(leap-visit-linewise)", "Visit linewise")
map({ "x", "o" }, "ar", "<Plug>(leap-visit-text-object)", "Remote text object")
map({ "x", "o" }, "ir", "<Plug>(leap-visit-inner-text-object)", "Remote inner text object")
map({ "o" }, "rr", "<Plug>(leap-visit-line)", "Remote line")

vim.api.nvim_create_autocmd("User", {
	pattern = "VisitDone",
	group = vim.api.nvim_create_augroup("VisitorMode", {}),
	callback = function(event)
		if vim.v.operator == "y" and event.data.register == '"' then
			vim.cmd("normal! p")
		end
	end,
})

vim.keymap.set({ "x", "o" }, "an", function()
	require("leap.treesitter").select({
		opts = require("leap.user").with_traversal_keys("n", "N"),
	})
end)
