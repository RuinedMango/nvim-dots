require("nvim-dap-virtual-text").setup({
	enabled = true,
	enabled_commands = true,
	highlight_changed_variables = true,
	highlight_new_as_changed = false,
	show_stop_reason = true,
	commented = false,
	only_first_definition = true,
	all_references = false,
	clear_on_continue = false,
	display_callback = function(variable, _, _, _, options)
		if options.virt_text_pos == "inline" then
			return " = " .. variable.value:gsub("%s+", " ")
		else
			return variable.name .. " = " .. variable.value:gsub("%s+", " ")
		end
	end,
	virt_text_pos = vim.fn.has("nvim-0.10") == 1 and "inline" or "eol",

	all_frames = false,
	virt_lines = false,
	virt_text_win_col = nil,
})

-- Stepping would fire a toast on every move, so only real stops get announced.
local quiet_reasons = { step = true, next = true, finish = true, entry = true }
local exit_code

local dap = require("dap")

dap.listeners.after.event_exited["notify"] = function(_, body)
	exit_code = body and body.exitCode
end

dap.listeners.after.event_stopped["notify"] = function(_, body)
	local reason = body and body.reason or "stopped"
	if quiet_reasons[reason] then
		return
	end
	vim.schedule(function()
		local name = vim.api.nvim_buf_get_name(0)
		local where = name == "" and "?" or vim.fn.fnamemodify(name, ":t")
		vim.notify(
			string.format("Stopped (%s) at %s:%d", reason, where, vim.api.nvim_win_get_cursor(0)[1]),
			vim.log.levels.INFO
		)
	end)
end

dap.listeners.after.event_terminated["notify"] = function()
	local suffix = exit_code and exit_code ~= 0 and string.format(" (exit %d)", exit_code) or ""
	exit_code = nil
	vim.notify("Debug session ended" .. suffix, vim.log.levels.INFO)
end
