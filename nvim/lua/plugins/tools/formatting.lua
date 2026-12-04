-- Formatting (conform.nvim) and linting (nvim-lint).
--
-- Save pipeline: :w writes at once, then conform runs async (LSP fix-all, then the
-- formatter) and writes a second time only if something changed. Typing is never blocked.
-- Missing tools stay silent; :ConformInfo and :LintInfo explain what is unavailable.

-- ============================================================================
-- Runtime guards (checked at format time, so tools installed later just work)
-- ============================================================================

local function has(bin)
  return function()
    return vim.fn.executable(bin) == 1
  end
end

-- utils.toolchain sees through macOS's /usr/bin/java stub; a new JDK needs a restart anyway.
local function has_jdk()
  return require('utils.toolchain').has 'java'
end

-- ============================================================================
-- LSP fix-all (ESLint / oxlint) as the first conform step
-- ============================================================================

-- Client names come from the LSP config; the first attached one wins.
local FIX_ALL_KINDS = { eslint = 'source.fixAll.eslint', oxlint = 'source.fixAll.oxc' }

local function fix_all_client(bufnr)
  for _, client in ipairs(vim.lsp.get_clients { bufnr = bufnr, method = 'textDocument/codeAction' }) do
    if FIX_ALL_KINDS[client.name] then
      return client
    end
  end
end

