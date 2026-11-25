-- neon.nvim is added here too so `neon.colors` resolves regardless of the order
-- plugins/init.lua happens to load files in (vim.fs.dir order isn't guaranteed).
vim.pack.add { Gh 'Zeioth/neon.nvim', Gh 'petertriho/nvim-scrollbar' }

local colors = require 'neon.colors'

-- nvim-scrollbar v2 config shape (see docs/migration.md in the plugin)
require('scrollbar').setup {
  marks = {
    Search = { highlight = { fg = colors.orange } },
    Error = { highlight = { fg = colors.error } },
    Warn = { highlight = { fg = colors.warning } },
    Info = { highlight = { fg = colors.warning } },
    Hint = { highlight = { fg = colors.hint } },
    Misc = { highlight = { fg = colors.purple } },
  },
  scrollbar = {
    thumb = {
      highlight = { bg = colors.bg_highlight },
    },
  },
}
