local map = Utils.map

-- Defaults that cost a pinky stretch from a WASD/IJKL grip, or that fire by accident.
-- Motions and operators that already sit under a finger stay exactly as Vim ships them.

-- q starts a macro and Q opens ex mode. Both are one slip away and rarely meant.
map("n", "q", "<Nop>", "No macro recording")
map("n", "Q", "<Nop>", "No ex mode")

-- C and D already run to the end of the line, so Y does too.
map("n", "Y", "y$", "Yank to end of line")

-- x deletes one character into a register that almost never wants it.
map("n", "x", '"_x', "Delete character without yanking")

-- A jump that leaves its match at the screen edge is half a jump.
map("n", "n", "nzzzv", "Next match")
map("n", "N", "Nzzzv", "Previous match")

-- H and L are screen corners and cost shift plus a reach. Start and end of line earn
-- them instead, and both still work in visual mode.
map({ "n", "x" }, "H", "^", "Start of line")
map({ "n", "x" }, "L", "$", "End of line")

-- J is a five line hop. A count multiplies it, so 3J is fifteen lines, and the hop
-- gets past hardtime's fourth repeat. The join keeps its spaced behaviour on gJ.
local function hop()
	local count = vim.v.count > 0 and vim.v.count or 1
	vim.cmd("normal! " .. count * 5 .. "j")
end

map("n", "J", hop, "Down five lines")
map("n", "gJ", "<Cmd>join<CR>", "Join lines")

-- K stays hover. Every language buffer with a server gives it that job already, and
-- a movement key would only make the same letter mean two things.
