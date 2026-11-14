local M = {}

local mason = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages")

local markers = { "settings.gradle", "settings.gradle.kts", "build.gradle", "build.gradle.kts", "pom.xml" }

local function jars(pattern)
	return vim.fs.find(function(name)
		return name:match(pattern) ~= nil
	end, { path = mason, type = "file", limit = 3 })
end

local function gradle_cmd(root)
	if vim.fn.filereadable(vim.fs.joinpath(root, "gradlew")) == 1 then
		return vim.fs.joinpath(root, "gradlew")
	end
	return "gradle"
end

local function find_mains(root)
	local files = vim.fn.systemlist({ "rg", "-l", "--glob", "*.java", "static void main", root })
	local mains = {}
	for _, file in ipairs(files) do
		local pkg = vim.fn.systemlist({ "rg", "-o", "-m1", "^package [%w_.]+", file })[1]
		local name = vim.fs.basename(file):gsub("%.java$", "")
		mains[#mains + 1] = {
			label = (pkg and pkg:gsub("^package ", "") .. "." or "") .. name,
			file = file,
		}
	end
	return mains
end

local function pick_main(root)
	local mains = find_mains(root)
	if #mains == 0 then
		vim.notify("No main classes under " .. root, vim.log.levels.WARN)
		return nil
	end
	local labels = vim.tbl_map(function(item)
		return item.label
	end, mains)
	local picked = require("fzf-lua").fzf_exec(labels, { prompt = "Main class> " })
	if not picked or not picked[1] then
		return nil
	end
	return picked[1]
end

local function overseer_task(name, cmd, cwd)
	require("overseer")
		.new_task({
			name = name,
			builder = function()
				return { cmd = cmd, cwd = cwd, name = name }
			end,
		})
		:start()
end

local function setup_maps(bufnr)
	local map = Utils.map
	local opts = { buffer = bufnr }
	local root = vim.fs.root(bufnr, markers) or vim.fn.getcwd()
	local jdtls = require("jdtls")

	map("n", "<leader>jo", function()
		jdtls.organize_imports(bufnr)
	end, "Organize imports", opts)
	map("n", "<leader>jd", function()
		require("dap").continue()
	end, "Debug", opts)
	map("n", "<leader>jn", function()
		require("neotest").run.run()
	end, "Nearest test", opts)
	map("n", "<leader>jt", function()
		require("neotest").run.run(vim.fn.expand("%"))
	end, "Test file", opts)
	map("n", "<leader>jb", function()
		overseer_task("gradle build", { gradle_cmd(root), "build" }, root)
	end, "Gradle build", opts)
	map("n", "<leader>jr", function()
		overseer_task("gradle run", { gradle_cmd(root), "run" }, root)
	end, "Gradle run", opts)
end

function M.enable()
	local jdtls = require("jdtls")
	local bundles = {}
	vim.list_extend(bundles, jars("java%-debug.*%.jar$"))
	vim.list_extend(bundles, jars("java%-test.*%.jar$"))

	require("neotest").setup({ adapters = { require("neotest-java") } })
	jdtls.setup_dap({ bundles = bundles, hotcodereplace = "auto" })

	local root = vim.fs.root(0, markers) or vim.fn.getcwd()
	require("dap").configurations.java = {
		{
			type = "java",
			request = "launch",
			name = "Launch with main picker",
			mainClass = function()
				return pick_main(root)
			end,
			cwd = root,
		},
	}

	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("IdeJava", { clear = true }),
		pattern = "*.java",
		callback = function(event)
			if vim.lsp.get_client_by_id(event.data.client_id).name == "jdtls" then
				setup_maps(event.buf)
			end
		end,
	})

	for _, client in ipairs(vim.lsp.get_clients({ name = "jdtls" })) do
		for _, bufnr in ipairs(vim.tbl_keys(client.attached_buffers or {})) do
			setup_maps(bufnr)
		end
	end
end

function M.cleanup()
	pcall(vim.api.nvim_del_augroup_by_name, "IdeJava")
	for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
		for _, lhs in ipairs({ "<leader>jo", "<leader>jd", "<leader>jn", "<leader>jt", "<leader>jb", "<leader>jr" }) do
			pcall(vim.api.nvim_buf_del_keymap, bufnr, "n", lhs)
		end
	end
end

return M
