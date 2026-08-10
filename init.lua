require 'deps'
require 'utils'

local g = vim.g

require 'gitconf'
require 'oilconf'
require 'atoneconf'
require 'undodirconf'
require 'harpoonconf'
require 'surroundconf'
require 'masonconf'
require 'visualconf'
require 'autopairconf'
require 'leapconf'
require 'multicursorconf'
require 'renamerconf'
require 'dapconf'
require 'hotreloadconf'
require 'notifyconf'


local autoCommands = {
	open_folds = {
		{ "BufReadPost,FileReadPost", "*", "normal zR" }
	},
	hide_tabline = {
		{ 'BufEnter', '*', function()
			vim.opt.showtabline = 2
			if vim.bo.filetype == 'oil' then
				vim.opt.showtabline = 1
				return
			end
			if vim.bo.filetype == 'spaceport' then
				vim.opt.showtabline = 1
				return
			end
		end }
	},
	spaceport_enter = {
		{ 'User', 'SpaceportEnter', function()
			vim.opt.showtabline = 1
		end }
	},
	spaceport_leave = {
		{ 'User', 'SpaceportDonePre', function()
			vim.bo.buflisted = false
			local success, _ = pcall(vim.api.nvim_buf_delete, 1, { unload = false })
			if not success then
				return
			end
		end }
	},
	treesitter_start = {
		{ 'FileType', '*', function()
			if vim.bo.filetype == 'oil' then
				return
			end

			local success, _ = pcall(vim.treesitter.start)
			if not success then return end
			vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
			vim.wo[0][0].foldmethod = 'expr'
			vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end }
	},
	lsp_start = {
		{ 'LspAttach', '*', function(args)
			local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
			if client:supports_method('textDocument/implementation') then
				-- Create a keymap for vim.lsp.buf.implementation ...
			end
			-- Enable auto-completion. Note: Use CTRL-Y to select an item. |complete_CTRL-Y|
			if client:supports_method('textDocument/completion') then
				-- Optional: trigger autocompletion on EVERY keypress. May be slow!
				-- local chars = {}; for i = 32, 126 do table.insert(chars, string.char(i)) end
				-- client.server_capabilities.completionProvider.triggerCharacters = chars
				vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
			end
			-- Auto-format ("lint") on save.
			-- Usually not needed if server supports "textDocument/willSaveWaitUntil".
			if not client:supports_method('textDocument/willSaveWaitUntil')
				and client:supports_method('textDocument/formatting') then
				vim.api.nvim_create_autocmd('BufWritePre', {
					group = vim.api.nvim_create_augroup('my.lsp', { clear = false }),
					buffer = args.buf,
					callback = function()
						vim.lsp.buf.format({ bufnr = args.buf, id = client.id, timeout_ms = 1000 })
					end,
				})
			end
		end }
	}
}

Utils.nvim_create_augroups(autoCommands)

g.no_plugin_maps = true

vim.env.CC       = "clang"
vim.env.CXX      = "clang++"
vim.diagnostic.config({ virtual_lines = true, underline = true, update_in_insert = true, signs = true })
