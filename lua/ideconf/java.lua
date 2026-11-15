local M = {}

local mason = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages")

local markers = { "settings.gradle", "settings.gradle.kts", "build.gradle", "build.gradle.kts", "pom.xml" }

local adapter_wrapped = false
local adapter_base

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

local function setup_jvm_maps(bufnr)
	local map = Utils.map
	local opts = { buffer = bufnr }
	local root = vim.fs.root(bufnr, markers) or vim.fn.getcwd()

	map("n", "<leader>jf", function()
		vim.lsp.buf.format({ bufnr = bufnr, async = false })
	end, "Format buffer", opts)
	map("n", "<leader>jb", function()
		overseer_task("gradle build", { gradle_cmd(root), "build" }, root)
	end, "Gradle build", opts)
	map("n", "<leader>jr", function()
		overseer_task("gradle run", { gradle_cmd(root), "run" }, root)
	end, "Gradle run", opts)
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
		vim.lsp.buf.format({ bufnr = bufnr, async = false })
	end, "Format buffer", opts)
	map("n", "<leader>jd", function()
		pick_main(root, function(main)
			require("dap").run(launch_config(main, root))
		end)
	end, "Debug", opts)
	map("n", "<leader>jD", function()
		-- neotest opens the test JVM itself and hands over its JDWP port; the java
		-- adapter below attaches straight to it.
		local ok, err = pcall(neotest().run.run, { vim.fn.expand("%"), strategy = "dap" })
		if not ok then
			vim.notify("Test debug failed: " .. tostring(err), vim.log.levels.ERROR)
		end
	end, "Debug test file", opts)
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

	require("neotest").setup({
		adapters = { require("neotest-java") },
		watch = {
			symbol_queries = {
				c_sharp = "(using_directive) @symbol",
				java = "(import_declaration) @symbol",
			},
		},
	})
	jdtls.setup_dap({ bundles = bundles, hotcodereplace = "auto" })
	local dap = require("dap")
	-- nvim-jdtls enriches every config as if it were a launch, which leaves attach configs
	-- stuck before the session starts. Attach requests only need the debug bridge port.
	if not adapter_wrapped then
		adapter_wrapped = true
		adapter_base = dap.adapters.java
		dap.adapters.java = function(callback, config)
			if config.request ~= "attach" then
				return adapter_base(callback, config)
			end
			local client = vim.tbl_filter(function(c)
				return c.config and c.config.root_dir == config.cwd
			end, vim.lsp.get_clients({ name = "jdtls" }))[1] or vim.lsp.get_clients({ name = "jdtls" })[1]
			if not client then
				vim.notify("No jdtls client to attach through", vim.log.levels.ERROR)
				return
			end
			-- JDWP listens on IPv4 only, and localhost resolves to ::1 first on this host.
			config.hostName = "127.0.0.1"
			local bufnr = next(client.attached_buffers) or vim.api.nvim_get_current_buf()
			client:exec_cmd({ command = "vscode.java.startDebugSession" }, { bufnr = bufnr }, function(err, port)
				if err or not port then
					vim.notify("Could not start the java debug bridge: " .. vim.inspect(err), vim.log.levels.ERROR)
					return
				end
				callback({ type = "server", host = "127.0.0.1", port = port })
			end)
		end
	end

	local root = vim.fs.root(0, markers) or vim.fn.getcwd()
	dap.configurations.java = {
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
		pattern = { "*.java", "*.kt", "*.kts", "*.groovy", "*.gradle" },
		callback = function(event)
			local name = vim.lsp.get_client_by_id(event.data.client_id).name
			if name == "jdtls" then
				setup_maps(event.buf)
			elseif
				name == "kotlin_lsp"
				or name == "kotlin_language_server"
				or name == "groovyls"
				or name == "gradle_ls"
			then
				setup_jvm_maps(event.buf)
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
	if adapter_wrapped and adapter_base then
		require("dap").adapters.java = adapter_base
		adapter_wrapped = false
		adapter_base = nil
	end
end

return M
