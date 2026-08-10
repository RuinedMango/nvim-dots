vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions"
local auto_session = require("auto-session")
auto_session.setup({})

local function restore_or_oil()
	local cwd = vim.fn.getcwd()

	local encoded = cwd:gsub("%%", "%%25"):gsub("/", "%%2F"):gsub("%.", "%%2E")

	local session_file = vim.fn.stdpath("data") .. "/sessions/" .. encoded .. ".vim"

	if vim.fn.filereadable(session_file) == 1 then
		vim.cmd("AutoSession restore")
	else
		vim.cmd("Oil .")
	end
end

vim.api.nvim_create_user_command("RestoreOrOil", restore_or_oil, {})
