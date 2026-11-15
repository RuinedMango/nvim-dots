local Terminal = require("toggleterm.terminal").Terminal

-- The TUI is only a client. Sessions live in the background service, so closing
-- this window never interrupts one that is already running.
local tui = Terminal:new({
	cmd = "opencode",
	direction = "float",
	hidden = true,
	close_on_exit = false,
	float_opts = { border = "rounded" },
	on_open = function(term)
		vim.keymap.set({ "n", "t" }, "<C-.>", function()
			term:close()
		end, { buffer = term.bufnr, desc = "Close OpenCode" })
		vim.cmd("startinsert")
	end,
})

vim.g.opencode_opts = {
	server = {
		start = function()
			tui:toggle()
		end,
	},
}

-- Attach to a service that is already running so edits made in the TUI reload here,
-- and the statusline lights up, without opening anything at startup.
vim.api.nvim_create_autocmd("VimEnter", {
	once = true,
	callback = function()
		vim.defer_fn(function()
			local registration = require("opencode.server.discovery").registrations()[1]
			if not registration then
				return
			end
			require("opencode.server")
				.new(registration.url, { password = registration.password })
				:next(function(server)
					return server:connect()
				end)
				:catch(function() end) -- Stale registration for a service that has since stopped.
		end, 1000)
	end,
})

local M = {}

function M.toggle()
	tui:toggle()
end

return M
