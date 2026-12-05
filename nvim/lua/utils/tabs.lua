-- ============================================================================
-- Editor tabs in the winbar, JetBrains style
-- ============================================================================
-- One tab per listed buffer, in the order they were opened. The window's own
-- buffer is a rounded pill; modified buffers get a dot. When the tabs don't
-- fit, the ones farthest from the current tab are left out.
-- Set on file windows by config/autocmds.lua; colours in plugins/ui/colorscheme.lua.
local M = {}

local has_devicons, devicons = pcall(require, 'nvim-web-devicons')

local function file_icon(name)
  if not has_devicons then
    return nil, nil
  end
  return devicons.get_icon(name, vim.fn.fnamemodify(name, ':e'), { default = true })
end

---@return {buf: integer, name: string, icon?: string, icon_hl?: string}[]
local function listed_tabs()
  local tabs, seen = {}, {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted then
      local path = vim.api.nvim_buf_get_name(buf)
      local name = path == '' and '[No Name]' or vim.fs.basename(path)
      local icon, icon_hl = file_icon(name)
      tabs[#tabs + 1] = { buf = buf, path = path, name = name, icon = icon, icon_hl = icon_hl }
      seen[name] = (seen[name] or 0) + 1
    end
  end
  -- Same file name twice: add the parent folder, like JetBrains does.
  for _, tab in ipairs(tabs) do
    if seen[tab.name] > 1 and tab.path ~= '' then
      tab.name = tab.name .. ' · ' .. vim.fs.basename(vim.fs.dirname(tab.path))
    end
    if vim.bo[tab.buf].modified then
      tab.name = tab.name .. ' ●'
    end
  end
  return tabs
end

local function tab_width(tab)
  return vim.api.nvim_strwidth(tab.name) + (tab.icon and 2 or 0) + 6
end

-- Mouse clicks are a bonus; the keys are <S-h>/<S-l>, <leader>fb and <leader>bd.
function M.select(buf)
  vim.api.nvim_set_current_buf(buf)
end

function M.close(buf)
  Snacks.bufdelete(buf)
end

local function render_tab(tab, current)
  local name = tab.name:gsub('%%', '%%%%')
  local click = '%' .. tab.buf .. "@v:lua.require'utils.tabs'.select@"
  local close = '%' .. tab.buf .. "@v:lua.require'utils.tabs'.close@×%X"
  if current then
    local icon = tab.icon and (tab.icon .. ' ') or ''
    return table.concat {
      click,
      '%#IslandsTabCap#%#IslandsTabActive#',
      icon,
      name,
      ' %#IslandsTabClose#',
      close,
      '%#IslandsTabCap#%#IslandsEditor# ',
    }
  end
  local icon = tab.icon and ('%#' .. (tab.icon_hl or 'IslandsTab') .. '#' .. tab.icon .. ' ') or ''
  return click .. '%#IslandsTab#  ' .. icon .. '%#IslandsTab#' .. name .. '%X   '
end

function M.render()
  local win = vim.g.statusline_winid or vim.api.nvim_get_current_win()
  local current_buf = vim.api.nvim_win_get_buf(win)
  local tabs = listed_tabs()

  local current = 1
  for i, tab in ipairs(tabs) do
    if tab.buf == current_buf then
      current = i
    end
  end

  -- Keep the current tab and as many neighbours as fit, alternating sides.
  local room = vim.api.nvim_win_get_width(win) - 6 -- leaves space for the +N
  local first, last = current, current
  local used = tabs[current] and tab_width(tabs[current]) or 0
  local grew = true
  while grew do
    grew = false
    for _, i in ipairs { last + 1, first - 1 } do
      if tabs[i] and used + tab_width(tabs[i]) <= room then
        used = used + tab_width(tabs[i])
        first, last = math.min(first, i), math.max(last, i)
        grew = true
      end
    end
  end

  local parts = { '%#IslandsEditor# ' }
  for i = first, last do
    if tabs[i] then
      parts[#parts + 1] = render_tab(tabs[i], i == current and tabs[i].buf == current_buf)
    end
  end
  -- Tabs that didn't fit: <leader>fb lists them all.
  local hidden = #tabs - (last - first + 1)
  if hidden > 0 then
    parts[#parts + 1] = '%=%#IslandsTab#+' .. hidden .. ' '
  end
  return table.concat(parts)
end

return M

-- vim: ts=2 sts=2 sw=2 et
