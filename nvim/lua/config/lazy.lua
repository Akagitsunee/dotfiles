local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', 'https://github.com/folke/lazy.nvim.git', lazypath }
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { 'Failed to clone lazy.nvim:\n', 'ErrorMsg' },
      { out, 'WarningMsg' },
      { '\nPress any key to exit...' },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- nvim-treesitter installs parsers into stdpath('data')/site, which is on 'runtimepath'
-- only if it existed at startup. Create it, or a fresh machine sees no parsers until a restart.
vim.fn.mkdir(vim.fn.stdpath 'data' .. '/site', 'p')

require('lazy').setup {
  spec = {
    { import = 'plugins.core' },
    { import = 'plugins.editor' },
    { import = 'plugins.tools' },
    require 'plugins.languages',
    { import = 'plugins.ui' },
  },

  defaults = { lazy = false, version = false },

  install = { missing = true, colorscheme = { 'habamax' } },

  ui = { border = _G.config.ui.border, size = { width = 0.8, height = 0.8 }, wrap = true },

  performance = {
    rtp = {
      disabled_plugins = { 'gzip', 'netrwPlugin', 'tarPlugin', 'tohtml', 'tutor', 'zipPlugin' },
    },
  },

  change_detection = { notify = false },
}

-- vim: ts=2 sts=2 sw=2 et
