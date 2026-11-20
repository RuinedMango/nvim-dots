vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions"
local auto_session = require("auto-session")
-- Keep the dashboard out of sessions; it collides on restore.
auto_session.setup({
	bypass_save_filetypes = { "spaceport" },
	args_allow_files_auto_save = true,
})

-- auto-session saves on VimLeavePre, after :q has already closed the window, so
-- the saved layout loses the window you just quit. Save on QuitPre instead,
-- while the window is still there, and skip the final save when only the
-- OpenCode panel is left so the last real layout survives.
local function tui_only()
	local wins = vim.api.nvim_tabpage_list_wins(0)
	if #wins ~= 1 then
		return false
	end
	local buf = vim.api.nvim_win_get_buf(wins[1])
	return vim.bo[buf].filetype == "toggleterm" and vim.api.nvim_buf_get_name(buf):find("opencode", 1, true) ~= nil
end

vim.api.nvim_clear_autocmds({ group = "auto_session_group", event = "VimLeavePre" })
vim.api.nvim_create_autocmd("QuitPre", {
	callback = function()
		require("auto-session").auto_save_session()
	end,
})
vim.api.nvim_create_autocmd("VimLeavePre", {
	callback = function()
		if not tui_only() then
			require("auto-session").auto_save_session()
		end
	end,
})

local function restore_or_oil()
	if not auto_session.restore_session(nil, { show_message = false }) then
		vim.cmd("Oil .")
	end
end

vim.api.nvim_create_user_command("RestoreOrOil", restore_or_oil, {})
