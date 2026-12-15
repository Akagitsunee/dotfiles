local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup

local groups = {
  ui = augroup('UIEnhancements', { clear = true }),
  files = augroup('FileManagement', { clear = true }),
  focus = augroup('FocusManagement', { clear = true }),
  general = augroup('General', { clear = true }),
}

local function is_file_buffer(buf)
  return vim.bo[buf].buftype == ''
end

autocmd('TextYankPost', {
  group = groups.ui,
  desc = 'Flash the yanked text',
  callback = function()
    vim.hl.on_yank { higroup = 'IncSearch', timeout = 300 }
  end,
})

autocmd('FileType', {
  group = groups.ui,
  pattern = {
    'help',
    'qf',
    'query',
    'startuptime',
    'PlenaryTestPopup',
    'man',
    'checkhealth',
    'neotest-output',
    'neotest-summary',
    'neotest-output-panel',
  },
  desc = 'Close helper windows with q',
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set('n', 'q', '<cmd>close<cr>', { buffer = event.buf, silent = true, desc = 'Close this helper window' })
  end,
})

local explorer_group = vim.api.nvim_create_augroup('ExplorerOnFirstFile', { clear = true })

local function open_explorer_for_first_file()
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_win_get_buf(win)
  local path = vim.api.nvim_buf_get_name(buf)
  if #Snacks.picker.get { source = 'explorer' } > 0 then
    vim.api.nvim_clear_autocmds { group = explorer_group }
    return
  end
  if vim.api.nvim_win_get_config(win).relative ~= '' or vim.bo[buf].buftype ~= '' or path == '' then
    return
  end
  if vim.o.diff or vim.o.columns < 120 or vim.fn.isdirectory(path) == 1 or path:find '/%.git/' then
    return
  end
  local root = vim.fs.root(path, '.git')
  if not root then
    return
  end
  vim.api.nvim_clear_autocmds { group = explorer_group }
  local picker = Snacks.explorer { cwd = root, focus = false }
  -- The filter row only auto-hides on a focus change; this one never had focus.
  if picker then
    picker:toggle('input', { enable = false })
  end
end

vim.api.nvim_create_autocmd('VimEnter', {
  group = explorer_group,
  desc = 'Open the explorer next to a file given on the command line',
  callback = function()
    vim.schedule(open_explorer_for_first_file)
  end,
})
vim.api.nvim_create_autocmd('BufWinEnter', {
  group = explorer_group,
  desc = 'Open the explorer next to the first file opened',
  callback = function()
    if vim.v.vim_did_enter == 1 then
      vim.schedule(open_explorer_for_first_file)
    end
  end,
})

autocmd('QuitPre', {
  group = groups.ui,
  desc = 'Quit when only the explorer would be left',
  callback = function()
    vim.schedule(function()
      if vim.v.exiting ~= vim.NIL then
        return
      end
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        local is_split = vim.api.nvim_win_get_config(win).relative == ''
        if is_split and not vim.bo[vim.api.nvim_win_get_buf(win)].filetype:match '^snacks_' then
          return
        end
      end
      vim.cmd(#vim.api.nvim_list_tabpages() > 1 and 'tabclose' or 'qa')
    end)
  end,
})

autocmd('BufReadPost', {
  group = groups.files,
  desc = 'Reopen files at the last cursor position',
  callback = function(args)
    local ft = vim.bo[args.buf].filetype
    if args.buf ~= vim.api.nvim_get_current_buf() or not is_file_buffer(args.buf) or ft == 'gitcommit' or ft == 'gitrebase' then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
      vim.api.nvim_win_set_cursor(0, mark)
      vim.cmd 'normal! zz'
    end
  end,
})

autocmd('BufWritePre', {
  group = groups.files,
  desc = 'Create missing parent directories on save',
  callback = function(args)
    local file = vim.api.nvim_buf_get_name(args.buf)
    if not is_file_buffer(args.buf) or file == '' or file:match '^%a+://' then
      return
    end
    vim.fn.mkdir(vim.fn.fnamemodify(file, ':p:h'), 'p')
  end,
})

autocmd({ 'FocusGained', 'BufEnter', 'CursorHold' }, {
  group = groups.files,
  desc = 'Reload files changed outside Neovim',
  callback = function()
    -- :checktime throws E11 inside the command-line window (q:, q/) and in cmdline mode.
    if vim.fn.getcmdwintype() == '' and vim.fn.mode() ~= 'c' then
      vim.cmd 'checktime'
    end
  end,
})

autocmd({ 'WinEnter', 'BufWinEnter' }, {
  group = groups.focus,
  desc = 'Cursor line in the active file window only',
  callback = function(args)
    if is_file_buffer(args.buf) and vim.wo.number then
      vim.wo.cursorline = true
    end
  end,
})

autocmd('WinLeave', {
  group = groups.focus,
  desc = 'Hide the cursor line when leaving a file window',
  callback = function(args)
    if is_file_buffer(args.buf) then
      vim.wo.cursorline = false
    end
  end,
})

autocmd('FileType', {
  group = groups.focus,
  pattern = 'gitcommit',
  desc = 'Start commit messages in insert mode',
  command = 'startinsert',
})

autocmd('TermOpen', {
  group = groups.general,
  desc = 'Plain terminal windows, in terminal mode',
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = 'no'
    vim.opt_local.spell = false
    vim.opt_local.wrap = false
    -- A hidden terminal, such as neotest's output panel, would put the code window in insert mode.
    if vim.fn.win_gettype() ~= 'autocmd' then
      vim.cmd 'startinsert'
    end
  end,
})

autocmd('FileType', {
  group = groups.general,
  pattern = { 'text', 'gitcommit' },
  desc = 'Spell checking for prose',
  callback = function()
    vim.opt_local.spell = true
    vim.opt_local.spelllang = 'en_us'
  end,
})

-- ftplugins add c/r/o back on every FileType, so this has to run per buffer.
autocmd('FileType', {
  group = groups.general,
  desc = 'No automatic comment continuation',
  callback = function()
    vim.opt_local.formatoptions:remove { 'c', 'r', 'o' }
  end,
})

local reload_group = vim.api.nvim_create_augroup('ConfigHotReload', { clear = true })

vim.api.nvim_create_autocmd('BufWritePost', {
  group = reload_group,
  pattern = { '*/config/globals.lua', '*/config/options.lua' },
  callback = function()
    for _, module in ipairs { 'config.globals', 'config.options' } do
      package.loaded[module] = nil
      local ok, err = pcall(require, module)
      if not ok then
        vim.notify('Hot reload failed: ' .. module .. '\n' .. err, vim.log.levels.ERROR)
        return
      end
    end
    vim.notify('Hot reloaded globals and options!', vim.log.levels.INFO)
  end,
  desc = 'Hot reload globals.lua/options.lua on save',
})

-- ============================================================================
-- 🔍 DIAGNOSTICS
-- ============================================================================

-- Diagnostics (LSP and nvim-lint): inline text on the cursor line only, the
-- rest stays in signs, underlines and the float.
vim.diagnostic.config {
  virtual_text = { current_line = true },
  underline = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = _G.config.icons.diagnostics.error,
      [vim.diagnostic.severity.WARN] = _G.config.icons.diagnostics.warn,
      [vim.diagnostic.severity.INFO] = _G.config.icons.diagnostics.info,
      [vim.diagnostic.severity.HINT] = _G.config.icons.diagnostics.hint,
    },
  },
  float = { source = 'if_many', border = _G.config.ui.border },
  severity_sort = true,
  update_in_insert = false,
}

