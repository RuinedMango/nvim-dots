-- nvim-lspconfig no longer ships a config for haxe_language_server, so
-- mason-lspconfig's automatic_enable has nothing to launch. Provide it here
-- via the Nvim 0.11+ vim.lsp.config format.

---Find the Haxe build file (.hxml) that the language server should use.
---Checks the given directory first, then falls back to a recursive search.
---@param dir string
---@return string|nil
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

---@type vim.lsp.Config
local config = {
	cmd = { "haxe-language-server" },
	filetypes = { "haxe" },

	---@param bufnr integer
	---@param on_dir fun(root_dir?: string)
	root_dir = function(bufnr, on_dir)
		local file = vim.api.nvim_buf_get_name(bufnr)
		local start = vim.fs.dirname(file)
		if not start or start == "" then
			start = vim.uv.cwd()
		end

		-- Prefer the directory holding the closest build file; otherwise fall
		-- back to the usual project markers.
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
		},
	},

	-- vshaxe needs the hxml to know what to build/analyze. Neovim builds
	-- initializationOptions from config.init_options *before* calling
	-- before_init, so the params table must be modified here (mutating
	-- config.init_options would be too late).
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
