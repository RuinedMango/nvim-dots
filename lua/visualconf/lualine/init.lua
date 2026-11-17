local function pomo()
	local ok, plugin = pcall(require, "pomo")
	if not ok then
		return ""
	end
	local timer = plugin.get_first_to_finish()
	return timer and "󰄉 " .. tostring(timer) or ""
end

local function dap_status()
	local ok, dap = pcall(require, "dap")
	if not ok then
		return ""
	end
	local status = dap.status()
	if not status or status == "" then
		return ""
	end
	return " " .. status
end

local function tasks()
	local ok, overseer = pcall(require, "overseer")
	if not ok then
		return ""
	end
	local running = 0
	for _, task in ipairs(overseer.list_tasks({ unique = true })) do
		if task:is_running() then
			running = running + 1
		end
	end
	return running > 0 and " " .. running or ""
end

local function opencode_status()
	local ok, status = pcall(require, "opencode.events.status")
	if not ok or not status.url then
		return ""
	end
	return require("opencode").statusline()
end

-- Counting walks every position, so it is cached and only shown while it matters.
local test_cache = { at = 0, count = 0, running = 0 }
local function tests()
	local ok, neotest = pcall(require, "neotest")
	if not ok then
		return ""
	end
	local state = neotest.state
	if type(state) ~= "table" or type(state.status_counts) ~= "function" then
		return ""
	end
	local now = vim.uv.now()
	if now - test_cache.at > 2000 then
		local failed, running = 0, 0
		for _, id in ipairs(state.adapter_ids()) do
			local counts = state.status_counts(id)
			if counts then
				failed = failed + (counts.failed or 0)
				running = running + (counts.running or 0)
			end
		end
		test_cache = { at = now, count = failed, running = running }
	end
	if test_cache.running > 0 then
		return "󰑮 " .. test_cache.running
	end
	return test_cache.count > 0 and "󰅚 " .. test_cache.count or ""
end

-- lualine refreshes the statusline every second, so minutes tick over on their own.
local function clock()
	return os.date("%H:%M")
end

-- Empty unless mpv is actually playing, so the bar costs nothing while idle.
local function media()
	local ok, player = pcall(require, "mediaconf")
	if not ok then
		return ""
	end
	return player.progress()
end

require("lualine").setup({
	options = {
		icons_enabled = true,
		theme = "auto",
		component_separators = { left = "", right = "" },
		section_separators = { left = "", right = "" },
		disabled_filetypes = {
			statusline = { "spaceport", "oil" },
			winbar = {},
		},
		ignore_focus = {},
		always_divide_middle = true,
		always_show_tabline = true,
		globalstatus = true,
		refresh = {
			statusline = 1000,
			tabline = 1000,
			winbar = 1000,
			refresh_time = 16,
			events = {
				"WinEnter",
				"BufEnter",
				"BufWritePost",
				"SessionLoadPost",
				"FileChangedShellPost",
				"VimResized",
				"Filetype",
				"CursorMoved",
				"CursorMovedI",
				"ModeChanged",
			},
		},
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "branch", "diff", "diagnostics" },
		lualine_c = { pomo },
		lualine_x = { dap_status, tests, tasks, opencode_status, "filetype" },
		lualine_y = { "lsp_status" },
		lualine_z = { media, clock, "location" },
	},
	inactive_sections = {
		lualine_a = {},
		lualine_b = {},
		lualine_c = { "filename" },
		lualine_x = { "location" },
		lualine_y = {},
		lualine_z = {},
	},
	tabline = {},
	winbar = {},
	inactive_winbar = {},
	extensions = {},
})
