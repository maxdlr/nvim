-- 23ae04a1-c71a-4bfd-bbaf-468ae29462ee
vim.pack.add {
  Gh 'nvim-lua/plenary.nvim',
  Gh 'folke/snacks.nvim',
  { src = Gh 'maxdlr/honcho.nvim', version = 'main' },
  { src = Gh 'maxdlr/airtable.nvim', version = 'v3' },
}

local fieldNames = {
  status = 'Status',
  priority = 'Priority',
  assignee = 'Assignee',
  createdBy = 'Created By',
  lastStatusChange = 'Last status change',
  featureFlag = 'Feature Flag',
  lienPR = 'Lien PR',
  todoDev = 'Todo Dev',
  qa = 'QA',
  qaAssignee = 'QA Assignee',
  todo = 'To do',
  enCours = 'En cours',
  backlog = 'Backlog',
  prAValider = 'PR à Valider',
  bloque = 'Bloqué',
  pretAQA = 'Prêt à QA',
  pretAPrio = 'Prêt à prio',
  titre = 'Titre',
  reviewers = 'Reviewers',
  description = 'Description',
  application = 'Application',
  loe = 'LOE (Jours)',
  raf = 'RAF (Jours)',
}

local status_result_line = {
  field = fieldNames.status,
  hl = {
    { value = fieldNames.todo, color = '#E32424' },
    { value = fieldNames.enCours, color = '#FFBF5E' },
    { value = fieldNames.prAValider, color = '#5F94E3' },
    { value = fieldNames.bloque, color = '#8E8E8E' },
    { value = fieldNames.pretAPrio, color = '#B15EC6' },
    { value = fieldNames.backlog, color = '#6BFFFF' },
    { value = fieldNames.pretAQA, color = '#C6E354' },
  },
}

local status_result_line_prefix = {
  { { icon = '󱖫', color = status_result_line.hl[1].color }, { field = fieldNames.status, value = fieldNames.todo } },
  { { icon = '󰲶', color = status_result_line.hl[2].color }, { field = fieldNames.status, value = fieldNames.enCours } },
  { { icon = '', color = status_result_line.hl[3].color }, { field = fieldNames.status, value = fieldNames.prAValider } },
  { { icon = '', color = status_result_line.hl[4].color }, { field = fieldNames.status, value = fieldNames.bloque } },
  { { icon = '', color = status_result_line.hl[5].color }, { field = fieldNames.status, value = fieldNames.pretAPrio } },
  { { icon = '', color = status_result_line.hl[6].color }, { field = fieldNames.status, value = fieldNames.backlog } },
  { { icon = '', color = status_result_line.hl[7].color }, { field = fieldNames.status, value = fieldNames.pretAQA } },
}

