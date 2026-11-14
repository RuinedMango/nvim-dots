vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions"
local auto_session = require("auto-session")
auto_session.setup({
	-- Do not save a session when the only visible window is the spaceport
	-- dashboard. Otherwise the dashboard buffer ends up in the session and
	-- collides with spaceport's own buffer on the next launch (E95).
	bypass_save_filetypes = { "spaceport" },
})

-- Restore the session for the current directory, or open Oil when there is
-- nothing to restore. auto-session resolves the session file itself, so this
-- stays correct for paths it percent-encodes differently (spaces, plus signs)
-- and for legacy session names.
local function restore_or_oil()
	if not auto_session.restore_session(nil, { show_message = false }) then
		vim.cmd("Oil .")
	end
end

vim.api.nvim_create_user_command("RestoreOrOil", restore_or_oil, {})
