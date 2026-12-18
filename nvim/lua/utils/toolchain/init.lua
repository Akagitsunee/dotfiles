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

-- /usr/bin/java on macOS is a stub that exists without any JDK installed; java_home
-- knows the JDKs behind it, but not the ones mise or SDKMAN put on $PATH.
local function has_jdk()
  local java = vim.env.JAVA_HOME and vim.fs.joinpath(vim.env.JAVA_HOME, 'bin', 'java') or vim.fn.exepath 'java'
  if vim.fn.has 'mac' == 1 and java == '/usr/bin/java' then
    return vim.system({ '/usr/libexec/java_home' }):wait().code == 0
  end
  return executable(java) and vim.system({ java, '-version' }):wait().code == 0
end

-- intellij-lsp.nvim brings its own server, debugger and test runner for Java and Kotlin, so
-- with it on nothing here may start or install a second one. The formatters stay either way.
local use_intellij_lsp = _G.config.lsp.use_intellij_lsp

---@class Runtime
---@field name string
---@field detect fun(): boolean
---@field hint? string
---@field detect_on_filetypes? string[]
---@field servers table<string, string>
---@field tools string[]

---@type Runtime[]
M.runtimes = {
  {
    name = 'prebuilt',
    detect = function()
      return true
    end,
    servers = {
      lemminx = 'lemminx',
      lua_ls = 'lua-language-server',
      marksman = 'marksman',
      rumdl = 'rumdl',
      tombi = 'tombi',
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
      biome = 'biome',
      eslint = 'vscode-eslint-language-server',
      oxlint = 'oxlint',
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
    detect_on_filetypes = { 'java', 'kotlin' },
    servers = use_intellij_lsp and {} or { kotlin_lsp = 'intellij-server' },
    tools = use_intellij_lsp and { 'google-java-format', 'ktlint' } or { 'jdtls', 'java-debug-adapter', 'java-test', 'google-java-format', 'ktlint' },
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

function M.servers()
  local names = {}
  for _, rt in ipairs(M.runtimes) do
    if M.has(rt.name) then
      vim.list_extend(names, vim.tbl_keys(rt.servers))
    end
  end
  return names
end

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

function M.enable_servers()
  for _, rt in ipairs(M.runtimes) do
    if rt.detect_on_filetypes and found[rt.name] == nil then
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('toolchain.' .. rt.name, { clear = true }),
        pattern = rt.detect_on_filetypes,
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
