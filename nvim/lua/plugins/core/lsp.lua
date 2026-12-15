-- Wraps instead of replacing: vue_ls needs its own on_init for vtsls forwarding.
---@param name string
---@param providers string[]
local function without(name, providers)
  local base = vim.lsp.config[name].on_init
  vim.lsp.config(name, {
    on_init = function(client, result)
      for _, provider in ipairs(providers) do
        client.server_capabilities[provider] = false
      end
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
    config = function()
      local toolchain = require 'utils.toolchain'
      toolchain.ensure_mason_on_path()

      vim.lsp.config('*', { capabilities = require 'utils.lsp_capabilities' })
      without('vtsls', { 'documentFormattingProvider', 'documentRangeFormattingProvider' })
      -- Nvim 0.12 draws a server's outdated hints once another one has answered, which throws
      -- after inserting a line. The hints in .vue files come from vtsls.
      without('vue_ls', { 'documentFormattingProvider', 'documentRangeFormattingProvider', 'inlayHintProvider' })

      vim.lsp.inlay_hint.enable(true)
      vim.lsp.codelens.enable(true)

      toolchain.enable_servers()
    end,
  },
  {
    'mason-org/mason-lspconfig.nvim',
    lazy = true,
  },
  {
    'mason-org/mason.nvim',
    build = ':MasonUpdate',
    cmd = { 'Mason', 'MasonInstall', 'MasonUpdate', 'MasonUninstall', 'MasonLog' },
    config = function()
      require('mason').setup {
        registries = { 'lua:utils.mason_overrides', 'github:mason-org/mason-registry' },
        ui = { border = _G.config.ui.border },
      }
      local registry = require 'mason-registry'
      registry:on('package:install:success', vim.schedule_wrap(require('utils.toolchain').enable_servers))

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
    event = 'CursorHold',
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
                  return require('trouble.sources.snacks').actions.trouble_open.action(...)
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
