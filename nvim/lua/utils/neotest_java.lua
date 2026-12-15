-- neotest-java with corrections for mixed projects and for a jdtls that is still starting.
local nio = require 'nio'
local project = require 'utils.jvm_project'

local M = require 'neotest-java'

local JDTLS_TIMEOUT_MS = 60000

local is_test_file = M.is_test_file
local build_spec = M.build_spec

-- It looks at the name only and takes GreeterTest.kt too.
function M.is_test_file(path)
  return path:find '%.java$' ~= nil and is_test_file(path)
end

---@async
---@param client vim.lsp.Client
---@param module string
---@return boolean
local function knows_module(client, module)
  local answered = nio.control.future()
  local command = {
    command = 'java.project.getSettings',
    arguments = { vim.uri_from_fname(module), { 'org.eclipse.jdt.ls.core.vm.location' } },
  }
  client:request('workspace/executeCommand', command, function(err)
    answered.set(err == nil)
  end)
  return answered.wait()
end

---It asks jdtls for the module's JDK and waits forever when the answer is an error,
---as it is until jdtls has imported the project.
---@async
---@param path string
local function wait_for_jdtls(path)
  nio.scheduler()
  local module = project.module(path)
  local deadline = vim.uv.now() + JDTLS_TIMEOUT_MS
  while module and vim.uv.now() < deadline do
    local client = vim.lsp.get_clients({ name = 'jdtls' })[1]
    -- Without a client neotest-java opens a Java file, which starts one.
    if not client or (client.initialized and knows_module(client, module)) then
      return
    end
    nio.sleep(500)
    nio.scheduler()
  end
  error(('jdtls has not loaded %s. :checkhealth vim.lsp shows its state.'):format(module or path), 0)
end

function M.build_spec(args)
  wait_for_jdtls(args.tree:data().path)
  return build_spec(args)
end

return M
