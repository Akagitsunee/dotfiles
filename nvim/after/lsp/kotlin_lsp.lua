-- The nearest pom.xml is one module; from the top one server sees the whole build.
return {
  root_dir = function(bufnr, on_dir)
    on_dir(require('utils.jvm_project').root(vim.api.nvim_buf_get_name(bufnr)))
  end,
}
