-- Thin wrappers around blink.cmp's generic `complete_func` source for Agentic's
-- slash-command (`/`) and file-picker (`@`) completions.
--
-- blink only opens the completion menu on `show_on_keyword` or on a trigger
-- character returned by a source's `get_trigger_characters()`. The stock
-- `complete_func` source doesn't implement that method (see
-- blink.cmp/lua/blink/cmp/sources/lib/provider/init.lua: `get_trigger_characters`
-- returns {} when the module lacks it), so typing `/` or `@` never triggers a
-- context and these sources never get a chance to run, regardless of their
-- `enabled()` check. Subclassing to add `get_trigger_characters` fixes this.

local ComplateFuncSource = require 'blink.cmp.sources.complete_func'

local M = {}

---`complete_func.lua`'s own `Source.new` sets each instance's metatable to
---`{ __index = Source }` using its *own* module table, so simply inheriting
---via `setmetatable({}, { __index = ComplateFuncSource })` would not let an
---override of `get_trigger_characters` take effect on constructed instances.
---Re-pointing the instance's metatable after construction fixes this.
---@param trigger_characters string[]
---@return blink.cmp.Source
local function with_trigger_characters(trigger_characters)
  local Source = setmetatable({}, { __index = ComplateFuncSource })

  function Source.new(...)
    local instance = ComplateFuncSource.new(...)
    return setmetatable(instance, { __index = Source })
  end

  function Source:get_trigger_characters() return trigger_characters end

  return Source
end

M.SlashSource = with_trigger_characters { '/' }
M.AtSource = with_trigger_characters { '@' }

return M
