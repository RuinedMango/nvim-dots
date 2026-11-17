-- mpv runs outside Neovim because Wayland cannot draw a video frame in a buffer.
-- The window is titled "Picture in Picture" on purpose: the Hyprland rule in
-- ~/.config/hypr/config/windowrules.lua floats, pins and sizes anything with that
-- title, so video sits in the corner and survives workspace switches. Everything
-- below is the IPC side, which is just JSON lines over a unix socket.

local M = {}

local SOCKET = "/tmp/nvim-mpv.sock"

local function notify_error(message)
	vim.notify(message, vim.log.levels.WARN, { title = "Media" })
end

local function request(args, callback)
	if not vim.uv.fs_stat(SOCKET) then
		return false
	end
	local pipe = vim.uv.new_pipe(false)
	local chunks, finished = {}, false

	local function finish(response)
		if finished then
			return
		end
		finished = true
		pcall(function()
			pipe:read_stop()
		end)
		pcall(function()
			pipe:close()
		end)
		if callback then
			callback(response)
		end
	end

	pipe:connect(SOCKET, function(err)
		if err then
			return finish(nil)
		end
		pipe:write(vim.json.encode({ command = args }) .. "\n")
		pipe:read_start(function(_, data)
			if not data then
				return finish(table.concat(chunks))
			end
			chunks[#chunks + 1] = data
			-- mpv keeps the socket open after replying, so a newline marks the end
			-- of the response, not EOF.
			local body = table.concat(chunks)
			if body:find("\n", 1, true) then
				finish(body)
			end
		end)
	end)

	vim.defer_fn(function()
		finish(nil)
	end, 800)
	return true
end

-- Synchronous read for one property, used by the now playing key.
local function property(name)
	local value
	local sent = request({ "get_property", name }, function(response)
		local ok, decoded = pcall(vim.json.decode, response or "")
		if ok and type(decoded) == "table" and decoded.data ~= nil then
			value = decoded.data
		end
	end)
	if not sent then
		return nil
	end
	vim.wait(800, function()
		return value ~= nil
	end, 10)
	return value
end

local function running()
	return property("idle-active") ~= nil
end

local function kill()
	if not vim.uv.fs_stat(SOCKET) then
		return
	end
	request({ "quit" })
	vim.wait(300, function()
		return not vim.uv.fs_stat(SOCKET)
	end, 10)
	pcall(vim.uv.fs_unlink, SOCKET)
end

-- Play a list of urls starting at index. Passing every result means "next" walks
-- the rest of the search results instead of stopping.
function M.play(urls, index, audio)
	if type(urls) == "string" then
		urls, index = { urls }, 1
	end
	if not urls or #urls == 0 then
		return
	end
	kill()

	local cmd = {
		"mpv",
		"--no-terminal",
		"--really-quiet",
		"--keep-open=no",
		"--input-ipc-server=" .. SOCKET,
	}
	if audio then
		cmd[#cmd + 1] = "--no-video"
		cmd[#cmd + 1] = "--force-window=no"
	else
		cmd[#cmd + 1] = "--force-window=yes"
		cmd[#cmd + 1] = "--title=Picture in Picture"
	end
	if index and index > 1 then
		cmd[#cmd + 1] = "--playlist-start=" .. index
	end
	for _, url in ipairs(urls) do
		cmd[#cmd + 1] = url
	end

	vim.fn.jobstart(cmd, { detach = true })
end

function M.toggle_pause()
	if not running() then
		return
	end
	local paused = property("pause")
	request({ "set_property", "pause", not paused })
end

function M.next()
	request({ "playlist-next", "force" })
end

function M.previous()
	request({ "playlist-prev", "force" })
end

function M.stop()
	kill()
end

function M.mute()
	if not running() then
		return
	end
	request({ "cycle", "mute" })
end

function M.volume(delta)
	request({ "add", "volume", delta })
end

function M.now_playing()
	local title = property("media-title")
	if not title then
		notify_error("Nothing is playing")
		return
	end
	notify_error(title)
end

-- yt-dlp search, then fzf-lua for the pick. Streaming happens in mpv, so the
-- search itself only needs the metadata pass.
function M.search(audio)
	local prompt = audio and "Music search: " or "YouTube search: "
	vim.ui.input({ prompt = prompt }, function(query)
		if not query or query == "" then
			return
		end
		vim.system({
			"yt-dlp",
			"--flat-playlist",
			"--no-warnings",
			"--print",
			"%(title)s\t%(webpage_url)s",
			"ytsearch15:" .. query,
		}, { text = true }, function(out)
			local lines = vim.split(out.stdout or "", "\n", { trimempty = true })
			local urls = {}
			for _, line in ipairs(lines) do
				urls[#urls + 1] = line:match("\t(.-)$")
			end
			if #urls == 0 then
				vim.schedule(function()
					notify_error("No results for " .. query)
				end)
				return
			end
			vim.schedule(function()
				require("fzf-lua").fzf_exec(lines, {
					prompt = audio and "Play audio> " or "Play video> ",
					fzf_opts = { ["--delimiter"] = "\t", ["--with-nth"] = "1" },
					actions = {
						default = function(selected)
							local line = selected and selected[1]
							local index
							for i, entry in ipairs(lines) do
								if entry == line then
									index = i
								end
							end
							M.play(urls, index or 1, audio)
						end,
					},
				})
			end)
		end)
	end)
end

function M.play_under_cursor()
	local line = vim.api.nvim_get_current_line()
	local url = line:match("https?://[%w%-%._~:/?#%[%]@!$&'()*+,;=]+")
	if not url then
		notify_error("No url on this line")
		return
	end
	M.play(url, 1, false)
end

function M.play_file()
	local file = vim.api.nvim_buf_get_name(0)
	if file == "" then
		notify_error("This buffer has no file")
		return
	end
	local audio = not file:match("%.mp4$") and not file:match("%.webm$") and not file:match("%.mkv$")
	M.play(file, 1, audio)
end

return M
