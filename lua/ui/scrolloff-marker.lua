-- Highlights the line exactly `scrolloff` rows away from the cursor (above and
-- below), as a visual cue that the view is about to scroll.
--
-- Highlight groups themselves can't target "the Nth relative line" — LineNrAbove/
-- LineNrBelow apply to every line above/below uniformly. Reaching a single specific
-- row requires an extmark recomputed on cursor movement.

local NAMESPACE = vim.api.nvim_create_namespace 'scrolloff_marker'

-- Tune these to change the look of the marker. `line` controls the full-line
-- background, `line_nr` controls the number column text, `sign` controls an
-- extra gitsigns-style column showing a character next to the line number.
-- Set any entry to `{}` (or `nil`) to disable that part of the marker.
--
-- `sign.priority` is what effectively picks the sign's column: Neovim doesn't
-- let a sign claim a specific slot directly — with multiple sign columns
-- (`signcolumn = 'yes:2'`, `'yes:3'`, ...) the highest-priority sign on a line
-- gets the leftmost slot. Raise it above other signs (gitsigns defaults to 6,
-- diagnostics to 10) to push this marker further left; lower it to push it
-- right / let it be covered by other signs.
local CONFIG = {
  line = {
    color = '#FFFFFF',
    opacity = 0.03, -- 0 = invisible (fully background), 1 = fully `color`
  },
  line_nr = {
    color = '#FFFFFF',
    opacity = 1,
  },
  sign = {
    char = '••',
    color = '#FFFFFF',
    opacity = 1,
    priority = 20,
  },
}

---Whether a CONFIG entry is populated (non-nil, non-empty table).
---@param entry table|nil
---@return boolean
local function is_enabled(entry) return entry ~= nil and next(entry) ~= nil end

---@param hex string Color in `#RRGGBB` form
---@return number, number, number
local function hex_to_rgb(hex) return tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16) end

---Blends `fg_hex` over `bg_hex` by `alpha` (0-1), simulating opacity since
---highlight groups have no native alpha channel.
---@param fg_hex string Foreground color in `#RRGGBB` form
---@param bg_hex string Background color in `#RRGGBB` form
---@param alpha number Opacity of the foreground, 0 (invisible) to 1 (opaque)
---@return string Blended color in `#RRGGBB` form
local function blend(fg_hex, bg_hex, alpha)
  local fr, fg, fb = hex_to_rgb(fg_hex)
  local br, bg, bb = hex_to_rgb(bg_hex)

  local r = math.floor(fr * alpha + br * (1 - alpha) + 0.5)
  local g = math.floor(fg * alpha + bg * (1 - alpha) + 0.5)
  local b = math.floor(fb * alpha + bb * (1 - alpha) + 0.5)

  return string.format('#%02X%02X%02X', r, g, b)
end

---Reads the editor's actual background so the marker blends against what's
---on screen rather than a hardcoded guess.
---@return string Background color in `#RRGGBB` form, defaulting to black
local function get_editor_bg()
  local normal = vim.api.nvim_get_hl(0, { name = 'Normal' })
  if normal.bg then return string.format('#%06X', normal.bg) end
  return '#000000'
end

local function define_highlight()
  local editor_bg = get_editor_bg()

  if is_enabled(CONFIG.line) then vim.api.nvim_set_hl(0, 'ScrollOffLine', { bg = blend(CONFIG.line.color, editor_bg, CONFIG.line.opacity) }) end

  if is_enabled(CONFIG.line_nr) then
    vim.api.nvim_set_hl(0, 'ScrollOffLineNr', { fg = blend(CONFIG.line_nr.color, editor_bg, CONFIG.line_nr.opacity), bold = true })
  end

  if is_enabled(CONFIG.sign) then vim.api.nvim_set_hl(0, 'ScrollOffSign', { fg = blend(CONFIG.sign.color, editor_bg, CONFIG.sign.opacity) }) end
end

define_highlight()

-- Colorschemes clear custom highlight groups on load, so redefine ours whenever
-- the colorscheme changes (handles both startup ordering and `:colorscheme` reloads).
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('ScrollOffMarkerHl', { clear = true }),
  callback = define_highlight,
})

---Builds the extmark opts for a marker line, including only the fields for
---parts of the marker that are currently enabled in CONFIG.
---@param show_number_hl boolean Whether the number column is visible
---@return table
local function build_extmark_opts(show_number_hl)
  local opts = {}

  if is_enabled(CONFIG.line) then opts.line_hl_group = 'ScrollOffLine' end
  if is_enabled(CONFIG.line_nr) and show_number_hl then opts.number_hl_group = 'ScrollOffLineNr' end
  if is_enabled(CONFIG.sign) then
    opts.sign_text = CONFIG.sign.char
    opts.sign_hl_group = 'ScrollOffSign'
    opts.priority = CONFIG.sign.priority
  end

  return opts
end

---Recomputes the extmark that highlights the scrolloff boundary lines
---in the current window.
local function update_scrolloff_marker()
  local buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_clear_namespace(buf, NAMESPACE, 0, -1)

  -- Only mark up real code/text buffers — filetrees, pickers, and the agentic
  -- panel all use non-empty buftypes (nofile/prompt/etc.), so this excludes
  -- them without having to enumerate every plugin's filetype.
  if vim.bo[buf].buftype ~= '' then return end

  local offset = vim.wo.scrolloff
  if offset <= 0 then return end

  local cursor_line = vim.api.nvim_win_get_cursor(0)[1] -- 1-indexed
  local last_line = vim.api.nvim_buf_line_count(buf)
  local show_number_hl = vim.wo.number or vim.wo.relativenumber

  local above_line = cursor_line - offset
  local below_line = cursor_line + offset

  if above_line >= 1 then vim.api.nvim_buf_set_extmark(buf, NAMESPACE, above_line - 1, 0, build_extmark_opts(show_number_hl)) end

  if below_line <= last_line then vim.api.nvim_buf_set_extmark(buf, NAMESPACE, below_line - 1, 0, build_extmark_opts(show_number_hl)) end
end

vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI', 'WinScrolled', 'BufEnter' }, {
  group = vim.api.nvim_create_augroup('ScrollOffMarker', { clear = true }),
  callback = update_scrolloff_marker,
})
