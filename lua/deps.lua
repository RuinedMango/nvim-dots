local vim = vim
local Plug = vim.fn['plug#']

vim.call('plug#begin')
Plug('bluz71/vim-moonfly-colors', { ['as'] = 'moonfly' })
Plug('nvimdev/dashboard-nvim')

Plug('junegunn/fzf', {
	['do'] = function()
		vim.fn['fzf#install']()
	end
})
Plug('ibhagwan/fzf-lua')

Plug('XXiaoA/atone.nvim')
Plug('smoka7/multicursors.nvim')

Plug('tpope/vim-fugitive')

Plug('stevearc/oil.nvim')
Plug('JezerM/oil-lsp-diagnostics.nvim')
Plug('benomahony/oil-git.nvim')

Plug('altermo/ultimate-autopair.nvim')
Plug('kylechui/nvim-surround')

Plug('nvim-lua/plenary.nvim')
Plug('nvimtools/hydra.nvim')

Plug('ThePrimeagen/harpoon', { ['branch'] = 'harpoon2' })

Plug('nvim-treesitter/nvim-treesitter', {
	['do'] = function()
		vim.cmd('TSUpdate')
	end
})
Plug('nvim-treesitter/nvim-treesitter-textobjects', { ['branch'] = 'main' })
Plug('williamboman/mason.nvim')
Plug('williamboman/mason-lspconfig.nvim')
Plug('neovim/nvim-lspconfig')

Plug('JefferyBoy/renamer.nvim')
vim.call('plug#end')
