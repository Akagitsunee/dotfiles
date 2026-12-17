require 'config.globals'

require('vim._core.ui2').enable { msg = { target = 'msg' } }

vim.g.base46_cache = vim.fn.stdpath 'config' .. '/.base46_cache/'

require 'config.lazy'

require 'config.options'
require 'config.keymaps'
require 'config.autocmds'

-- vim: ts=2 sts=2 sw=2 et
