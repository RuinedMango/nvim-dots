local ns = vim.api.nvim_create_namespace("ideconf_codelens")
local group = vim.api.nvim_create_augroup("CodelensLine", { clear = true })

local cache = {}
local enabled = true

local function render(bufnr)
	vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)
	if not enabled or not vim.api.nvim_buf_is_valid(bufnr) then
		return
	end

	local rows = {}
	for _, lens in ipairs(cache[bufnr] or {}) do
		local title = lens.command and lens.command.title
		if title and title ~= "" then
			local row = lens.range.start.line
			rows[row] = rows[row] or {}
			table.insert(rows[row], lens)
		end
	end

	for row, lenses in pairs(rows) do
		local titles = vim.tbl_map(function(lens)
			return lens.command.title
		end, lenses)
		vim.api.nvim_buf_set_extmark(bufnr, ns, row, 0, {
			virt_text = { { table.concat(titles, "  │  "), "LspCodeLens" } },
			virt_text_pos = "eol",
		})
	end
end

local function fetch(bufnr)
	if not enabled then
		return
	end

	-- jdtls sends lenses without a command and expects codeLens/resolve before they can be run.
	local awaiting = 0
	local collected = {}

	local function settle()
		awaiting = awaiting - 1
		if awaiting > 0 then
			return
		end
		table.sort(collected, function(a, b)
			return a.range.start.line < b.range.start.line
		end)
		cache[bufnr] = collected
		render(bufnr)
	end

	local function collect(client, lens)
		lens.client_id = client.id
		if lens.command then
			table.insert(collected, lens)
			return
		end
		awaiting = awaiting + 1
		client:request("codeLens/resolve", lens, function(err, resolved)
			if not err and resolved then
				resolved.client_id = client.id
				table.insert(collected, resolved)
			end
			settle()
		end, bufnr)
	end

	for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
		if client:supports_method("textDocument/codeLens") then
			awaiting = awaiting + 1
			client:request("textDocument/codeLens", {
				textDocument = vim.lsp.util.make_text_document_params(bufnr),
			}, function(err, result)
				if not err and result then
					for _, lens in ipairs(result) do
						collect(client, lens)
					end
				end
				settle()
			end, bufnr)
		end
	end

	if awaiting == 0 then
		cache[bufnr] = {}
		render(bufnr)
	end
end

local function lenses_on_cursor()
	local bufnr = vim.api.nvim_get_current_buf()
	local line = vim.api.nvim_win_get_cursor(0)[1] - 1
	return vim.tbl_filter(function(lens)
		return lens.range.start.line == line and lens.command
	end, cache[bufnr] or {})
end

local function run(lens)
	local ok, client = pcall(vim.lsp.get_client_by_id, lens.client_id)
	if ok and client and lens.command then
		client:exec_cmd(lens.command, { bufnr = vim.api.nvim_get_current_buf() })
	end
end

-- jdtls turns its "N references" lens into a client-side command that fills the quickfix list
-- and opens it. Send that command to fzf-lua instead, so a lens and <leader>xr look the same.
local function show_references(command)
	-- executeClientCommand hands over the bare argument list, exec_cmd the whole command.
	local arguments = command.arguments or command
	local uri, position = arguments[1], arguments[2]
	if type(uri) ~= "string" or type(position) ~= "table" then
		return
	end
	require("fzf-lua").lsp_references({
		async_or_timeout = 10000,
		lsp_params = {
			textDocument = { uri = uri },
			position = position,
			context = { includeDeclaration = true },
		},
	})
end

-- nvim-jdtls installs its own version when it loads, so take the slot back once the server attaches.
local function install_commands(client_id)
	local client = vim.lsp.get_client_by_id(client_id)
	if client and client.name == "jdtls" then
		vim.lsp.commands["java.show.references"] = show_references
	end
end

Utils.map("n", "<leader>lc", function()
	local lenses = lenses_on_cursor()
	if #lenses == 0 then
		vim.notify("No code lens on this line", vim.log.levels.INFO)
		return
	end
	if #lenses == 1 then
		run(lenses[1])
		return
	end
	vim.ui.select(lenses, {
		prompt = "Run lens: ",
		format_item = function(lens)
			return lens.command.title
		end,
	}, function(choice)
		if choice then
			run(choice)
		end
	end)
end, "Run code lens")

Utils.map("n", "<leader>lC", function()
	enabled = not enabled
	if enabled then
		fetch(vim.api.nvim_get_current_buf())
	else
		for bufnr in pairs(cache) do
			if vim.api.nvim_buf_is_valid(bufnr) then
				vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)
			end
		end
	end
