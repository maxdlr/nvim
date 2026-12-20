---@diagnostic disable: missing-fields
vim.pack.add {
  Gh 'nvim-lua/plenary.nvim',
  Gh 'folke/snacks.nvim',
  { src = Gh 'maxdlr/legolar.nvim', version = 'main' },
  { src = Gh 'maxdlr/prs.nvim', version = 'v3' },
}

local pr = require 'prs'

---@param parts string[]
---@return string
local function join(parts) return table.concat(parts, ' ') end

local basics = join { 'is:pr', 'is:open', 'draft:false', 'archived:false' }

local betakornRepos = {
  'BetaKorn/gdn-app-front-v2',
  'betakorn/gdn-app-front',
  'betakorn/gm-app-front',
  'betakorn/gedeon.io',

  'betakorn/extranet-frontend',

  'betakorn/gedeon-api',
  'betakorn/api-fi.gedeon.io',

  'betakorn/mongodb-migration-scripts',
  'betakorn/gedeon-docker',

  'betakorn/simulation-api',
  -- 'betakorn/perin.gedeon.io',
}

local isBetakornRepo = join(vim.tbl_map(function(repo) return 'repo:' .. repo end, betakornRepos))

local needsReview = join {
  '-author:@me',
  '-reviewed-by:@me',
  '-review:approved',
  '-review-requested:@me',
}

local hasBeenReviewed = join {
  'reviewed-by:@me',
  'review:approved',
}

local misc = {
  isNot = join {
    'NOT Bump in:title',
    'NOT Clean in:title',
  },
  is = join {
    'Bump in:title',
    'Clean in:title',
  },
}

local isNotMiched = '-label:"needs-mich"'
local isMiched = 'label:"needs-mich"'

