local map = Utils.map

local function media(name)
	return function()
		require("mediaconf")[name]()
	end
end

-- y for yt-dlp. Video goes to the Picture in Picture window, audio opens no window at all.
map("n", "<leader>yy", function()
	require("mediaconf").search(false)
end, "Live YouTube search")
map("n", "<leader>ya", function()
	require("mediaconf").search(true)
end, "Live music search")
map("n", "<leader>yp", media("toggle_pause"), "Pause or resume")
map("n", "<leader>yn", media("next"), "Next")
map("n", "<leader>yq", media("stop"), "Stop")
map("n", "<leader>ym", media("mute"), "Mute")
map("n", "<leader>y>", function()
	require("mediaconf").volume(5)
end, "Volume up")
map("n", "<leader>y<", function()
	require("mediaconf").volume(-5)
end, "Volume down")
map("n", "<leader>yv", media("pick_quality"), "Video quality")
map("n", "<leader>yi", media("now_playing"), "Now playing")
map("n", "<leader>yu", media("play_under_cursor"), "Play url under cursor")
map("n", "<leader>yl", media("play_file"), "Play this file")
