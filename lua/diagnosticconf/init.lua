local M = {}

-- Warnings and errors, cursor line only.
local virtual_lines = {
	current_line = true,
	severity = { min = vim.diagnostic.severity.WARN },
}

local enabled = true

vim.diagnostic.config({
	virtual_lines = virtual_lines,
	underline = true,
	update_in_insert = true,
	signs = true,
})

function M.toggle_virtual_lines()
	enabled = not enabled
	vim.diagnostic.config({ virtual_lines = enabled and virtual_lines or false })
end

return M
