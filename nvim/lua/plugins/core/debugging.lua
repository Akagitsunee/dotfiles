local toolchain = require 'utils.toolchain'

local js_filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'vue', 'svelte' }

local skip_files = { '<node_internals>/**', '**/node_modules/**' }

---@param bufnr integer
---@param rel string
---@return string?
local function find_up(bufnr, rel)
  local start = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
  for dir in vim.fs.parents(start .. '/_') do
    local path = vim.fs.joinpath(dir, rel)
    if vim.uv.fs_stat(path) then
      return path
    end
  end
end

local dev_ports = {
  { 'angular.json', 4200 },
  { { 'vite.config.ts', 'vite.config.js', 'vite.config.mts', 'vite.config.mjs' }, 5173 },
  { { 'next.config.ts', 'next.config.js', 'next.config.mjs' }, 3000 },
}

local function dev_server_url(bufnr)
  for _, entry in ipairs(dev_ports) do
    local root = vim.fs.root(bufnr, entry[1])
    if root then
      local names = type(entry[1]) == 'table' and entry[1] or { entry[1] }
      local file = io.open(vim.fs.find(names, { path = root })[1])
      local port = file and file:read('*a'):match 'server%s*:%s*{[^}]-port%s*:%s*(%d+)'
      if file then
        file:close()
      end
      return ('http://localhost:%d'):format(port or entry[2])
    end
  end
  return 'http://localhost:3000'
end

---@param dap table
local function setup_js(dap)
  local adapter = vim.fn.exepath 'js-debug-adapter'
  if not toolchain.has 'node' or adapter == '' then
    return
  end

  for _, kind in ipairs { 'node', 'chrome' } do
    dap.adapters['pwa-' .. kind] = {
      type = 'server',
      host = 'localhost',
      port = '${port}',
      executable = { command = adapter, args = { '${port}' } },
    }
    -- launch.json files use the VS Code names; js-debug only accepts pwa-*.
    dap.adapters[kind] = function(on_adapter, config)
      config.type = 'pwa-' .. kind
      on_adapter(dap.adapters['pwa-' .. kind])
    end
  end

  local vscode = require 'dap.ext.vscode'
  for _, kind in ipairs { 'node', 'pwa-node', 'chrome', 'pwa-chrome' } do
    vscode.type_to_filetypes[kind] = js_filetypes
  end

  dap.providers.configs['js-debug'] = function(bufnr)
    if not vim.list_contains(js_filetypes, vim.bo[bufnr].filetype) then
      return {}
    end
    local configs = {
      {
        type = 'pwa-node',
        request = 'attach',
        name = 'Attach to Node process',
        processId = function()
          return require('dap.utils').pick_process { filter = 'node' }
        end,
        cwd = '${workspaceFolder}',
        skipFiles = skip_files,
      },
      {
        type = 'pwa-chrome',
        request = 'launch',
        name = 'Chrome: open dev server',
        url = function()
          return coroutine.create(function(dap_run_co)
            vim.ui.input({ prompt = 'URL: ', default = dev_server_url(bufnr) }, function(url)
              coroutine.resume(dap_run_co, (url and url ~= '') and url or dap.ABORT)
            end)
          end)
        end,
        webRoot = '${workspaceFolder}',
        sourceMaps = true,
        skipFiles = skip_files,
      },
    }

    -- A component runs in the browser or in the test that mounts it.
    if vim.list_contains({ 'vue', 'svelte' }, vim.bo[bufnr].filetype) then
      return configs
    end

    local tsx = find_up(bufnr, 'node_modules/.bin/tsx')
    table.insert(configs, 1, {
      type = 'pwa-node',
      request = 'launch',
      name = tsx and 'Launch file (tsx)' or 'Launch file (node)',
      program = '${file}',
      cwd = '${workspaceFolder}',
      runtimeExecutable = tsx or 'node',
      sourceMaps = true,
      skipFiles = skip_files,
    })

    -- Under pnpm the node_modules/.bin entries are shell shims, so point node at the real JS.
    local vitest = find_up(bufnr, 'node_modules/vitest/vitest.mjs')
    if vitest then
      configs[#configs + 1] = {
        type = 'pwa-node',
        request = 'launch',
        name = 'Vitest: debug file',
        program = vitest,
        args = { 'run', '${file}' },
        cwd = vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(vitest))),
        autoAttachChildProcesses = true,
        smartStep = true,
        console = 'integratedTerminal',
        skipFiles = skip_files,
      }
    end
    local jest = find_up(bufnr, 'node_modules/jest/bin/jest.js')
    if jest then
      configs[#configs + 1] = {
        type = 'pwa-node',
        request = 'launch',
        name = 'Jest: debug file',
        program = jest,
        args = { '--runInBand', '${file}' },
        cwd = vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(jest)))),
        console = 'integratedTerminal',
        skipFiles = skip_files,
      }
    end
    return configs
  end
end

local function define_signs()
  local signs = {
    DapBreakpoint = { '', 'DiagnosticError' },
    DapBreakpointCondition = { '', 'DiagnosticWarn' },
    DapBreakpointRejected = { '', 'DiagnosticHint' },
    DapLogPoint = { '', 'DiagnosticInfo' },
    DapStopped = { '', 'DiagnosticOk', 'Visual' },
  }
  for name, sign in pairs(signs) do
    vim.fn.sign_define(name, { text = sign[1], texthl = sign[2], linehl = sign[3] or '', numhl = '' })
  end
