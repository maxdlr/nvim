vim.pack.add {
  Gh 'nvim-lua/plenary.nvim',
  Gh 'folke/snacks.nvim',
  { src = Gh 'maxdlr/prs.nvim', version = 'main' },
}

local pr = require 'prs'

pr.setup {
  threads = {
    -- Faint background of each review thread's box, by state (hex). false: no tint.
    background = { open = '#58A6FF', resolved = '#8B949E' },
  },
}

vim.keymap.set('n', '<leader>gp', function() pr.menu() end, { desc = 'PR commands' })
vim.keymap.set('n', '<leader>gd', function() pr.diff() end, { desc = 'PR diff' })