pr.setup {
  -- Branches where "View" won't look for a PR.
  -- Values: list of branch names.
  -- protected_branches = { 'main', 'master' },

  -- Options of "Create": draft PR, assignee, body template path from the repo root.
  -- Values: draft = boolean; assignee = login or '@me' or nil; template = path or nil.
  -- create = { draft = true, assignee = '@me', template = '.github/pull_request_template.md' },

  -- The PR lists of the menu.
  -- Values: list of { name, state = 'open'|'closed'|'merged'|'all', search?, author?, head?, draft? }.
  -- lists = {
  --   { name = 'Open', state = 'open' },
  --   { name = 'Review requested', state = 'open', search = 'review-requested:@me' },
  --   { name = 'Branch', state = 'all', head = '@branch' },
  -- },

  -- The PR commands menu: border color and the actions it lists, in order.
  -- Values: border_color = hex; actions = list of 'create', 'view', 'find', 'list', 'list_review',
  -- 'list_branch', 'resume', 'diff', 'dashboard', 'open', 'url', 'repo'.
  -- menu = { border_color = '#A1C7FF', actions = { 'create', 'view', 'find', 'list', 'list_review', 'list_branch', 'resume', 'diff', 'dashboard', 'open', 'url', 'repo' } },

  -- Saves the edits of a PR buffer to GitHub by itself, after a pause.
  -- Values: enabled = boolean; debounce_ms = milliseconds.
  -- autosave = { enabled = true, debounce_ms = 1000 },

  -- Look of the PR buffer: section bar, border color of editable parts, links shown as text.
  -- Values: section_border_character = string; editable_border_color = hex; conceal = boolean.
  -- style = { section_border_character = '▌ ', editable_border_color = '#FFA500', conceal = true },

  -- Max PRs fetched per list.
  -- Values: integer.
  -- limit = 100,

  -- Order of the linked PRs menu.
  -- Values: sort = 'status' (open, draft, then merged and closed) | 'none' (as found).
  -- linked = { sort = 'status' },

  threads = {
    -- Fold the resolved review threads.
    -- Values: boolean.
    -- collapse_resolved = true,

    -- Lines of diff shown above a thread.
    -- Values: integer.
    -- hunk_lines = 6,

    -- Faint background of each review thread's box, by state.
    -- Values: { open = hex|false, resolved = hex|false } | false (no tint).
    -- background = { open = '#58A6FF', resolved = '#8B949E' },
    background = { open = '#58A6FF', resolved = '#8B949E' },
  },
  dashboard = {
    -- Where the dashboard looks; both empty = all of GitHub.
    -- Values: orgs = list of owners; repos = list of 'owner/name'.
    -- scope = { orgs = {}, repos = {} },
    scope = { orgs = { 'betakorn' } },

    -- Minutes between auto refreshes while the dashboard shows.
    -- Values: integer, 0 = never.
    -- refresh = 5,
    refresh = 0,

    -- Minutes of age past which entering the dashboard refreshes it.
    -- Values: integer, 0 = never.
    -- focus_refresh = 5,
    focus_refresh = 0,

    -- The preview under the sections: rows kept before it hides, and hide it when sections don't fit.
    -- Values: min_height = integer (at least 4); hide_when_small = boolean.
    -- preview = { min_height = 8, hide_when_small = false },
    preview = { hide_when_small = true },

    -- Widths: least width of an open column (they stack into one under it), and of a column folded with `-`.
    -- Values: min_width = integer (at least 10); folded_width = integer (at least 3).
    -- layout = { min_width = 50, folded_width = 6 },
    layout = { min_width = 50, folded_width = 10 },

    -- Dashboard width under which the columns become one, My PRs first.
    -- Values: integer.
    -- stack_below = 120,

    -- What counts as a stack: branches never a parent, and a base shared by this many PRs is one too.
    -- Values: long_lived = list of branch names; shared_base = integer, 0 = off.
    stack = { long_lived = { 'main', 'master', 'develop', 'gedeon-v2' }, shared_base = 5 },

    -- Mark the PRs that changed since you last previewed or opened them.
    -- Values: boolean.
    -- seen = true,

    -- What yy, visual y and the section copy put in the register.
    -- Values: 'url' | 'markdown' | 'title_url'.
    -- copy_format = 'url',

    -- Icons of the rows, over the defaults.
    -- Values: ci = { success, failure, pending }, review = { approved, changes, required }, new, badge, warn, blocked, airtable, linked, state = { open, draft, merged, closed }: strings.
    -- icons = {},

    -- ASCII default icons, for fonts without the Unicode ones.
    -- Values: boolean.
    -- ascii = false,

    -- Keys for the dashboard actions, buffer-local; none by default.
    -- Values: { [action] = lhs }, actions: 'split', 'peek', 'browser', 'url', 'copy_stack', 'copy_section', 'checkout', 'rerequest', 'approve', 'comments', 'description', 'fold_repo', 'fold_section', 'fold_column', 'raise_column', 'isolate_column', 'open_columns', 'preview', 'airtable', 'airtable_copy', 'linked', 'goto_linked', 'update_stack', 'search_stack', 'update_branch'.
    -- keys = {},

    -- The columns, left to right, with their sections top to bottom. A built-in section listed nowhere is hidden.
    -- Values: list of { title, id = 'mine'|'others'|any name, collapsed = boolean, sections = list of a built-in id ('to_act', 'waiting_review', 'ready', 'ci_failing', 'drafts', 'to_review', 'back_to_me', 'waiting_reply', 'waiting_author', 'mentioned') or { name|title, query, description?, folded = boolean } }.
    -- columns = {
    --   { id = 'mine', title = 'My PRs', sections = { 'to_act', 'waiting_review', 'ready', 'ci_failing', 'drafts' } },
    --   { id = 'others', title = "Others' PRs", sections = { 'to_review', 'back_to_me', 'waiting_reply', 'waiting_author', 'mentioned' } },
    -- },
    columns = {
      {
        title = 'My PRs',
        id = 'mine',
        sections = { 'to_act', 'waiting_review', 'ci_failing', 'drafts' },
      },
      {
        title = "Others' PRs",
        id = 'others',
        sections = {
          'to_review',
          'back_to_me',
          'waiting_reply',
          'waiting_author',
          {
            title = 'Team PRs',
            query = join {
              basics,
              '-assignee:@me',
              isBetakornRepo,
              needsReview,
              isNotMiched,
              misc.isNot,
              'sort:updated-desc',
            },
          },
          {
            title = 'Reviewed',
            folded = true,
            query = join {
              basics,
              '-assignee:@me',
              isBetakornRepo,
              hasBeenReviewed,
              misc.isNot,
              'sort:updated-desc',
            },
          },
          {
            title = 'Needs Mich',
            folded = true,
            query = join {
              basics,
              isMiched,
              'sort:updated-desc',
            },
          },
          'mentioned',
        },
      },
      {
        title = 'misc',
        collapsed = true,
        sections = {
          {
            title = 'Bumps',
            -- folded = true,
            query = join {
              basics,
              isBetakornRepo,
              isNotMiched,
              needsReview,
              'Bump in:title',
              'sort:updated-desc',
            },
          },
          {
            title = 'Clean',
            query = join {
              basics,
              isBetakornRepo,
              isNotMiched,
              needsReview,
              'Clean in:title',
              'sort:updated-desc',
            },
          },
        },
      },
    },
  },
}

vim.keymap.set('n', '<leader>gp', function() pr.menu() end, { desc = 'PR commands' })
vim.keymap.set('n', '<leader>gd', function() pr.diff() end, { desc = 'PR diff' })
