local M = {}

local INDENT_KEPT_CELLS = 2
local STATUS_SIGN_CELLS = 2

local function follow(list, leftcol)
  local win, row = list.win.win, list:idx2row(list.cursor)
  local line = vim.api.nvim_buf_get_lines(list.win.buf, row - 1, row, false)[1] or ''
  local name = line:find '%S'
  if not name then
    return leftcol
  end
  local furthest = math.max(0, name - 1 - INDENT_KEPT_CELLS)
  local overflow = vim.fn.strdisplaywidth(line) + STATUS_SIGN_CELLS - vim.api.nvim_win_get_width(win)
  local wanted = math.min(math.max(0, overflow), furthest)
  if wanted > leftcol or furthest < leftcol then
    leftcol = wanted
  end
  vim.api.nvim_win_call(win, function()
    -- Nvim scrolls back to the cursor, so it has to sit on the name, not in column 0.
    vim.fn.winrestview { lnum = row, col = name - 1, leftcol = leftcol }
  end)
  return leftcol
end

---snacks resets the list to column 0 on every render, so follow the row after each one.
---@param list snacks.picker.list
function M.attach(list)
  local leftcol = 0
  local function update()
    if list.win:valid() and list:count() > 0 then
      leftcol = follow(list, leftcol)
    end
  end
  local render, redraw = list.render, list.win.redraw
  list.render = function(...)
    render(...)
    update()
  end
  -- A full render flushes to the screen before it returns; scroll first, or it flickers.
  list.win.redraw = function(...)
    update()
    redraw(...)
  end
  update()
end

return M