-- ============================================================================
-- 📖 MARKDOWN READING MODE
-- ============================================================================

local reading_options = { wrap = true, number = false, relativenumber = false, signcolumn = 'no', showbreak = 'NONE' }

local function set_markdown_reading(reading)
  for name, value in pairs(reading_options) do
    if reading then
      vim.wo[0][0][name] = value
    else
      vim.wo[0][0][name] = vim.go[name]
    end
  end
  vim.wo[0][0].spell = not reading
  vim.diagnostic.enable(not reading, { bufnr = 0 })
  require('utils.paper').set(reading)
  vim.b.markdown_reading = reading
end

autocmd('BufWinEnter', {
  group = groups.general,
  desc = 'Open Markdown files in reading mode',
  callback = function(args)
    if vim.bo[args.buf].filetype ~= 'markdown' or not is_file_buffer(args.buf) or vim.b[args.buf].markdown_reading ~= nil then
      return
    end
    set_markdown_reading(true)
    vim.keymap.set('n', '<leader>um', function()
      set_markdown_reading(not vim.b.markdown_reading)
      vim.notify(vim.b.markdown_reading and 'Reading mode' or 'Edit mode', vim.log.levels.INFO, { title = 'Markdown' })
    end, { buffer = args.buf, desc = 'Toggle Markdown reading / edit mode' })
    vim.keymap.set('n', '<leader>up', function()
      require('utils.paper').set(not vim.b.paper)
    end, { buffer = args.buf, desc = 'Toggle light paper page' })
  end,
})

-- JetBrains-style file tabs (utils/tabs.lua) along the top of every file window.
local tabs_group = vim.api.nvim_create_augroup('EditorTabs', { clear = true })
vim.api.nvim_create_autocmd({ 'BufWinEnter', 'FileType' }, {
  group = tabs_group,
  desc = 'Show the file tabs on file windows only',
  callback = function()
    local win = vim.api.nvim_get_current_win()
    if vim.api.nvim_win_get_config(win).relative ~= '' then
      return
    end
    local is_file = vim.bo.buftype == '' and vim.bo.filetype ~= 'snacks_dashboard'
    vim.wo[win].winbar = is_file and "%{%v:lua.require'utils.tabs'.render()%}" or ''
  end,
})
vim.api.nvim_create_autocmd({ 'BufAdd', 'BufDelete', 'BufModifiedSet' }, {
  group = tabs_group,
  desc = 'Redraw the file tabs when buffers come, go or change',
  callback = function()
    vim.schedule(function()
      vim.cmd.redrawstatus { bang = true }
    end)
  end,
})

-- vim: ts=2 sts=2 sw=2 et
