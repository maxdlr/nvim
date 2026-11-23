-- sess_b1c1c521-3049-4fb3-b0bf-c827df275ca1
vim.pack.add { Gh 'folke/sidekick.nvim' }
require('sidekick').setup {
  cli = {
    win = {
      layout = 'right',
      float = { width = 0.9, height = 0.9 },
      split = { width = 80, height = 20 },
      keys = {
        normal_mode = { '<c-q>', 'stopinsert', mode = 't' },
      },
    },
    tools = {
      kiro = {
        cmd = { 'kiro-cli' },
        is_proc = '\\<kiro\\>',
        url = 'https://kiro.dev',
      },

      aider = {},
    },
    mux = {
      backend = 'tmux',
      enabled = true,
      create = 'window',
    },
  },
}

local function kill_session(state)
  if not state or not state.session then return end
  local Session = require 'sidekick.cli.session'
  local session = state.session

  pcall(Session.detach, session)
  if state.terminal then pcall(function() state.terminal:close() end) end

  local backend = session.mux_backend or session.backend
  if backend == 'tmux' then
    if session.tmux_pane_id then
      vim.system { 'tmux', 'kill-pane', '-t', session.tmux_pane_id }
    elseif session.mux_session then
      vim.system { 'tmux', 'kill-session', '-t', session.mux_session }
    end
  elseif backend == 'zellij' then
    if session.mux_session then vim.system { 'zellij', 'delete-session', '--force', session.mux_session } end
  else
    -- plain terminal backend: terminate the tool processes directly
    for _, pid in ipairs(session.pids or {}) do
      pcall(vim.uv.kill, pid, 'sigterm')
    end
  end

  vim.notify(('Killed sidekick session `%s`'):format(state.tool.name), vim.log.levels.INFO)
end

local function select_session()
  require('sidekick.cli.ui.select').select {
    filter = { started = true },
    cb = function(state)
      if state then require('sidekick.cli').toggle { name = state.tool.name, focus = true } end
    end,
  }
end

local function kill_pick()
  require('sidekick.cli.ui.select').select {
    filter = { started = true },
    cb = function(state)
      if state then kill_session(state) end
    end,
  }
end

local function kill_all()
  local states = require('sidekick.cli.state').get { started = true }
  if vim.tbl_isempty(states) then
    vim.notify('No sidekick sessions to kill', vim.log.levels.INFO)
    return
  end
  for _, state in ipairs(states) do
    kill_session(state)
  end
end

local function resume_id(id)
  if not id or id == '' then return end

  local existing = require('sidekick.cli.state').get { name = 'kiro', started = true }
  for _, s in ipairs(existing) do
    kill_session(s)
  end

  local Config = require 'sidekick.config'
  Config.cli.tools.kiro.cmd = { 'kiro-cli', '--resume-id', id }

  local toggle = function() require('sidekick.cli').toggle { name = 'kiro', focus = true } end
  if vim.tbl_isempty(existing) then
    toggle()
  else
    vim.defer_fn(toggle, 150)
  end
end

local function kiro_resume()
  local state = require('sidekick.cli.state').get({ attached = true, terminal = true })[1]
  if state and state.terminal and state.terminal:is_focused() then state.terminal:blur() end

  vim.schedule(function() vim.ui.input({ prompt = 'Kiro session id to resume: ' }, resume_id) end)
end