end, "Toggle code lenses")

local hints_off = {}
-- Hints render only within this many lines of the cursor; the server still answers for the whole
-- buffer, so the response gets trimmed here instead.
local HINT_RADIUS = 3
local hint_timers = {}
local hint_lines = {}

local default_hint_handler = vim.lsp.handlers["textDocument/inlayHint"]

local function cursor_line(bufnr)
	local win = vim.api.nvim_get_current_win()
	if vim.api.nvim_win_get_buf(win) ~= bufnr then
		win = vim.fn.bufwinid(bufnr)
	end
	if win == -1 then
		return nil
	end
	return vim.api.nvim_win_get_cursor(win)[1] - 1
end

-- The builtin refresh always asks for the whole buffer, so trim its answer to the cursor window.
vim.lsp.handlers["textDocument/inlayHint"] = function(err, result, ctx)
	local line = cursor_line(ctx.bufnr)
	if not err and type(result) == "table" and line then
		result = vim.tbl_filter(function(hint)
			return math.abs(hint.position.line - line) <= HINT_RADIUS
		end, result)
	end
	return default_hint_handler(err, result, ctx)
end

-- Re-enabling clears the builtin bookkeeping; without that its decorator skips lines it already
-- drew and our trimmed answer never shows up.
local function request_hints(bufnr)
	if hints_off[bufnr] or not vim.api.nvim_buf_is_valid(bufnr) then
		return
	end
	vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
end

local function schedule_hints(bufnr)
	local timer = hint_timers[bufnr]
	if not timer then
		timer = assert(vim.uv.new_timer())
		hint_timers[bufnr] = timer
	end
	timer:stop()
	timer:start(
		80,
		0,
		vim.schedule_wrap(function()
			if vim.api.nvim_buf_is_valid(bufnr) then
				request_hints(bufnr)
			end
		end)
	)
end

local function enable_hints(bufnr)
	if hints_off[bufnr] or not vim.api.nvim_buf_is_valid(bufnr) then
		return
	end
	hint_lines[bufnr] = cursor_line(bufnr)
	request_hints(bufnr)
end

Utils.map("n", "<leader>lI", function()
	local bufnr = vim.api.nvim_get_current_buf()
	if vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }) then
		hints_off[bufnr] = true
		vim.lsp.inlay_hint.enable(false, { bufnr = bufnr })
	else
		hints_off[bufnr] = nil
		enable_hints(bufnr)
	end
end, "Toggle inlay hints")

vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
	group = group,
	callback = function(event)
		local line = cursor_line(event.buf)
		if not line or hint_lines[event.buf] == line then
			return
		end
		hint_lines[event.buf] = line
		schedule_hints(event.buf)
	end,
})

vim.api.nvim_create_autocmd("BufDelete", {
	group = group,
	callback = function(event)
		local timer = hint_timers[event.buf]
		if timer then
			timer:stop()
			hint_timers[event.buf] = nil
		end
		hint_lines[event.buf] = nil
		hints_off[event.buf] = nil
	end,
})

vim.api.nvim_create_autocmd({ "LspAttach", "BufEnter", "BufWritePost", "InsertLeave" }, {
	group = group,
	callback = function(event)
		local bufnr = event.buf
		if vim.bo[bufnr].buftype ~= "" then
			return
		end
		if event.event == "LspAttach" then
			install_commands(event.data.client_id)
			enable_hints(bufnr)
			-- Servers such as jdtls register inlay hints after the handshake, so ask again shortly after.
			vim.defer_fn(function()
				enable_hints(bufnr)
			end, 2000)
		else
			enable_hints(bufnr)
		end
		vim.schedule(function()
			if vim.api.nvim_buf_is_valid(bufnr) then
				fetch(bufnr)
			end
		end)
	end,
})

-- Servers announce that lens counts changed, for example after an edit adds a caller.
local refresh = vim.lsp.handlers["workspace/codeLens/refresh"]
vim.lsp.handlers["workspace/codeLens/refresh"] = function(err, result, ctx)
	if type(refresh) == "function" then
		refresh(err, result, ctx)
	end
	for bufnr in pairs(cache) do
		if vim.api.nvim_buf_is_valid(bufnr) then
			vim.defer_fn(function()
				if vim.api.nvim_buf_is_valid(bufnr) then
					fetch(bufnr)
				end
			end, 1500)
		end
	end
	return vim.NIL
end
