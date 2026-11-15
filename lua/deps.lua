local vim = vim
local Plug = vim.fn["plug#"]

vim.call("plug#begin")
Plug("folke/tokyonight.nvim")
Plug("CWood-sdf/spaceport.nvim")
Plug("nvim-lualine/lualine.nvim")
Plug("akinsho/bufferline.nvim")
Plug("rcarriga/nvim-notify")
Plug("nvim-tree/nvim-web-devicons")

Plug("lewis6991/gitsigns.nvim")
Plug("tpope/vim-fugitive")

Plug("junegunn/fzf", {
	["do"] = function()
		vim.fn["fzf#install"]()
	end,
})
Plug("ibhagwan/fzf-lua")
Plug("GooseRooster/cairn.nvim")
Plug("https://codeberg.org/andyg/leap.nvim.git")

Plug("stevearc/oil.nvim")
Plug("JezerM/oil-lsp-diagnostics.nvim")
Plug("malewicz1337/oil-git.nvim")

Plug("XXiaoA/atone.nvim")
Plug("smoka7/multicursors.nvim")
Plug("altermo/ultimate-autopair.nvim")
Plug("kylechui/nvim-surround")
Plug("MunifTanjim/nui.nvim")
Plug("m4xshen/hardtime.nvim")

Plug("nvim-lua/plenary.nvim")
Plug("nvimtools/hydra.nvim")
Plug("folke/which-key.nvim")
Plug("Zeioth/hot-reload.nvim")
Plug("A-raj468/pomo.nvim")
Plug("reybits/scratch.nvim")

Plug("mfussenegger/nvim-jdtls")
Plug("nvim-neotest/neotest")
Plug("nvim-neotest/nvim-nio")
Plug("rcasia/neotest-java", {
	["do"] = function()
		vim.cmd("NeotestJava setup")
	end,
})
Plug("Issafalcon/neotest-dotnet")
Plug("stevearc/overseer.nvim")
Plug("saghen/blink.lib")
Plug("saghen/blink.cmp")
Plug("rafamadriz/friendly-snippets")

Plug("nvim-treesitter/nvim-treesitter", {
	["do"] = function()
		vim.cmd("TSUpdate")
	end,
})
Plug("nvim-treesitter/nvim-treesitter-textobjects", { ["branch"] = "main" })
Plug("nvim-treesitter/nvim-treesitter-context")

Plug("williamboman/mason.nvim")
Plug("williamboman/mason-lspconfig.nvim")
Plug("jay-babu/mason-nvim-dap.nvim")
Plug("neovim/nvim-lspconfig")
Plug("mfussenegger/nvim-dap")
Plug("theHamsta/nvim-dap-virtual-text")
Plug("filipdutescu/renamer.nvim")

Plug("akinsho/toggleterm.nvim")

Plug("stevearc/conform.nvim")

Plug("rmagatti/auto-session")

Plug("folke/todo-comments.nvim")
Plug("nickjvandyke/opencode.nvim")
Plug("milanglacier/minuet-ai.nvim")
vim.call("plug#end")
