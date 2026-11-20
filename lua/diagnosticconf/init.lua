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

-- The wrapped lines are computed when diagnostics are shown, so a window
-- resize leaves them at the old width until the next diagnostic update. Show
-- them again once the layout settles.
local pending = false

local function refresh()
	if pending then
		return
	end
	pending = true
	vim.defer_fn(function()
		pending = false
		local seen = {}
		for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
			if vim.api.nvim_win_is_valid(win) then
				local buf = vim.api.nvim_win_get_buf(win)
				if not seen[buf] and #vim.diagnostic.get(buf) > 0 then
					seen[buf] = true
					vim.api.nvim_win_call(win, function()
						vim.diagnostic.show(nil, buf)
					end)
				end
			end
		end
	end, 50)
end

vim.api.nvim_create_autocmd({ "WinResized", "VimResized", "SessionLoadPost" }, {
	callback = refresh,
})

return M
