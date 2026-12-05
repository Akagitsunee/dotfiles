-- Language servers, Mason and the problems panel.
--
-- Server settings live in after/lsp/<name>.lua (merged over nvim-lspconfig's
-- lsp/<name>.lua by vim.lsp.config). Which servers run, and what Mason
-- installs, is decided by utils/toolchain.

-- Mirrors blink.cmp 1.x get_lsp_capabilities() so the first buffer does not
-- load blink (~30-50 ms) just to build this table. blink re-applies the same
-- table through vim.lsp.config('*') when it loads.
local capabilities = {
  textDocument = {
    completion = {
      completionItem = {
        snippetSupport = true,
        commitCharactersSupport = false,
        documentationFormat = { 'markdown', 'plaintext' },
        deprecatedSupport = true,
        preselectSupport = false,
        tagSupport = { valueSet = { 1 } },
        insertReplaceSupport = true,
        resolveSupport = {
          properties = { 'documentation', 'detail', 'additionalTextEdits', 'command', 'data' },
        },
        insertTextModeSupport = { valueSet = { 1 } },
        labelDetailsSupport = true,
      },
      completionList = {
        itemDefaults = { 'commitCharacters', 'editRange', 'insertTextFormat', 'insertTextMode', 'data' },
      },
      contextSupport = true,
      insertTextMode = 1,
    },
  },
}

-- Formatting belongs to conform (project formatter, else oxfmt). svelte keeps
-- its formatter: outside Prettier/Biome projects it is the only one. Dropping the
-- capability in on_init also keeps these servers out of formatexpr (gq).
-- Wraps instead of replacing: vue_ls needs its own on_init for vtsls forwarding.
local function without_formatting(name)
  local base = vim.lsp.config[name].on_init
  vim.lsp.config(name, {
    on_init = function(client, result)
      client.server_capabilities.documentFormattingProvider = false
      client.server_capabilities.documentRangeFormattingProvider = false
      if base then
        return base(client, result)
      end
    end,
  })
end

return {
  {
    'neovim/nvim-lspconfig',
    event = { 'BufReadPre', 'BufNewFile' },
    -- mason.nvim is intentionally not a dependency: it loads on VeryLazy via
    -- mason-tool-installer instead of delaying the first buffer.
    config = function()
      local toolchain = require 'utils.toolchain'
      toolchain.ensure_mason_on_path()

      vim.lsp.config('*', { capabilities = capabilities })
      for _, name in ipairs { 'vtsls', 'vue_ls' } do
        without_formatting(name)
      end

      -- On wherever a server offers them; <leader>uh toggles hints per buffer.
      vim.lsp.inlay_hint.enable(true)
      vim.lsp.codelens.enable(true)

      toolchain.enable_servers()
    end,
  },
  -- Only its lspconfig -> Mason package name table, for mason-tool-installer.
  {
    'mason-org/mason-lspconfig.nvim',
    lazy = true,
  },
  {
    'mason-org/mason.nvim',
    build = ':MasonUpdate',
    cmd = { 'Mason', 'MasonInstall', 'MasonUpdate', 'MasonUninstall', 'MasonLog' },
    config = function()
      require('mason').setup { ui = { border = _G.config.ui.border } }
      local registry = require 'mason-registry'
      -- On a fresh machine servers appear while nvim runs: start them right away.
      -- Servers are enabled by utils.toolchain only, never just because Mason has them.
      registry:on('package:install:success', vim.schedule_wrap(require('utils.toolchain').enable_servers))

      -- Installs report in one updating notification; failures also get their own
      -- error toast from mason-tool-installer.
      local started, finished, failed = 0, 0, 0
      local function progress()
        local msg = finished < started and ('Installing %d/%d'):format(finished, started) or ('Installed %d packages'):format(finished - failed)
        if failed > 0 then
          msg = msg .. (', %d failed (:Mason shows why)'):format(failed)
        end
        vim.notify(msg, failed > 0 and vim.log.levels.WARN or vim.log.levels.INFO, { id = 'mason_install', title = 'Mason' })
      end
      registry:on(
        'package:install:handle',
        vim.schedule_wrap(function()
          started = started + 1
          progress()
        end)
      )
      registry:on(
        'package:install:success',
        vim.schedule_wrap(function()
          finished = finished + 1
          progress()
        end)
      )
      registry:on(
        'package:install:failed',
        vim.schedule_wrap(function()
          finished, failed = finished + 1, failed + 1
          progress()
        end)
      )
    end,
  },
  {
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    dependencies = { 'mason-org/mason.nvim', 'mason-org/mason-lspconfig.nvim' },
    cmd = { 'MasonToolsInstall', 'MasonToolsUpdate' },
    -- Its per-package "installing" / "installed" toasts (two per package on a fresh
    -- machine) give way to mason's progress notification; its errors stay.
    specs = {
      {
        'folke/snacks.nvim',
        opts = {
          notifier = {
            filter = function(notif)
              return notif.title ~= 'mason-tool-installer' or notif.level == 'error'
            end,
          },
        },
      },
    },
    -- Loading mason + mason-lspconfig + the tool installer costs ~100 ms of main-thread
    -- time. Do it shortly after startup finished instead of competing with it; the
    -- servers already resolve through $PATH (see utils/toolchain).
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
        -- Servers too: mason-lspconfig skips its own ensure_installed when headless,
        -- and install.sh bootstraps through MasonToolsInstallSync.
        ensure_installed = vim.list_extend(require('utils.toolchain').servers(), require('utils.toolchain').tools()),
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
