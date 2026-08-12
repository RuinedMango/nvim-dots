local vim = vim
local api = vim.api

Utils = {}
-------- This function is taken from https://github.com/norcalli/nvim_utils
function Utils.create_augroups(definitions)
	for group_name, definition in pairs(definitions) do
		local augroup = api.nvim_create_augroup(group_name, { clear = true })

		for _, def in ipairs(definition) do
			local events = def[1]
			local pattern = def[2]
			local action = def[3]
			local opts = def[4] or {}

			if type(action) == "function" then
				api.nvim_create_autocmd(
					vim.split(events, ","),
					vim.tbl_extend("force", {
						group = augroup,
						pattern = pattern,
						callback = function(ev)
							action(ev)
						end,
					}, opts)
				)
			else
				api.nvim_create_autocmd(
					vim.split(events, ","),
					vim.tbl_extend("force", {
						group = augroup,
						pattern = pattern,
						command = action,
					}, opts)
				)
			end
		end
	end
end

function Utils.map(mode, lhs, rhs, desc, opts)
	opts = opts or {}
	opts.desc = desc
	opts.silent = opts.silent ~= false

	vim.keymap.set(mode, lhs, rhs, opts)
end
