-- :checkhealth utils.toolchain: which runtimes, servers and Mason tools exist.
local M = {}

function M.check()
  local toolchain = require 'utils.toolchain'
  -- :checkhealth can run before nvim-lspconfig loaded and put Mason on $PATH.
  toolchain.ensure_mason_on_path()
  for _, rt in ipairs(toolchain.runtimes) do
    vim.health.start(rt.name)
    if not toolchain.has(rt.name) then
      local off = vim.list_extend(vim.tbl_keys(rt.servers), vim.deepcopy(rt.tools))
      table.sort(off)
      vim.health.warn(('%s not found%s'):format(rt.name, #off > 0 and (': turned off: ' .. table.concat(off, ', ')) or ''), rt.hint)
    else
      vim.health.ok(rt.name == 'prebuilt' and 'no runtime needed' or (rt.name .. ' found'))
      for server, bin in vim.spairs(rt.servers) do
        if vim.fn.executable(bin) == 1 then
          vim.health.ok(('server %s (%s)'):format(server, bin))
        else
          vim.health.warn(('server %s: %s is not installed'):format(server, bin), 'Run :Mason or wait for the auto-install.')
        end
      end
      for _, tool in ipairs(rt.tools) do
        if vim.uv.fs_stat(toolchain.mason_path('packages', tool)) then
          vim.health.ok('tool ' .. tool)
        else
          vim.health.warn(('tool %s is not installed'):format(tool), 'Run :MasonToolsInstall.')
        end
      end
    end
  end
end

return M
