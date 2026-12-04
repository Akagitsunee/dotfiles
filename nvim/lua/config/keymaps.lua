-- ============================================================================
-- Keymaps
-- ============================================================================
-- Leader groups, one job per letter (named for which-key in plugins/ui/interface.lua):
--   b buffers   c code    d debug   f find   g git    l Lazy/Mason   q quit
--   r run       s search/replace    t test   u UI toggles   x problems
-- Keys of lazy-loaded plugins live in their spec (`keys = {...}`), so pressing
-- one loads the plugin. doc/keymaps.md is the cheat sheet.

local keymap = vim.keymap.set
local opts = { noremap = true, silent = true }

local function desc_opts(description, extra_opts)
  return vim.tbl_extend('force', opts, { desc = description }, extra_opts or {})
end

local function safe_require(mod)
  local ok, module = pcall(require, mod)
  if ok then
    return module
  end

  vim.notify(('Module not available: %s'):format(mod), vim.log.levels.WARN)
  return nil
end

local function with_module(mod, cb)
  return function(...)
    local module = safe_require(mod)
    if module then
      return cb(module, ...)
    end
  end
end

-- =============================================================================
-- 📦 LAZY & MASON
-- =============================================================================
keymap('n', '<leader>ll', '<cmd>Lazy<cr>', desc_opts 'Lazy')
keymap('n', '<leader>lc', '<cmd>Lazy check<cr>', desc_opts 'Check plugin updates')
keymap('n', '<leader>lu', '<cmd>Lazy update<cr>', desc_opts 'Update plugins')
keymap('n', '<leader>ls', '<cmd>Lazy sync<cr>', desc_opts 'Sync plugins')
keymap('n', '<leader>lp', '<cmd>Lazy profile<cr>', desc_opts 'Startup profile')
keymap('n', '<leader>ld', '<cmd>Lazy debug<cr>', desc_opts 'Lazy debug')
keymap('n', '<leader>lm', '<cmd>Mason<cr>', desc_opts 'Mason (servers and tools)')

-- =============================================================================
-- 🪟 WINDOWS & BUFFERS
-- =============================================================================
-- <C-h/j/k/l> move between nvim splits and tmux panes (plugins/editor/tmux.lua).
keymap('n', '<C-Up>', '<cmd>resize -2<cr>', desc_opts 'Decrease window height')
keymap('n', '<C-Down>', '<cmd>resize +2<cr>', desc_opts 'Increase window height')
keymap('n', '<C-Left>', '<cmd>vertical resize -2<cr>', desc_opts 'Decrease window width')
keymap('n', '<C-Right>', '<cmd>vertical resize +2<cr>', desc_opts 'Increase window width')

keymap('n', '<S-l>', '<cmd>bnext<cr>', desc_opts 'Next buffer')
keymap('n', '<S-h>', '<cmd>bprevious<cr>', desc_opts 'Previous buffer')
keymap('n', '<leader>bb', '<cmd>buffer #<cr>', desc_opts 'Alternate buffer')
-- Snacks.bufdelete keeps the window layout; :bdelete would close the split too.
keymap('n', '<leader>bd', function()
  Snacks.bufdelete()
end, desc_opts 'Close buffer')
keymap('n', '<leader>bo', function()
  Snacks.bufdelete.other()
end, desc_opts 'Close other buffers')

-- =============================================================================
-- 💾 SAVE & QUIT
-- =============================================================================
keymap('n', '<leader>w', '<cmd>write<cr>', desc_opts 'Save file')
-- Two keys on purpose: a lone <leader>q used to quit Neovim by accident.
keymap('n', '<leader>qq', '<cmd>qall<cr>', desc_opts 'Quit Neovim (asks about unsaved files)')

