require("ultimate-autopair").setup({
	bs = {
		enable = true,
	},

	cr = {
		enable = true,
	},

	fastwarp = {
		enable = true,
	},

	extensions = {
		filetype = {
			nft = {
				"oil",
				"spaceport",
			},
		},
	},

	pairs = {
		{
			"<>",
			"<>",
			ft = { "html", "xml", "typescriptreact", "javascriptreact" },
		},

		{
			"(",
			")",
		},

		{
			"[",
			"]",
		},

		{
			"{",
			"}",
		},

		{
			"'",
			"'",
		},

		{
			'"',
			'"',
		},

		{
			"`",
			"`",
		},
	},
})
