require("nvim-surround").setup({
	surrounds = {

		-- ( hello )
		["("] = {
			add = { "( ", " )" },
			find = function()
				return require("nvim-surround.config").get_selection({
					motion = "a(",
				})
			end,
			delete = "^(%s*%()().-(%s*%)%s*)$",
		},

		-- { hello }
		["{"] = {
			add = { "{ ", " }" },
			find = function()
				return require("nvim-surround.config").get_selection({
					motion = "a{",
				})
			end,
			delete = "^(%s*%{)().-(%s*%}%s*)$",
		},

		-- [ hello ]
		["["] = {
			add = { "[ ", " ]" },
			find = function()
				return require("nvim-surround.config").get_selection({
					motion = "a[",
				})
			end,
			delete = "^(%s*%[)().-(%s*%]%s*)$",
		},

		-- HTML tags
		["t"] = {
			add = function()
				local tag = require("nvim-surround.config").get_input("Tag: ")

				if tag then
					return {
						{ "<" .. tag .. ">" },
						{ "</" .. tag .. ">" },
					}
				end
			end,

			find = function()
				return require("nvim-surround.config").get_selection({
					motion = "at",
				})
			end,

			delete = "^<.->().-</.->$",
		},

		-- functions
		["f"] = {
			add = function()
				local name = require("nvim-surround.config").get_input("Function: ")

				if name then
					return {
						{ name .. "(" },
						{ ")" },
					}
				end
			end,

			find = function()
				return require("nvim-surround.config").get_selection({
					pattern = "[^=%s%(%){}]+%b()",
				})
			end,

			delete = "^(.-%()().-(%))()$",
		},
	},

	aliases = {
		a = ">",
		b = ")",
		B = "}",
		r = "]",

		q = {
			'"',
			"'",
			"`",
		},

		s = {
			"}",
			"]",
			")",
			">",
			'"',
			"'",
			"`",
		},
	},
})