-- Apply LSP TextEdits to a list of lines without touching any buffer.
local function apply_text_edits(lines, edits, encoding)
  local text = table.concat(lines, '\n') .. '\n'
  local line_start, pos = {}, 0
  for i, line in ipairs(lines) do
    line_start[i], pos = pos, pos + #line + 1
  end
  local function offset(p)
    local line = lines[p.line + 1]
    if not line then
      return #text
    end
    return line_start[p.line + 1] + vim.str_byteindex(line, encoding, p.character, false)
  end
  local spans = {}
  for _, e in ipairs(edits) do
    spans[#spans + 1] = { offset(e.range.start), offset(e.range['end']), e.newText }
  end
  -- Back to front, so earlier offsets stay valid.
  table.sort(spans, function(a, b)
    return a[1] > b[1]
  end)
  for _, s in ipairs(spans) do
    text = text:sub(1, s[1]) .. s[3] .. text:sub(s[2] + 1)
  end
  return vim.split(text:gsub('\n$', ''), '\n', { plain = true })
end

local function edits_for_uri(workspace_edit, uri)
  local edits = vim.list_extend({}, (workspace_edit.changes or {})[uri] or {})
  for _, change in ipairs(workspace_edit.documentChanges or {}) do
    if change.textDocument and change.textDocument.uri == uri then
      vim.list_extend(edits, change.edits)
    end
  end
  return edits
end

---@type conform.LuaFormatterConfig
local lsp_fix_all = {
  meta = { url = 'https://github.com/microsoft/vscode-eslint', description = 'ESLint / oxlint fix-all code action' },
  condition = function(_, ctx)
    return not ctx.range and fix_all_client(ctx.buf) ~= nil
  end,
  format = function(_, ctx, lines, callback)
    local client = assert(fix_all_client(ctx.buf))
    local uri = vim.uri_from_bufnr(ctx.buf)
    local params = {
      textDocument = { uri = uri },
      range = { start = { line = 0, character = 0 }, ['end'] = { line = #lines, character = 0 } },
      context = { only = { FIX_ALL_KINDS[client.name] }, diagnostics = {} },
    }
    local done = false
    local function finish(err, out)
      if not done then
        done = true
        callback(err, out)
      end
    end
    local _, request_id = client:request('textDocument/codeAction', params, function(err, actions)
      if err then
        return finish(err.message)
      end
      local edits = {}
      for _, action in ipairs(actions or {}) do
        if action.edit then
          vim.list_extend(edits, edits_for_uri(action.edit, uri))
        end
      end
      finish(nil, #edits > 0 and apply_text_edits(lines, edits, client.offset_encoding) or lines)
    end, ctx.buf)
    -- A busy server (ESLint still loading) must not stall the formatter behind it.
    vim.defer_fn(function()
      if not done and request_id then
        client:cancel_request(request_id)
      end
      finish(nil, lines)
    end, 3000)
  end,
}

-- ============================================================================
-- Formatter selection: the project's config wins
-- ============================================================================

-- Global style for files outside a configured project, shared by prettierd and oxfmt.
-- It sets printWidth explicitly because the two tools default to 80 and 100.
local DEFAULT_STYLE = vim.fn.stdpath 'config' .. '/prettierrc.json'

-- oxfmt's own config files. conform also counts vite.config.*, which only Vite+
-- uses for formatting; in a plain Vite project that dropped DEFAULT_STYLE.
local OXFMT_CONFIGS = { '.oxfmtrc.json', '.oxfmtrc.jsonc', 'oxfmt.config.ts', 'oxfmt.config.mts' }

-- Prettier config (.prettierrc*, prettier.config.*, package.json "prettier") -> prettierd,
-- biome.json(c) -> biome, otherwise nil. conform's own root detection decides.
local function project_formatter(bufnr)
  local conform = require 'conform'
  for _, name in ipairs { 'prettierd', 'biome' } do
    if conform.get_formatter_info(name, bufnr).cwd then
      return name
    end
  end
end

local function web(bufnr)
  return { 'lsp_fix_all', project_formatter(bufnr) or 'oxfmt' }
end

-- oxfmt cannot format Svelte without the project's svelte compiler; without a project
-- formatter, the Svelte language server formats after the fix-all. 'fallback' would
-- never reach it: conform counts lsp_fix_all as a formatter.
local function svelte(bufnr)
  local project = project_formatter(bufnr)
  return { 'lsp_fix_all', project, lsp_format = project and 'never' or 'last' }
end

local formatters_by_ft = {
  lua = { 'stylua' },
  toml = { 'tombi' },
  go = { 'goimports', 'gofumpt' },
  java = { 'google-java-format' },
  kotlin = { 'ktlint' },
  sh = { 'shfmt' },
  bash = { 'shfmt' },
  svelte = svelte,
  -- Anything else: language server formatting if one is attached, else trim whitespace.
  -- Diffs keep theirs: a context line can be a single space.
  ['_'] = function(bufnr)
    if vim.bo[bufnr].filetype == 'diff' then
      return {}
    end
    local lsp = vim.lsp.get_clients { bufnr = bufnr, method = 'textDocument/formatting' }
    return #lsp > 0 and {} or { 'trim_whitespace' }
  end,
}
for _, ft in ipairs {
  'javascript',
  'javascriptreact',
  'typescript',
  'typescriptreact',
  'json',
  'jsonc',
  'css',
  'scss',
  'less',
  'html',
  'htmlangular',
  'vue',
  'graphql',
  'yaml',
  'markdown',
} do
  formatters_by_ft[ft] = web
end

-- ============================================================================
-- Toggles and manual formatting
-- ============================================================================

local function format_enabled(bufnr)
  return _G.config.behavior.format_on_save and vim.b[bufnr].format_on_save ~= false and vim.bo[bufnr].filetype ~= 'bigfile'
end

local function toggle_format(buffer_only)
  local state
  if buffer_only then
    vim.b.format_on_save = vim.b.format_on_save == false
    state = vim.b.format_on_save
  else
    _G.config.behavior.format_on_save = not _G.config.behavior.format_on_save
    state = _G.config.behavior.format_on_save
  end
  local scope = buffer_only and 'buffer' or 'global'
  vim.notify(('Format on save %s (%s)'):format(state and 'on' or 'off', scope), vim.log.levels.INFO, { title = 'Formatting' })
end

-- Formats the visual selection in visual mode, else the whole buffer.
local function reformat()
  require('conform').format { async = true }
end

return {
  {
    'stevearc/conform.nvim',
    event = 'BufWritePre',
    cmd = { 'ConformInfo', 'Format', 'FormatToggle' },
    keys = {
      { '<leader>cf', reformat, mode = { 'n', 'x' }, desc = 'Reformat (buffer / selection)' },
      -- Ghostty sends Alt-Shift-L for Cmd-Opt-L (JetBrains "Reformat Code").
      { '<M-L>', reformat, mode = { 'n', 'x' }, desc = 'Reformat (buffer / selection)' },
      {
        '<leader>uf',
        function()
          toggle_format(false)
        end,
        desc = 'Toggle format on save (global)',
      },
      {
        '<leader>uF',
        function()
          toggle_format(true)
        end,
        desc = 'Toggle format on save (buffer)',
      },
    },
    config = function()
      require('conform').setup {
        formatters_by_ft = formatters_by_ft,
        default_format_opts = { lsp_format = 'fallback' },
        format_after_save = function(bufnr)
          if format_enabled(bufnr) then
            return {}
          end
        end,
        -- Missing tools are expected (no node, Go or JDK); :ConformInfo lists them.
        notify_no_formatters = false,

        formatters = {
          lsp_fix_all = lsp_fix_all,
          -- prettierd takes exactly one argument (the path), so its fallback style comes
          -- from this env var; it is ignored inside projects with a Prettier config.
          prettierd = { condition = has 'node', env = { PRETTIERD_DEFAULT_CONFIG = DEFAULT_STYLE } },
          biome = { condition = has 'node' },
          oxfmt = {
            condition = has 'node',
            cwd = function(_, ctx)
              return vim.fs.root(ctx.dirname, OXFMT_CONFIGS)
            end,
            prepend_args = function(self, ctx)
              return self:cwd(ctx) and {} or { '--config', DEFAULT_STYLE }
            end,
          },
          goimports = { condition = has 'go' },
          gofumpt = { condition = has 'go' },
          ['google-java-format'] = { condition = has_jdk },
          ktlint = { condition = has_jdk },
        },
      }

      vim.api.nvim_create_user_command('Format', function(args)
        local range
        if args.count ~= -1 then
          local last = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
          range = { start = { args.line1, 0 }, ['end'] = { args.line2, #last } }
        end
        require('conform').format { async = true, range = range }
      end, { range = true, desc = 'Format buffer or range' })

      vim.api.nvim_create_user_command('FormatToggle', function(args)
        toggle_format(args.bang)
      end, { bang = true, desc = 'Toggle format on save (! = buffer only)' })
    end,
  },

  -- ============================================================================
  -- Linting: only what no language server covers
  -- ============================================================================
  -- ESLint/oxlint, Markdown (rumdl), YAML (yamlls) and shellcheck (bashls) run as LSPs.
  {
    'mfussenegger/nvim-lint',
    event = { 'BufReadPost', 'BufNewFile' },
    cmd = { 'LintBuffer', 'LintInfo' },
    config = function()
      local lint = require 'lint'

      lint.linters_by_ft = {
        go = { 'golangcilint' },
        dockerfile = { 'hadolint' },
      }
      -- Linters that need a toolchain besides their own binary.
      local needs = { golangcilint = 'go' }

      local function runnable(name)
        local linter = lint.linters[name]
        if type(linter) == 'function' then
          linter = linter()
        end
        local cmd = type(linter.cmd) == 'function' and linter.cmd() or linter.cmd
        return vim.fn.executable(cmd) == 1 and (not needs[name] or vim.fn.executable(needs[name]) == 1)
      end

      local function linters_for(bufnr)
        return lint.linters_by_ft[vim.bo[bufnr].filetype] or {}
      end

      -- Automatic runs ignore spawn errors; :LintBuffer reports them.
      local function lint_buf(bufnr, manual)
        if not vim.api.nvim_buf_is_valid(bufnr) or vim.bo[bufnr].filetype == 'bigfile' or vim.bo[bufnr].buftype ~= '' then
          return
        end
        local names = vim.tbl_filter(runnable, linters_for(bufnr))
        if #names > 0 then
          vim.api.nvim_buf_call(bufnr, function()
            lint.try_lint(names, { ignore_errors = not manual })
          end)
        end
      end

      -- One debounce timer per buffer, so a pending lint never hits the wrong buffer.
      local timers = {}
      local group = vim.api.nvim_create_augroup('Linting', { clear = true })
      vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost', 'InsertLeave' }, {
        group = group,
        desc = 'Lint (debounced per buffer)',
        -- The filetype is checked when the timer fires: on the first BufReadPost it is not set yet.
        callback = function(args)
          local timer = timers[args.buf] or assert(vim.uv.new_timer())
          timers[args.buf] = timer
          timer:start(
            _G.config.behavior.diagnostic_delay,
            0,
            vim.schedule_wrap(function()
              lint_buf(args.buf, false)
            end)
          )
        end,
      })
      vim.api.nvim_create_autocmd('BufWipeout', {
        group = group,
        callback = function(args)
          local timer = timers[args.buf]
          if timer then
            timer:close()
            timers[args.buf] = nil
          end
        end,
      })

      vim.api.nvim_create_user_command('LintBuffer', function()
        lint_buf(vim.api.nvim_get_current_buf(), true)
      end, { desc = 'Lint current buffer' })

      vim.api.nvim_create_user_command('LintInfo', function()
        local bufnr = vim.api.nvim_get_current_buf()
        local lines = {}
        for _, name in ipairs(linters_for(bufnr)) do
          lines[#lines + 1] = ('%s %s'):format(runnable(name) and '✓' or '✗ (binary or its runtime missing)', name)
        end
        local msg = #lines > 0 and table.concat(lines, '\n') or ('No linters for ' .. vim.bo[bufnr].filetype)
        vim.notify(msg, vim.log.levels.INFO, { title = 'Linting' })
      end, { desc = 'Show linters for the current filetype' })
    end,
  },
}

-- vim: ts=2 sts=2 sw=2 et
