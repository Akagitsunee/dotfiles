-- ============================================================================
-- Entry point: globals, plugins, then editor settings
-- ============================================================================

-- _G.config (colors, icons, layout) is read by everything below.
require 'config.globals'

-- base46 compiles the theme into Lua files here; colorscheme.lua sources them.
vim.g.base46_cache = vim.fn.stdpath 'config' .. '/.base46_cache/'

require 'config.lazy'

require 'config.options'
require 'config.keymaps'
require 'config.autocmds'

-- vim: ts=2 sts=2 sw=2 et
