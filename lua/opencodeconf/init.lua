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

-- The TUI paints its own transcript. Neovim's scrollback only holds its screen
-- updates, so scrolling there shows a pile of escape codes instead of the
-- conversation. The TUI's Ctrl+Alt keys only parse as a base letter plus
-- modifier 7; Neovim encodes <C-A-y> with the control codepoint, which the TUI
-- ignores, so the bytes go straight to the job.
local tui_scroll = {
	{ "<A-k>", "\27[121;7u", "Scroll the transcript up a line" },
	{ "<A-j>", "\27[101;7u", "Scroll the transcript down a line" },
	{ "<A-h>", "\27[117;7u", "Scroll the transcript up half a page" },
	{ "<A-l>", "\27[100;7u", "Scroll the transcript down half a page" },
	{ "<A-g>", string.rep("\27[5~", 25), "Jump to the first message" },
	{ "<A-G>", "\27[F", "Jump to the last message" },
}

local function tui_send(buf, bytes)
	local job = vim.b[buf].terminal_job_id
	if job and job > 0 then
		vim.api.nvim_chan_send(job, bytes)
	end
end

-- Give a TUI buffer its own scroll keys and put the cursor back in terminal
-- mode. The defer lets the window switch finish, or startinsert is dropped and
-- the buffer stays in terminal-normal.
local function prime_tui(buf)
	for _, scroll in ipairs(tui_scroll) do
		vim.keymap.set({ "n", "t" }, scroll[1], function()
			tui_send(buf, scroll[2])
		end, { buffer = buf, desc = scroll[3] })
	end
	vim.schedule(function()
		if vim.api.nvim_get_current_buf() == buf then
			vim.cmd("startinsert")
		end
	end)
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
		prime_tui(term.bufnr)
	end,
})

-- The panel is usually the window you were typing in when you quit. A plain :q
-- there closes only the panel, so turn it into a full quit. This is global and
-- checks the buffer when the abbreviation runs, so a restored panel still gets
-- it even if prime_tui never ran for that buffer.
vim.cmd(
	[[cnoreabbrev <expr> q getcmdtype() ==# ':' && getcmdline() ==# 'q' && &buftype ==# 'terminal' && expand('%') =~# 'opencode' ? 'qa' : 'q']]
)

local function is_tui(buf)
	return vim.bo[buf].buftype == "terminal" and vim.api.nvim_buf_get_name(buf):find("opencode", 1, true) ~= nil
end

-- auto-session restores this terminal straight from the last session, which
-- skips on_open. Prime every restored TUI buffer, not just the current one, or
-- it sits in terminal-normal and the scroll keys move its cursor instead of the
-- transcript.
vim.api.nvim_create_autocmd({ "TermOpen", "SessionLoadPost" }, {
	callback = function(event)
		if event.event == "TermOpen" then
			if is_tui(event.buf) then
				prime_tui(event.buf)
			end
			return
		end
		for _, buf in ipairs(vim.api.nvim_list_bufs()) do
			if vim.api.nvim_buf_is_loaded(buf) and is_tui(buf) then
				prime_tui(buf)
			end
		end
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
