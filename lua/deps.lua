local vim = vim
local Plug = vim.fn['plug#']

vim.call('plug#begin')
Plug('bluz71/vim-moonfly-colors', { ['as'] = 'moonfly' })
Plug('CWood-sdf/spaceport.nvim')
Plug('lewis6991/gitsigns.nvim')
Plug('nvim-lualine/lualine.nvim')
Plug('romgrk/barbar.nvim')
Plug('rcarriga/nvim-notify')
Plug('nvim-tree/nvim-web-devicons')

Plug('junegunn/fzf', {
	['do'] = function()
		vim.fn['fzf#install']()
	end
})
Plug('ibhagwan/fzf-lua')

Plug('https://codeberg.org/andyg/leap.nvim.git')
Plug('XXiaoA/atone.nvim')
Plug('smoka7/multicursors.nvim')

Plug('tpope/vim-fugitive')

Plug('stevearc/oil.nvim')
Plug('JezerM/oil-lsp-diagnostics.nvim')
Plug('malewicz1337/oil-git.nvim')

Plug('altermo/ultimate-autopair.nvim')
Plug('kylechui/nvim-surround')

Plug('nvim-lua/plenary.nvim')
Plug('nvimtools/hydra.nvim')

Plug('Zeioth/hot-reload.nvim')

Plug('ThePrimeagen/harpoon', { ['branch'] = 'harpoon2' })

Plug('nvim-treesitter/nvim-treesitter', {
	['do'] = function()
		vim.cmd('TSUpdate')
	end
})
Plug('nvim-treesitter/nvim-treesitter-textobjects', { ['branch'] = 'main' })
Plug('nvim-treesitter/nvim-treesitter-context')
Plug('williamboman/mason.nvim')
Plug('williamboman/mason-lspconfig.nvim')
Plug('jay-babu/mason-nvim-dap.nvim')
Plug('neovim/nvim-lspconfig')
Plug('mfussenegger/nvim-dap')
Plug('theHamsta/nvim-dap-virtual-text')

Plug('filipdutescu/renamer.nvim')
vim.call('plug#end')
