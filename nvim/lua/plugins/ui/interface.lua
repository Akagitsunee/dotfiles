return {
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
          { '<leader>c', group = 'Code / LSP', icon = _G.config.icons.groups.code },
          { '<leader>d', group = 'Debug', icon = _G.config.icons.groups.debug },
          { '<leader>e', group = 'Explorer', icon = _G.config.icons.groups_simple.explorer },
          { '<leader>f', group = 'Find', icon = _G.config.icons.groups.find },
          { '<leader>g', group = 'Git', icon = _G.config.icons.groups.git },
          { '<leader>l', group = 'Lazy', icon = _G.config.icons.groups.lazy },
          { '<leader>q', group = 'Quit', icon = _G.config.icons.groups.quit },
          { '<leader>s', group = 'Search', icon = _G.config.icons.groups.search },
          { '<leader>t', group = 'Text', icon = _G.config.icons.groups.text },
          { '<leader>u', group = 'UI', icon = _G.config.icons.groups.ui },
          { '<leader>v', group = 'Utilities', icon = _G.config.icons.ui.vim },
          { '<leader>x', group = 'Lists / Trouble', icon = _G.config.icons.groups.trouble },

          { '[', group = 'prev', icon = { icon = _G.config.icons.groups.prev, color = 'blue' } },
          { ']', group = 'next', icon = { icon = _G.config.icons.groups.next, color = 'blue' } },
          { 'g', group = 'goto', icon = { icon = _G.config.icons.groups.go_to, color = 'cyan' } },
          { 'gs', group = 'surround', icon = { icon = _G.config.icons.groups.surround, color = 'yellow' } },
          { 'z', group = 'fold', icon = { icon = _G.config.icons.groups.fold, color = 'purple' } },
          { 'gx', desc = 'Open with system app' },
        },
      },
    },
    -- Your custom key triggers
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
    keys = {
      {
        '<leader>gg',
        function()
          if vim.fn.executable 'lazygit' == 0 then
            vim.notify('lazygit is not installed (brew install lazygit)', vim.log.levels.WARN)
            return
          end
          Snacks.lazygit()
        end,
        desc = 'Lazygit',
      },
    },
  },
}

-- vim: ts=2 sts=2 sw=2 et
