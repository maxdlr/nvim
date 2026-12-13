-- You can add your own plugins here or in other files in this directory!
--  I promise not to create any merge conflicts in this directory :)
--
-- See the kickstart.nvim README for more information

-- Load snacks first (other plugins may trigger vim.pack confirm which uses Snacks picker)
require 'plugins.snacks'

vim.pack.add {
  Gh 'nvim-lua/plenary.nvim',
  Gh 'nvim-telescope/telescope.nvim',
  { src = Gh 'maxdlr/honcho.nvim', version = 'main' },
  Gh 'mrjones2014/smart-splits.nvim',
}

local lazy = require 'utils.lazy'

---Plugin files nothing needs before the first screen: loaded right after VimEnter.
---Every other file loads eagerly, in directory order.
---@type table<string, true>
local deferred = { mini = true, lualine = true, copilot = true, multicursor = true, ['nvim-scrollbar'] = true }

-- Iterate over all Lua files in the plugins directory and load them
local plugins_dir = vim.fs.joinpath(vim.fn.stdpath 'config', 'lua', 'plugins')
for file_name, type in vim.fs.dir(plugins_dir) do
  if type == 'file' and file_name:match '%.lua$' and file_name ~= 'init.lua' and file_name ~= 'snacks.lua' and file_name ~= 'snacks-explorer.lua' then
    local module = file_name:gsub('%.lua$', '')
    -- pcall so one broken plugin file (e.g. a breaking upstream update) doesn't
    -- abort the loop and silently skip every plugin loaded after it.
    local function load()
      local ok, err = pcall(require, 'plugins.' .. module)
      if not ok then vim.schedule(function() vim.notify(('Failed to load plugins.%s:\n%s'):format(module, err), vim.log.levels.ERROR) end) end
    end
    if deferred[module] then lazy.after_ui(load) else load() end
  end
end
