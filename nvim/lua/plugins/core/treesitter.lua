-- ============================================================================
-- Treesitter (nvim-treesitter `main` branch)
-- ============================================================================
-- `main` only installs parsers and ships queries. Highlighting, indent and
-- folds come from Neovim core once a parser is started on a buffer. The plugin
-- does not support lazy-loading. Big files never reach this: snacks.bigfile
-- gives them the `bigfile` filetype, which has no parser.

-- Parsers installed on startup. Anything else: `:TSInstall <lang>`.
-- stylua: ignore
local parsers = {
  -- Web / JS
  'angular', 'css', 'graphql', 'html', 'javascript', 'jsdoc', 'scss', 'svelte', 'tsx', 'typescript', 'vue',
  -- Go
  'go', 'gomod', 'gosum', 'gotmpl', 'gowork',
  -- JVM
  'groovy', 'java', 'kotlin', 'properties', 'xml',
  -- Lua / Vim
  'lua', 'luadoc', 'luap', 'query', 'vim', 'vimdoc',
  -- Shell, config and data
  'bash', 'diff', 'dockerfile', 'editorconfig', 'git_config', 'git_rebase', 'gitattributes', 'gitcommit',
  'gitignore', 'ini', 'json', 'json5', 'make', 'ssh_config', 'toml', 'yaml', 'zsh',
  -- Docs and injections
  'markdown', 'markdown_inline', 'printf', 'regex',
}

-- Treesitter indent is experimental upstream; these keep filetype indent.
local indent_disabled = { python = true, yaml = true, markdown = true }

