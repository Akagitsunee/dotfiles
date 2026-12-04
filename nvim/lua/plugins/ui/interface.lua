return {
  -- ==========================================================================
  -- which-key: names the leader groups (one job per letter, see keymaps.lua)
  -- ==========================================================================
  {
    'folke/which-key.nvim',
    event = 'VeryLazy',
    config = function(_, opts)
      require('which-key').setup(opts)
    end,
    opts = {
      preset = 'helix',
      win = {
        border = _G.config.ui.border,
        wo = { winblend = _G.config.ui.winblend },
      },
      keys = {
        scroll_down = '<PageDown>',
        scroll_up = '<PageUp>',
      },
      sort = { 'manual', 'local', 'order', 'group', 'alphanum', 'mod' },
      spec = {
        {
          mode = { 'n', 'v' },
          { '<leader>b', group = 'Buffers', icon = _G.config.icons.groups.buffer },
          { '<leader>c', group = 'Code', icon = _G.config.icons.groups.code },
          { '<leader>d', group = 'Debug', icon = _G.config.icons.groups.debug },
          { '<leader>f', group = 'Find', icon = _G.config.icons.groups.find },
          { '<leader>g', group = 'Git', icon = _G.config.icons.groups.git },
          { '<leader>l', group = 'Lazy / Mason', icon = _G.config.icons.groups.lazy },
          { '<leader>q', group = 'Quit', icon = _G.config.icons.groups.quit },
          { '<leader>r', group = 'Run', icon = { icon = '󰐊 ', color = 'green' } },
          { '<leader>s', group = 'Search / replace', icon = _G.config.icons.groups.search },
          { '<leader>t', group = 'Test', icon = { icon = '󰙨 ', color = 'yellow' } },
          { '<leader>u', group = 'UI toggles', icon = _G.config.icons.groups.ui },
          { '<leader>v', group = 'Practice', icon = _G.config.icons.ui.vim },
          { '<leader>x', group = 'Problems', icon = _G.config.icons.groups.trouble },

          { '[', group = 'prev', icon = { icon = _G.config.icons.groups.prev, color = 'blue' } },
          { ']', group = 'next', icon = { icon = _G.config.icons.groups.next, color = 'blue' } },
          { 'g', group = 'goto', icon = { icon = _G.config.icons.groups.go_to, color = 'cyan' } },
          { 'gs', group = 'surround', icon = { icon = _G.config.icons.groups.surround, color = 'yellow' } },
          { 'z', group = 'fold', icon = { icon = _G.config.icons.groups.fold, color = 'purple' } },
          { 'gx', desc = 'Open with system app' },
        },
      },
    },
    keys = {
      {
        '<leader>?',
        function()
          require('which-key').show()
        end,
        desc = 'Keymaps (which-key)',
      },
      {
        '<c-w><space>',
        function()
          require('which-key').show { keys = '<c-w>', loop = true }
        end,
        desc = 'Window Hydra Mode (which-key)',
      },
    },
  },
  -- ==========================================================================
  -- snacks.nvim UI modules
  -- ==========================================================================
  -- Modules not listed stay off. The picker and explorer are configured in
  -- plugins/editor/navigation.lua, notifications in notifications.lua.
  {
    'folke/snacks.nvim',
    priority = 1000,
    lazy = false,
    opts = {
      -- Big or minified files open as `bigfile`: no treesitter, LSP or folds.
      bigfile = { enabled = true },
      dashboard = {
        preset = {
          header = [[
███╗   ██╗██╗   ██╗██╗███╗   ███╗
████╗  ██║██║   ██║██║████╗ ████║
██╔██╗ ██║██║   ██║██║██╔████╔██║
██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝
]],
        },
      },
      indent = {
        enabled = true,
        indent = { char = '│' },
        scope = { enabled = false },
        animate = { enabled = false },
      },
      -- vim.ui.input (LSP rename, ...) as a small float at the cursor.
      input = { enabled = true },
      lazygit = { enabled = true },
      -- Signs and marks on the left, fold and git markers on the right.
      statuscolumn = { enabled = true },
      -- Highlight other uses of the symbol under the cursor (LSP), like JetBrains.
      words = { enabled = true },
    },
  },
}

-- vim: ts=2 sts=2 sw=2 et
