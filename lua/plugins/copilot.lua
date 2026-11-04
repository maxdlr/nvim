vim.pack.add { Gh 'zbirenbaum/copilot.lua' }

require('copilot').setup {
  suggestion = {
    enabled = true,
    auto_trigger = true,
    debounce = 75,
    hide_during_completion = false,
    keymap = {
      accept = '<M-h>',
      accept_word = '<M-l>',
      -- accept_line = '€',
      -- next = 'Ï',
      -- prev = 'È',
      -- dismiss = '∂',
    },
  },
  panel = { enabled = false },
  should_attach = function(bufnr, bufname)
    local filetype = vim.bo[bufnr].filetype

    -- if filetype == 'AgenticInput' then return true end

    -- Delegate to default behavior for all other buffers
    local default_should_attach = require('copilot.config.should_attach').default
    return default_should_attach(bufnr, bufname)
  end,
}
