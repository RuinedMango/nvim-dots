local map = Utils.map

-- z for zzz. The timer is a rest tool, not something you reach for mid edit.
map("n", "<leader>zs", "<Cmd>TimerSession ultradian<CR>", "Start ultradian")
map("n", "<leader>zx", "<Cmd>TimerStop<CR>", "Stop pomo")
map("n", "<leader>zp", "<Cmd>TimerPause<CR>", "Pause pomo")
map("n", "<leader>zr", "<Cmd>TimerResume<CR>", "Resume pomo")
