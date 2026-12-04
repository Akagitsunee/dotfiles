-- Java through nvim-jdtls (workspace handling and jdtls' extended commands).
-- Without a JDK or Mason's jdtls, Java buffers just have no language server.
-- The java-debug and java-test bundles below make jdtls the debug adapter;
-- on_attach registers it with nvim-dap.
local toolchain = require 'utils.toolchain'
if not toolchain.has 'java' or vim.fn.executable 'jdtls' == 0 then
  return
end

local root = vim.fs.root(0, {
  { 'gradlew', 'mvnw', 'settings.gradle', 'settings.gradle.kts', 'pom.xml', 'build.gradle', 'build.gradle.kts' },
  '.git',
}) or vim.fn.getcwd()

-- jdtls keeps one index per project.
local workspace = vim.fs.joinpath(vim.fn.stdpath 'cache', 'jdtls', vim.fs.basename(root) .. '-' .. vim.fn.sha256(root):sub(1, 8))

-- java-debug and java-test plugins for jdtls. The test runner and jacoco jars
-- are launched by java-test itself and must not be loaded as plugins.
local bundles = vim.fn.glob(toolchain.mason_path('packages', 'java-debug-adapter', 'extension', 'server', 'com.microsoft.java.debug.plugin-*.jar'), true, true)
for _, jar in ipairs(vim.fn.glob(toolchain.mason_path('packages', 'java-test', 'extension', 'server', '*.jar'), true, true)) do
  local name = vim.fs.basename(jar)
  if name ~= 'com.microsoft.java.test.runner-jar-with-dependencies.jar' and name ~= 'jacocoagent.jar' then
    bundles[#bundles + 1] = jar
  end
end

local cmd = { 'jdtls', '-data', workspace }
local lombok = toolchain.mason_path('packages', 'jdtls', 'lombok.jar')
if vim.uv.fs_stat(lombok) then
  cmd[#cmd + 1] = '--jvm-arg=-javaagent:' .. lombok
end

require('jdtls').start_or_attach {
  cmd = cmd,
  root_dir = root,
  -- vim.lsp.start does not apply vim.lsp.config('*'), so pass the shared capabilities.
  capabilities = vim.lsp.config['*'].capabilities,
  init_options = { bundles = bundles },
  -- Adapter plus one launch configuration per main class (a dap provider,
  -- resolved when a session starts). Needs the java-debug bundle.
  on_attach = function()
    if #bundles > 0 then
      require('jdtls').setup_dap { hotcodereplace = 'auto' }
    end
  end,
  settings = {
    java = {
      inlayHints = { parameterNames = { enabled = 'all' } },
      signatureHelp = { enabled = true },
      contentProvider = { preferred = 'fernflower' }, -- decompile library classes on gd
      sources = { organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 } },
    },
  },
}