-- `main` compiles parsers with the tree-sitter CLI and a C compiler.
local function build_tools_missing()
  local missing = {}
  for _, bin in ipairs { 'tree-sitter', 'cc', 'curl', 'tar' } do
    if vim.fn.executable(bin) == 0 then
      missing[#missing + 1] = bin
    end
  end
  return missing
end

-- A parser older than the plugin's queries makes start() throw on every open.
-- Keep regex highlighting then, and say once per language how to fix it.
local outdated = {}
local function attach(buf, lang)
  if not vim.treesitter.language.add(lang) then
    return
  end
  local ok, err = pcall(vim.treesitter.start, buf, lang)
  if not ok then
    if not outdated[lang] then
      outdated[lang] = true
      local reason = tostring(err):match '[^\n]*'
      reason = reason:match '.*:%d+: (.*)' or reason -- drop the file:line prefixes
      vim.notify(('Treesitter %s: %s\nUsing regex highlighting. Run :TSUpdate %s to fix it.'):format(lang, reason, lang), vim.log.levels.WARN)
    end
    return
  end
  if not indent_disabled[vim.bo[buf].filetype] then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    -- Parse the indent query (~10 ms) while idle instead of on the first o / <CR>.
    vim.api.nvim_create_autocmd('CursorHold', {
      buffer = buf,
      once = true,
      callback = function()
        vim.treesitter.query.get(lang, 'indents')
      end,
    })
  end
end

local function attach_loaded_buffers()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local ft = vim.bo[buf].filetype
    if vim.api.nvim_buf_is_loaded(buf) and ft ~= '' and not vim.treesitter.highlighter.active[buf] then
      attach(buf, vim.treesitter.language.get_lang(ft) or ft)
    end
  end
end

-- Install what is missing in the background, then start it on open buffers.
-- Without build tools, say once per session what to install instead of failing
-- on every file open.
local function ensure_parsers()
  local ts = require 'nvim-treesitter'
  local installed = ts.get_installed()
  local missing = vim.tbl_filter(function(lang)
    return not vim.list_contains(installed, lang)
  end, parsers)
  if #missing == 0 then
    return
  end

  local tools = build_tools_missing()
  if #tools > 0 then
    vim.notify(
      ('Treesitter: %d parsers not installed, missing %s. Install them (brew install tree-sitter-cli) and restart.'):format(#missing, table.concat(tools, ', ')),
      vim.log.levels.WARN
    )
    return
  end

  -- nvim-treesitter echoes two or three lines per parser (~150 on a fresh machine).
  -- While this install runs, its info lines become one updating notification;
  -- warnings and errors still print.
  local Logger = require('nvim-treesitter.log').Logger
  local info, done = Logger.info, 0
  local function progress(msg)
    vim.notify(msg, vim.log.levels.INFO, { id = 'treesitter_install', title = 'Treesitter' })
  end
  -- Query-only dependencies (ecma, jsx, ...) log "Language installed" too; count ours.
  Logger.info = function(self, msg)
    if msg == 'Language installed' and vim.list_contains(missing, (self.ctx or ''):match 'install/(.+)') then
      done = done + 1
      progress(('Installing parsers %d/%d'):format(done, #missing))
    end
  end
  progress(('Installing %d parsers'):format(#missing))
  vim.g.treesitter_installing = true -- install.sh's headless bootstrap waits for it
  ts.install(missing):await(vim.schedule_wrap(function()
    vim.g.treesitter_installing = false
    Logger.info = info
    progress(('Installed %d/%d parsers'):format(done, #missing))
    attach_loaded_buffers()
  end))
end

return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    dependencies = {
      { 'nvim-treesitter/nvim-treesitter-textobjects', branch = 'main' },
      {
        'nvim-treesitter/nvim-treesitter-context',
        event = 'VeryLazy',
        opts = {
          max_lines = 3,
          trim_scope = 'outer',
          patterns = {
            default = { 'class', 'function', 'method', 'for', 'while', 'if', 'switch', 'case' },
          },
        },
      },
    },
    config = function()
      vim.schedule(ensure_parsers)

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('TreesitterAttach', { clear = true }),
        callback = function(args)
          attach(args.buf, vim.treesitter.language.get_lang(args.match) or args.match)
        end,
      })

      -- ----------------------------------------------------------------------
      -- Text objects, motions and swaps (`main` has no keymap table)
      -- ----------------------------------------------------------------------
      require('nvim-treesitter-textobjects').setup {
        select = {
          lookahead = true,
          selection_modes = {
            ['@parameter.outer'] = 'v',
            ['@function.outer'] = 'V',
            ['@class.outer'] = '<c-v>',
          },
        },
        move = { set_jumps = true },
      }

      local select_textobject = require('nvim-treesitter-textobjects.select').select_textobject
      local move = require 'nvim-treesitter-textobjects.move'
      local swap = require 'nvim-treesitter-textobjects.swap'

      local objects = {
        f = { '@function', 'function' },
        c = { '@class', 'class' },
        a = { '@parameter', 'argument' },
        i = { '@conditional', 'conditional' },
        l = { '@loop', 'loop' },
      }
      for key, obj in pairs(objects) do
        vim.keymap.set({ 'x', 'o' }, 'a' .. key, function()
          select_textobject(obj[1] .. '.outer', 'textobjects')
        end, { desc = 'Around ' .. obj[2] })
        vim.keymap.set({ 'x', 'o' }, 'i' .. key, function()
          select_textobject(obj[1] .. '.inner', 'textobjects')
        end, { desc = 'Inside ' .. obj[2] })
      end

      -- Class motions use the section keys (]] [[ ][ []): ]c / [c are gitsigns hunks.
      local motions = {
        { 'goto_next_start', ']f', '@function.outer', 'Next function start' },
        { 'goto_next_start', ']]', '@class.outer', 'Next class start' },
        { 'goto_next_start', ']a', '@parameter.inner', 'Next argument' },
        { 'goto_next_end', ']F', '@function.outer', 'Next function end' },
        { 'goto_next_end', '][', '@class.outer', 'Next class end' },
        { 'goto_next_end', ']A', '@parameter.inner', 'Next argument end' },
        { 'goto_previous_start', '[f', '@function.outer', 'Previous function start' },
        { 'goto_previous_start', '[[', '@class.outer', 'Previous class start' },
        { 'goto_previous_start', '[a', '@parameter.inner', 'Previous argument' },
        { 'goto_previous_end', '[F', '@function.outer', 'Previous function end' },
        { 'goto_previous_end', '[]', '@class.outer', 'Previous class end' },
        { 'goto_previous_end', '[A', '@parameter.inner', 'Previous argument end' },
      }
      for _, m in ipairs(motions) do
        vim.keymap.set({ 'n', 'x', 'o' }, m[2], function()
          move[m[1]](m[3], 'textobjects')
        end, { desc = m[4] })
      end

      -- Code group: move an argument or a whole function past its neighbour.
      local swaps = {
        { '<leader>cp', 'swap_next', '@parameter.inner', 'Swap argument with next' },
        { '<leader>cP', 'swap_previous', '@parameter.inner', 'Swap argument with previous' },
        { '<leader>cj', 'swap_next', '@function.outer', 'Move function down' },
        { '<leader>ck', 'swap_previous', '@function.outer', 'Move function up' },
      }
      for _, s in ipairs(swaps) do
        vim.keymap.set('n', s[1], function()
          swap[s[2]](s[3])
        end, { desc = s[4] })
      end
    end,
  },
}

-- vim: ts=2 sts=2 sw=2 et
