local notify = require("notify")

notify.setup({
	stages = "fade_in_slide_out",
	timeout = 2500,
	max_width = 60,
	merge = true,
	render = "compact",
})

vim.notify = notify

-- Servers fire many short progress rounds. Only ones that actually took time are worth a toast.
local progress = vim.lsp.handlers["$/progress"]
if type(progress) == "function" then
	local started = {}
	local seen = {}

	local function key(params)
		return params and tostring(params.token) or "?"
	end

	-- Validation and publish rounds fire on every keystroke in jdtls, so they never toast.
	local noise = { "validate", "publish", "diagnostic" }
	local function noisy(text)
		if not text or text == "" then
			return false
		end
		local lowered = text:lower()
		for _, word in ipairs(noise) do
			if lowered:find(word, 1, true) then
				return true
			end
		end
		return false
	end

	vim.lsp.handlers["$/progress"] = function(err, params, ctx)
		progress(err, params, ctx)
		local value = params and params.value
		if not value then
			return
		end

		local token = key(params)
		if value.kind == "begin" then
			started[token] = vim.uv.now()
			return
		end
		if value.kind ~= "end" then
			return
		end

		local elapsed = vim.uv.now() - (started[token] or 0)
		started[token] = nil
		local message = value.message
		if elapsed < 3000 or not message or message == "" or seen[message] or noisy(message) or noisy(value.title) then
			return
		end

		seen[message] = true
		vim.notify(message, vim.log.levels.INFO, { title = "LSP" })
	end
end

return notify
