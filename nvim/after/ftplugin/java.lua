-- intellij-lsp.nvim serves Java when it is switched on; jdtls must not start beside it.
if _G.config.lsp.use_intellij_lsp then
  return
end

local toolchain = require 'utils.toolchain'
if not toolchain.has 'java' or vim.fn.executable 'jdtls' == 0 then
  return
end

-- The whole build, because jdtls knows only the modules below its root.
local root = require('utils.jvm_project').build_root(vim.api.nvim_buf_get_name(0)) or vim.fs.root(0, '.git') or vim.fn.getcwd()

local workspace = vim.fs.joinpath(vim.fn.stdpath 'cache', 'jdtls', vim.fs.basename(root) .. '-' .. vim.fn.sha256(root):sub(1, 8))

-- The test runner and jacoco jars are launched by java-test itself and must
-- not be loaded as plugins.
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
  on_attach = function()
    if #bundles > 0 then
      require('jdtls').setup_dap { hotcodereplace = 'auto' }
      -- neotest-java sends the Maven module's name, which jdtls may not know the project by; without one it searches them all.
      require('dap').listeners.on_config['neotest-java'] = function(config)
        if vim.startswith(config.name, 'neotest-java') then
          config = vim.deepcopy(config)
          config.projectName = nil
        end
        return config
      end
    end
  end,
  settings = {
    java = {
      inlayHints = { parameterNames = { enabled = 'all' } },
      signatureHelp = { enabled = true },
      contentProvider = { preferred = 'fernflower' },
      sources = { organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 } },
    },
  },
}
