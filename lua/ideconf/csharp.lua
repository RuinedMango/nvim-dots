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

local function is_marker(name)
	return name:match("%.sln$") ~= nil
		or name:match("%.csproj$") ~= nil
		or name:match("%.fsproj$") ~= nil
		or name == "global.json"
		or name == "Directory.Build.props"
end

local function root_of(bufnr)
	return vim.fs.root(bufnr, is_marker) or vim.fn.getcwd()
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

-- neotest-dotnet has three defects on Neovim 0.11+ that stop test discovery. Each
-- patch is applied defensively and only changes behaviour when the defect shows up,
-- so an upstream fix makes them no-ops. Delete the matching fix when the plugin
-- starts returning a correct tree on its own:
--   1. framework detection throws because iter_matches no longer indexes captures by number
--   2. file scoped namespaces report a one line range, so neotest cannot nest the classes
--   3. xunit post-processing recurses forever on [Theory] tests and invents child cases
--      from tests whose names prefix each other, so it is skipped
local function patch(module, field, wrapper)
	local ok, target = pcall(require, module)
	if not ok or not target or type(target[field]) ~= "function" then
		return false
	end
	target[field] = wrapper(target[field])
	return true
end

local function fix_framework_detection()
	return patch("neotest-dotnet.framework-discovery", "get_test_framework_utils_from_source", function(detect)
		return function(source, custom)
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
	end)
end

local function fix_file_scoped_namespaces()
	for _, name in ipairs({ "xunit", "nunit", "mstest" }) do
		patch("neotest-dotnet." .. name, "build_position", function(build)
			return function(file_path, source, captured)
				local position = build(file_path, source, captured)
				local definition = captured and captured["namespace.definition"]
				if
					position
					and position.type == "namespace"
					and definition
					and vim.treesitter.get_node_text(definition, source):find(";%s*$")
				then
					position.range = { 0, 0, select(2, source:gsub("\n", "\n")), 0 }
				end
				return position
			end
		end)
	end
end

local function skip_broken_post_processing()
	return patch("neotest-dotnet.xunit", "post_process_tree_list", function()
		return function(tree)
			return tree
		end
	end)
end

function M.enable()
	fix_framework_detection()
	fix_file_scoped_namespaces()
	skip_broken_post_processing()
	-- neotest parses tests in a child nvim started with -u NONE, which has neither the
	-- c_sharp filetype mapping nor the fix above, so parsing runs in this process instead.
	pcall(function()
		require("neotest.lib.subprocess").enabled = function()
			return false
		end
	end)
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
