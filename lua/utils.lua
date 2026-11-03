local vim = vim

--- Logs anything (string, table, number, nil, ...) as a Snacks notification.
--- Useful for debugging code that runs during redraws (e.g. statusline/
--- tabline `fmt` functions), where `print()` gets wiped before you can read
--- it.
---
--- Reuses the same notification id by default, so calling it repeatedly
--- (e.g. from a loop or a function invoked on every redraw) updates a single
--- toast in place instead of stacking dozens of them.
---@param value any Value to log — tables are pretty-printed
---@param opts? { id?: string } Pass a different `id` to show a separate toast
function Log(value, opts)
  opts = opts or {}
  local text = type(value) == 'string' and value or vim.inspect(value)
  Snacks.notify(text, { id = opts.id or 'log', title = 'Log', level = 'debug' })
end

local api = vim.api

function Create_autoCmdGroups(definitions)
  for group_name, definition in pairs(definitions) do
    api.nvim_command('augroup ' .. group_name)
    api.nvim_command 'autocmd!'
    for _, def in ipairs(definition) do
      local command = table.concat(vim.iter({ 'autocmd', def }):flatten():totable(), ' ')
      api.nvim_command(command)
    end
    api.nvim_command 'augroup END'
  end
end

---@param repo string
---@return string
function Gh(repo) return 'https://github.com/' .. repo end

function Snippet_keymap(mode, lhs, snippet, opts)
  opts = opts or {}
  vim.keymap.set(mode, lhs, function()
    -- If snippet is a function, just call it directly
    if type(snippet) == 'function' then
      snippet()
      return
    end

    local function insert(text) vim.api.nvim_put(vim.split(text, '\n'), 'l', true, true) end
    if opts.from_register then
      local value = vim.fn.getreg(opts.from_register)
      insert((snippet:gsub('%%s', value)))
    elseif opts.prompt then
      Snacks.input({ prompt = opts.prompt }, function(input)
        if input == nil or input == '' then return end
        insert((snippet:gsub('%%s', input)))
      end)
    else
      insert(snippet)
    end
  end, { desc = opts.desc })
end

--- Cubic-bezier easing — works exactly like CSS `cubic-bezier(x1, y1, x2, y2)`.
---
--- The curve is defined by two control points P1=(x1,y1) and P2=(x2,y2).
--- P0=(0,0) and P3=(1,1) are implicit (animation goes from 0% to 100%).
---
--- x-axis = time progress (0→1), y-axis = animation progress (0→1).
---   - x1, y1: first control point  — influences the START of the curve
---   - x2, y2: second control point — influences the END of the curve
---
--- Common presets to try:
---   ease:        (0.25, 0.1,  0.25, 1.0)  — slight slow start, gentle deceleration
---   ease-in:     (0.42, 0,    1.0,  1.0)  — slow start, accelerates to the end
---   ease-out:    (0,    0,    0.58, 1.0)  — fast start, gradually decelerates
---   ease-in-out: (0.42, 0,    0.58, 1.0)  — slow start and slow end, fast middle
---   smooth:      (0.25, 1.0,  0.5,  1.0)  — quick start, long smooth deceleration
---   overshoot:   (0.2,  1.5,  0.3,  1.0)  — bursts past target, settles back (y1 > 1)
---
--- Play with values at https://cubic-bezier.com/
function Cubic_bezier(x1, y1, x2, y2)
  -- A bezier curve is parametric: both x and y are functions of t ∈ [0,1].
  -- Given an x (time progress), we need to find the corresponding t,
  -- then compute y (animation progress) at that t.
  -- We solve for t numerically using Newton-Raphson (8 iterations is plenty).
  local function solve_t(x)
    local t = x -- initial guess: t ≈ x (works well for most curves)
    for _ = 1, 8 do
      -- Bezier x(t) - target x (we want this to be 0)
      local cx = 3 * x1 * t * (1 - t) ^ 2 + 3 * x2 * (1 - t) * t ^ 2 + t ^ 3 - x
      -- Derivative dx/dt (slope of x with respect to t)
      local dx = 3 * x1 * (1 - t) ^ 2 - 6 * x1 * t * (1 - t) + 6 * x2 * t * (1 - t) - 3 * x2 * t ^ 2 + 3 * t ^ 2
      if math.abs(dx) < 1e-6 then break end
      t = t - cx / dx -- Newton step
    end
    return t
  end

  -- Returns y (animation progress) for a given x (time progress)
  return function(x)
    local t = solve_t(x)
    return 3 * y1 * t * (1 - t) ^ 2 + 3 * y2 * (1 - t) * t ^ 2 + t ^ 3
  end
