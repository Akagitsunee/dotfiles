local M = {}

M.base46 = {
  theme = 'islands_dark', -- lua/themes/islands_dark.lua
  transparency = _G.config and _G.config.theme and _G.config.theme.transparent_background or false,
  theme_toggle = { 'onedark', 'one_light' },
  -- Highlight sets for the plugins in use, on top of base46's defaults.
  -- Changing this list rebuilds the theme cache on the next start.
  integrations = {
    'blink-pair',
    'dap',
    'diffview',
    'flash',
    'grug_far',
    'neotest',
    'render-markdown',
    'semantic_tokens',
    'snacks',
    'todo',
    'trouble',
  },
  changed_themes = {},
  excluded = { 'nvcheatsheet', 'nvimtree', 'statusline', 'tbline', 'telescope' },
  hl_add = {},
  hl_override = {
    Comment = {
      italic = true,
    },
    CursorLineNr = {
      bold = true,
    },
  },
}

M.ui = {
  cmp = {
    style = 'default',
  },
  -- Compatibility shim for base46 internals; actual picker is snacks.nvim.
  telescope = {
    style = 'bordered',
  },
  statusline = {
    enabled = false,
    theme = 'default',
  },
}

return M

-- vim: ts=2 sts=2 sw=2 et
