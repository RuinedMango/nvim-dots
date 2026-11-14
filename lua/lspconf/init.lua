require("lspconf.haxe_language_server")

-- Mason's jdtls needs a JDK 25+ runtime; pass one without changing the system default.
local function newest_jdk()
	local best
	for _, dir in ipairs(vim.fn.glob("/usr/lib/jvm/*", false, true)) do
		local release = vim.fs.joinpath(dir, "release")
		if vim.fn.filereadable(release) == 1 then
			local major
			for _, line in ipairs(vim.fn.readfile(release)) do
				major = major or tonumber(line:match('^JAVA_VERSION="(%d+)'))
			end
			if major and major >= 25 and (not best or major > best.major) then
				best = { dir = dir, major = major }
			end
		end
	end
	return best and best.dir
end

local jdk = newest_jdk()
if jdk then
	vim.lsp.config("jdtls", { cmd_env = { JAVA_HOME = jdk } })
end

-- jdtls only answers vscode.java.startDebugSession when the debug and test plugin jars
-- are loaded into the server, so hand them over at initialize time.
local mason = vim.fs.joinpath(vim.fn.stdpath("data"), "mason")
local function package_jars(pkg)
	local dir = vim.fs.joinpath(mason, "packages", pkg)
	if vim.fn.isdirectory(dir) == 0 then
		return {}
	end
	return vim.fs.find(function(name)
		return name:match("^com%.microsoft%.java%..*%.jar$") ~= nil
			and (name:match("%.plugin%-.+%.jar$") ~= nil or name:match("runner%-jar%-with%-dependencies") ~= nil)
	end, { path = dir, type = "file", limit = math.huge })
end

local bundles = {}
vim.list_extend(bundles, package_jars("java-debug-adapter"))
vim.list_extend(bundles, package_jars("java-test"))
if #bundles > 0 then
	vim.lsp.config("jdtls", { init_options = { bundles = bundles } })
end
