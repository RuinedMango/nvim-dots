local notify = require("notify")

notify.setup({
	stages = "fade_in_slide_out",
	timeout = 2500,
	max_width = 60,
	merge = true,
	render = "compact",
})

vim.notify = notify

-- Progress itself lives in the statusline. Only the closing message is worth a toast.
local progress = vim.lsp.handlers["$/progress"]
if type(progress) == "function" then
	vim.lsp.handlers["$/progress"] = function(err, params, ctx)
		progress(err, params, ctx)
		local value = params and params.value
		if value and value.kind == "end" and value.message and value.message ~= "" then
			vim.notify(value.message, vim.log.levels.INFO, { title = "LSP" })
		end
	end
end

return notify