require('airtable').setup {
  -- export AIRTABLE_TOKEN="replace_me" in your env # — generate at airtable.com/create/tokens
  -- os.getenv(M.options.token_env)
  token_env = 'AIRTABLE_TOKEN',

  -- Find your base id - https://support.airtable.com/articles/4688931572-finding-airtable-ids#finding-base-ids
  base_id = 'appYmJlF6osd8y9Pi',

  -- Exact name of the table you want to query (or use its table id, e.g. 'tbllXO2M4wggGjKlO')
  table_name = '🚀 Team Gedeon',

  default_filter = 'Mine',

  menu = { border_color = '#D1FF1B' },

  buffer = {
    name = { field = fieldNames.titre },

    -- Panes of the record view, top to bottom. width: 'full' | 'half' (two halves sit side by side).
    -- Fields listed in no pane go to a last 'Other' pane. { comments = true } is the comments pane.
    layout = {
      {
        title = 'Meta',
        width = 'half',
        fields = {
          fieldNames.status,
          fieldNames.priority,
          fieldNames.reviewers,
          fieldNames.qaAssignee,
          fieldNames.createdBy,
          fieldNames.lastStatusChange,
        },
      },
      { title = 'Links', width = 'half', fields = { fieldNames.lienPR, fieldNames.featureFlag } },
      { title = 'Description', fields = { fieldNames.description } },
      { title = 'Todo Dev', width = 'half', fields = { fieldNames.todoDev } },
      { title = 'QA', width = 'half', fields = { fieldNames.qa } },
      { comments = true },
    },

    -- Map these to your team's actual Airtable field names
    fields = {
      { key = 'Title', field = fieldNames.titre },
      { key = 'Created By', field = fieldNames.createdBy },
      { key = 'QA Assignee', field = fieldNames.qaAssignee },
      { key = 'Last update', field = fieldNames.lastStatusChange, date_format = 'short_date' },
      { key = 'Reviewers', field = fieldNames.reviewers },
      { key = 'Priority', field = fieldNames.priority },
      { key = 'Status', field = fieldNames.status },
      { key = 'Feature Flag', field = fieldNames.featureFlag },
      { key = 'Lien PR', field = fieldNames.lienPR },
      { key = 'Description', field = fieldNames.description },
      { key = 'Todo Dev', field = fieldNames.todoDev },
      { key = 'QA', field = fieldNames.qa },
    },

    editable = {
      { field = fieldNames.titre, type = 'text' },
      { field = fieldNames.reviewers, type = 'select' },
      { field = fieldNames.description, type = 'text' },
      { field = fieldNames.status, type = 'select' },
      { field = fieldNames.lienPR, type = 'text' },
      { field = fieldNames.featureFlag, type = 'text' },
      { field = fieldNames.todoDev, type = 'text' },
      { field = fieldNames.loe, type = 'text' },
      { field = fieldNames.raf, type = 'text' },
    },

    style = {
      -- section_border_character = 'x',

      -- section_separator = { -- to dev
      --  enabled = true,
      --  character = '─',
      -- }
      editable_section_border_color = '#D1FF1B',
    },
  },

  pickers = {
    {
      name = 'Mine',
      icon = '🫱',
      color = '#D1FF1B',

      filters = {
        { field = fieldNames.assignee, value = os.getenv 'AIRTABLE_EMAIL', by = 'email' },
        {
          field = fieldNames.status,
          value = {
            fieldNames.todo,
            fieldNames.enCours,
            fieldNames.prAValider,
            fieldNames.pretAQA,
            fieldNames.bloque,
          },
        },
      },

      sort = { field = fieldNames.priority, order = 'asc' },

      result_line = {
        status_result_line,
        { field = fieldNames.titre, hl = '#E3E3E3' },
        { field = fieldNames.priority, hl = '#00FFFF' },
        { field = fieldNames.createdBy, hl = '#F2BCFF' },
        { field = fieldNames.application },
      },

      result_line_prefix = status_result_line_prefix,
    },

    {
      name = 'Mine Prep',
      icon = '🫱',
      color = '#D1FF1B',

      filters = {
        { field = fieldNames.assignee, value = os.getenv 'AIRTABLE_EMAIL', by = 'email' },
        {
          field = fieldNames.status,
          value = {
            fieldNames.pretAPrio,
            fieldNames.backlog,
          },
        },
      },

      sort = { field = fieldNames.status, order = 'asc' },

      result_line = {
        status_result_line,
        { field = fieldNames.titre, hl = '#E3E3E3' },
        { field = fieldNames.priority, hl = '#00FFFF' },
        { field = fieldNames.createdBy, hl = '#F2BCFF' },
        { field = fieldNames.application },
      },

      result_line_prefix = status_result_line_prefix,
    },

    {
      name = 'Everyone',
      icon = '🧑‍🤝‍🧑',
      color = '#36FFFF',

      filters = {
        {
          field = fieldNames.status,
          value = {
            fieldNames.todo,
            fieldNames.pretAQA,
            fieldNames.pretAPrio,
            fieldNames.enCours,
            fieldNames.prAValider,
          },
        },
      },

      sort = { field = fieldNames.lastStatusChange, order = 'desc' },

      result_line = {
        status_result_line,
        { field = fieldNames.lastStatusChange, date_format = 'short_date' },
        { field = fieldNames.assignee, hl = '#48FF1B' },
        { field = fieldNames.createdBy, hl = '#F2BCFF' },
        { field = fieldNames.titre, hl = '#E3E3E3' },
      },

      result_line_prefix = status_result_line_prefix,
    },
  },
}

vim.keymap.set('n', '<leader>rr', function() require('airtable').resume() end, { desc = 'Airtable' })
vim.keymap.set('n', '<leader>ra', function() require('airtable').menu() end, { desc = 'Airtable' })
