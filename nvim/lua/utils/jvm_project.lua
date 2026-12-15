local M = {}

local MAVEN = { 'pom.xml' }
local GRADLE = { 'settings.gradle', 'settings.gradle.kts', 'build.gradle', 'build.gradle.kts' }
local BUILD_FILES = vim.list_extend(vim.deepcopy(MAVEN), GRADLE)

---The module a path belongs to: the nearest directory with a build file.
---@param path string
---@return string?
function M.module(path)
  return vim.fs.root(path, { BUILD_FILES })
end

---The whole build: the outermost directory with a build file, inside the git repository.
---@param path string
---@param build_files? string[]
---@return string?
function M.root(path, build_files)
  local repo = vim.fs.root(path, '.git')
  local found = vim.fs.find(build_files or BUILD_FILES, { path = path, upward = true, limit = math.huge, stop = repo and vim.fs.dirname(repo) })
  return found[1] and vim.fs.dirname(found[#found])
end

---@param path string
---@return string?
function M.maven_root(path)
  return M.root(path, MAVEN)
end

---The largest parts of a test tree that each belong to one module.
---@param tree neotest.Tree
---@return neotest.Tree[]
function M.split_by_module(tree)
  local module = M.module(tree:data().path)
  for _, position in tree:iter() do
    if position.type == 'file' and M.module(position.path) ~= module then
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
