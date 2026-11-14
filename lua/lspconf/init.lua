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
