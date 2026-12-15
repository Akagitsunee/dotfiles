local keymap = vim.keymap.set
local opts = { noremap = true, silent = true }

local function desc_opts(description, extra_opts)
  return vim.tbl_extend('force', opts, { desc = description }, extra_opts or {})
end

keymap('n', '<leader>ll', '<cmd>Lazy<cr>', desc_opts 'Lazy')
keymap('n', '<leader>lc', '<cmd>Lazy check<cr>', desc_opts 'Check plugin updates')
keymap('n', '<leader>lu', '<cmd>Lazy update<cr>', desc_opts 'Update plugins')
keymap('n', '<leader>ls', '<cmd>Lazy sync<cr>', desc_opts 'Sync plugins')
keymap('n', '<leader>lp', '<cmd>Lazy profile<cr>', desc_opts 'Startup profile')
keymap('n', '<leader>ld', '<cmd>Lazy debug<cr>', desc_opts 'Lazy debug')
keymap('n', '<leader>lm', '<cmd>Mason<cr>', desc_opts 'Mason (servers and tools)')

keymap('n', '<C-Up>', '<cmd>resize -2<cr>', desc_opts 'Decrease window height')
keymap('n', '<C-Down>', '<cmd>resize +2<cr>', desc_opts 'Increase window height')
keymap('n', '<C-Left>', '<cmd>vertical resize -2<cr>', desc_opts 'Decrease window width')
keymap('n', '<C-Right>', '<cmd>vertical resize +2<cr>', desc_opts 'Increase window width')

keymap('n', '<S-l>', '<cmd>bnext<cr>', desc_opts 'Next buffer')
keymap('n', '<S-h>', '<cmd>bprevious<cr>', desc_opts 'Previous buffer')
keymap('n', '<leader>bb', '<cmd>buffer #<cr>', desc_opts 'Alternate buffer')
keymap('n', '<leader>bd', function()
  Snacks.bufdelete()
end, desc_opts 'Close buffer')
keymap('n', '<leader>bo', function()
  Snacks.bufdelete.other()
end, desc_opts 'Close other buffers')

keymap('n', '<leader>w', '<cmd>write<cr>', desc_opts 'Save file')
keymap('n', '<leader>qq', '<cmd>qall<cr>', desc_opts 'Quit Neovim (asks about unsaved files)')

-- =============================================================================
-- 🔍 SEARCH
-- =============================================================================
keymap('n', '<Esc>', '<cmd>nohlsearch<cr><Esc>', desc_opts 'Clear search highlight')
keymap('n', 'n', 'nzzzv', desc_opts 'Next search result centered')
keymap('n', 'N', 'Nzzzv', desc_opts 'Previous search result centered')
keymap('n', '*', '*zzzv', desc_opts 'Search word forward, centered')
keymap('n', '#', '#zzzv', desc_opts 'Search word backward, centered')

keymap('i', '<C-c>', '<Esc>', desc_opts 'Leave insert mode') -- plain <C-c> skips InsertLeave
keymap('x', '<', '<gv', desc_opts 'Indent left, keep selection')
keymap('x', '>', '>gv', desc_opts 'Indent right, keep selection')

keymap('n', '<M-j>', '<cmd>move .+1<cr>==', desc_opts 'Move line down')
keymap('n', '<M-k>', '<cmd>move .-2<cr>==', desc_opts 'Move line up')
keymap('x', '<M-j>', ":move '>+1<cr>gv=gv", desc_opts 'Move lines down')
keymap('x', '<M-k>', ":move '<-2<cr>gv=gv", desc_opts 'Move lines up')

keymap('n', '<C-d>', '<C-d>zz', desc_opts 'Half page down, centered')
keymap('n', '<C-u>', '<C-u>zz', desc_opts 'Half page up, centered')
keymap('n', '<leader>P', 'o<Esc>O<Esc>p', desc_opts 'Paste on its own line, padded')

-- Some terminals send <C-/> as <C-_>, and inside tmux Alt-F12 arrives as <F60>.
local function toggle_terminal()
  Snacks.terminal(nil, { cwd = Snacks.git.get_root() or vim.uv.cwd() })
end
for _, lhs in ipairs { '<C-/>', '<C-_>', '<M-F12>', '<F60>' } do
  keymap('n', lhs, toggle_terminal, desc_opts 'Terminal')
  keymap('t', lhs, '<cmd>close<cr>', desc_opts 'Hide terminal')
end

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
  vim.lsp.buf.code_action {
    filter = function(action)
      return not action.disabled
    end,
  }
end

