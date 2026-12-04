-- ============================================================================
-- oil.nvim: edit a directory like a buffer
-- ============================================================================
-- Create, rename, move and delete files by editing lines, then :w. The Snacks
-- explorer stays the project view, so oil never takes over directories.
return {
  'stevearc/oil.nvim',
  cmd = 'Oil',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  keys = {
    {
      '-',
      function()
        require('oil').open_float()
      end,
      desc = 'Edit parent directory (oil)',
    },
  },
  opts = {
    default_file_explorer = false,
    columns = { 'icon', 'permissions', 'size', 'mtime' },
    keymaps = {
      ['<C-v>'] = 'actions.select_vsplit',
      ['<C-x>'] = 'actions.select_split',
      ['<C-t>'] = 'actions.select_tab',
      ['<C-p>'] = 'actions.preview',
      ['<C-c>'] = 'actions.close',
      ['<C-r>'] = 'actions.refresh',
      ['q'] = 'actions.close',
      -- Free <C-h>/<C-l> for vim-tmux-navigator (oil's defaults: split / refresh).
      ['<C-h>'] = false,
      ['<C-l>'] = false,
    },
    view_options = { show_hidden = true },
    float = { max_width = 0.6, max_height = 0.7 },
  },
}

-- vim: ts=2 sts=2 sw=2 et
