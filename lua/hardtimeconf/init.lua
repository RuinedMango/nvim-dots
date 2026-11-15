-- Blocks the motions worth unlearning: held h/j/k/l and the arrow keys.
-- The toast that follows a block is the lesson, so it stays on.
require("hardtime").setup({
	restriction_mode = "block",
})
