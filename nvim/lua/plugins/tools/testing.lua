local toolchain = require 'utils.toolchain'

local function adapters()
  local list = {}
  if toolchain.has 'node' then
    list[#list + 1] = require 'neotest-vitest'
    list[#list + 1] = require 'neotest-jest'
  end
  if toolchain.has 'go' then
    list[#list + 1] = require 'neotest-golang'
  end
  -- Both adapters run through jdtls and kotlin-lsp, which intellij-lsp.nvim replaces.
  if toolchain.has 'java' and not _G.config.lsp.use_intellij_lsp then
    list[#list + 1] = require 'utils.neotest_java'
    list[#list + 1] = require 'utils.neotest_kotlin'
  end
  return list
end

---Adapters run one Maven or Gradle module at a time, and neotest mixes up the results
---of a run with several parts, so every module gets its own run.
---@param client neotest.Client
local function split_runs_by_module(client)
  client.listeners.starting = function()
    local runner = client._runner
    local run_tree = runner.run_tree
    runner.run_tree = function(self, tree, ...)
      local options = { ... }
      local parts = require('utils.jvm_project').split_by_module(tree)
      if #parts == 1 then
        return run_tree(self, parts[1], ...)
      end
      local results = require('nio').gather(vim.tbl_map(function(part)
        return function()
          return run_tree(self, part, unpack(options))
        end
      end, parts))
      return vim.tbl_extend('force', unpack(results))
    end
  end
end

---neotest's own run(cwd) picks one adapter at random when a project has several,
---such as Java and Kotlin or Vitest and Jest.
---@param client neotest.Client
local function every_adapter(client)
  split_runs_by_module(client)
  return {
    run = function()
      local nio = require 'nio'
      nio.run(function()
        local ids = client:get_adapters()
        if #ids == 0 then
          vim.notify('No tests found', vim.log.levels.INFO)
        end
        for _, id in ipairs(ids) do
          nio.run(function()
            require('neotest').run.run { suite = true, adapter = id }
          end)
        end
      end)
    end,
  }
end

---@param fn fun(neotest: table)
local function neotest(fn)
  return function()
    fn(require 'neotest')
  end
end

return {
  {
    'nvim-neotest/neotest',
    dependencies = { 'nvim-neotest/nvim-nio', 'nvim-lua/plenary.nvim' },
    -- stylua: ignore
    keys = {
      { '<leader>tt', neotest(function(n) n.run.run() end), desc = 'Run nearest test' },
      { '<leader>tf', neotest(function(n) n.run.run(vim.fn.expand '%') end), desc = 'Run file' },
      { '<leader>tT', neotest(function(n) n.every_adapter.run() end), desc = 'Run all tests' },
      { '<leader>tl', neotest(function(n) n.run.run_last() end), desc = 'Run last' },
      { '<leader>td', neotest(function(n) n.run.run { strategy = 'dap' } end), desc = 'Debug nearest test' },
      { '<leader>tS', neotest(function(n) n.run.stop() end), desc = 'Stop' },
      { '<leader>ts', neotest(function(n) n.summary.toggle() end), desc = 'Toggle summary' },
      { '<leader>to', neotest(function(n) n.output.open { enter = true, auto_close = true } end), desc = 'Show output' },
      { '<leader>tO', neotest(function(n) n.output_panel.toggle() end), desc = 'Toggle output panel' },
    },
    config = function()
      require('neotest').setup {
        adapters = adapters(),
        consumers = { every_adapter = every_adapter },
        status = { signs = true, virtual_text = false },
        output = { open_on_run = false },
        quickfix = { open = false },
      }
    end,
  },
  { 'marilari88/neotest-vitest', lazy = true },
  { 'nvim-neotest/neotest-jest', lazy = true },
  { 'fredrikaverpil/neotest-golang', lazy = true },
  { 'rcasia/neotest-java', lazy = true },
}

-- vim: ts=2 sts=2 sw=2 et
