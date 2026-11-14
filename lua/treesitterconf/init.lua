-- nvim-treesitter has no Haxe parser in its registry, so register the
-- community grammar manually. The `User TSUpdate` autocmd is required: this
-- is when nvim-treesitter reloads its parser table and reads custom entries.
--
-- https://github.com/tong/tree-sitter-haxe
vim.api.nvim_create_autocmd("User", {
	pattern = "TSUpdate",
	callback = function()
		require("nvim-treesitter.parsers").haxe = {
			install_info = {
				url = "https://github.com/tong/tree-sitter-haxe",
				branch = "main",
				queries = "queries",
			},
		}
	end,
})

-- Treesitter text objects. These only work in buffers with a parser, and the
-- `]m`/`[m` moves deliberately shadow the native method motions: on a parsed
-- buffer they jump between functions instead of Java members.
require("nvim-treesitter-textobjects").setup({
	select = { lookahead = true },
	move = { set_jumps = true },
})

local function select_textobject(capture)
	return function()
		require("nvim-treesitter-textobjects.select").select_textobject(capture, "textobjects")
	end
end

Utils.map({ "x", "o" }, "af", select_textobject("@function.outer"), "Select function")
Utils.map({ "x", "o" }, "if", select_textobject("@function.inner"), "Select inside function")
Utils.map({ "x", "o" }, "ac", select_textobject("@class.outer"), "Select class")
Utils.map({ "x", "o" }, "ic", select_textobject("@class.inner"), "Select inside class")

local move = require("nvim-treesitter-textobjects.move")

Utils.map({ "n", "x", "o" }, "]m", function()
	move.goto_next_start("@function.outer", "textobjects")
end, "Next function")
Utils.map({ "n", "x", "o" }, "[m", function()
	move.goto_previous_start("@function.outer", "textobjects")
end, "Previous function")
Utils.map({ "n", "x", "o" }, "]M", function()
	move.goto_next_end("@function.outer", "textobjects")
end, "End of next function")
Utils.map({ "n", "x", "o" }, "[M", function()
	move.goto_previous_end("@function.outer", "textobjects")
end, "End of previous function")
