-- ============================================================================
-- ⚙️ NEOVIM CORE SETTINGS
-- ============================================================================

local opt = vim.opt
local g = vim.g

-- ============================================================================
-- 🎨 APPEARANCE & UI
-- ============================================================================
opt.termguicolors = true
opt.background = 'dark'
opt.winborder = _G.config.ui.border
opt.signcolumn = 'yes:2'
opt.numberwidth = 3
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.cursorlineopt = 'both'
opt.wrap = false
opt.linebreak = true
opt.showbreak = '↪ '
opt.scrolloff = _G.config.layout.scroll_context
opt.sidescrolloff = 8
opt.cmdheight = 0
opt.showmode = false
opt.showcmdloc = 'statusline'
opt.showtabline = 2
opt.tabline = "%!v:lua.require'utils.titlebar'.render()"
opt.laststatus = 3
opt.listchars = { tab = '→ ', trail = '·', nbsp = '␣', extends = '▶', precedes = '◀' }
opt.fillchars:append {
  stl = ' ',
  stlnc = ' ',
  vert = ' ',
  horiz = ' ',
  horizup = ' ',
  horizdown = ' ',
  vertleft = ' ',
  vertright = ' ',
  verthoriz = ' ',
  eob = ' ',
  fold = ' ',
  foldopen = '',
  foldsep = ' ',
  foldclose = '',
}
opt.pumheight = 15
opt.pumblend = _G.config.ui.blend
opt.winblend = _G.config.ui.winblend
opt.conceallevel = 0
opt.shortmess:append 'cIWF'

opt.ignorecase = true
opt.smartcase = true
opt.grepprg = 'rg --vimgrep'
opt.grepformat = '%f:%l:%c:%m'

-- ============================================================================
-- ✏️ EDITING & INDENTATION
-- ============================================================================
opt.expandtab = true
opt.tabstop = _G.config.layout.indent_size
opt.shiftwidth = _G.config.layout.indent_size
opt.softtabstop = _G.config.layout.indent_size
opt.smartindent = true
opt.breakindent = true
opt.shiftround = true
opt.completeopt = { 'menu', 'menuone', 'noselect' }
opt.clipboard = 'unnamedplus'
opt.mouse = 'a'
opt.mousemodel = 'popup'

opt.backup = false
opt.writebackup = false
opt.swapfile = false
opt.undofile = true
opt.undodir = vim.fn.stdpath 'cache' .. '/undo'
opt.confirm = true

opt.splitbelow = true
opt.splitright = true
opt.splitkeep = 'screen'
opt.equalalways = false

opt.updatetime = _G.config.behavior.update_time
opt.timeoutlen = _G.config.behavior.timeout_len
opt.ttimeoutlen = 10
opt.synmaxcol = 300

opt.foldmethod = 'expr'
opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
opt.foldtext = "v:lua.require'utils.fold'.text()"
opt.foldcolumn = '0'
opt.foldlevel = 99
opt.foldlevelstart = 99

g.loaded_node_provider = 0
g.loaded_perl_provider = 0
g.loaded_python3_provider = 0
g.loaded_ruby_provider = 0

vim.api.nvim_create_user_command('ToggleTransparency', function()
  _G.config.theme.transparent_background = not _G.config.theme.transparent_background
  _G.refresh_theme_ui()
end, { desc = 'Toggle transparent background' })

vim.api.nvim_create_user_command('ThemeInfo', function()
  print('Current theme: ' .. require('nvconfig').base46.theme)
  print('Transparent: ' .. tostring(_G.config.theme.transparent_background))
end, { desc = 'Show current theme information' })

-- vim: ts=2 sts=2 sw=2 et
