require 'deps'
require 'utils'

local cmd = vim.cmd
local g = vim.g

require 'oildir'

cmd('colorscheme moonfly')

cmd('set tabstop=4')
cmd('set shiftwidth=4')

cmd('set number')

cmd('set nowrap')

local autoCommands = {
    open_folds = {
        {"BufReadPost,FileReadPost", "*", "normal zR"}
    },
	save_format = {
		{'BufWritePre', '*', 'lua vim.lsp.buf.format()'}
	},
	treesitter_start = {
		{'FileType', '<filetype>', 'lua vim.treesitter.start()'}
	},
}

utils.nvim_create_augroups(autoCommands)

g.no_plugin_maps = true

vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "nvim_treesitter#foldexpr()"
vim.o.completeopt = "menuone,noinsert,fuzzy"
vim.keymap.set('n', '<leader><F5>', vim.cmd.UndotreeToggle)

vim.opt.undodir = os.getenv('HOME') .. "/.undodir"
vim.opt.undofile = true

require("ultimate-autopair").setup()
require("nvim-surround").setup()

vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.wo[0][0].foldmethod = 'expr'
vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

require("mason").setup()
require("mason-lspconfig").setup()

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)

    if client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, args.buf, {autotrigger = true})
    end
  end,
})
vim.diagnostic.config({ virtual_lines = true })

local pumMaps = {
  ['<Tab>'] = '<C-n>',
  ['<S-Tab>'] = '<C-p>',
  ['<Down>'] = '<C-n>',
  ['<Up>'] = '<C-p>',
  ['<CR>'] = '<C-y>',
}
for insertKmap, pumKmap in pairs(pumMaps) do
  vim.keymap.set('i', insertKmap, function()
    return vim.fn.pumvisible() == 1 and pumKmap or insertKmap
  end, { expr = true })
end

vim.g.dirvish_git_icons = {
    modified = '🖋️',
    staged = '✅',
    renamed = '➜',
    unmerged = '❌',
    ignored = '🙈',
    untracked = '❓',
    file = '📄',
    directory = '📁',
}

local harpoon = require("harpoon")

-- REQUIRED
harpoon.setup()
-- REQUIRED

vim.keymap.set("n", "<leader>a", function() harpoon.list().add() end)
vim.keymap.set("n", "<C-e>", function() harpoon.ui.toggle_quick_menu(harpoon.list()) end)

vim.keymap.set("n", "<C-h>", function() harpoon.list().select(1) end)
vim.keymap.set("n", "<C-t>", function() harpoon.list().select(2) end)
vim.keymap.set("n", "<C-n>", function() harpoon.list().select(3) end)
vim.keymap.set("n", "<C-s>", function() harpoon.list().select(4) end)

-- Toggle previous & next buffers stored within Harpoon list
vim.keymap.set("n", "<C-S-P>", function() harpoon.list().prev() end)
vim.keymap.set("n", "<C-S-N>", function() harpoon.list().next() end)
