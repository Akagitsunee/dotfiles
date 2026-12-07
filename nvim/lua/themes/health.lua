local M = {}

local function vec3(hex)
  local r, g, b = hex:match '#(%x%x)(%x%x)(%x%x)'
  return ('vec3(%d.0, %d.0, %d.0)'):format(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
end

function M.check()
  vim.health.start 'islands_dark colours copied outside nvim'
  local p = require('themes.islands_dark').base_30
  local repo = vim.fs.dirname(vim.fn.resolve(vim.fn.stdpath 'config'))
  local copies = {
    { 'ghostty/shaders/islands.glsl', 'const vec3 FRAME = ' .. vec3(p.statusline_bg) },
    { 'ghostty/shaders/islands.glsl', 'const vec3 TOOL_WINDOW = ' .. vec3(p.darker_black) },
    { 'ghostty/shaders/islands.glsl', 'const vec3 EDITOR = ' .. vec3(p.black) },
    { 'ghostty/themes/Islands Dark', 'background = ' .. p.black },
    { 'tmux/tmux.conf', "set -g status-style bg='" .. p.statusline_bg .. "'" },
  }
  for _, copy in ipairs(copies) do
    local path, line = repo .. '/' .. copy[1], copy[2]
    local found = vim.uv.fs_stat(path) and vim.iter(io.lines(path)):any(function(l)
      return vim.startswith(l:lower(), line:lower())
    end)
    if found then
      vim.health.ok(('%s: %s'):format(copy[1], line))
    else
      vim.health.error(('%s does not start a line with: %s'):format(copy[1], line), 'Update it to match nvim/lua/themes/islands_dark.lua.')
    end
  end
end

return M
