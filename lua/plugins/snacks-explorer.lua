---@diagnostic disable: undefined-global
-- Everything explorer-related for snacks.nvim. Required from lua/plugins/snacks.lua, which
-- plugs `M.opts` into `explorer` and `M.source` into `picker.sources.explorer`.
local M = {}

-- Design cues: any entry whose ABSOLUTE path matches `regex` (Vim regex syntax; anchor with
-- `/name$` or `/name(/|$)`, otherwise parent dirs like ~/dev-folder match too) gets the listed cues. First matching rule wins. Every cue is optional:
--   hl     highlight attrs for the name (fg, bg, bold, italic, underline, strikethrough, ...)
--   icon   replaces the file/folder icon          icon_hl  attrs for that icon (defaults to `hl`)
--   badge  virtual text shown after the name      badge_hl attrs for that badge (defaults to `hl`)
-- Rules also override the dimmed look of hidden/ignored entries.
local RULES = {
  { regex = [[\v(^|/)\.env(\..*)?$]], hl = { fg = '#30E3E3' }, icon = '󰌋', badge = 'secrets' },
  { regex = [[\v(^|/)\.kiro(/|$)]], hl = { fg = '#bb9af7' }, icon_hl = { fg = '#bb9af7' } },
  -- contents of any dev folder (the folder itself is matched by the `/dev$` rule below)
  { regex = [[\v/dev/]], hl = { fg = '#8FA83A' } },
  { regex = [[\v/dev$]], hl = { fg = '#C6E354', bold = true }, icon = '' },
}

local HL_KEYS = { 'hl', 'icon_hl', 'badge_hl' }

local function group_name(index, key) return ('SnacksExplorerRule%d_%s'):format(index, key) end

local function define_highlights()
  for i, rule in ipairs(RULES) do
    for _, key in ipairs(HL_KEYS) do
      -- icon/badge fall back to the name's attrs
      local attrs = rule[key] or rule.hl
      if attrs then
        vim.api.nvim_set_hl(0, group_name(i, key), attrs)
        rule['_' .. key] = group_name(i, key)
      end
    end
  end
end

for _, rule in ipairs(RULES) do
  rule.regex = vim.regex(rule.regex)
end
define_highlights()
-- colorschemes wipe custom groups on load, so re-create them
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('SnacksExplorerRules', { clear = true }),
  callback = define_highlights,
})

---@param item snacks.picker.Item
---@param picker snacks.Picker
local function format(item, picker)
  local ret = Snacks.picker.format.file(item, picker)
  if not item.file then return ret end
  for _, rule in ipairs(RULES) do
    if rule.regex:match_str(item.file) then
      for idx, seg in ipairs(ret) do
        if seg.field == 'file' then
          if rule._hl then seg[2] = rule._hl end
          local icon = ret[idx - 1]
          if icon and icon.virtual then
            if rule.icon then icon[1] = Snacks.picker.util.align(rule.icon, 2) end
            if rule._icon_hl then icon[2] = rule._icon_hl end
          end
          if rule.badge then table.insert(ret, idx + 1, { ' ' .. rule.badge, rule._badge_hl, virtual = true }) end
          break
        end
      end
      break
    end
  end
  return ret
end

---@type snacks.explorer.Config
M.opts = {
  list = {
    keys = {
      ['<C-p>'] = 'focus_preview',
    },
  },
}

---@type snacks.picker.explorer.Config
M.source = {
  format = format,
  include = {
    '/.env',
    '/.env.*',
    '/.kiro',
    '/.kiro/**',
    '/.github',
    '/.github/**',
    '/dev',
  },
  win = {
    list = {
      keys = {
        ['<C-p>'] = 'focus_preview',
        -- the explorer list is a floating window, so smart-splits can't walk out of it
        -- on its own; call it directly to keep <C-h/j/k/l> consistent with split navigation
        ['<C-h>'] = function() require('smart-splits').move_cursor_left() end,
        ['<C-j>'] = function() require('smart-splits').move_cursor_down() end,
        ['<C-k>'] = function() require('smart-splits').move_cursor_up() end,
        ['<C-l>'] = function() require('smart-splits').move_cursor_right() end,
      },
    },
  },
}

-- replace with an autocommand
vim.keymap.set('n', '<leader>e', function() Snacks.explorer() end, { desc = 'Explorer' })
vim.keymap.set('n', '<leader>E', function() Snacks.explorer.reveal() end, { desc = 'Explorer (reveal file)' })

return M
