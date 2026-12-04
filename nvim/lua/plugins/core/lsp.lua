-- lua/plugins/core/lsp.lua

-- Servers/tools that need a language SDK on $PATH to be useful at all
-- (e.g. gopls needs `go` to install and to do anything meaningful).
-- Everything else (JS/TS, shell, yaml, lua, the npm-based web stack, ...)
-- only needs Node (guaranteed by install.sh via nvm) or nothing, so it's
-- always installed. This lets nvim work on a fresh machine without the
-- SDK, instead of Mason repeatedly failing to install servers it can't use.
local SDK_GATED_TOOLS = {
  {
    executable = 'go',
    servers = { 'gopls' },
    tools = { 'goimports', 'gofumpt', 'golangci-lint', 'delve' },
  },
}

local function with_gated(base_list, field)
  local list = vim.deepcopy(base_list)
  for _, gated in ipairs(SDK_GATED_TOOLS) do
    if vim.fn.executable(gated.executable) == 1 then
      vim.list_extend(list, gated[field])
    end
  end
  return list
end

return {
  {
    'neovim/nvim-lspconfig',
    event = { 'BufReadPre', 'BufNewFile' },
    -- mason.nvim is intentionally not a dependency: it loads on VeryLazy via
    -- mason-tool-installer instead of delaying the first buffer. Only the PATH
    -- entry mason would add is needed up front.
    config = function(_, opts)
      -- Diagnostic display is configured once, in config/autocmds.lua -- don't
      -- duplicate vim.diagnostic.config() here, it'll race against that call.

      local lsp_utils = require 'utils.lsp'
      lsp_utils.ensure_mason_on_path()
      local capabilities = lsp_utils.capabilities()

      -- Global override for floating preview border
      local orig_util_open_floating_preview = vim.lsp.util.open_floating_preview
      vim.lsp.util.open_floating_preview = function(contents, syntax, opts, ...)
        opts = opts or {}
        opts.border = opts.border or _G.config.ui.border -- Use global border
        return orig_util_open_floating_preview(contents, syntax, opts, ...)
      end

      -- On wherever a server offers them; <leader>uh toggles hints per buffer.
      vim.lsp.inlay_hint.enable(true)
      vim.lsp.codelens.enable(true)

      local servers = opts.servers or {}
      for server_name, server_opts in pairs(servers) do
        server_opts.capabilities = vim.tbl_deep_extend('force', capabilities, server_opts.capabilities or {})
        vim.lsp.config(server_name, server_opts)
        vim.lsp.enable(server_name)
      end
    end,
  },
  {
    'mason-org/mason-lspconfig.nvim',
    lazy = true,
  },
  {
    'mason-org/mason.nvim',
    build = ':MasonUpdate',
    cmd = 'Mason',
    config = function()
      require('mason').setup { ui = { border = _G.config.ui.border } }
      require('mason-lspconfig').setup {
        ensure_installed = with_gated({
          'bashls',
          'cssls',
          'graphql',
          'html',
          'svelte',
          'jsonls',
          'lua_ls',
          'vtsls',
          'tailwindcss',
          'yamlls',
          'vue_ls',
          -- 'prismals',
        }, 'servers'),
        automatic_enable = true,
      }
    end,
  },
  {
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    dependencies = { 'mason-org/mason.nvim' },
    lazy = true,
    -- Loading mason + mason-lspconfig + the tool installer costs ~100 ms of main-thread
    -- time. Do it shortly after startup finished instead of competing with it; the
    -- servers already resolve through $PATH (see utils/lsp.lua).
    init = function()
      vim.api.nvim_create_autocmd('User', {
        pattern = 'VeryLazy',
        once = true,
        callback = function()
          vim.defer_fn(function()
            require('lazy').load { plugins = { 'mason-tool-installer.nvim' } }
          end, 1500)
        end,
      })
    end,
    config = function()
      require('mason-tool-installer').setup {
        ensure_installed = with_gated({
          -- Formatters & Linters
          'eslint_d',
          'prettierd',
          'stylua',
          'shellcheck',
          'shfmt',
          'markdownlint',
          'yamllint',
          'hadolint',
        }, 'tools'),
        run_on_start = true,
        start_delay = 3000,
        debounce_hours = 8,
      }
      -- The plugin normally triggers itself off a VimEnter autocmd registered in its
      -- plugin/ script, but since we lazy-load on VeryLazy (which fires after VimEnter
      -- has already passed), that autocmd never runs. Trigger it ourselves instead.
      require('mason-tool-installer').run_on_start()
    end,
  },
  -- Problems panel and symbol outline
  {
    'folke/trouble.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    cmd = 'Trouble',
    opts = {},
    keys = {
      { '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', desc = 'Diagnostics (Trouble)' },
      { '<leader>xb', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', desc = 'Buffer diagnostics (Trouble)' },
      { '<leader>xs', '<cmd>Trouble symbols toggle focus=false<cr>', desc = 'Symbols outline (Trouble)' },
      { '<leader>xL', '<cmd>Trouble loclist toggle<cr>', desc = 'Location list (Trouble)' },
      { '<leader>xQ', '<cmd>Trouble qflist toggle<cr>', desc = 'Quickfix list (Trouble)' },
    },
    specs = {
      {
        'folke/snacks.nvim',
        opts = function(_, opts)
          return vim.tbl_deep_extend('force', opts or {}, {
            picker = {
              actions = {
                trouble_open = function(...)
                  return require('trouble.sources.snacks').actions.trouble_open(...)
                end,
              },
              win = {
                input = {
                  keys = {
                    ['<c-t>'] = {
                      'trouble_open',
                      mode = { 'n', 'i' },
                    },
                  },
                },
              },
            },
          })
        end,
      },
    },
  },
}
-- vim: ts=2 sts=2 sw=2 et
