local M = {}

-- Virtual lines do not wrap, so a long message runs under a terminal split on
-- the right. Break it at the width of the windows showing the buffer instead.
local function wrap(text, width)
	local lines = {}
	for line in (text .. "\n"):gmatch("(.-)\n") do
		local rest = line
		while vim.fn.strdisplaywidth(rest) > width do
			local chunk = vim.fn.strcharpart(rest, 0, width)
			local space = chunk:match("^.*()%s")
			if space and space > width * 0.6 then
				chunk = chunk:sub(1, space - 1)
			end
			table.insert(lines, chunk)
			rest = vim.fn.strcharpart(rest, vim.fn.strchars(chunk)):gsub("^%s+", "")
		end
		table.insert(lines, rest)
	end
	return table.concat(lines, "\n")
end

local function wrapped_message(diagnostic)
	local width = vim.o.columns - 10
	for _, win in ipairs(vim.fn.win_findbuf(diagnostic.bufnr)) do
		local info = vim.fn.getwininfo(win)[1]
		local avail = vim.api.nvim_win_get_width(win) - (info and info.textoff or 0) - 8
		width = math.min(width, avail)
	end
	local text = diagnostic.code and (diagnostic.code .. ": " .. diagnostic.message) or diagnostic.message
	return wrap(text, math.max(20, width))
end

-- Warnings and errors, cursor line only.
local virtual_lines = {
	current_line = true,
	severity = { min = vim.diagnostic.severity.WARN },
	format = wrapped_message,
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
