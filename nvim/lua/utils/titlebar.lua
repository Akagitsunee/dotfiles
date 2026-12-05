-- ============================================================================
-- Title bar (tabline), JetBrains style
-- ============================================================================
-- A coloured project badge, the project name and the git branch on the frame
-- row above the panels. Colours in plugins/ui/colorscheme.lua.
local M = {}

-- JetBrains picks the badge colour from the project name; so do we.
local BADGE_COLOURS = 6

local function project_root()
  local buf = vim.api.nvim_get_current_buf()
  local root = vim.b[buf].islands_project_root
  if not root then
    root = vim.fs.root(buf, '.git') or vim.uv.cwd() or ''
    vim.b[buf].islands_project_root = root
  end
  return root
end

function M.render()
  local name = vim.fs.basename(project_root())
  if name == '' then
    name = vim.fs.basename(vim.uv.cwd() or '')
  end
  local hash = 0
  for i = 1, #name do
    hash = (hash * 31 + name:byte(i)) % 997
  end
  local badge = 'IslandsBadge' .. (hash % BADGE_COLOURS + 1)
  local branch = vim.b.gitsigns_head or vim.g.gitsigns_head
  local escaped = name:gsub('%%', '%%%%')

  local parts = {
    '%#IslandsTitleBar# ',
    '%#' .. badge .. 'Cap#',
    '%#' .. badge .. '#' .. name:sub(1, 1):upper(),
    '%#' .. badge .. 'Cap#',
    '%#IslandsTitleBar# ' .. escaped,
  }
  if branch and branch ~= '' then
    parts[#parts + 1] = '%#IslandsTitleBarMuted#     ' .. branch:gsub('%%', '%%%%')
  end
  return table.concat(parts)
end

return M

-- vim: ts=2 sts=2 sw=2 et
