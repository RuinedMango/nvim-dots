local map = Utils.map

map("n", "<leader>dd", vim.diagnostic.open_float, "Line diagnostics")
map("n", "<leader>dl", vim.diagnostic.setloclist, "Diagnostics list")

map("n", "<leader>db", function()
	require("dap").toggle_breakpoint()
end, "Toggle breakpoint")
map("n", "<leader>dc", function()
	require("dap").continue()
end, "Continue")
map("n", "<leader>dn", function()
	require("dap").step_over()
end, "Step over")
map("n", "<leader>di", function()
	require("dap").step_into()
end, "Step into")
map("n", "<leader>do", function()
	require("dap").step_out()
end, "Step out")
map("n", "<leader>dt", function()
	require("dap").terminate()
end, "Terminate")

local function picker(name)
	return function()
		require("fzf-lua")[name]()
	end
end

map("n", "<leader>dB", picker("dap_breakpoints"), "Breakpoints")
map("n", "<leader>dV", picker("dap_variables"), "Variables")
map("n", "<leader>dF", picker("dap_frames"), "Frames")
