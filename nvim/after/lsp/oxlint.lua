local function claimed_by(server, bufnr)
  local claimed = false
  vim.lsp.config[server].root_dir(bufnr, function()
    claimed = true
  end)
  return claimed
end

local root_markers = {
  { '.oxlintrc.json', '.oxlintrc.jsonc', 'oxlint.config.ts' },
  { 'package-lock.json', 'yarn.lock', 'pnpm-lock.yaml', 'bun.lockb', 'bun.lock', '.git' },
  'package.json',
}

return {
  root_dir = function(bufnr, on_dir)
    if claimed_by('eslint', bufnr) or claimed_by('biome', bufnr) then
      return
    end
    on_dir(vim.fs.root(bufnr, root_markers) or vim.fn.getcwd())
  end,
}
