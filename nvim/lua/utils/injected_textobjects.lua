-- nvim-treesitter-textobjects jumps and swaps within the file's outermost language only.
-- In Vue and Svelte the functions and arguments are in the script and template expressions.
local M = {}

---@param bufnr integer
---@param capture string
---@param query_group string
---@return Range6[]
local function ranges_in_all_languages(bufnr, capture, query_group)
  local parser = vim.treesitter.get_parser(bufnr, nil, { error = false })
  if not parser then
    return {}
  end
  parser:parse(true)

  local ranges = {}
  parser:for_each_tree(function(tree, language_tree)
    local query = vim.treesitter.query.get(language_tree:lang(), query_group)
    if not query then
      return
    end
    for _, match, metadata in query:iter_matches(tree:root(), bufnr) do
      for id, nodes in pairs(match) do
        if query.captures[id] == capture then
          local first = vim.treesitter.get_range(nodes[1], bufnr, metadata[id])
          local last = { nodes[#nodes]:range(true) }
          if #nodes > 1 then
            first = { first[1], first[2], first[3], last[4], last[5], last[6] }
          end
          ranges[#ranges + 1] = first
        end
      end
    end
  end)
  return ranges
end

---Replaces `find_best_range` of nvim-treesitter-textobjects.shared, same signature.
---@param bufnr integer
---@param capture string
---@param query_group string
---@param accepts fun(range: Range6): boolean
---@param score fun(range: Range6): number
---@return Range6?
function M.find_best_range(bufnr, capture, query_group, accepts, score)
  local best, best_score
  for _, range in ipairs(ranges_in_all_languages(bufnr, (capture:gsub('^@', '')), query_group)) do
    if accepts(range) and (not best or score(range) > best_score) then
      best, best_score = range, score(range)
    end
  end
  return best
end

return M