local function kiro_sessions_picker()
  local cwd = require('sidekick.cli.session').cwd()

  local out = vim.system({ 'kiro-cli', 'chat', '--list-sessions', '--format', 'json' }, { text = true, cwd = cwd }):wait()
  if out.code ~= 0 then
    vim.notify('Failed to list kiro sessions:\n' .. (out.stderr or ''), vim.log.levels.ERROR)
    return
  end

  local ok, decoded = pcall(vim.json.decode, out.stdout or '')
  if not ok or type(decoded) ~= 'table' then
    vim.notify('Could not parse kiro session list', vim.log.levels.ERROR)
    return
  end

  local sessions = {}
  for _, env in ipairs(decoded) do
    vim.list_extend(sessions, env.sessions or {})
  end
  if vim.tbl_isempty(sessions) then
    vim.notify('No saved kiro sessions for this directory', vim.log.levels.INFO)
    return
  end

  table.sort(sessions, function(a, b) return (a.updatedAt or '') > (b.updatedAt or '') end)

  local items = {} ---@type table[]
  for i = 1, math.min(10, #sessions) do
    local s = sessions[i]
    local title = s.title and s.title ~= '' and s.title or '(no title)'
    items[#items + 1] = {
      idx = i,
      session_id = s.sessionId,
      text = ('%s %s %s'):format(title, s.sessionId or '', s.source or ''), -- matched against by the picker
      title = title,
      updated_at = s.updatedAt,
      source = s.source,
    }
  end

  Snacks.picker.pick {
    source = 'kiro_sessions',
    items = items,
    format = function(item)
      local when = (item.updated_at or ''):gsub('T', ' '):gsub('%..*$', '')
      return {
        { item.title, 'SnacksPickerLabel' },
        { '  ' },
        { when, 'SnacksPickerComment' },
        { '  ' },
        { '[' .. (item.source or '?') .. ']', 'SnacksPickerSpecial' },
      }
    end,
    confirm = function(picker, item)
      picker:close()
      if item then resume_id(item.session_id) end
    end,
  }
end

local map = vim.keymap.set

map('n', '<M-h>', function() require('sidekick').nes_jump_or_apply() end, { expr = true, desc = 'Goto/Apply Next Edit Suggestion' })

map('n', '<leader>ae', function() require('sidekick.nes').toggle() end, { desc = 'Toggle Next Edit Suggestions' })
map('n', '<leader>aa', function()
  require('sidekick.config').cli.tools.kiro.cmd = { 'kiro-cli' }
  require('sidekick.cli').toggle { name = 'kiro', focus = true }
end, { desc = 'Sidekick Toggle Kiro (default)' })
map('n', '<leader>ac', function() require('sidekick.cli').toggle { name = 'claude', focus = true } end, { desc = 'Sidekick Toggle Claude (default)' })
-- map('n', '<leader>ac', function() require('sidekick.cli').toggle { name = 'copilot', focus = true } end, { desc = 'Sidekick Toggle Copilot' })
map('n', '<leader>ar', kiro_resume, { desc = 'Sidekick Resume Kiro Session (by id)' })
map('n', '<leader>al', kiro_sessions_picker, { desc = 'Sidekick Recent Kiro Sessions (resume)' })
map('n', '<leader>aL', select_session, { desc = 'Sidekick Select Running Session (attach)' })

map('n', '<leader>as', function() require('sidekick.cli').select() end, { desc = 'Select CLI' })
map('n', '<leader>ad', function() require('sidekick.cli').close() end, { desc = 'Detach a CLI Session' })
map('n', '<leader>af', function() require('sidekick.cli').send { msg = '{file}' } end, { desc = 'Send File' })
map('x', '<leader>av', function() require('sidekick.cli').send { msg = '{selection}' } end, { desc = 'Send Visual Selection' })

-- map({ 'x', 'n' }, '<leader>at', function() require('sidekick.cli').send { msg = '{this}' } end, { desc = 'Send This' })
-- map('n', '<leader>au', function() require('sidekick').update() end, { expr = true, desc = 'Update Next Edit Suggestion' })
-- map({ 'n', 'x' }, '<leader>ap', function() require('sidekick.cli').prompt() end, { desc = 'Sidekick Select Prompt' })

map('n', '<leader>ax', kill_pick, { desc = 'Kill a CLI Session (incl. detached)' })
map('n', '<leader>aX', kill_all, { desc = 'Kill all CLI Sessions' })
