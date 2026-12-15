local M = {}

local MAVEN = { 'pom.xml' }
local GRADLE = { 'settings.gradle', 'settings.gradle.kts', 'build.gradle', 'build.gradle.kts' }
local BUILD_FILES = vim.list_extend(vim.deepcopy(MAVEN), GRADLE)

---@param path string
---@return string?
function M.nearest_module(path)
  return vim.fs.root(path, { BUILD_FILES })
end

---@param path string
---@param build_files? string[]
---@return string?
function M.build_root(path, build_files)
  local repo = vim.fs.root(path, '.git')
  local found = vim.fs.find(build_files or BUILD_FILES, { path = path, upward = true, limit = math.huge, stop = repo and vim.fs.dirname(repo) })
  return found[1] and vim.fs.dirname(found[#found])
end

---@param path string
---@return string?
function M.maven_root(path)
  return M.build_root(path, MAVEN)
end

---@param tree neotest.Tree
---@return neotest.Tree[]
function M.split_by_module(tree)
  local module = M.nearest_module(tree:data().path)
  for _, position in tree:iter() do
    if position.type == 'file' and M.nearest_module(position.path) ~= module then
      local parts = {}
      for _, child in ipairs(tree:children()) do
        vim.list_extend(parts, M.split_by_module(child))
      end
      return parts
    end
  end
  return { tree }
end

return M
