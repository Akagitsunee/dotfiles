local config_files = {
  ['tailwind.config.js'] = true,
  ['tailwind.config.cjs'] = true,
  ['tailwind.config.mjs'] = true,
  ['tailwind.config.ts'] = true,
}

local function file_matches(path, pattern)
  local f = io.open(path)
  if not f then
    return false
  end
  local text = f:read '*a'
  f:close()
  return text:find(pattern) ~= nil
end

local function uses_tailwind(name, dir)
  if config_files[name] then
    return true
  elseif name == 'package.json' then
    return file_matches(vim.fs.joinpath(dir, name), 'tailwindcss')
  elseif name:match '%.css$' then
    return file_matches(vim.fs.joinpath(dir, name), '@import%s+["\']tailwindcss')
  end
  return false
end

return {
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, uses_tailwind)
    if root then
      on_dir(root)
    end
  end,
  settings = {
    tailwindCSS = {
      experimental = {
        classRegex = {
          'tw`([^`]*)',
          'tw="([^"]*)',
          'tw={"([^"}]*)',
          'tw\\.\\w+`([^`]*)',
          'tw\\(.*?\\)`([^`]*)',
          { 'clsx\\(([^)]*)\\)', "(?:'|\"|`)([^']*)(?:'|\"|`)" },
          { 'cn\\(([^)]*)\\)', "(?:'|\"|`)([^']*)(?:'|\"|`)" },
        },
      },
    },
  },
}