end

local function setup_repl_highlights()
  local installed = vim.treesitter.language.add 'dap_repl'
  if not installed and (not toolchain.has 'tree-sitter' or vim.fn.executable 'cc' == 0) then
    return
  end
  require('nvim-dap-repl-highlights').setup()
  if not installed then
    require('nvim-treesitter').install { 'dap_repl' }
  end
end

local function dap_call(fn)
  return function()
    require('dap')[fn]()
  end
end

local function view_call(fn)
  return function()
    require('dap-view')[fn]()
  end
end

---@param prompt string
---@param set fun(input: string)
local function with_input(prompt, set)
  return function()
    vim.ui.input({ prompt = prompt }, function(input)
      if input and input ~= '' then
        set(input)
      end
    end)
  end
end

local keys = {
  -- JetBrains
  { '<F7>', dap_call 'step_into', desc = 'Step into' },
  { '<F8>', dap_call 'step_over', desc = 'Step over' },
  { '<S-F8>', dap_call 'step_out', desc = 'Step out' },
  { '<F9>', dap_call 'continue', desc = 'Resume / start debugging' },
  { '<S-F9>', dap_call 'continue', desc = 'Debug (pick configuration)' },
  { '<M-F9>', dap_call 'run_to_cursor', desc = 'Run to cursor' },
  { '<C-F8>', dap_call 'toggle_breakpoint', desc = 'Toggle breakpoint' },
  { '<C-F2>', dap_call 'terminate', desc = 'Stop debugging' },
  { '<M-F8>', view_call 'hover', desc = 'Evaluate expression', mode = { 'n', 'x' } },
  -- <leader>d
  { '<leader>dc', dap_call 'continue', desc = 'Continue / start' },
  { '<leader>dl', dap_call 'run_last', desc = 'Run last' },
  { '<leader>dC', dap_call 'run_to_cursor', desc = 'Run to cursor' },
  { '<leader>dt', dap_call 'terminate', desc = 'Terminate' },
  { '<leader>do', dap_call 'step_over', desc = 'Step over' },
  { '<leader>di', dap_call 'step_into', desc = 'Step into' },
  { '<leader>dO', dap_call 'step_out', desc = 'Step out' },
  { '<leader>db', dap_call 'toggle_breakpoint', desc = 'Toggle breakpoint' },
  {
    '<leader>dB',
    with_input('Breakpoint condition: ', function(cond)
      require('dap').set_breakpoint(cond)
    end),
    desc = 'Conditional breakpoint',
  },
  {
    '<leader>dp',
    with_input('Log message: ', function(msg)
      require('dap').set_breakpoint(nil, nil, msg)
    end),
    desc = 'Log point',
  },
  { '<leader>dx', dap_call 'clear_breakpoints', desc = 'Clear breakpoints' },
  { '<leader>du', view_call 'toggle', desc = 'Toggle debug view' },
  { '<leader>de', view_call 'hover', desc = 'Evaluate expression', mode = { 'n', 'x' } },
  { '<leader>dw', view_call 'add_expr', desc = 'Watch expression', mode = { 'n', 'x' } },
  {
    '<leader>dr',
    function()
      require('dap-view').jump_to_view 'repl'
    end,
    desc = 'REPL',
  },
}

-- What tmux and Ghostty actually send for the modified F-keys above.
local terminal_alias = {
  ['<S-F8>'] = '<F20>',
  ['<S-F9>'] = '<F21>',
  ['<M-F9>'] = '<F57>',
  ['<C-F8>'] = '<F32>',
  ['<C-F2>'] = '<F26>',
  ['<M-F8>'] = '<F56>',
}
for i = 1, #keys do
  local alias = terminal_alias[keys[i][1]]
  if alias then
    keys[#keys + 1] = vim.tbl_extend('force', keys[i], { alias })
  end
end

return {
  {
    'mfussenegger/nvim-dap',
    dependencies = {
      'igorlfs/nvim-dap-view',
      'leoluz/nvim-dap-go',
    },
    keys = keys,
    config = function()
      local dap = require 'dap'
      dap.set_log_level 'WARN'
      define_signs()

      require('dap-view').setup {
        winbar = {
          sections = { 'scopes', 'watches', 'breakpoints', 'threads', 'repl', 'console' },
          default_section = 'scopes',
          controls = { enabled = true },
        },
        virtual_text = { enabled = true, position = 'eol' },
      }
      -- The view opens with a session and stays open after it ends, so a
      -- panic or failed assertion in the console is still there to read.
      -- Kotlin test runs are sessions without debugging and leave it closed.
      dap.listeners.before.event_initialized['open-view'] = function(session)
        if not session.config.noDebug then
          require('dap-view').open()
        end
      end

      setup_js(dap)
      if toolchain.has 'java' then
        require('utils.kotlin').setup_dap(dap)
      end

      -- dap-go's own configurations cover file, package and test debugging.
      if toolchain.has 'go' and vim.fn.executable 'dlv' == 1 then
        require('dap-go').setup()
      end

      setup_repl_highlights()
    end,
  },
  { 'igorlfs/nvim-dap-view', version = '1.*', lazy = true },
  { 'leoluz/nvim-dap-go', lazy = true },
  { 'LiadOz/nvim-dap-repl-highlights', lazy = true },
}

-- vim: ts=2 sts=2 sw=2 et
