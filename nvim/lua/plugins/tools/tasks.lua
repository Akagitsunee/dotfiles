-- ============================================================================
-- Run configurations: overseer
-- ============================================================================
-- One picker for the project's tasks, like JetBrains' run configurations.
-- Built in: package.json scripts (run with the manager the lockfile names, so
-- pnpm in pnpm projects), Makefile targets and .vscode/tasks.json. Added
-- here: Go and Gradle, each only when its runtime exists.

local toolchain = require 'utils.toolchain'

---@param dir string
---@param names string[]
local function find_up(dir, names)
  local found = vim.fs.find(names, { upward = true, path = dir })[1]
  return found and vim.fs.dirname(found)
end

---@param cmds string[][] one task per command
---@param cwd string
local function tasks(cmds, cwd)
  return vim.tbl_map(function(cmd)
    return {
      name = table.concat(cmd, ' '),
      builder = function()
        return { cmd = cmd, cwd = cwd }
      end,
    }
  end, cmds)
end

local providers = {
  {
    name = 'go',
    generator = function(search)
      local root = find_up(search.dir, { 'go.mod' })
      if not root or not toolchain.has 'go' then
        return 'No go.mod or no Go toolchain'
      end
      return tasks({
        { 'go', 'build', './...' },
        { 'go', 'test', './...' },
        { 'go', 'run', '.' },
        { 'go', 'vet', './...' },
        { 'go', 'mod', 'tidy' },
      }, root)
    end,
  },
  {
    name = 'gradle',
    generator = function(search)
      local root = find_up(search.dir, { 'gradlew', 'settings.gradle', 'settings.gradle.kts', 'build.gradle', 'build.gradle.kts' })
      if not root or not toolchain.has 'java' then
        return 'No Gradle project or no JDK'
      end
      local gradle = vim.uv.fs_stat(vim.fs.joinpath(root, 'gradlew')) and './gradlew' or 'gradle'
      if gradle == 'gradle' and vim.fn.executable 'gradle' == 0 then
        return 'No gradlew and no gradle on $PATH'
      end
      return tasks({
        { gradle, 'build' },
        { gradle, 'test' },
        { gradle, 'run' },
        { gradle, 'check' },
        { gradle, 'clean' },
      }, root)
    end,
  },
}

local function restart_last()
  local overseer = require 'overseer'
  local finished = { overseer.STATUS.SUCCESS, overseer.STATUS.FAILURE, overseer.STATUS.CANCELED }
  local last = overseer.list_tasks({ status = finished, sort = require('overseer.task_list').sort_finished_recently })[1]
  if last then
    overseer.run_action(last, 'restart')
  else
    vim.notify('No finished task to rerun', vim.log.levels.INFO)
  end
end

return {
  {
    'stevearc/overseer.nvim',
    cmd = { 'OverseerRun', 'OverseerToggle', 'OverseerShell', 'OverseerTaskAction' },
    keys = {
      { '<leader>rr', '<cmd>OverseerRun<cr>', desc = 'Run task' },
      { '<leader>rl', restart_last, desc = 'Rerun last task' },
      { '<leader>rt', '<cmd>OverseerToggle!<cr>', desc = 'Toggle task list' },
      { '<leader>ra', '<cmd>OverseerTaskAction<cr>', desc = 'Task action' },
    },
    config = function()
      local overseer = require 'overseer'
      overseer.setup {}
      for _, provider in ipairs(providers) do
        overseer.register_template(provider)
      end
    end,
  },
}

-- vim: ts=2 sts=2 sw=2 et
