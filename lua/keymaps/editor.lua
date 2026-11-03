vim.keymap.set('n', '<M-j>', ':m .+1<CR>==', { desc = 'move line down' })
vim.keymap.set('n', '<M-k>', ':m .-2<CR>==', { desc = 'move line up' })

vim.keymap.set('v', '<M-j>', ":m '>+1<CR>gv=gv", { desc = 'move selection down' })
vim.keymap.set('v', '<M-k>', ":m '<-2<CR>gv=gv", { desc = 'move selection up' })

vim.keymap.set('i', '<M-j>', '<Esc>:m .+1<CR>==gi', { desc = 'move line down' })
vim.keymap.set('i', '<M-k>', '<Esc>:m .-2<CR>==gi', { desc = 'move line up' })

vim.keymap.set({ 'n', 'x' }, '<PageDown>', '5j', { desc = 'Scroll down 5 lines' })
vim.keymap.set({ 'n', 'x' }, '<PageUp>', '5k', { desc = 'Scroll up 5 lines' })

vim.keymap.set('i', '<PageDown>', '<C-o>5j', { desc = 'Scroll down 5 lines' })
vim.keymap.set('i', '<PageUp>', '<C-o>5k', { desc = 'Scroll up 5 lines' })
