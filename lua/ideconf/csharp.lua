local M = {}

local markers = { "*.sln", "*.csproj", "*.fsproj", "global.json", "Directory.Build.props" }
local maps = {
	"<leader>co",
	"<leader>cf",
	"<leader>cd",
	"<leader>cD",
	"<leader>cn",
	"<leader>ct",
	"<leader>ca",
	"<leader>cs",
	"<leader>cw",
	"<leader>cb",
	"<leader>cr",
	"<leader>cc",
	"<leader>ci",
}

local function root_of(bufnr)
	return vim.fs.root(bufnr, markers) or vim.fn.getcwd()
end

local function pick_dll(root)
	local found = vim.fs.find(function(name)
		return name:match("%.dll$") ~= nil
			and not name:match("^System%.")
			and not name:match("^Microsoft%.")
			and not name:match("^xunit%.")
			and not name:match("^testhost%.")
	end, { path = vim.fs.joinpath(root, "bin"), type = "file", limit = math.huge })
	table.sort(found)
	local base = vim.fs.basename(root)
	for _, path in ipairs(found) do
		if vim.fs.basename(path) == base .. ".dll" then
			return path
		end
	end
	return found[#found]
end

local function overseer_task(name, cmd, cwd)
	require("overseer")
		.new_task({
			name = name,
			strategy = "jobstart",
			cmd = cmd,
			cwd = cwd,
			components = { "default" },
		})
		:start()
end

local function organize_usings(bufnr)
	local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
	local first, last
	for i, line in ipairs(lines) do
		if line:match("^using [%w_%.]+;") or line:match("^using static ") or line:match("^using [%w_%.]+ = ") then
			first = first or i
			last = i
		elseif first then
			break
		end
	end
	if not first then
		return
	end
	local block, seen = {}, {}
	for i = first, last do
		local line = lines[i]
		if not seen[line] then
			seen[line] = true
			block[#block + 1] = line
		end
	end
	table.sort(block)
	vim.api.nvim_buf_set_lines(bufnr, first - 1, last, false, block)
end

local function setup_maps(bufnr)
	local map = Utils.map
	local opts = { buffer = bufnr }
	local root = root_of(bufnr)

	map("n", "<leader>cn", function()
		require("neotest").run.run()
	end, "Nearest test", opts)
	map("n", "<leader>ct", function()
		require("neotest").run.run(vim.fn.expand("%"))
	end, "Test file", opts)
	map("n", "<leader>cb", function()
		overseer_task("dotnet build", { "dotnet", "build" }, root)
	end, "Build", opts)
	map("n", "<leader>cr", function()
		overseer_task("dotnet run", { "dotnet", "run", "--project", root }, root)
	end, "Run", opts)
	map("n", "<leader>co", function()
		organize_usings(bufnr)
	end, "Organize usings", opts)
	map("n", "<leader>cf", function()
		organize_usings(bufnr)
		vim.lsp.buf.format({ bufnr = bufnr, async = false })
	end, "Format buffer", opts)
	map("n", "<leader>cd", function()
		local dll = pick_dll(root)
		if not dll then
			vim.notify("No built assembly under " .. root .. "/bin, build the project first", vim.log.levels.WARN)
			return
		end
		require("dap").run({
			type = "netcoredbg",
			request = "launch",
			name = "Launch " .. vim.fs.basename(dll),
			program = dll,
			cwd = root,
		})
	end, "Debug main", opts)
	map("n", "<leader>cD", function()
		local ok, err = pcall(require("neotest").run.run, { vim.fn.expand("%"), strategy = "dap" })
		if not ok then
			vim.notify("Test debug failed: " .. tostring(err), vim.log.levels.ERROR)
		end
	end, "Debug test file", opts)
	map("n", "<leader>ca", function()
		require("neotest").run.run(root)
	end, "All tests", opts)
	map("n", "<leader>cs", function()
		pcall(require("neotest").summary.toggle)
	end, "Test summary", opts)
	map("n", "<leader>cw", function()
		pcall(require("neotest").watch.toggle, vim.fn.expand("%"))
	end, "Watch tests", opts)
	map("n", "<leader>cc", function()
		for _, path in
			ipairs(vim.fs.find(function(name)
				return name:match("%.csproj$") ~= nil or name:match("%.fsproj$") ~= nil
			end, { path = root, upward = true, type = "file", limit = 1 }))
		do
			overseer_task("dotnet build", { "dotnet", "build", path }, vim.fs.dirname(path))
			return
		end
		overseer_task("dotnet build", { "dotnet", "build" }, root)
	end, "Compile project", opts)
	map("n", "<leader>ci", function()
		vim.lsp.buf.implementation()
	end, "Implementations", opts)
end

-- Upstream neotest-dotnet reads captures[1] from iter_matches, which is nil on Neovim
-- 0.11+, so framework detection throws before any test is discovered.
local function fix_framework_detection()
	local discovery = require("neotest-dotnet.framework-discovery")
	if discovery._ideconf_fixed then
		return
	end
	discovery._ideconf_fixed = true
	local detect = discovery.get_test_framework_utils_from_source
	discovery.get_test_framework_utils_from_source = function(source, custom)
		local ok, framework = pcall(detect, source, custom)
		if ok then
			return framework
		end
		if source:find("%[TestMethod") then
			return require("neotest-dotnet.mstest")
		elseif source:find("%[Test%]") or source:find("%[TestCase") then
			return require("neotest-dotnet.nunit")
		end
		return require("neotest-dotnet.xunit")
	end
end

-- A file scoped namespace covers one line in the tree, so neotest can't nest the
-- classes under it and drops every test in the file. Stretch it over the whole file.
local function fix_file_scoped_namespaces()
	for _, name in ipairs({ "xunit", "nunit", "mstest" }) do
		local ok, framework = pcall(require, "neotest-dotnet." .. name)
		if ok and framework.build_position and not framework._ideconf_namespace_fixed then
			framework._ideconf_namespace_fixed = true
			local build = framework.build_position
			framework.build_position = function(file_path, source, captured)
				local position = build(file_path, source, captured)
				local definition = captured and captured["namespace.definition"]
				if
					position
					and position.type == "namespace"
					and definition
					and vim.treesitter.get_node_text(definition, source):find(";%s*$")
				then
					local lines = select(2, source:gsub("\n", "\n"))
					position.range = { 0, 0, lines, 0 }
				end
				return position
			end
		end
	end
end

-- xunit post-processing treats a test as parameterized whenever its name is a
-- prefix of another test name, which adds fake child cases. Nested tests are
-- only ever those fake cases here, so children under a test are dropped.
local function fix_nested_tests()
	local xunit = require("neotest-dotnet.xunit")
	if xunit._ideconf_pruned then
		return
	end
	xunit._ideconf_pruned = true
	local post = xunit.post_process_tree_list
	xunit.post_process_tree_list = function(tree, path)
		local function prune(list)
			if not vim.islist(list) then
				return list
			end
			local data = list[1]
			if data.type == "test" then
				return { data }
			end
			local out = { data }
			for i = 2, #list do
				out[#out + 1] = prune(list[i])
			end
			return out
		end
		local processed = post(tree, path)
		return require("neotest.types").Tree.from_list(prune(processed:to_list()), function(pos)
			return pos.id
		end)
	end
end

function M.enable()
	fix_framework_detection()
	fix_file_scoped_namespaces()
	fix_nested_tests()
	-- neotest parses tests in a child nvim started with -u NONE, which has neither the
	-- c_sharp filetype mapping nor the fix above, so parsing runs in this process instead.
	require("neotest.lib.subprocess").enabled = function()
		return false
	end
	require("neotest").setup({
		adapters = { require("neotest-dotnet") },
		watch = {
			symbol_queries = {
				c_sharp = "(using_directive) @symbol",
				java = "(import_declaration) @symbol",
			},
		},
	})

	local dap = require("dap")
	dap.adapters.netcoredbg = {
		type = "executable",
		command = vim.fn.exepath("netcoredbg"),
		args = { "--interpreter=vscode" },
	}

	-- dap resolves no functions of its own, so the built assembly is looked up when the
	-- config is picked, not when the mode turns on.
	dap.providers.configs["ideconf-csharp"] = function()
		local root = root_of(0)
		local dll = pick_dll(root)
		if not dll then
			vim.notify("No built assembly under " .. root .. "/bin, build the project first", vim.log.levels.WARN)
			return {}
		end
		return {
			{
				type = "netcoredbg",
				request = "launch",
				name = "Launch " .. vim.fs.basename(dll),
				program = dll,
				cwd = root,
			},
		}
	end

	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("IdeCsharp", { clear = true }),
		pattern = { "*.cs", "*.csx" },
		callback = function(event)
			if vim.lsp.get_client_by_id(event.data.client_id).name == "roslyn_ls" then
				setup_maps(event.buf)
			end
		end,
	})

	for _, client in ipairs(vim.lsp.get_clients({ name = "roslyn_ls" })) do
		for bufnr in pairs(client.attached_buffers or {}) do
			setup_maps(bufnr)
		end
	end
end

function M.cleanup()
	pcall(vim.api.nvim_del_augroup_by_name, "IdeCsharp")
	require("dap").providers.configs["ideconf-csharp"] = nil
	for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
		for _, lhs in ipairs(maps) do
			pcall(vim.api.nvim_buf_del_keymap, bufnr, "n", lhs)
		end
	end
end

return M