-- =============================================================================
-- 🔍 SEARCH
-- =============================================================================
-- Esc clears the search highlight (replaces a searchcount() on every cursor move).
keymap('n', '<Esc>', '<cmd>nohlsearch<cr><Esc>', desc_opts 'Clear search highlight')
keymap('n', 'n', 'nzzzv', desc_opts 'Next search result centered')
keymap('n', 'N', 'Nzzzv', desc_opts 'Previous search result centered')
keymap('n', '*', '*zzzv', desc_opts 'Search word forward, centered')
keymap('n', '#', '#zzzv', desc_opts 'Search word backward, centered')

-- =============================================================================
-- ✏️ EDITING
-- =============================================================================
keymap('i', '<C-c>', '<Esc>', desc_opts 'Leave insert mode') -- plain <C-c> skips InsertLeave
keymap('x', '<', '<gv', desc_opts 'Indent left, keep selection')
keymap('x', '>', '>gv', desc_opts 'Indent right, keep selection')

-- Move lines like JetBrains Alt-Shift-Up/Down; visual J (join) and K stay Vim's.
keymap('n', '<M-j>', '<cmd>move .+1<cr>==', desc_opts 'Move line down')
keymap('n', '<M-k>', '<cmd>move .-2<cr>==', desc_opts 'Move line up')
keymap('x', '<M-j>', ":move '>+1<cr>gv=gv", desc_opts 'Move lines down')
keymap('x', '<M-k>', ":move '<-2<cr>gv=gv", desc_opts 'Move lines up')

keymap('n', '<C-d>', '<C-d>zz', desc_opts 'Half page down, centered')
keymap('n', '<C-u>', '<C-u>zz', desc_opts 'Half page up, centered')
keymap('n', '<leader>P', 'o<Esc>O<Esc>p', desc_opts 'Paste on its own line, padded')

-- =============================================================================
-- 🖥️ TERMINAL
-- =============================================================================
-- JetBrains Alt-F12. Some terminals send <C-/> as <C-_>, and inside tmux
-- Alt-F12 arrives as <F60>. In the terminal a double <Esc> goes to normal
-- mode (snacks); a single one reaches the program at once.
local function toggle_terminal()
  Snacks.terminal(nil, { cwd = Snacks.git.get_root() or vim.uv.cwd() })
end
for _, lhs in ipairs { '<C-/>', '<C-_>', '<M-F12>', '<F60>' } do
  keymap('n', lhs, toggle_terminal, desc_opts 'Terminal')
  keymap('t', lhs, '<cmd>close<cr>', desc_opts 'Hide terminal')
end

-- =============================================================================
-- 🎯 LSP KEYMAPS
-- =============================================================================
-- Set per buffer when a server attaches, so buffers without one keep Vim's own
-- gd/K. Nvim 0.12 already maps grr/gri/grn/gra/grt/gO, K and [d/]d.
local function organize_imports()
  vim.lsp.buf.code_action { context = { only = { 'source.organizeImports' }, diagnostics = {} }, apply = true }
end

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('user.lsp.keymaps', { clear = true }),
  desc = 'Buffer-local LSP keymaps',
  callback = function(args)
    local function map(mode, lhs, rhs, desc)
      keymap(mode, lhs, rhs, desc_opts(desc, { buffer = args.buf }))
    end

    -- Navigation through Snacks pickers (a single result jumps straight there)
    for _, item in ipairs {
      { 'gd', 'lsp_definitions', 'Go to definition' },
      { 'gy', 'lsp_type_definitions', 'Go to type definition' },
      { '<leader>cu', 'lsp_references', 'Find usages' },
      { '<leader>ci', 'lsp_implementations', 'Implementations' },
      { '<leader>cs', 'lsp_symbols', 'Document symbols' },
      { '<leader>cS', 'lsp_workspace_symbols', 'Workspace symbols' },
      { '<leader>ch', 'lsp_incoming_calls', 'Incoming calls' },
      { '<leader>cH', 'lsp_outgoing_calls', 'Outgoing calls' },
    } do
      map('n', item[1], function()
        Snacks.picker[item[2]]()
      end, item[3])
    end

    -- Refactoring, with the JetBrains keys beside the leader ones.
    -- Some terminals send Shift-F6 as F18.
    for _, lhs in ipairs { '<S-F6>', '<F18>', '<leader>cr' } do
      map('n', lhs, vim.lsp.buf.rename, 'Rename symbol')
    end
    for _, lhs in ipairs { '<M-CR>', '<leader>ca' } do
      map({ 'n', 'x' }, lhs, vim.lsp.buf.code_action, 'Code action')
    end
    for _, lhs in ipairs { '<C-M-o>', '<leader>co' } do
      map('n', lhs, organize_imports, 'Organize imports')
    end
    map('n', '<leader>cR', function()
      Snacks.rename.rename_file()
    end, 'Rename file')
    map('n', '<leader>cc', vim.lsp.codelens.run, 'Run code lens')
  end,
})

