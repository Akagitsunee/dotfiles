-- marksman exits when it closes a file whose folder does not exist, such as diffview's index side.
return {
  root_dir = function(bufnr, on_dir)
    if vim.uv.fs_stat(vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))) then
      on_dir(vim.fs.root(bufnr, { '.marksman.toml', '.git' }))
    end
  end,
}
