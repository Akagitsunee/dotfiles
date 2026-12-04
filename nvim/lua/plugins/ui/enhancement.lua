-- ============================================================================
-- Editing aids
-- ============================================================================
-- Colour swatches come from core LSP document colors (cssls, tailwindcss, ...),
-- which 0.12 enables by default; indent guides come from snacks.indent.
return {
  {
    'folke/zen-mode.nvim',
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