-- Diagnostics also come from nvim-lint, so this one stays global.
keymap('n', '<leader>cd', vim.diagnostic.open_float, desc_opts 'Line diagnostics')

-- =============================================================================
-- 🔧 FORMATTING & LINTING
-- =============================================================================

-- <leader>cf / <M-L> reformat lives with conform in plugins/tools/formatting.lua.
keymap('n', '<leader>cl', '<cmd>LintBuffer<cr>', desc_opts 'Lint current buffer')

-- Show linter info for current filetype
keymap('n', '<leader>cL', '<cmd>LintInfo<cr>', desc_opts 'Show linter info')

-- =============================================================================
-- 🌈 UI TOGGLES
-- =============================================================================
keymap('n', '<leader>uc', function()
  _G.pick_base46_theme()
end, desc_opts 'Pick theme')
keymap('n', '<leader>ut', '<cmd>ToggleTransparency<cr>', desc_opts 'Toggle transparency')
keymap('n', '<leader>uz', '<cmd>ZenMode<cr>', desc_opts 'Toggle zen mode')
keymap('n', '<leader>ur', function()
  vim.wo.relativenumber = not vim.wo.relativenumber
end, desc_opts 'Toggle relative numbers')
keymap('n', '<leader>uw', function()
  vim.wo.wrap = not vim.wo.wrap
end, desc_opts 'Toggle line wrap')
keymap('n', '<leader>us', function()
  vim.wo.spell = not vim.wo.spell
end, desc_opts 'Toggle spell checking')
keymap('n', '<leader>uo', function()
  vim.o.scrolloff = 999 - vim.o.scrolloff
end, desc_opts 'Toggle cursor centering')
keymap('n', '<leader>uh', function()
  local buf = vim.api.nvim_get_current_buf()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = buf }, { bufnr = buf })
end, desc_opts 'Toggle inlay hints')
keymap('n', '<leader>ud', function()
  local on = vim.diagnostic.config().virtual_text
  vim.diagnostic.config { virtual_text = not on and { current_line = true } or false }
end, desc_opts 'Toggle inline diagnostics')

-- =============================================================================
-- 🐛 DEBUGGING (DAP)
-- =============================================================================
-- ▶️ Core debugging controls
keymap(
  'n',
  '<Leader>dc',
  with_module('dap', function(dap)
    dap.continue()
  end),
  desc_opts 'Debug: Continue'
)
keymap(
  'n',
  '<Leader>dt',
  with_module('dap', function(dap)
    dap.terminate()
  end),
  desc_opts 'Debug: Terminate'
)
keymap(
  'n',
  '<Leader>dl',
  with_module('dap', function(dap)
    dap.run_last()
  end),
  desc_opts 'Debug: Run Last'
)
keymap(
  'n',
  '<Leader>dj',
  with_module('dap', function(dap)
    dap.run_to_cursor()
  end),
  desc_opts 'Debug: Run to Cursor'
)

