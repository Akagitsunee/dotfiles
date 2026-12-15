local M = {}

-- stylua: ignore
local parsers = {
  'angular', 'css', 'graphql', 'html', 'javascript', 'jsdoc', 'scss', 'svelte', 'tsx', 'typescript', 'vue',
  'go', 'gomod', 'gosum', 'gotmpl', 'gowork',
  'groovy', 'java', 'kotlin', 'properties', 'xml',
  'lua', 'luadoc', 'luap', 'query', 'vim', 'vimdoc',
  'bash', 'diff', 'dockerfile', 'editorconfig', 'git_config', 'git_rebase', 'gitattributes', 'gitcommit',
  'gitignore', 'ini', 'json', 'json5', 'make', 'ssh_config', 'toml', 'yaml', 'zsh',
  'markdown', 'markdown_inline', 'printf', 'regex',
}

local indent_disabled = { python = true, yaml = true, markdown = true }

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
local outdated = {}
function M.attach(buf, lang)
  if not vim.treesitter.language.add(lang) then
    return
  end
  local ok, err = pcall(vim.treesitter.start, buf, lang)
  if not ok then
    if not outdated[lang] then
      outdated[lang] = true
      local reason = tostring(err):match '[^\n]*'
      reason = reason:match '.*:%d+: (.*)' or reason
      vim.notify(('Treesitter %s: %s\nUsing regex highlighting. Run :TSUpdate %s to fix it.'):format(lang, reason, lang), vim.log.levels.WARN)
    end
    return
  end
  -- Without an indents query (Kotlin, say) the treesitter indentexpr puts every line in column 0.
  if not indent_disabled[vim.bo[buf].filetype] and #vim.treesitter.query.get_files(lang, 'indents') > 0 then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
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
      M.attach(buf, vim.treesitter.language.get_lang(ft) or ft)
    end
  end
end

local running

---Installs missing parsers and rebuilds outdated ones in the background.
---@return table? task the running install (nvim-treesitter async task), nil when there is nothing to do
function M.install_missing()
  if running then
    return running
  end
  local ts = require 'nvim-treesitter'
  local installed = ts.get_installed()
  local queries = require('nvim-treesitter.config').get_install_dir 'queries'
  -- A query folder is a link into the plugin that installed it; a reinstall from
  -- another plugin directory (a test NVIM_APPNAME, say) leaves it dangling.
  local function dangling(lang)
    local dir = vim.fs.joinpath(queries, lang)
    return vim.uv.fs_lstat(dir) ~= nil and vim.uv.fs_stat(dir) == nil
  end
  -- Queries come with the plugin, parsers are built here: an interrupted :TSUpdate
  -- leaves a parser behind its queries, which can then throw wherever they are used.
  local available = require 'nvim-treesitter.parsers'
  local revisions = require('nvim-treesitter.config').get_install_dir 'parser-info'
  local function outdated_build(lang)
    local info = available[lang] and available[lang].install_info
    if not (info and info.revision) then
      return false
    end
    local file = io.open(vim.fs.joinpath(revisions, lang .. '.revision'))
    local built = file and file:read '*a'
    if file then
      file:close()
    end
    return built ~= info.revision
  end
  local missing = vim.tbl_filter(function(lang)
    return not vim.list_contains(installed, lang) or dangling(lang) or outdated_build(lang)
  end, parsers)
  if #missing == 0 then
    return
  end

  local tools = build_tools_missing()
  if #tools > 0 then
    vim.notify(
      ('Treesitter: %d parsers missing or outdated, but building them needs %s. Install them (brew install tree-sitter-cli) and restart.'):format(
        #missing,
        table.concat(tools, ', ')
      ),
      vim.log.levels.WARN
    )
    return
  end

  local Logger = require('nvim-treesitter.log').Logger
  local info, done = Logger.info, 0
  local function progress(msg)
    vim.notify(msg, vim.log.levels.INFO, { id = 'treesitter_install', title = 'Treesitter' })
  end
  Logger.info = function(self, msg)
    if msg == 'Language installed' and vim.list_contains(missing, (self.ctx or ''):match 'install/(.+)') then
      done = done + 1
      progress(('Installing parsers %d/%d'):format(done, #missing))
    end
  end
  progress(('Installing %d parsers'):format(#missing))
  running = ts.install(missing, { force = true })
  running:await(vim.schedule_wrap(function()
    running = nil
    Logger.info = info
    progress(('Installed %d/%d parsers'):format(done, #missing))
    attach_loaded_buffers()
  end))
  return running
end

return M
