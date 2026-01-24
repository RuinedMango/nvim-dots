local vim = vim
local api = vim.api

utils = {}
-- function to create a list of commands and convert them to autocommands
-------- This function is taken from https://github.com/norcalli/nvim_utils
function utils.nvim_create_augroups(definitions)
    for group_name, definition in pairs(definitions) do
        local augroup = api.nvim_create_augroup(group_name, { clear = true })

        for _, def in ipairs(definition) do
            -- def is { events, pattern, command_or_callback, opts? }
            local events  = def[1]
            local pattern = def[2]
            local action  = def[3]
            local opts    = def[4] or {}

            if type(action) == "function" then
                -- create with callback so we get args table
                api.nvim_create_autocmd(vim.split(events, ","), vim.tbl_extend("force", {
                    group = augroup,
                    pattern = pattern,
                    callback = function(ev) action(ev) end,
                }, opts))
            else
                -- treat as plain command string (legacy)
                api.nvim_create_autocmd(vim.split(events, ","), vim.tbl_extend("force", {
                    group = augroup,
                    pattern = pattern,
                    command = action, -- string
                }, opts))
            end
        end
    end
end