end

--- Creates a mini.animate timing function that distributes `total_ms` across
--- all animation steps using the given cubic-bezier easing.
---
--- Control points use CSS cubic-bezier semantics (x = time, y = progress):
--- @param x1 number First control point X (0–1). Higher = delayed start.
--- @param y1 number First control point Y. >1 overshoots, 0 = flat start.
--- @param x2 number Second control point X (0–1). Lower = earlier deceleration.
--- @param y2 number Second control point Y. Usually 1 for smooth landing.
--- @param total_ms number Total animation duration in milliseconds.
---
--- How it works: mini.animate steps are equal-distance scroll increments.
--- The timing function returns how many ms to wait before the next step.
--- CSS bezier maps time→progress, but we need progress→time (the inverse),
--- so we swap x↔y in the control points internally.
--- Short delays = fast movement, long delays = slow movement.
function Bezier_timing(x1, y1, x2, y2, total_ms)
  -- Invert the curve: swap (x,y) coords to get progress→time
  local progress_to_time = Cubic_bezier(y1, x1, y2, x2)
  return function(step, total)
    local time_before = progress_to_time((step - 1) / total) * total_ms
    local time_after = progress_to_time(step / total) * total_ms
    return math.max(1, math.floor(time_after - time_before + 0.5))
  end
end

--- Reveals `file` in an existing window across all tabpages if one is
--- already showing it, focusing that window instead of opening a duplicate.
--- If no window has it open, opens it in a new right vertical split of the
--- current window.
---
--- Used as the target of lazygit's `e` keybinding (see `os.edit`/
--- `os.editAtLine` in lua/plugins/snacks.lua): lazygit's `nvim-remote`
--- preset normally forces `--remote-tab`, which always creates a new tab.
--- This gives "focus if open, else split" behaviour instead.
---@param file string Absolute path to the file
---@param line? number 1-indexed line to jump to (optional)
---@return nil
function Reveal_or_vsplit(file, line)
  -- Resolve symlinks (e.g. macOS /tmp -> /private/tmp) so comparisons against
  -- nvim_buf_get_name — which stores the resolved path — don't false-negative
  -- and open a duplicate split for a file that's already open.
  local target = vim.uv.fs_realpath(file) or vim.fn.fnamemodify(file, ':p')

  -- Clamps to the buffer's last line so a stale/out-of-range line number
  -- (e.g. from a diff hunk after the file shrank) doesn't error instead of
  -- just jumping as close as possible, matching `nvim +{{line}}`'s behaviour.
  local function set_cursor(win, buf)
    if not line then return end
    local last_line = vim.api.nvim_buf_line_count(buf)
    vim.api.nvim_win_set_cursor(win, { math.min(line, last_line), 0 })
  end

  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    local buf_name = vim.api.nvim_buf_get_name(buf)
    if (vim.uv.fs_realpath(buf_name) or buf_name) == target then
      vim.api.nvim_set_current_win(win)
      set_cursor(win, buf)
      return
    end
  end

  vim.cmd('vsplit ' .. vim.fn.fnameescape(target))
  set_cursor(0, vim.api.nvim_get_current_buf())
end

---@param file string
---@param size 'sm' | 'md' | 'lg'
---@return nil
function Open_file_in_float(file, size)
  local size_map = {
    sm = { height = 0.5, width = 0.5 },
    md = { height = 0.7, width = 0.7 },
    lg = { height = 0.9, width = 0.9 },
  }

  if file ~= vim.api.nvim_buf_get_name(0) then
    Snacks.win {
      file = file,
      position = 'float',
      backdrop = 60,
      height = size_map[size].height,
      width = size_map[size].width,
      zindex = 50,
      wo = {
        spell = false,
        wrap = true,
        signcolumn = 'yes',
        statuscolumn = ' ',
        conceallevel = 3,
        number = true,
        relativenumber = true,
      },
      bo = {
        bufhidden = 'hide',
      },
    }
  end
end
