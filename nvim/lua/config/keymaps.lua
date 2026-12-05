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
-- Global, each guarded by the LSP method it needs: a buffer without a server
-- that supports it gets an info note instead of an error toast or, for the
-- leader keys, Vim's change operator. These also replace Nvim 0.12's own
-- grr/gri/grn/gra/grt/grx/gO, which raise errors there.
local function lsp_note(method)
  local ft = vim.bo.filetype ~= '' and vim.bo.filetype or 'this buffer'
  local names = vim.tbl_map(function(c)
    return c.name
  end, vim.lsp.get_clients { bufnr = 0 })
  local msg = #names == 0 and ('No language server for %s'):format(ft) or ('%s: no %s for %s'):format(table.concat(names, ', '), (method:gsub('^%w+/', '')), ft)
  vim.notify(msg, vim.log.levels.INFO, { title = 'LSP' })
end

---@param method string LSP method the action needs
---@param fallback? fun() Used instead of the note when no server supports it
local function lsp_action(method, fn, fallback)
  return function()
    if #vim.lsp.get_clients { bufnr = 0, method = method } > 0 then
      fn()
    elseif fallback then
      fallback()
    else
      lsp_note(method)
    end
  end
end

local function picker(name)
  return function()
    Snacks.picker[name]()
  end
end

local function code_action()
  -- vtsls lists a dozen refactors marked disabled; they cannot be applied.
  vim.lsp.buf.code_action {
    filter = function(action)
      return not action.disabled
    end,
  }
end

local function organize_imports()
  vim.lsp.buf.code_action { context = { only = { 'source.organizeImports' }, diagnostics = {} }, apply = true }
end

-- K: a doc tool chosen by the ftplugin (:help in Vim script, zsh's run-help)
-- wins, then hover, then :help for Lua (Neovim's API) and man pages for shell.
local function hover()
  local ft = vim.bo.filetype
  if vim.api.nvim_get_option_value('keywordprg', { scope = 'local' }) ~= '' then
    vim.cmd 'normal! K'
  elseif #vim.lsp.get_clients { bufnr = 0, method = 'textDocument/hover' } > 0 then
    vim.lsp.buf.hover()
  elseif ft == 'lua' then
    local word = vim.fn.expand '<cword>'
    if not pcall(vim.cmd.help, word) then
      vim.notify('No help for ' .. word, vim.log.levels.INFO)
    end
  elseif ft == 'sh' or ft == 'bash' then
    vim.cmd 'normal! K'
  else
    lsp_note 'textDocument/hover'
  end
end
keymap('n', 'K', hover, desc_opts 'Hover documentation')

-- { modes, keys, method, action, description, fallback }
-- stylua: ignore
local lsp_keys = {
  -- Navigation through Snacks pickers (a single result jumps straight there)
  { 'n', { 'gd' }, 'textDocument/definition', picker 'lsp_definitions', 'Go to definition', function() vim.cmd 'normal! gd' end },
  { 'n', { 'gy' }, 'textDocument/typeDefinition', picker 'lsp_type_definitions', 'Go to type definition' },
  { 'n', { '<leader>cu' }, 'textDocument/references', picker 'lsp_references', 'Find usages' },
  { 'n', { '<leader>ci' }, 'textDocument/implementation', picker 'lsp_implementations', 'Implementations' },
  { 'n', { '<leader>cs' }, 'textDocument/documentSymbol', picker 'lsp_symbols', 'Document symbols' },
  { 'n', { '<leader>cS' }, 'workspace/symbol', picker 'lsp_workspace_symbols', 'Workspace symbols' },
  { 'n', { '<leader>ch' }, 'textDocument/prepareCallHierarchy', picker 'lsp_incoming_calls', 'Incoming calls' },
  { 'n', { '<leader>cH' }, 'textDocument/prepareCallHierarchy', picker 'lsp_outgoing_calls', 'Outgoing calls' },
  -- Refactoring, with the JetBrains keys beside the leader ones (some terminals send Shift-F6 as F18)
  { 'n', { '<S-F6>', '<F18>', '<leader>cr', 'grn' }, 'textDocument/rename', vim.lsp.buf.rename, 'Rename symbol' },
  { { 'n', 'x' }, { '<M-CR>', '<leader>ca', 'gra' }, 'textDocument/codeAction', code_action, 'Code action' },
  { 'n', { '<C-M-o>', '<leader>co' }, 'textDocument/codeAction', organize_imports, 'Organize imports' },
  { 'n', { '<leader>cc', 'grx' }, 'textDocument/codeLens', vim.lsp.codelens.run, 'Run code lens' },
  -- Nvim's defaults, kept on their own functions
  { 'n', { 'grr' }, 'textDocument/references', vim.lsp.buf.references, 'References' },
  { 'n', { 'gri' }, 'textDocument/implementation', vim.lsp.buf.implementation, 'Implementations' },
  { 'n', { 'grt' }, 'textDocument/typeDefinition', vim.lsp.buf.type_definition, 'Type definition' },
  { 'n', { 'gO' }, 'textDocument/documentSymbol', vim.lsp.buf.document_symbol, 'Document symbols (loclist)' },
}
for _, k in ipairs(lsp_keys) do
  local action = lsp_action(k[3], k[4], k[6])
  for _, lhs in ipairs(k[2]) do
    keymap(k[1], lhs, action, desc_opts(k[5]))
  end
end

-- Snacks renames the file and tells any attached server, so it needs none.
keymap('n', '<leader>cR', function()
  Snacks.rename.rename_file()
end, desc_opts 'Rename file')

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
-- 🎮 PRACTICE
-- =============================================================================
keymap('n', '<leader>vg', '<cmd>VimBeGood<cr>', desc_opts 'VimBeGood (motion practice)')

-- vim: ts=2 sts=2 sw=2 et
