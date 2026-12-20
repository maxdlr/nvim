vim.pack.add {
  Gh 'folke/snacks.nvim',
  { src = Gh 'maxdlr/honcho.nvim', version = 'main' },
  { src = Gh 'maxdlr/kcrew.nvim', version = 'main' },
}

require('kcrew').setup {
  chat = { max_messages = 12 },
}

vim.keymap.set('n', '<leader>kk', '<cmd>Kcrew<cr>', { desc = 'Kcrew' })
vim.keymap.set('n', '<leader>kb', '<cmd>Kcrew bots<cr>', { desc = 'Kcrew bots' })

vim.keymap.set('n', '<leader>kc', '<cmd>Kcrew chat<cr>', { desc = 'Kcrew chat (last bot)' })
vim.keymap.set('n', '<leader>ki', '<cmd>Kcrew input<cr>', { desc = 'Kcrew write a message' })

-- vim.keymap.set('n', '<leader>ks', '<cmd>Kcrew stop<cr>', { desc = 'Kcrew stop the turn' })
-- vim.keymap.set('n', '<leader>kl', '<cmd>Kcrew log<cr>', { desc = 'Kcrew log' })
-- vim.keymap.set('n', '<leader>kh', '<cmd>checkhealth kcrew<cr>', { desc = 'Kcrew health' })
vim.keymap.set('n', '<leader>kn', '<cmd>Kcrew attention<cr>', { desc = 'Kcrew next bot waiting for me' })
-- vim.keymap.set('n', '<leader>k]', '<cmd>Kcrew next<cr>', { desc = 'Kcrew next bot' })
-- vim.keymap.set('n', '<leader>k[', '<cmd>Kcrew prev<cr>', { desc = 'Kcrew previous bot' })

vim.keymap.set('x', '<leader>km', ':Kcrew send selection<cr>', { desc = 'Kcrew send the selection to a bot' })
vim.keymap.set('n', '<leader>kf', '<cmd>Kcrew send file<cr>', { desc = 'Kcrew send this file path to a bot' })
vim.keymap.set('n', '<leader>kd', '<cmd>Kcrew send diagnostics<cr>', { desc = 'Kcrew send the diagnostics to a bot' })

-- vim.keymap.set('n', '<leader>km', '<cmd>Kcrew mute 30m<cr>', { desc = 'Kcrew mute notifications 30 min' })
-- vim.keymap.set('n', '<leader>kM', '<cmd>Kcrew mute off<cr>', { desc = 'Kcrew unmute notifications' })
