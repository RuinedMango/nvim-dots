local bufferline = require("bufferline")
bufferline.setup({
	options = {
		mode = "buffers",
		style_preset = bufferline.style_preset.no_italic,
		separator_style = "slant",
		diagnostics = "nvim_lsp",
		diagnostics_indicator = function(count, level, _, _)
			local icon = level:match("error") and " " or " "
			return " " .. icon .. count
		end,
	},
})
