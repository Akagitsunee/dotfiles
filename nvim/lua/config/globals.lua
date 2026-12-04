-- ╭─────────────────────────────────────────────────────────╮
-- │                    GLOBAL OPTIONS                       │
-- ╰─────────────────────────────────────────────────────────╯
_G.config = {
  -- 🎨 VISUAL DESIGN
  ui = {
    border = 'rounded', -- Plugin floats (Mason, Lazy, diagnostics); core floats use winborder
    borderchars = { '─', '│', '─', '│', '╭', '╮', '╯', '╰' },
    transparency = 0.9, -- Global transparency level
    -- Keep floats fully opaque: with blend > 0 the blank cells of a float let the
    -- text underneath bleed through (pickers, Lazy, which-key, completion menu).
    blend = 0, -- Popup (pum) blend amount
    winblend = 0, -- Floating window blend
  },

  -- 🌈 COLOR SYSTEM
  colors = {
    bg = '#1e2127',
    panel = '#282c34',
    surface = '#2c323c',
    subtle = '#3e4452',
    fg = '#abb2bf',
    muted = '#5c6370',
    primary = '#61afef', -- Accent color for highlights
    secondary = '#c678dd', -- Secondary accent
    success = '#98c379', -- Success states
    warning = '#e5c07b', -- Warning states
    error = '#e06c75', -- Error states
    info = '#56b6c2', -- Info states
    line_number = '#4b5263',
  },

  -- 📐 SPACING & LAYOUT
  layout = {
    indent_size = 2, -- Global indentation
    line_spacing = 0, -- Additional line spacing
    sidebar_width = 50, -- File explorer width
    popup_max_height = 15, -- Max height for popups
    popup_max_width = 80, -- Max width for popups
    scroll_context = 10,
    -- For dynamic, responsive notifications
    notification_max_height_percent = 0.75,
    notification_max_width_percent = 0.75,
  },

  -- 🔤 TYPOGRAPHY
  fonts = {
    size = 15, -- Font size (if using GUI)
    family = 'JetBrainsMono Nerd Font', -- Font family preference
  },

  -- 🎯 ICONS & SYMBOLS (Consistent across all plugins)
  icons = {
    diagnostics = {
      error = ' ',
      warn = ' ',
      info = '󰋼 ',
      hint = '󰛩 ',
    },
    git = {
      added = '│',
      ignored = ' ',
      modified = '│',
      removed = ' ',
      renamed = ' ',
      untracked = '│',
      unstaged = '󰄱 ',
      staged = '│',
      conflict = '',
      logo = ' ',
      branch = ' ',
      commit = ' ',
      merge = ' ',
      compare = ' ',
    },
    ui = {
      folder_closed = ' ',
      folder_open = ' ',
      file = ' ',
      modified = '● ',
      readonly = '',
      symlink = '',
      separator = {
        lualine = { left = '', right = '' },
        standard = ' › ',
      },
      close = '󰅖 ',
      package = '󰏓 ',
      vim = ' ',
      neovim = ' ',
      clock = ' ',
      directory = ' ',
      dots = ' ',
      telescope = ' ',
      terminal = ' ',
      text = ' ',
      search = ' ',
      tag = ' ',
    },
    tab = {
      head = '󰓩 ',
      active = ' ',
      inactive = ' ',
    },
    kinds = { -- LSP completion item kinds
      Copilot = ' ',
      Text = '󰉿 ',
      Method = ' ',
      Function = '󰡱 ',
      Constructor = ' ',
      Field = ' ',
      Variable = ' ',
      Property = ' ',
      Class = ' ',
      Interface = ' ',
      Struct = ' ',
      Module = ' ',
      Unit = '󰪚 ',
      Value = ' ',
      Enum = ' ',
      EnumMember = ' ',
      Keyword = '󰻾 ',
      Constant = ' ',
      Snippet = '󱄽 ',
      Color = '󰏘 ',
      File = ' ',
      Reference = '󰬲 ',
      Folder = '󰉋 ',
      Event = ' ',
      Operator = ' ',
      TypeParameter = ' ',
    },
    groups_simple = {
      ai = '󰚩 ',
      code = '󰅱 ',
      debug = '󰃤 ',
      explorer = '󰙅 ',
      file = '',
      git = ' ',
      hunks = '󰊢 ',
      quit = '󰗼 ',
      search = '󰍉 ',
      ui = '󰙵 ',
      project = '󰏗 ',
      paste = '󰆒 ',
      diagnostics = '󱖫 ',
      buffer = '󰓩 ',
      windows = '󱂬 ',
      go_to = '󰌑 ',
      surround = '󰅪',
      fold = '󰙴 ',
      prev = '󰁅 ',
      next = '󰁄 ',
    },
    groups = {
      ai = '󰚩 ',
      code = '󰅱 ',
      debug = '󰃤 ',
      find = '󰍉 ',
      git = ' ',
      lazy = '󰒲 ',
      paste_project = '󰆏 ',
      quit = '󰗼 ',
      search = '󰍉 ',
      text = '󰭷 ',
      ui = '󰙵 ',
      trouble = '󱖫 ',
      buffer = '󰓩 ',
      windows = '󱂬 ',
      go_to = '󰌑 ',
      surround = '󰅪 ',
      fold = '󰙴 ',
      prev = '󰁍 ',
      next = '󰁔 ',
    },
  },

  -- ⚙️ BEHAVIOR SETTINGS
  behavior = {
    format_on_save = true, -- Auto-format files
    scroll_context = 8, -- Lines to keep visible when scrolling
    completion_delay = 100, -- Completion trigger delay (ms)
    diagnostic_delay = 500, -- Diagnostic update delay (ms)
    timeout_len = 250, -- Which-key timeout
    update_time = 300,
  },

  -- 🎭 THEME SETTINGS
  theme = {
    name = 'onedark', -- Default colorscheme
    transparent_background = false,
    italic_comments = true,
    italic_keywords = false,
    bold_functions = true,
  },
}

-- ╭─────────────────────────────────────────────────────────╮
-- │                      LEADER KEY                         │
-- ╰─────────────────────────────────────────────────────────╯

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- vim: ts=2 sts=2 sw=2 et
