-- ╭─────────────────────────────────────────────────────────╮
-- │                    GLOBAL OPTIONS                       │
-- ╰─────────────────────────────────────────────────────────╯
_G.config = {
  -- 🎨 VISUAL DESIGN
  ui = {
    border = 'rounded',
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
    scroll_context = 10,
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
    diagnostic_delay = 500, -- Lint debounce after opening, saving or leaving insert mode (ms)
    timeout_len = 250, -- Which-key timeout
    update_time = 300,
  },

  -- ☕ LANGUAGE SERVERS
  lsp = {
    -- Which server handles Java and Kotlin:
    --   false: nvim-jdtls for Java, kotlin-lsp for Kotlin (free, installed by Mason)
    --   true:  JetBrains' intellij-lsp.nvim for both. Needs an IntelliJ IDEA Ultimate
    --          license (or its 30-day trial). Neovim cannot reliably tell whether you
    --          have one, so this is switched by hand.
    -- Restart Neovim after changing it.
    use_intellij_lsp = false,
  },

  -- 🎭 THEME SETTINGS
  theme = {
    transparent_background = false,
  },
}

-- ╭─────────────────────────────────────────────────────────╮
-- │                      LEADER KEY                         │
-- ╰─────────────────────────────────────────────────────────╯

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- vim: ts=2 sts=2 sw=2 et
