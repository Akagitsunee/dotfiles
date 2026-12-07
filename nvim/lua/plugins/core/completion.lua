return {
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = { { path = '${3rd}/luv/library', words = { 'vim%.uv' } } },
    },
  },

  {
    'saghen/blink.cmp',
    -- Release tags ship the prebuilt fuzzy matcher (no cargo) and skip the v2 rewrite.
    version = '1.*',
    event = { 'InsertEnter', 'CmdlineEnter', 'CursorHold' },
    dependencies = { 'rafamadriz/friendly-snippets' },

    config = function(_, opts)
      opts.appearance.kind_icons = _G.config.icons.kinds
      local blink = require 'blink.cmp'
      blink.setup(opts)
      if not vim.deep_equal(require 'utils.lsp_capabilities', blink.get_lsp_capabilities({}, false)) then
        vim.notify('utils/lsp_capabilities.lua differs from blink.cmp.get_lsp_capabilities({}, false); copy it over.', vim.log.levels.WARN)
      end
    end,

    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      keymap = {
        preset = 'super-tab',
        ['<C-k>'] = { 'select_prev', 'fallback' },
        ['<C-j>'] = { 'select_next', 'fallback' },
        ['<C-u>'] = { 'scroll_documentation_up', 'fallback' },
        ['<C-d>'] = { 'scroll_documentation_down', 'fallback' },
        ['<C-e>'] = { 'cancel', 'fallback' },
        ['<C-y>'] = { 'accept', 'fallback' },
      },

      appearance = { nerd_font_variant = 'mono' },

      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
        per_filetype = { lua = { inherit_defaults = true, 'lazydev' } },
        providers = {
          lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink', score_offset = 100 },
          buffer = {
            max_items = 5,
            opts = {
              get_bufnrs = function()
                return { vim.api.nvim_get_current_buf() }
              end,
            },
          },
        },
      },

      fuzzy = { implementation = 'prefer_rust_with_warning' },

      completion = {
        trigger = {
          show_on_x_blocked_trigger_characters = { "'", '"', '(', '{', '[', '=', ',' },
        },
        menu = {
          max_height = 10,
          border = _G.config.ui.border,
          draw = {
            columns = {
              { 'label', 'label_description', gap = 1 },
              { 'kind_icon', 'kind', gap = 1 },
            },
            treesitter = { 'lsp' },
          },
        },
        accept = {
          auto_brackets = {
            enabled = true,
            force_allow_filetypes = { 'typescript', 'javascript', 'lua' },
          },
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 300,
          treesitter_highlighting = true,
          window = { border = _G.config.ui.border, max_width = 60, max_height = 20 },
        },
        ghost_text = { enabled = true },
        list = { max_items = 15 },
      },

      signature = {
        enabled = true,
        window = { border = _G.config.ui.border },
      },

      cmdline = {
        completion = {
          menu = {
            auto_show = function()
              return vim.fn.getcmdtype() == ':'
            end,
          },
        },
      },
    },
    opts_extend = { 'sources.default' },
  },

  {
    'saghen/blink.pairs',
    version = '*',
    event = { 'InsertEnter', 'CursorHold' },
    dependencies = {
      { 'saghen/blink.lib', commit = 'e53ebc7dbb1794c97788c85c7c6100c0403ff586' },
    },
    build = function()
      require('blink.pairs').download():pwait(60000)
    end,
    opts = {
      mappings = {
        enabled = true,
        disabled_filetypes = { 'spectre_panel' },
      },
      highlights = {
        enabled = false,
        matchparen = { enabled = true, group = 'MatchParen' },
      },
    },
  },
}

-- vim: ts=2 sts=2 sw=2 et