local function organize_imports()
  vim.lsp.buf.code_action { context = { only = { 'source.organizeImports' }, diagnostics = {} }, apply = true }
end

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

-- stylua: ignore
local lsp_keys = {
  { mode = 'n', keys = { 'gd' }, method = 'textDocument/definition', action = picker 'lsp_definitions', desc = 'Go to definition', fallback = function() vim.cmd 'normal! gd' end },
  { mode = 'n', keys = { 'gy' }, method = 'textDocument/typeDefinition', action = picker 'lsp_type_definitions', desc = 'Go to type definition' },
  { mode = 'n', keys = { '<leader>cu' }, method = 'textDocument/references', action = picker 'lsp_references', desc = 'Find usages' },
  { mode = 'n', keys = { '<leader>ci' }, method = 'textDocument/implementation', action = picker 'lsp_implementations', desc = 'Implementations' },
  { mode = 'n', keys = { '<leader>cs' }, method = 'textDocument/documentSymbol', action = picker 'lsp_symbols', desc = 'Document symbols' },
  { mode = 'n', keys = { '<leader>cS' }, method = 'workspace/symbol', action = picker 'lsp_workspace_symbols', desc = 'Workspace symbols' },
  { mode = 'n', keys = { '<leader>ch' }, method = 'textDocument/prepareCallHierarchy', action = picker 'lsp_incoming_calls', desc = 'Incoming calls' },
  { mode = 'n', keys = { '<leader>cH' }, method = 'textDocument/prepareCallHierarchy', action = picker 'lsp_outgoing_calls', desc = 'Outgoing calls' },
  -- Some terminals send Shift-F6 as F18.
  { mode = 'n', keys = { '<S-F6>', '<F18>', '<leader>cr', 'grn' }, method = 'textDocument/rename', action = vim.lsp.buf.rename, desc = 'Rename symbol' },
  { mode = { 'n', 'x' }, keys = { '<M-CR>', '<leader>ca', 'gra' }, method = 'textDocument/codeAction', action = code_action, desc = 'Code action' },
  { mode = 'n', keys = { '<C-M-o>', '<leader>co' }, method = 'textDocument/codeAction', action = organize_imports, desc = 'Organize imports' },
  { mode = 'n', keys = { '<leader>cc', 'grx' }, method = 'textDocument/codeLens', action = vim.lsp.codelens.run, desc = 'Run code lens' },
  { mode = 'n', keys = { 'grr' }, method = 'textDocument/references', action = vim.lsp.buf.references, desc = 'References' },
  { mode = 'n', keys = { 'gri' }, method = 'textDocument/implementation', action = vim.lsp.buf.implementation, desc = 'Implementations' },
  { mode = 'n', keys = { 'grt' }, method = 'textDocument/typeDefinition', action = vim.lsp.buf.type_definition, desc = 'Type definition' },
  { mode = 'n', keys = { 'gO' }, method = 'textDocument/documentSymbol', action = vim.lsp.buf.document_symbol, desc = 'Document symbols (loclist)' },
}
for _, k in ipairs(lsp_keys) do
  local action = lsp_action(k.method, k.action, k.fallback)
  for _, lhs in ipairs(k.keys) do
    keymap(k.mode, lhs, action, desc_opts(k.desc))
  end
end

keymap('n', '<leader>cR', function()
  Snacks.rename.rename_file()
end, desc_opts 'Rename file')

keymap('n', '<leader>cd', vim.diagnostic.open_float, desc_opts 'Line diagnostics')

-- =============================================================================
-- 🔧 FORMATTING & LINTING
-- =============================================================================

keymap('n', '<leader>cl', '<cmd>LintBuffer<cr>', desc_opts 'Lint current buffer')

-- Show linter info for current filetype
keymap('n', '<leader>cL', '<cmd>LintInfo<cr>', desc_opts 'Show linter info')

keymap('n', '<leader>uc', function()
  _G.pick_base46_theme()
end, desc_opts 'Pick theme')
keymap('n', '<leader>ut', '<cmd>ToggleTransparency<cr>', desc_opts 'Toggle transparency')
keymap('n', '<leader>uz', '<cmd>ZenMode<cr>', desc_opts 'Toggle zen mode')
keymap('n', '<leader>ur', function()
  vim.wo.relativenumber = not vim.wo.relativenumber
end, desc_opts 'Toggle relative numbers')
keymap('n', '<leader>uw', function()
  vim.wo[0][0].wrap = not vim.wo.wrap
end, desc_opts 'Toggle line wrap (this buffer)')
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