-- 🛑 Breakpoint management
keymap(
  'n',
  '<Leader>db',
  with_module('dap', function(dap)
    dap.toggle_breakpoint()
  end),
  desc_opts 'Debug: Toggle Breakpoint'
)
keymap(
  'n',
  '<Leader>dB',
  with_module('dap', function(dap)
    dap.set_breakpoint(vim.fn.input 'Breakpoint condition: ')
  end),
  desc_opts 'Debug: Conditional Breakpoint'
)
keymap(
  'n',
  '<Leader>dp',
  with_module('dap', function(dap)
    dap.set_breakpoint(nil, nil, vim.fn.input 'Log point message: ')
  end),
  desc_opts 'Debug: Log Point'
)
keymap(
  'n',
  '<Leader>dx',
  with_module('dap', function(dap)
    dap.clear_breakpoints()
  end),
  desc_opts 'Debug: Clear Breakpoints'
)

-- 🪜 Step controls
keymap(
  'n',
  '<Leader>di',
  with_module('dap', function(dap)
    dap.step_into()
  end),
  desc_opts 'Debug: Step Into'
)
keymap(
  'n',
  '<Leader>do',
  with_module('dap', function(dap)
    dap.step_out()
  end),
  desc_opts 'Debug: Step Out'
)
keymap(
  'n',
  '<Leader>dO',
  with_module('dap', function(dap)
    dap.step_over()
  end),
  desc_opts 'Debug: Step Over'
)

-- 🧩 DAP UI management
keymap(
  'n',
  '<Leader>du',
  with_module('dapui', function(dapui)
    dapui.toggle()
  end),
  desc_opts 'Debug: Toggle UI'
)
keymap(
  'n',
  '<Leader>dq',
  with_module('dapui', function(dapui)
    dapui.close()
  end),
  desc_opts 'Debug: Close UI'
)
keymap(
  'n',
  '<Leader>de',
  with_module('dapui', function(dapui)
    dapui.eval()
  end),
  desc_opts 'Evaluate Expression'
)

-- 🧠 Evaluation and inspection
keymap(
  { 'n', 'v' },
  '<Leader>dh',
  with_module('dap.ui.widgets', function(widgets)
    widgets.hover()
  end),
  desc_opts 'Debug: Hover Value'
)
keymap(
  'n',
  '<Leader>dw',
  with_module('dapui', function(dapui)
    dapui.float_element('watches', { enter = true })
  end),
  desc_opts 'Debug: Show Watches'
)
keymap(
  'n',
  '<Leader>ds',
  with_module('dapui', function(dapui)
    dapui.float_element('scopes', { enter = true })
  end),
  desc_opts 'Debug: Show Scopes'
)
keymap(
  'n',
  '<Leader>dr',
  with_module('dapui', function(dapui)
    dapui.float_element('repl', { enter = true })
  end),
  desc_opts 'Debug: Open REPL'
)
keymap(
  'n',
  '<Leader>df',
  with_module('dap.ui.widgets', function(widgets)
    widgets.centered_float(widgets.frames)
  end),
  desc_opts 'Debug: Show Frames'
)
keymap(
  'n',
  '<Leader>dv',
  with_module('dap.ui.widgets', function(widgets)
    widgets.centered_float(widgets.scopes)
  end),
  desc_opts 'Debug: Show Variables'
)
keymap(
  'n',
  '<Leader>dgt',
  with_module('dap-go', function(dap_go)
    dap_go.debug_test()
  end),
  desc_opts 'Debug Go Test'
)
keymap(
  'n',
  '<Leader>dgl',
  with_module('dap-go', function(dap_go)
    dap_go.debug_last_test()
  end),
  desc_opts 'Debug Last Go Test'
)
keymap(
  'n',
  '<Leader>dgp',
  with_module('dap', function(dap)
    dap.run {
      type = 'go',
      name = 'Debug Package',
      request = 'launch',
      program = vim.fn.expand '%:p:h',
    }
  end),
  desc_opts 'Debug Go Package'
)

-- 🔲 Window Management
keymap('n', '<Leader>dm', '<Cmd>MaximizerToggle<CR>', desc_opts 'Toggle Maximize Current Split')

-- =============================================================================
-- 🎮 PRACTICE
-- =============================================================================
keymap('n', '<leader>vg', '<cmd>VimBeGood<cr>', desc_opts 'VimBeGood (motion practice)')

-- vim: ts=2 sts=2 sw=2 et
