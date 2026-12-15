-- kotlin-lsp also builds, runs and debugs: these are the commands JetBrains' own VS Code extension uses.
local project = require 'utils.jvm_project'

local M = {}

---@param path string
---@return vim.lsp.Client?
function M.client(path)
  for _, client in ipairs(vim.lsp.get_clients { name = 'kotlin_lsp' }) do
    if client.root_dir and vim.fs.relpath(client.root_dir, path) then
      return client
    end
  end
end

---@param client vim.lsp.Client
---@param command string
---@param argument table?
---@param callback fun(err: lsp.ResponseError?, result: any)
function M.execute(client, command, argument, callback)
  client:request('workspace/executeCommand', { command = command, arguments = { argument } }, callback)
end

---A launch that builds the module of `file` first.
---@param file string
---@param config table
---@return dap.Configuration
function M.launch_config(file, config)
  return vim.tbl_extend('error', { type = 'kotlin', request = 'launch', file = file, tool = 'java', repl_lang = 'kotlin' }, config)
end

---@param file string
---@return string
local function main_class(file)
  local package
  for line in io.lines(file) do
    package = package or line:match '^package%s+([%w_.]+)'
  end
  local name = vim.fn.fnamemodify(file, ':t:r'):gsub('[^%w_]', '_'):gsub('^%l', string.upper) .. 'Kt'
  return package and package .. '.' .. name or name
end

---@param bufnr integer
---@return dap.Configuration[]
local function main_configs(bufnr)
  if vim.bo[bufnr].filetype ~= 'kotlin' then
    return {}
  end
  local root = project.root(vim.api.nvim_buf_get_name(bufnr))
  if not root then
    return {}
  end
  local search = vim.system({ 'rg', '--files-with-matches', '--glob', '*.kt', [[^(suspend )?fun main\(]], root }, { text = true }):wait()
  return vim.tbl_map(function(file)
    local class = main_class(file)
    return M.launch_config(file, { name = 'Launch ' .. class, mainClass = class, cwd = root })
  end, vim.split(search.stdout, '\n', { trimempty = true }))
end

---@param dap table
function M.setup_dap(dap)
  dap.adapters.kotlin = function(on_adapter, config)
    local client = M.client(config.file)
    if not client then
      vim.notify('kotlin-lsp runs Kotlin programs: open a Kotlin file of this project first', vim.log.levels.WARN)
      return
    end
    M.execute(client, 'start_debug_server', nil, function(err, port)
      if err then
        vim.notify('kotlin-lsp: ' .. err.message, vim.log.levels.ERROR)
        return
      end
      on_adapter { type = 'server', host = '127.0.0.1', port = port, id = 'intellij_jvm' }
    end)
  end
  dap.providers.configs.kotlin = main_configs
end

return M
