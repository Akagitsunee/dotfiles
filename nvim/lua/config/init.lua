-- ============================================================================
-- Entry point: globals, plugins, then editor settings
-- ============================================================================

-- _G.config (colors, icons, layout) is read by everything below.
require 'config.globals'

-- Native message and cmdline UI (experimental in 0.12). With cmdheight=0 the
-- cmdline appears only while typing; messages go to ui2's floating msg window
-- (g< or :messages shows the history) instead of a hit-enter prompt.
local has_ui2, ui2 = pcall(require, 'vim._core.ui2')
if has_ui2 then
  ui2.enable { msg = { target = 'msg' } }
end

-- base46 compiles the theme into Lua files here; colorscheme.lua sources them.
vim.g.base46_cache = vim.fn.stdpath 'config' .. '/.base46_cache/'

require 'config.lazy'

require 'config.options'
require 'config.keymaps'
require 'config.autocmds'

-- vim: ts=2 sts=2 sw=2 et
