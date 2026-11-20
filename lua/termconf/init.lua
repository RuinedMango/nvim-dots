require("toggleterm").setup()

-- A floating terminal renders above every normal window, so it covers whatever
-- sits under it, diagnostic virtual lines included. Close it when it loses
-- focus; the job keeps running and the next toggle brings the same terminal
-- back. Split terminals are left alone.
local closing = {}

vim.api.nvim_create_autocmd("WinLeave", {
	callback = function()
		local win = vim.api.nvim_get_current_win()
		if vim.api.nvim_win_get_config(win).relative == "" then
			return
		end
		local buf = vim.api.nvim_win_get_buf(win)
		if vim.bo[buf].filetype ~= "toggleterm" or closing[win] then
			return
		end
		-- The OpenCode panel is long lived, not a scratch float. Leave it alone.
		if vim.api.nvim_buf_get_name(buf):find("opencode", 1, true) then
			return
		end
		closing[win] = true
		local _, term = require("toggleterm.terminal").identify(vim.api.nvim_buf_get_name(buf))
		vim.schedule(function()
			closing[win] = nil
			if term and term:is_open() then
				term:close()
			elseif vim.api.nvim_win_is_valid(win) then
				vim.api.nvim_win_close(win, true)
			end
		end)
	end,
})
