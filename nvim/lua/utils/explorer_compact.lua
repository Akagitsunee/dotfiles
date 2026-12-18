-- =============================================================================
-- 📁 COMPACT FOLDERS FOR THE SNACKS EXPLORER
-- =============================================================================
-- Shows a chain of folders that hold nothing but one other folder as a single row,
-- like "Compact Middle Packages" in JetBrains:
--
--   src/main/java/com/example      instead of      src
--     App.java                                       main
--                                                      java ...
--
-- snacks has no option for this, so the explorer's finder is wrapped:
--   1. settle() looks ahead in snacks' tree, so closed chains are known too
--   2. snacks builds its usual items, one per folder and file
--   3. fold() merges each chain into the item of its deepest folder
--
-- The row IS the deepest folder: add, rename, delete and so on act on that one.

local M = {}

---The only visible entry of a folder, if that entry is a real folder (not a symlink).
---@param dir snacks.picker.explorer.Node
---@param visible fun(node: snacks.picker.explorer.Node): boolean
---@return snacks.picker.explorer.Node?
local function only_subfolder(dir, visible)
  local tree = require 'snacks.explorer.tree'
  tree:expand(dir) -- reads the folder from disk, once until snacks refreshes it
  local only
  for _, child in pairs(dir.children) do
    if visible(child) then
      if only or child.type ~= 'directory' then
        return nil
      end
      only = child
    end
  end
  return only
end

---Give every visible chain one open/closed state, kept on its deepest folder.
---The folders above it are always open, so snacks lists the chain down to its end.
---@param dir snacks.picker.explorer.Node an open folder
---@param visible fun(node: snacks.picker.explorer.Node): boolean
local function settle(dir, visible)
  require('snacks.explorer.tree'):expand(dir)
  for _, child in pairs(dir.children) do
    if child.dir and visible(child) then
      local deepest, closed = child, false
      -- A symlink keeps its own row, because that row shows where the link points.
      local below = child.type == 'directory' and only_subfolder(child, visible) or nil
      while below do
        closed = closed or not deepest.open
        deepest.open = true
        deepest = below
        below = only_subfolder(deepest, visible)
      end
      -- One closed folder anywhere in the chain means that the row was closed.
      if closed then
        deepest.open = false
      end
      if deepest.open then
        settle(deepest, visible)
      end
    end
  end
end

---Merge each chain into the item of its deepest folder.
---@param items snacks.picker.explorer.Item[] parents come before their children
---@return snacks.picker.explorer.Item[]
local function fold(items)
  local child_count, merged = {}, {}
  for _, item in ipairs(items) do
    if item.parent then
      child_count[item.parent] = (child_count[item.parent] or 0) + 1
    end
  end
  for _, item in ipairs(items) do
    local parent = item.parent
    -- Only the project root has no parent. It always keeps its own row.
    local parent_can_merge = parent and parent.parent and parent.type == 'directory' and child_count[parent] == 1
    if parent_can_merge and item.type == 'directory' then
      item.compact_name = (parent.compact_name or vim.fs.basename(parent.file)) .. '/' .. vim.fs.basename(item.file)
      -- Take over the parent's place in the tree, and its dimming (.github/workflows).
      item.parent, item.last = parent.parent, parent.last
      item.hidden = item.hidden or parent.hidden
      item.ignored = item.ignored or parent.ignored
      merged[parent] = true
    end
  end
  return vim.tbl_filter(function(item)
    return not merged[item]
  end, items)
end

---Finder for the explorer source.
---@param opts snacks.picker.explorer.Config
---@type snacks.picker.finder
function M.finder(opts, ctx)
  local source = require 'snacks.picker.source.explorer'
  -- Search results come from fd in pieces and keep one row per folder.
  if not ctx.filter:is_empty() then
    return source.explorer(opts, ctx)
  end

  -- The first call refreshes the tree and opens the current file's folders, so it
  -- comes before settle(). snacks then starts its file watchers on the open folders,
  -- so settle() comes before source.explorer().
  source.get_state(ctx.picker)
  local tree = require 'snacks.explorer.tree'
  local visible = tree:filter { hidden = opts.hidden, ignored = opts.ignored, exclude = opts.exclude, include = opts.include }
  settle(tree:find(ctx.filter.cwd), visible)

  local find = source.explorer(opts, ctx)
  return function(cb)
    local items = {}
    find(function(item)
      items[#items + 1] = item
    end)
    for _, item in ipairs(fold(items)) do
      cb(item)
    end
  end
end

---`h` in the explorer. On a closed row snacks closes the folder one level up on disk,
---which for a compact row is hidden inside that same row. Close the row above instead.
---@param picker snacks.Picker
---@param item? snacks.picker.explorer.Item
function M.close(picker, item)
  local actions = require 'snacks.explorer.actions'
  if item and item.compact_name and not item.open then
    local above = item.parent.file
    require('snacks.explorer.tree'):close(above)
    actions.update(picker, { target = above, refresh = true })
  else
    actions.actions.explorer_close(picker, item)
  end
end

return M
