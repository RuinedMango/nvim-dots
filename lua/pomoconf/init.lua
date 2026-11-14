require("pomo").setup({
	update_interval = 1000,

	notifiers = {
		{
			name = "Default",
			opts = {
				sticky = false,

				title_icon = "󱎫",
				text_icon = "󰄉",
			},
		},
	},

	timers = {
		Break = {
			{ name = "System" },
		},
	},
	sessions = {
		pomodoro = {
			{ name = "Work", duration = "25m" },
			{ name = "Short Break", duration = "5m" },
			{ name = "Work", duration = "25m" },
			{ name = "Short Break", duration = "5m" },
			{ name = "Work", duration = "25m" },
			{ name = "Long Break", duration = "15m" },
		},
		ultradian = {
			{ name = "Deep Work", duration = "1h30m" },
			{ name = "Recovery", duration = "25m" },
			{ name = "Deep Work", duration = "1h30m" },
			{ name = "Recovery", duration = "25m" },
			{ name = "Deep Work", duration = "1h30m" },
			{ name = "Long Recovery", duration = "30m" },
		},
	},
})
