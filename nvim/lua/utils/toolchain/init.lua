-- Runtimes and the language servers / Mason tools that need them.
--
-- One table decides both what Mason installs and which servers get enabled. A
-- server starts only when its runtime exists and its binary is on $PATH, so a
-- machine without Node, Go or a JDK just has fewer features instead of errors.
-- `:checkhealth utils.toolchain` lists what is missing.
local M = {}

local mason_root = vim.env.MASON or vim.fs.joinpath(vim.fn.stdpath 'data', 'mason')

---@param ... string
function M.mason_path(...)
  return vim.fs.joinpath(mason_root, ...)
end

-- Mason prepends its bin dir to $PATH only once it is set up, which happens
-- after startup; servers must resolve before the first buffer attaches.
function M.ensure_mason_on_path()
  local bin = M.mason_path 'bin'
  if not (vim.env.PATH or ''):find(bin, 1, true) then
    vim.env.PATH = bin .. ':' .. (vim.env.PATH or '')
  end
end

local function executable(bin)
  return vim.fn.executable(bin) == 1
end

-- /usr/bin/java on macOS is a stub that exists without any JDK installed.
local function has_jdk()
  if vim.fn.has 'mac' == 1 then
    return vim.system({ '/usr/libexec/java_home' }):wait().code == 0
  end
  local java = vim.env.JAVA_HOME and vim.fs.joinpath(vim.env.JAVA_HOME, 'bin', 'java') or 'java'
  return executable(java) and vim.system({ java, '-version' }):wait().code == 0
end

---@class Runtime
---@field name string
---@field detect fun(): boolean
---@field hint? string How to get it, shown by :checkhealth
---@field filetypes? string[] Detect lazily, when one of these filetypes opens
---@field servers table<string, string> lspconfig name -> binary it runs
---@field tools string[] Mason packages: formatters, linters, debug adapters

---@type Runtime[]
M.runtimes = {
  {
    name = 'prebuilt', -- Mason downloads a ready binary
    detect = function()
      return true
    end,
    servers = {
      lua_ls = 'lua-language-server',
      marksman = 'marksman', -- Markdown links, headings, references
      rumdl = 'rumdl', -- Markdown lint
      tombi = 'tombi', -- TOML
    },
    tools = { 'stylua', 'shfmt', 'shellcheck', 'hadolint' },
  },
  {
    name = 'node',
    hint = 'Install Node.js with npm: Mason installs these packages through npm.',
    detect = function()
      return executable 'node' and executable 'npm'
    end,
    servers = {
      angularls = 'ngserver',
      bashls = 'bash-language-server',
      biome = 'biome', -- only in projects with a biome config
      eslint = 'vscode-eslint-language-server', -- only in projects with an ESLint config
      oxlint = 'oxlint', -- everywhere else (after/lsp/oxlint.lua)
      cssls = 'vscode-css-language-server',
      graphql = 'graphql-lsp',
      html = 'vscode-html-language-server',
      jsonls = 'vscode-json-language-server',
      svelte = 'svelteserver',
      tailwindcss = 'tailwindcss-language-server',
      vtsls = 'vtsls',
      vue_ls = 'vue-language-server',
      yamlls = 'yaml-language-server',
    },
    tools = { 'prettierd', 'oxfmt', 'js-debug-adapter' },
  },
  {
    name = 'go',
    hint = 'Install Go (dotfiles installer component `go`).',
    detect = function()
      return executable 'go'
    end,
    servers = { gopls = 'gopls' },
    tools = { 'goimports', 'gofumpt', 'golangci-lint', 'delve' },
  },
  {
    name = 'java',
    hint = 'Install a JDK 21+ (dotfiles installer component `java`, Temurin 21).',
    detect = has_jdk,
    filetypes = { 'java', 'kotlin' },
    -- jdtls is started by nvim-jdtls from after/ftplugin/java.lua, not vim.lsp.enable.
    servers = { kotlin_lsp = 'intellij-server' },
    tools = { 'jdtls', 'java-debug-adapter', 'java-test', 'google-java-format', 'ktlint' },
  },
  {
    name = 'tree-sitter',
    hint = 'Install the tree-sitter CLI: nvim-treesitter needs it to build parsers.',
    detect = function()
      return executable 'tree-sitter'
    end,
    servers = {},
    tools = {},
  },
}

local found = {} ---@type table<string, boolean>

--- Whether a runtime is installed. Detected once per session.
---@param name string
function M.has(name)
  if found[name] == nil then
    for _, rt in ipairs(M.runtimes) do
      if rt.name == name then
        found[name] = rt.detect()
      end
    end
  end
  return found[name]
end

--- lspconfig names of the servers Mason should install on this machine.
function M.servers()
  local names = {}
  for _, rt in ipairs(M.runtimes) do
    if M.has(rt.name) then
      vim.list_extend(names, vim.tbl_keys(rt.servers))
    end
  end
  return names
end

--- Mason packages (non-servers) to install on this machine.
function M.tools()
  local names = {}
  for _, rt in ipairs(M.runtimes) do
    if M.has(rt.name) then
      vim.list_extend(names, rt.tools)
    end
  end
  return names
end

---@param rt Runtime
local function enable_runtime(rt)
  if not M.has(rt.name) then
    return
  end
  local names = {}
  for server, bin in pairs(rt.servers) do
    if not vim.lsp.is_enabled(server) and executable(bin) then
      names[#names + 1] = server
    end
  end
  if #names > 0 then
    vim.lsp.enable(names)
  end
end

--- Enable every server whose runtime and binary exist. Safe to call again,
--- e.g. after Mason finished installing something.
function M.enable_servers()
  for _, rt in ipairs(M.runtimes) do
    if rt.filetypes and found[rt.name] == nil then
      -- Detection is slow (spawns a process): wait for a buffer that needs it.
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('toolchain.' .. rt.name, { clear = true }),
        pattern = rt.filetypes,
        once = true,
        callback = function()
          enable_runtime(rt)
        end,
      })
    else
      enable_runtime(rt)
    end
  end
end

return M
