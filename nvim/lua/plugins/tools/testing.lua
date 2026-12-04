-- ============================================================================
-- Tests: neotest
-- ============================================================================
-- Run/debug the nearest test, a file or the project, with results in the sign
-- column, a summary tree and an output panel. An adapter registers only when
-- its runtime exists, so a machine without Go or a JDK has no Go/Java tests
-- instead of errors. Vitest and Jest run from the project's node_modules/.bin,
-- which works the same under pnpm. Debugging goes through nvim-dap
-- (js-debug, delve via dap-go, or jdtls).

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
  if toolchain.has 'java' then
    list[#list + 1] = require 'neotest-java'
  end
  return list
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
      { '<leader>tT', neotest(function(n) n.run.run(vim.uv.cwd()) end), desc = 'Run all tests' },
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
        -- Failures show in the gutter and the output panel, not as inline text.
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
