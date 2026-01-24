-- Persistent undo (create ~/.undodir if missing)
local undodir = vim.fn.expand("~/.undodir") -- expands ~ to full home path

-- Create the directory if it doesn't exist (recursive, cross-platform)
if vim.fn.isdirectory(undodir) == 0 then
    vim.fn.mkdir(undodir, "p") -- "p" = create parents if needed
end

-- Now set the options
vim.opt.undodir  = undodir
vim.opt.undofile = true -- enable persistent undo
