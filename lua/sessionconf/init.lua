vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions"
local auto_session = require("auto-session")
-- Keep the dashboard out of sessions; it collides on restore.
auto_session.setup({
	bypass_save_filetypes = { "spaceport" },
})

local function restore_or_oil()
	if not auto_session.restore_session(nil, { show_message = false }) then
		vim.cmd("Oil .")
	end
end

vim.api.nvim_create_user_command("RestoreOrOil", restore_or_oil, {})
