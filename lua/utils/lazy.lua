local M = {}

---@param fn fun(...): any
---@return fun(...): any
function M.once(fn)
  local done, res = false, nil
  return function(...)
    if not done then
      done = true
      res = fn(...)
    end
    return res
  end
end

---Runs `fn` once, on the first matching autocmd.
---@param events string|string[]
---@param fn fun()
---@param opts? { pattern?: string|string[] }
function M.on(events, fn, opts)
  local run = M.once(fn)
  vim.api.nvim_create_autocmd(events, {
    pattern = opts and opts.pattern,
    once = true,
    callback = function() run() end,
  })
end

---Placeholder keymaps: the first press runs `fn`, then replays the key against the real mapping.
---@param keys (string|{ [1]: string, mode?: string|string[], desc?: string })[]
---@param fn fun()
function M.on_keys(keys, fn)
  local run = M.once(fn)
  local placed = {}
  for _, spec in ipairs(keys) do
    local lhs = type(spec) == 'string' and spec or spec[1]
    local mode = type(spec) == 'table' and spec.mode or 'n'
    local desc = type(spec) == 'table' and spec.desc or nil
    placed[#placed + 1] = { mode, lhs }
    vim.keymap.set(mode, lhs, function()
      for _, p in ipairs(placed) do
        pcall(vim.keymap.del, p[1], p[2])
      end
      run()
      local count = vim.v.count > 0 and vim.v.count or ''
      vim.api.nvim_feedkeys(count .. vim.api.nvim_replace_termcodes(lhs, true, true, true), 'm', false)
    end, { desc = desc })
  end
end

---Placeholder user commands: the first call runs `fn`, then re-runs the command with its args, bang and range.
---@param names string|string[]
---@param fn fun()
function M.on_cmd(names, fn)
  names = type(names) == 'table' and names or { names }
  local run = M.once(function()
    for _, name in ipairs(names) do
      pcall(vim.api.nvim_del_user_command, name)
    end
    fn()
  end)
  for _, name in ipairs(names) do
    vim.api.nvim_create_user_command(name, function(o)
      run()
      vim.cmd { cmd = name, args = o.fargs, bang = o.bang, range = o.range > 0 and { o.line1, o.line2 } or nil }
    end, {
      nargs = '*',
      bang = true,
      range = true,
      complete = function(_, line)
        run()
        return vim.fn.getcompletion(line, 'cmdline')
      end,
    })
  end
end

---Runs `fn` right after startup (VimEnter; headless included), off the critical path.
---@param fn fun()
function M.after_ui(fn)
  if vim.v.vim_did_enter == 1 then return vim.schedule(fn) end
  vim.api.nvim_create_autocmd('VimEnter', { once = true, callback = function() vim.schedule(fn) end })
end

return M
