-- mpv runs outside Neovim because Wayland cannot draw a video frame in a buffer.
-- The window is titled "Picture in Picture" on purpose: the Hyprland rule in
-- ~/.config/hypr/config/windowrules.lua floats, pins and sizes anything with that
-- title, so video sits in the corner and survives workspace switches. Everything
-- below is the IPC side, which is just JSON lines over a unix socket.

local M = {}

local SOCKET = "/tmp/nvim-mpv.sock"

-- Quality is a ceiling for yt-dlp, not an exact stream. mpv hands the url to its
-- yt-dlp hook at load time, so changing it means reloading the file at the same
-- position rather than flipping a property.
local QUALITIES = {
	{ "Best available", nil },
	{ "2160p", 2160 },
	{ "1440p", 1440 },
	{ "1080p", 1080 },
	{ "720p", 720 },
	{ "480p", 480 },
	{ "360p", 360 },
	{ "240p", 240 },
	{ "144p", 144 },
}

local quality, last_audio = nil, false

-- Give the children the proxy too. yt-dlp reads HTTPS_PROXY, and mpv hands
-- youtube urls to its own yt-dlp hook, so an editor level export covers both.
local proxy = vim.env.MEDIA_PROXY
if proxy and proxy ~= "" then
	vim.env.HTTPS_PROXY = vim.env.HTTPS_PROXY or proxy
	vim.env.HTTP_PROXY = vim.env.HTTP_PROXY or proxy
	vim.env.ALL_PROXY = vim.env.ALL_PROXY or proxy
end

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

-- The statusline asks for progress every second, so mpv is polled in the
-- background and the answers land here. Asking from the component itself would
-- block the redraw for up to the IPC timeout.
local status = { active = false, position = 0, duration = 0, paused = false }

local function read(name, apply)
	request({ "get_property", name }, function(response)
		local ok, decoded = pcall(vim.json.decode, response or "")
		if ok and type(decoded) == "table" then
			apply(decoded.data)
		end
	end)
end

local function refresh()
	if not vim.uv.fs_stat(SOCKET) then
		status.active = false
		status.position, status.duration, status.paused = 0, 0, false
		return
	end
	status.active = true
	read("time-pos", function(value)
		if type(value) == "number" then
			status.position = value
		end
	end)
	read("duration", function(value)
		if type(value) == "number" then
			status.duration = value
		end
	end)
	read("pause", function(value)
		status.paused = value == true
	end)
end

local timer = vim.uv.new_timer()
timer:start(0, 1000, vim.schedule_wrap(refresh))

local function clock_time(seconds)
	local total = math.max(0, math.floor(seconds or 0))
	local hours = math.floor(total / 3600)
	local minutes = math.floor((total % 3600) / 60)
	if hours > 0 then
		return ("%d:%02d:%02d"):format(hours, minutes, total % 60)
	end
	return ("%d:%02d"):format(minutes, total % 60)
end

-- One line for lualine: a small bar plus elapsed and total. Empty when idle.
function M.progress()
	if not status.active or status.duration <= 0 then
		return ""
	end
	local ratio = math.min(1, math.max(0, status.position / status.duration))
	local cells = 10
	local filled = math.floor(ratio * cells + 0.5)
	local bar = string.rep("█", filled) .. string.rep("░", cells - filled)
	return ("%s %s %s/%s"):format(
		status.paused and "▮▮" or "▶",
		bar,
		clock_time(status.position),
		clock_time(status.duration)
	)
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
	status.active = false
	status.position, status.duration, status.paused = 0, 0, false
end

-- Play a list of urls starting at index. Passing every result means "next" walks
-- the rest of the search results instead of stopping.
function M.play(urls, index, audio, start)
	if type(urls) == "string" then
		urls, index = { urls }, 1
	end
	if not urls or #urls == 0 then
		return
	end
	kill()
	last_audio = audio and true or false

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
		if quality then
			cmd[#cmd + 1] = ("--ytdl-format=bestvideo[height<=%d]+bestaudio/best[height<=%d]"):format(quality, quality)
		end
	end
	if start and start > 1 then
		cmd[#cmd + 1] = ("--start=%.2f"):format(start)
	end
	if index and index > 1 then
		cmd[#cmd + 1] = "--playlist-start=" .. index
	end
	for _, url in ipairs(urls) do
		cmd[#cmd + 1] = url
	end

	vim.fn.jobstart(cmd, { detach = true })
end

-- Remember the ceiling, then reload whatever is playing so it takes effect now.
function M.set_quality(height)
	quality = height
	if not running() then
		vim.notify(
			"Quality set to " .. (height and (height .. "p") or "best"),
			vim.log.levels.INFO,
			{ title = "Media" }
		)
		return
	end
	local url, position = property("path"), property("time-pos")
	if not url or url == "" then
		-- Nothing was loaded from a url, so the next play picks the setting up.
		return
	end
	M.play(url, 1, last_audio, position)
end

function M.pick_quality()
	local current
	for _, entry in ipairs(QUALITIES) do
		if entry[2] == quality then
			current = entry[1]
		end
	end
	require("fzf-lua").fzf_exec(
		vim.tbl_map(function(entry)
			return entry[1]
		end, QUALITIES),
		{
			prompt = "Quality> ",
			winopts = { title = "Quality " .. (current or "Best available") .. " " },
			actions = {
				default = function(selected)
					local label = selected and selected[1]
					if not label then
						return
					end
					for _, entry in ipairs(QUALITIES) do
						if entry[1] == label then
							M.set_quality(entry[2])
							return
						end
					end
				end,
			},
		}
	)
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

-- fzf-lua's live mode turns the picker into a selector: fuzzy matching is off and
-- every typed query reruns the command. yt-dlp takes a second or two per search,
-- so query_delay waits for a pause in typing before the reload fires.
local function search_command()
	-- The tab matters. It is passed through single quotes to yt-dlp and used by
	-- fzf as the field delimiter, so the list shows titles and holds the url.
	local format = "%(title)s\t%(webpage_url)s"
	local command = "yt-dlp --flat-playlist --no-progress --no-warnings --print '" .. format .. "'"
	-- Point yt-dlp at a proxy when one is exported, otherwise it goes direct.
	local proxy = vim.env.MEDIA_PROXY
	if proxy and proxy ~= "" then
		command = command .. " --proxy '" .. proxy .. "'"
	end
	return command .. " ytsearch20:<query>"
end

function M.search(audio)
	require("fzf-lua").fzf_live(search_command(), {
		prompt = audio and "Music> " or "YouTube> ",
		query_delay = 700,
		-- Errors belong in the list. An empty picker with no reason is useless when
		-- the network is the thing that broke.
		stderr_to_stdout = true,
		fzf_opts = { ["--delimiter"] = "\t", ["--with-nth"] = "1" },
		actions = {
			default = function(selected)
				local url = selected and selected[1] and selected[1]:match("\t(.-)$")
				if url then
					M.play(url, 1, audio)
				end
			end,
		},
	})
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
