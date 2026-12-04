-- Fold text: the fold's first line in its syntax colours, then the line count.
local M = {}

-- Highlight chunks for row (0-based) from the treesitter captures on that line.
-- Buffers without a parsed tree get the plain line.
local function line_chunks(buf, row, text)
  local parser = vim.treesitter.get_parser(buf, nil, { error = false })
  local tree = parser and parser:trees()[1]
  local query = tree and vim.treesitter.query.get(parser:lang(), 'highlights')
  if not query then
    return { { text } }
  end

  local col_hl = {}
  for id, node in query:iter_captures(tree:root(), buf, row, row + 1) do
    local name = query.captures[id]
    if not name:find '^_' then
      local start_row, start_col, end_row, end_col = node:range()
      local from = start_row < row and 0 or start_col
      local to = end_row > row and #text or end_col
      for col = from, to - 1 do
        col_hl[col] = '@' .. name
      end
    end
  end

  local chunks = {}
  for col = 0, #text - 1 do
    local char, hl = text:sub(col + 1, col + 1), col_hl[col]
    local last = chunks[#chunks]
    if last and last[2] == hl then
      last[1] = last[1] .. char
    else
      chunks[#chunks + 1] = { char, hl }
    end
  end
  return chunks
end

function M.text()
  local buf = vim.api.nvim_get_current_buf()
  local start = vim.v.foldstart
  local text = vim.api.nvim_buf_get_lines(buf, start - 1, start, false)[1]
  local tab = (' '):rep(vim.bo[buf].tabstop)

  local chunks = line_chunks(buf, start - 1, text)
  for _, chunk in ipairs(chunks) do
    chunk[1] = chunk[1]:gsub('\t', tab)
  end
  chunks[#chunks + 1] = { ' ⋯ ', 'Comment' }
  chunks[#chunks + 1] = { ('󰁂 %d lines'):format(vim.v.foldend - start + 1), 'MoreMsg' }
  return chunks
end

return M
