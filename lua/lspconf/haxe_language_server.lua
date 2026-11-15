local function find_hxml(dir)
	local found = {}

	local ok, entries = pcall(vim.fs.dir, dir)
	if ok then
		for name, kind in entries do
			if kind == "file" and name:match("%.hxml$") then
				found[#found + 1] = vim.fs.joinpath(dir, name)
			end
		end
	end

	if #found == 0 then
		return vim.fs.find(function(name)
			return name:match("%.hxml$") ~= nil
		end, { path = dir, type = "file", limit = 1 })[1]
	end

	table.sort(found)
	return found[1]
end

local config = {
	cmd = { "haxe-language-server" },
	filetypes = { "haxe" },

	root_dir = function(bufnr, on_dir)
		local file = vim.api.nvim_buf_get_name(bufnr)
		local start = vim.fs.dirname(file)
		if not start or start == "" then
			start = vim.uv.cwd()
		end

		local hxml = vim.fs.find(function(name)
			return name:match("%.hxml$") ~= nil
		end, { path = start, upward = true, type = "file" })[1]

		local root = hxml and vim.fs.dirname(hxml)
			or vim.fs.root(bufnr, { "haxelib.json", "project.xml", ".git" })
			or start

		on_dir(root)
	end,

	settings = {
		haxe = {
			executable = "haxe",
			inlayHints = {
				variableTypes = true,
				parameterNames = true,
				parameterTypes = true,
				functionReturnTypes = true,
				conditionals = true,
			},
		},
	},

	-- Params are built before this runs, so set init options here.
	before_init = function(params, config)
		local init_options = params.initializationOptions or {}
		if init_options.displayArguments then
			return
		end
		if not config.root_dir then
			return
		end

		local hxml = find_hxml(config.root_dir)
		if not hxml then
			vim.notify("haxe-language-server: no .hxml build file found in " .. config.root_dir, vim.log.levels.WARN)
			return
		end

		init_options.displayArguments = { hxml }
		params.initializationOptions = init_options
	end,
}

vim.lsp.config("haxe_language_server", config)

return config
