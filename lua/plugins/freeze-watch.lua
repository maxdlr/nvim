---Freeze watcher: logs each main-loop stall over `THRESHOLD_MS` to `LOG`, with what was on screen.
---A 100 ms timer that fires late means the loop was blocked; the log is written asynchronously.
---Read it with `:e ~/.local/state/nvim/freeze.log`. Delete this file to turn it off.

local INTERVAL_MS = 100
local THRESHOLD_MS = 200
local LOG = vim.fs.joinpath(vim.fn.stdpath 'state', 'freeze.log')

---@return string
local function screen()
  local parts = {}
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    local float = vim.api.nvim_win_get_config(win).relative ~= ''
    table.insert(parts, string.format(
      '%s%s:%d',
      float and '~' or '',
      vim.bo[buf].filetype ~= '' and vim.bo[buf].filetype or vim.bo[buf].buftype,
      vim.api.nvim_buf_line_count(buf)
    ))
  end
  return table.concat(parts, ' ')
end

---@param line string
local function append(line)
  vim.uv.fs_open(LOG, 'a', 420, function(err, fd)
    if err or not fd then return end
    vim.uv.fs_write(fd, line .. '\n', -1, function() vim.uv.fs_close(fd) end)
  end)
end

local last = vim.uv.hrtime()
local timer = vim.uv.new_timer()
if timer then
  timer:start(INTERVAL_MS, INTERVAL_MS, vim.schedule_wrap(function()
    local now = vim.uv.hrtime()
    local late = (now - last) / 1e6 - INTERVAL_MS
    last = now
    if late < THRESHOLD_MS then return end
    append(string.format(
      '%s  %5d ms  mode=%s  ft=%s  wins=[%s]',
      os.date '%Y-%m-%d %H:%M:%S',
      late,
      vim.api.nvim_get_mode().mode,
      vim.bo.filetype,
      screen()
    ))
  end))
end
