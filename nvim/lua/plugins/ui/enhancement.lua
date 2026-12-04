return {
  -- Colorizer
  {
    'brenoprata10/nvim-highlight-colors',
    event = 'BufReadPost',
    opts = {
      enable_tailwind = false,
    },
  },
  {
    'folke/zen-mode.nvim',
    event = 'CmdlineEnter',
    cmd = 'ZenMode',
    opts = {
      window = {
        width = 0.85,
        options = {
          number = true,
          relativenumber = true,
        },
      },
      plugins = {
        options = {
          enabled = true,
          ruler = false,
          showcmd = false,
          laststatus = 0,
        },
        twilight = { enabled = false },
        gitsigns = { enabled = false },
        tmux = { enabled = true },
      },
    },
  },
}

-- vim: ts=2 sts=2 sw=2 et
