local M = {}

local markers = { "*.sln", "*.csproj", "*.fsproj", "global.json", "Directory.Build.props" }
local maps = { "<leader>cn", "<leader>ct", "<leader>cb", "<leader>cr", "<leader>cd" }

local function root_of(bufnr)
	return vim.fs.root(bufnr, markers) or vim.fn.getcwd()
end

local function pick_dll(root)
	local found = vim.fs.find(function(name)
		return name:match("%.dll$") ~= nil and not name:match("^System%.")
	end, { path = vim.fs.joinpath(root, "bin"), type = "file" })
	table.sort(found)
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
	map("n", "<leader>cd", function()
		require("dap").continue()
	end, "Debug", opts)
end

function M.enable()
	require("neotest").setup({
		adapters = { require("neotest-dotnet") },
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
