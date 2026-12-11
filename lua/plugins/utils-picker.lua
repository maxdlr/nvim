local honcho = require 'honcho'
local picker = honcho.picker

local removeOrphanPlugins = function()
  local orphans = vim.iter(vim.pack.get()):filter(function(x) return not x.active end):map(function(x) return x.spec.name end):totable()

  if #orphans == 0 then
    vim.notify('No inactive plugins to remove', vim.log.levels.INFO)
    return
  end

  honcho.confirm {
    title = string.format('Delete %d inactive plugin(s) from disk?', #orphans),
    lines = orphans,
    label = 'Delete',
    on_confirm = function()
      vim.pack.del(orphans)
      vim.notify(string.format('Removed %d plugin(s): %s', #orphans, table.concat(orphans, ', ')), vim.log.levels.INFO)
    end,
  }
end

-- Fetches over SSH while the plugins stay declared with https URLs: GitHub can block
-- https from an IP (403 "Access to this site has been restricted") while SSH still works.
-- vim.pack hands every git call Neovim's environment, and waits for the fetches before
-- returning, so the rewrite lasts for this update only.
---@param names? string[] nil updates every plugin
local function updatePluginsOverSsh(names)
  local count = tonumber(vim.env.GIT_CONFIG_COUNT) or 0
  local saved = { vim.env.GIT_CONFIG_COUNT, vim.env['GIT_CONFIG_KEY_' .. count], vim.env['GIT_CONFIG_VALUE_' .. count] }
  vim.env['GIT_CONFIG_KEY_' .. count] = 'url.git@github.com:.insteadOf'
  vim.env['GIT_CONFIG_VALUE_' .. count] = 'https://github.com/'
  vim.env.GIT_CONFIG_COUNT = tostring(count + 1)
  local ok, err = pcall(vim.pack.update, names)
  vim.env.GIT_CONFIG_COUNT, vim.env['GIT_CONFIG_KEY_' .. count], vim.env['GIT_CONFIG_VALUE_' .. count] = saved[1], saved[2], saved[3]
  if not ok then error(err, 0) end
end

-- 'maxdlr/honcho.nvim', 'honcho.nvim', 'honcho' and the full URL all reduce to the
-- same key as the plugin's name or its owner/repo.
---@param value string
---@return string
local function pluginKey(value)
  local key = vim.trim(value):lower():gsub('/+$', ''):gsub('%.git$', ''):gsub('%.nvim$', '')
  return key
end

---@param query string
---@return string[] names exact matches, or else every plugin containing the query
local function findPlugins(query)
  local wanted = pluginKey(query)
  local repo_query = wanted:match '([^/:]+/[^/]+)$'
  local exact, partial = {}, {}
  for _, plugin in ipairs(vim.pack.get()) do
    local name = plugin.spec.name
    local repo = pluginKey(plugin.spec.src):match '([^/:]+/[^/]+)$'
    if (repo_query and repo_query == repo) or wanted == pluginKey(name) then
      table.insert(exact, name)
    elseif (repo or name:lower()):find(wanted, 1, true) then
      table.insert(partial, name)
    end
  end
  return #exact > 0 and exact or partial
end

local function updatePluginByName()
  vim.ui.input({ prompt = 'Update plugin: ' }, function(input)
    if not input or vim.trim(input) == '' then return end
    local names = findPlugins(input)
    if #names == 0 then
      vim.notify('No plugin matches "' .. input .. '"', vim.log.levels.WARN)
    elseif #names == 1 then
      updatePluginsOverSsh(names)
    else
      local items = vim.tbl_map(function(name)
        return { label = name, action = function() updatePluginsOverSsh { name } end }
      end, names)
      table.insert(items, honcho.separator())
      table.insert(items, {
        label = string.format('Update all %d matches', #names),
        color = '#D1FF1B',
        action = function() updatePluginsOverSsh(names) end,
      })
      honcho.menu('Update which plugin?', items, { border_color = '#D1FF1B' })
    end
  end)
end

local cmds = {
  {
    icon = '󱐥',
    label = 'Update plugins',
    -- function() vim.pack.update() end,
    action = updatePluginsOverSsh,
    color = '#D1FF1B',
  },
  {
    icon = '󱐥',
    label = 'Update plugin…',
    desc = 'by name',
    action = updatePluginByName,
    color = '#D1FF1B',
  },
  {
    icon = '󱐥',
    label = 'Remove inactive plugins',
    action = removeOrphanPlugins,
    color = '#D1FF1B',
  },

  honcho.separator 'Files',
  {
    icon = '',
    label = 'Copy File Name',
    action = function()
      local path = vim.fn.expand '%:t:r'
      vim.fn.setreg('+', path)
      vim.notify('Copied: ' .. path, vim.log.levels.INFO)
    end,
    color = '#FFA41B',
  },
  {
    icon = '',
    label = 'Copy File Path',
    action = function()
      local path = vim.fn.expand '%'
      vim.fn.setreg('+', path)
      vim.notify('Copied: ' .. path, vim.log.levels.INFO)
    end,
    color = '#FFA41B',
  },

  honcho.separator 'Other',
  {
    icon = '',
    label = 'Toggle CsvView',
    action = function() vim.cmd [[CsvViewToggle delimiter=; display_mode=border header_lnum=1]] end,
    color = '#9479FF',
  },
  {
    icon = '',
    label = 'Digraphs',
    action = 'digraphs',
    color = '#9479FF',
  },
}

vim.keymap.set('n', '<leader>$', picker('Utils', cmds, { border_color = '#D1FF1B' }))
