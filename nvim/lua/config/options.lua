-- ============================================================================
-- ⚙️ NEOVIM CORE SETTINGS
-- ============================================================================
-- Only settings that differ from Neovim's defaults live here.

local opt = vim.opt
local g = vim.g

-- ============================================================================
-- 🎨 APPEARANCE & UI
-- ============================================================================
opt.termguicolors = true
opt.background = 'dark'
opt.winborder = 'rounded' -- one border style for every float, core and plugin
opt.signcolumn = 'yes:2'
opt.numberwidth = 3
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.cursorlineopt = 'both'
opt.wrap = false
opt.linebreak = true -- when wrap is toggled on, break at word boundaries
opt.showbreak = '↪ '
opt.scrolloff = _G.config.layout.scroll_context
opt.sidescrolloff = 8
-- No empty row under the statusline: ui2 shows the cmdline only while typing
-- and messages in its floating msg window.
opt.cmdheight = 0
opt.showmode = false -- the statusline shows the mode
opt.showcmdloc = 'statusline' -- pending keys (2d, "a) show in lualine, not the hidden cmd row
-- A one-row title bar in the frame colour (project name), like the JetBrains
-- title bar. It also gives the panels below a top edge to round off
-- (ghostty/shaders/islands.glsl).
opt.showtabline = 2
opt.tabline = "%#IslandsTitleBar#  %{fnamemodify(getcwd(), ':t')}"
opt.laststatus = 3 -- one global statusline
opt.listchars = { tab = '→ ', trail = '·', nbsp = '␣', extends = '▶', precedes = '◀' }
-- Editor windows carry the editor colour; Normal itself has none, so the gaps
-- between windows show the terminal background (frosted glass in Ghostty).
-- Plugin windows set their own 'winhighlight'.
opt.winhighlight = 'Normal:IslandsEditor,NormalNC:IslandsEditor'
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
opt.shortmess:append 'cIWF' -- no completion, intro, "written" or file-info messages

-- ============================================================================
-- 🔍 SEARCH
-- ============================================================================
opt.ignorecase = true
opt.smartcase = true -- case-sensitive once the pattern has an uppercase letter
opt.grepprg = 'rg --vimgrep' -- respects .gitignore, unlike the -uu default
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

-- ============================================================================
-- 💾 FILES
-- ============================================================================
-- Files are only written on an explicit :w; confirm asks before dropping changes.
opt.backup = false
opt.writebackup = false
opt.swapfile = false
opt.undofile = true
opt.undodir = vim.fn.stdpath 'cache' .. '/undo'
opt.confirm = true

-- ============================================================================
-- 🪟 WINDOWS
-- ============================================================================
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = 'screen'
opt.equalalways = false

-- ============================================================================
-- ⏱️ TIMING
-- ============================================================================
opt.updatetime = _G.config.behavior.update_time -- CursorHold delay
opt.timeoutlen = _G.config.behavior.timeout_len -- mapped sequences / which-key
opt.ttimeoutlen = 10 -- key codes (Esc) resolve almost at once
opt.synmaxcol = 300 -- legacy syntax stops at this column on long lines

-- ============================================================================
-- 🎯 FOLDING
-- ============================================================================
-- Treesitter folds, computed incrementally by core; buffers without a parser
-- simply have none. snacks.bigfile switches big files back to manual.
opt.foldmethod = 'expr'
opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
opt.foldtext = "v:lua.require'utils.fold'.text()"
opt.foldcolumn = '0' -- snacks.statuscolumn draws the fold markers
opt.foldlevel = 99 -- start with everything open; zM / zR close / open all
opt.foldlevelstart = 99

-- ============================================================================
-- 🔌 PROVIDERS
-- ============================================================================
-- No remote plugins use them; skipping them speeds up startup and checkhealth.
g.loaded_node_provider = 0
g.loaded_perl_provider = 0
g.loaded_python3_provider = 0
g.loaded_ruby_provider = 0

-- ============================================================================
-- 🎨 THEME COMMANDS
-- ============================================================================
vim.api.nvim_create_user_command('ToggleTransparency', function()
  _G.config.theme.transparent_background = not _G.config.theme.transparent_background
  _G.refresh_theme_ui()
end, { desc = 'Toggle transparent background' })

vim.api.nvim_create_user_command('ThemeInfo', function()
  print('Current theme: ' .. require('nvconfig').base46.theme)
  print('Transparent: ' .. tostring(_G.config.theme.transparent_background))
end, { desc = 'Show current theme information' })

-- vim: ts=2 sts=2 sw=2 et
