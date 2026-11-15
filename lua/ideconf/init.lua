local M = {}

local modes = {
	java = {
		markers = {
			"settings.gradle",
			"settings.gradle.kts",
			"build.gradle",
			"build.gradle.kts",
			"pom.xml",
			"gradlew",
			"gradle.properties",
		},
		filetypes = { "java", "kotlin", "groovy", "gradle" },
	},
	csharp = {
		markers = { "*.sln", "*.csproj", "*.fsproj", "global.json", "Directory.Build.props" },
		filetypes = { "cs", "csproj", "sln" },
	},
}

M.state = { java = false, csharp = false }
M.manual = {}
M.actions = { java = {}, csharp = {} }
M.cleanup = { java = {}, csharp = {} }

table.insert(M.actions.java, function(root)
	require("ideconf.java").enable(root)
end)
table.insert(M.cleanup.java, function()
	require("ideconf.java").cleanup()
end)

table.insert(M.actions.csharp, function(root)
	require("ideconf.csharp").enable(root)
end)
table.insert(M.cleanup.csharp, function()
	require("ideconf.csharp").cleanup()
end)

-- Marker names may contain globs (*.csproj). vim.fs.find compares names literally,
-- so globs are turned into patterns before matching.
local function matches(name, marker)
	return name == marker or name:match("^" .. vim.pesc(marker):gsub("%%%*", ".*") .. "$") ~= nil
end

local function find_root()
	local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
	if not dir or dir == "" then
		dir = vim.fn.getcwd()
	end
	local best
	for name, mode in pairs(modes) do
		local found = vim.fs.find(function(file)
			return vim.iter(mode.markers):any(function(marker)
				return matches(file, marker)
			end)
		end, { path = dir, upward = true, type = "file" })[1]
		if found then
			local root = vim.fs.dirname(found)
			if not best or #root > #best.root then
				best = { name = name, root = root }
			end
		end
	end
	if best then
		return best.name, best.root
	end
end

function M.enable(mode, root, manual)
	if M.state[mode] then
		return
	end
	-- Only one mode at a time: enabling one turns the other off.
	for other, on in pairs(M.state) do
		if on and other ~= mode then
			M.disable(other)
		end
	end
	M.state[mode] = true
	if manual then
		M.manual[mode] = true
	end
	for _, action in ipairs(M.actions[mode]) do
		pcall(action, root)
	end
	vim.notify("IDE mode on: " .. mode, vim.log.levels.INFO)
end

function M.disable(mode, manual)
	if not M.state[mode] then
		return
	end
	M.state[mode] = false
	for _, fn in ipairs(M.cleanup[mode]) do
		pcall(fn)
	end
	if manual then
		M.manual[mode] = false
	end
	vim.notify("IDE mode off: " .. mode, vim.log.levels.INFO)
end

function M.toggle(mode, root)
	if M.state[mode] then
		M.disable(mode, true)
	else
		M.enable(mode, root, true)
	end
end

function M.detect()
	local mode, root = find_root()
	if not mode or M.manual[mode] == false then
		return
	end
	if not M.state[mode] then
		M.enable(mode, root, false)
	end
end

vim.api.nvim_create_user_command("Ide", function(args)
	local mode, action = args.fargs[1], args.fargs[2]
	if mode == "status" or not mode then
		for name, on in pairs(M.state) do
			print(name .. ": " .. (on and "on" or "off"))
		end
		return
	end
	if not modes[mode] then
		vim.notify("Unknown IDE mode: " .. tostring(mode), vim.log.levels.ERROR)
		return
	end
	if action == "on" then
		local name, root = find_root()
		M.enable(mode, name == mode and root or nil, true)
	elseif action == "off" then
		M.disable(mode, true)
	elseif action == "toggle" or action == nil then
		local name, root = find_root()
		M.toggle(mode, name == mode and root or nil)
	else
		vim.notify("Usage: :Ide {java|csharp} {on|off|toggle}", vim.log.levels.ERROR)
	end
end, {
	nargs = "*",
	complete = function(arg)
		local items = { "status", "java", "csharp", "on", "off", "toggle" }
		return vim.tbl_filter(function(item)
			return item:find(arg, 1, true) == 1
		end, items)
	end,
})

vim.api.nvim_create_autocmd({ "BufEnter", "DirChanged" }, {
	group = vim.api.nvim_create_augroup("IdeDetect", { clear = true }),
	callback = function()
		vim.schedule(M.detect)
	end,
})

return M
