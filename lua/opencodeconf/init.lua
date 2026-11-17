local Terminal = require("toggleterm.terminal").Terminal

-- A bare `opencode` always starts a new conversation, which throws away the one
-- you were in when the TUI closed. The service already tracks the last session
-- per project, so ask it and reopen that one by id. `--continue` alone does the
-- same thing, but it paints an error banner in a project with no history yet.
local function resume_args()
	local output = vim.fn.systemlist({ "opencode", "session", "list", "--format", "json", "-n", "1" })
	if vim.v.shell_error ~= 0 then
		return {}
	end
	local ok, sessions = pcall(vim.json.decode, table.concat(output, "\n"))
	local id = ok and type(sessions) == "table" and sessions[1] and sessions[1].id
	if type(id) ~= "string" or not id:find("^ses") then
		return {}
	end
	return { "--session", id }
end

-- Resolved on every spawn, not once at startup, so a session created in the TUI
-- is the one that comes back the next time it opens.
local function cmd()
	local argv = { "opencode" }
	for _, arg in ipairs(resume_args()) do
		argv[#argv + 1] = vim.fn.shellescape(arg)
	end
	return table.concat(argv, " ")
end

-- The TUI is only a client. Sessions live in the background service, so closing
-- this window never interrupts one that is already running.
local tui = Terminal:new({
	cmd = cmd,
	direction = "vertical",
	hidden = true,
	close_on_exit = false,
	on_open = function(term)
		vim.keymap.set({ "n", "t" }, "<C-.>", function()
			term:close()
		end, { buffer = term.bufnr, desc = "Close OpenCode" })
		vim.cmd("startinsert")
	end,
})

-- toggleterm ignores `size` on the terminal itself, and a width passed on every
-- toggle would override one you resized by hand. Seed 50 columns once, then let
-- the persisted size take over.
local seeded = false
local function toggle_tui()
	if seeded then
		tui:toggle()
	else
		seeded = true
		tui:toggle(50)
	end
end

vim.g.opencode_opts = {
	server = {
		start = function()
			toggle_tui()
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
	toggle_tui()
end

return M
