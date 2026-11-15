-- Inline AI completion through Minuet, using the OpenCode Go subscription the
-- CLI already stores. Nothing new to sign up for.
local cached_token
local cached_at

local function console_token()
	if cached_token and (vim.uv.now() - cached_at) < 600000 then
		return cached_token
	end

	local output = vim.fn.system({ "opencode", "auth", "export" })
	if vim.v.shell_error ~= 0 then
		return nil
	end

	local ok, credentials = pcall(vim.json.decode, output)
	if not ok or type(credentials) ~= "table" then
		return nil
	end

	for _, credential in ipairs(credentials) do
		local access = credential.value and credential.value.access
		if credential.active and type(access) == "string" and access ~= "" then
			cached_token, cached_at = access, vim.uv.now()
			return cached_token
		end
	end
end

local function token()
	return vim.env.OPENCODE_GO_API_KEY or console_token()
end

-- Go wants a stable session id per conversation, and it feeds prompt caching.
local session = vim.fn.sha256(tostring(vim.fn.getpid()) .. vim.uv.hrtime()):sub(1, 32)

-- No credential check here: it costs a shell call on every launch, and the
-- predicate below already refuses requests without a token.
local warned = false

require("minuet").setup({
	provider = "openai_compatible",
	request_timeout = 2.5,
	throttle = 1200,
	debounce = 500,
	context_window = 12000,
	enable_predicates = {
		function()
			local found = token() ~= nil
			if not found and not warned then
				warned = true
				vim.notify("Minuet: no OpenCode Go credential found", vim.log.levels.WARN)
			end
			return found
		end,
	},
	provider_options = {
		openai_compatible = {
			-- The function is only called when a completion actually fires, so startup
			-- never waits on the auth lookup.
			api_key = function()
				return token() or "missing"
			end,
			end_point = "https://opencode.ai/inference/go/openai/v1/chat/completions",
			model = "deepseek-v4.1-flash",
			name = "OpenCode Go",
			stream = true,
			optional = {
				max_tokens = 128,
				top_p = 0.9,
				thinking = { type = "disabled" },
			},
			transform = {
				function(data)
					data.headers["x-opencode-session"] = session
					data.headers["User-Agent"] = "neovim-minuet/1.0"
					return data
				end,
			},
		},
	},
	-- Blink is the only frontend now, so no virtual text and no second set of
	-- accept keys. Suggestions land in the normal completion menu.
	virtualtext = {
		auto_trigger_ft = {},
	},
})
