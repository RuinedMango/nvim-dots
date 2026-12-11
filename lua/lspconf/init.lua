require("lspconf.haxe_language_server")

-- ZVM installs zls beside the Zig version it manages, so take that binary over the Mason copy:
-- the two drift apart and only the ZVM one matches the toolchain in use. zls finds the compiler
-- through PATH, so the same bin dir has to go first or it runs without a Zig at all.
local zvm_bin = vim.fs.joinpath(vim.fn.expand("~"), ".zvm", "bin")
local zvm_zls = vim.fs.joinpath(zvm_bin, "zls")
if vim.fn.executable(zvm_zls) == 1 then
	local sep = package.config:sub(1, 1) == "\\" and ";" or ":"
	vim.lsp.config("zls", {
		cmd = { zvm_zls },
		cmd_env = { PATH = zvm_bin .. sep .. (vim.env.PATH or "") },
	})
	vim.lsp.enable("zls")
end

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

-- jdtls only answers the debug and test requests when the java-debug and java-test plugins
-- are loaded, and the test plugin will not start without the JUnit runtime bundles beside
-- it. The rest of that server dir cannot be passed: the runner and asm jars are either not
-- OSGi bundles or already installed by jdtls, and either one aborts the whole load.
local mason = vim.fs.joinpath(vim.fn.stdpath("data"), "mason")
local function package_jars(pattern)
	return vim.fn.glob(vim.fs.joinpath(mason, "packages", pattern), false, true)
end

local bundles = package_jars("java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar")
for _, pattern in ipairs({
	"com.microsoft.java.test.plugin-*.jar",
	"org.eclipse.jdt.junit4.runtime_*.jar",
	"org.eclipse.jdt.junit5.runtime_*.jar",
	"org.eclipse.jdt.junit6.runtime_*.jar",
}) do
	vim.list_extend(bundles, package_jars("java-test/extension/server/" .. pattern))
end
if #bundles > 0 then
	vim.lsp.config("jdtls", { init_options = { bundles = bundles } })
end

-- Ask jdtls for every hint it can produce: parameter names on all arguments, parameter types on
-- lambdas, inferred types on var locals, and the argument behind each formatter specifier.
vim.lsp.config("jdtls", {
	settings = {
		java = {
			inlayHints = {
				parameterNames = { enabled = "all" },
				parameterTypes = { enabled = true },
				variableTypes = { enabled = true },
				formatParameters = { enabled = true },
			},
		},
	},
})

-- gopls leaves every hint off unless asked, so turn the whole set on.
vim.lsp.config("gopls", {
	settings = {
		gopls = {
			hints = {
				assignVariableTypes = true,
				compositeLiteralFields = true,
				compositeLiteralTypes = true,
				constantValues = true,
				functionTypeParameters = true,
				ignoredError = true,
				parameterNames = true,
				rangeVariableTypes = true,
			},
		},
	},
})

require("lspconf.lenses")
