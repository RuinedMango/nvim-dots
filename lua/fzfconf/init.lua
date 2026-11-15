local fzf = require("fzf-lua")

-- vim.ui.select is what code actions, mason prompts, and session pickers call.
fzf.register_ui_select()

return fzf
