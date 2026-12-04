return {
  {
    'echasnovski/mini.surround',
    version = '*',
    event = 'VeryLazy',
    config = function()
      -- gs* instead of the default s*: a bare `s` is flash.nvim's jump key, and the
      -- shared prefix made it wait for 'timeoutlen' on every press. which-key already
      -- labels `gs` as "surround".
      require('mini.surround').setup {
        mappings = {
          add = 'gsa',
          delete = 'gsd',
          find = 'gsf',
          find_left = 'gsF',
          highlight = 'gsh',
          replace = 'gsr',
          update_n_lines = 'gsn',
          -- No next/previous variants (gsdn, gsdl, ...): they made gsd/gsr/gsf
          -- prefixes of longer maps, which is a timeout wait.
          suffix_last = '',
          suffix_next = '',
        },
      }
    end,
  },
  { 'tpope/vim-sleuth', event = { 'BufReadPre', 'BufNewFile' } },

  -- Project-wide find & replace with a live preview (JetBrains "Replace in Files").
  -- Edit the result lines and sync them back, or replace all at once.
  {
    'MagicDuck/grug-far.nvim',
    cmd = 'GrugFar',
    opts = { headerMaxWidth = 80 },
    keys = {
      {
        '<leader>sr',
        function()
          require('grug-far').open()
        end,
        desc = 'Replace in files',
      },
      {
        '<leader>sr',
        function()
          require('grug-far').with_visual_selection()
        end,
        mode = 'x',
        desc = 'Replace selection in files',
      },
      {
        '<leader>sw',
        function()
          require('grug-far').open { prefills = { search = vim.fn.expand '<cword>' } }
        end,
        desc = 'Replace word in files',
      },
      {
        '<leader>sf',
        function()
          require('grug-far').open { prefills = { paths = vim.fn.expand '%' } }
        end,
        desc = 'Replace in current file',
      },
    },
  },
}

-- vim: ts=2 sts=2 sw=2 et
