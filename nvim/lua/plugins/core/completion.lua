-- Completion (blink.cmp), auto-pairs (blink.pairs) and Neovim-API completion for Lua (lazydev).

return {
  -- ============================================================================
  -- Lua: vim.* types for this config, completed through blink's per-filetype source
  -- ============================================================================
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = { { path = '${3rd}/luv/library', words = { 'vim%.uv' } } },
    },
  },

  -- ============================================================================
  -- blink.cmp
  -- ============================================================================
  {
    'saghen/blink.cmp',
    -- Release tags ship the prebuilt fuzzy matcher (no cargo) and skip the v2 rewrite.
    version = '1.*',
    -- CursorHold: load while the user is idle, so the first keystroke in insert
    -- mode does not pay the ~25 ms load.
    event = { 'InsertEnter', 'CmdlineEnter', 'CursorHold' },
    -- Snippets use Neovim's built-in engine; blink loads friendly-snippets by itself.
    dependencies = { 'rafamadriz/friendly-snippets' },

    config = function(_, opts)
      opts.appearance.kind_icons = _G.config.icons.kinds
      require('blink.cmp').setup(opts)
    end,

    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      -- Keys
      keymap = {
        preset = 'super-tab',
        ['<C-k>'] = { 'select_prev', 'fallback' },
        ['<C-j>'] = { 'select_next', 'fallback' },
        ['<C-u>'] = { 'scroll_documentation_up', 'fallback' },
        ['<C-d>'] = { 'scroll_documentation_down', 'fallback' },
        ['<C-e>'] = { 'cancel', 'fallback' },
        -- Not <C-Space>: that is the tmux prefix and never reaches nvim.
        ['<C-y>'] = { 'accept', 'fallback' },
      },

      appearance = { nerd_font_variant = 'mono' },

      -- Sources
      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
        per_filetype = { lua = { inherit_defaults = true, 'lazydev' } },
        providers = {
          lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink', score_offset = 100 },
          -- Current buffer only, few items: words from other buffers were mostly noise.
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

      -- Insert-mode menu, docs and ghost text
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

      -- The only signature-help popup; nothing else should open one while typing.
      signature = {
        enabled = true,
        window = { border = _G.config.ui.border },
      },

      -- Command line: menu while typing : commands, Tab-only for / and ? searches.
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

  -- ============================================================================
  -- blink.pairs
  -- ============================================================================
  {
    'saghen/blink.pairs',
    version = '*',
    event = { 'InsertEnter', 'CursorHold' },
    dependencies = {
      -- blink.lib has no releases; pin the commit blink.pairs v0.7.x was tested with,
      -- because an unpinned blink.lib once broke startup.
      { 'saghen/blink.lib', commit = 'e53ebc7dbb1794c97788c85c7c6100c0403ff586' },
    },
    -- Download the prebuilt binary from the GitHub release (no cargo needed).
    build = function()
      require('blink.pairs').download():pwait(60000)
    end,
    opts = {
      mappings = {
        enabled = true,
        disabled_filetypes = { 'spectre_panel' },
      },
      highlights = {
        -- Rainbow highlighting stays off: its experimental watcher crashed startup.
        enabled = false,
        matchparen = { enabled = true, group = 'MatchParen' },
      },
    },
  },
}

-- vim: ts=2 sts=2 sw=2 et
