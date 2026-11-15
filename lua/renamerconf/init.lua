local mappings_utils = require("renamer.mappings.utils")

-- renamer.nvim still asks vim.lsp.buf_get_clients, which stopped reporting attached clients
-- after Neovim 0.11, so every rename bailed out with "no LSP client found".
require("renamer.utils").are_lsp_clients_running = function()
	return #vim.lsp.get_clients({ bufnr = 0 }) > 0
end

require("renamer").setup({
	title = "",
	padding = {
		top = 0,
		left = 0,
		bottom = 0,
		right = 0,
	},
	min_width = 15,
	max_width = 45,
	border = true,
	border_chars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
	show_refs = true,
	with_qf_list = true,
	with_popup = true,
	mappings = {
		["<c-i>"] = mappings_utils.set_cursor_to_start,
		["<c-a>"] = mappings_utils.set_cursor_to_end,
		["<c-e>"] = mappings_utils.set_cursor_to_word_end,
		["<c-b>"] = mappings_utils.set_cursor_to_word_start,
		["<c-c>"] = mappings_utils.clear_line,
		["<c-u>"] = mappings_utils.undo,
		["<c-r>"] = mappings_utils.redo,
	},
	handler = function()
		print("Renamed")
	end,
})
