local M = {}

local mason = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages")

local markers = { "settings.gradle", "settings.gradle.kts", "build.gradle", "build.gradle.kts", "pom.xml" }

local map_keys = {
	"<leader>jo",
	"<leader>jf",
	"<leader>jd",
	"<leader>jD",
	"<leader>jn",
	"<leader>jt",
	"<leader>ja",
	"<leader>js",
	"<leader>jw",
	"<leader>jb",
	"<leader>jr",
	"<leader>jc",
	"<leader>je",
	"<leader>ji",
}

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
		local pkg = vim.fn.systemlist({ "rg", "-o", "-m1", [[^package\s+[\w.]+]], file })[1]
		local name = vim.fs.basename(file):gsub("%.java$", "")
		mains[#mains + 1] = {
			label = (pkg and pkg:gsub("^package%s+", "") .. "." or "") .. name,
			file = file,
		}
	end
	return mains
end

local function pick_main(root, on_select, opts)
	local mains = find_mains(root)
	if #mains == 0 then
		vim.notify("No main classes under " .. root, vim.log.levels.WARN)
		return
	end
	local labels = vim.tbl_map(function(item)
		return item.label
	end, mains)
	local picker = vim.tbl_deep_extend("force", {
		prompt = "Main class> ",
		actions = {
			["enter"] = function(selected)
				if selected and selected[1] then
					on_select(selected[1])
				end
			end,
		},
	}, opts or {})
	require("fzf-lua").fzf_exec(labels, picker)
end

local function launch_config(main, root)
	return {
		type = "java",
		request = "launch",
		name = "Launch " .. main,
		mainClass = main,
		cwd = root,
	}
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

local function main_class_here()
	local bufnr = vim.api.nvim_get_current_buf()
	local pkg
	for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, 30, false)) do
		pkg = pkg or line:match("^package%s+([%w_%.]+)")
	end
	local name = vim.fs.basename(vim.api.nvim_buf_get_name(bufnr)):gsub("%.java$", "")
	return (pkg and pkg .. "." or "") .. name
end

local function setup_maps(bufnr)
	local map = Utils.map
	local opts = { buffer = bufnr }
	local root = vim.fs.root(bufnr, markers) or vim.fn.getcwd()
	local jdtls = require("jdtls")
	local neotest = function()
		return require("neotest")
	end

	map("n", "<leader>jo", function()
		jdtls.organize_imports(bufnr)
	end, "Organize imports", opts)
	map("n", "<leader>jf", function()
		jdtls.organize_imports(bufnr)
		vim.lsp.buf.format({ bufnr = bufnr, async = true })
	end, "Format buffer", opts)
	map("n", "<leader>jd", function()
		pick_main(root, function(main)
			require("dap").run(launch_config(main, root))
		end)
	end, "Debug", opts)
	map("n", "<leader>jD", function()
		-- nvim-jdtls attaches its own debugger to the JUnit run, which neotest's dap
		-- strategy never reaches because jdtls ignores the port neotest hands over.
		local ok, err = pcall(function()
			require("jdtls").test_nearest_method()
		end)
		if not ok then
			vim.notify("Test debug failed: " .. tostring(err), vim.log.levels.ERROR)
		end
	end, "Debug nearest test", opts)
	map("n", "<leader>jn", function()
		neotest().run.run()
	end, "Nearest test", opts)
	map("n", "<leader>jt", function()
		neotest().run.run(vim.fn.expand("%"))
	end, "Test file", opts)
	map("n", "<leader>ja", function()
		neotest().run.run(root)
	end, "Test all", opts)
	map("n", "<leader>js", function()
		local ok, err = pcall(require("neotest").summary.toggle)
		if not ok then
			vim.notify("neotest summary failed: " .. tostring(err), vim.log.levels.ERROR)
		end
	end, "Test summary", opts)
	map("n", "<leader>jw", function()
		local ok, err = pcall(require("neotest").watch.toggle, vim.fn.expand("%"))
		if not ok then
			vim.notify("neotest watch failed: " .. tostring(err), vim.log.levels.ERROR)
		end
	end, "Watch tests", opts)
	map("n", "<leader>jb", function()
		overseer_task("gradle build", { gradle_cmd(root), "build" }, root)
	end, "Gradle build", opts)
	map("n", "<leader>jr", function()
		overseer_task("gradle run", { gradle_cmd(root), "run" }, root)
	end, "Gradle run", opts)
	map("n", "<leader>jc", function()
		pcall(jdtls.compile, "full")
	end, "Compile", opts)
	map("n", "<leader>je", function()
		pcall(jdtls.extract_variable)
	end, "Extract variable", opts)
	map("n", "<leader>ji", function()
		pcall(jdtls.super_implementation)
	end, "Super implementation", opts)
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
			name = "Launch class in buffer",
			mainClass = main_class_here(),
			cwd = root,
		},
		{
			type = "java",
			request = "attach",
			name = "Attach to port",
			hostName = "127.0.0.1",
			port = function()
				return tonumber(vim.fn.input("Port> ", "5005"))
			end,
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

M.pick_main = pick_main
M.launch_config = launch_config

function M.cleanup()
	pcall(vim.api.nvim_del_augroup_by_name, "IdeJava")
	for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
		for _, lhs in ipairs(map_keys) do
			pcall(vim.api.nvim_buf_del_keymap, bufnr, "n", lhs)
		end
	end
end

return M
