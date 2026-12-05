local function hex(value)
  if type(value) ~= 'number' then
    return value
  end
  return string.format('#%06x', value)
end

local function hl(name)
  local ok, value = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
  if not ok then
    return {}
  end

  return {
    fg = hex(value.fg),
    bg = hex(value.bg),
    bold = value.bold,
    italic = value.italic,
  }
end

-- base46's palette for the active theme. Used for the colours that must stay opaque:
-- base46 itself blanks NormalFloat/NvimTreeNormal/... when its transparency flag is on,
-- so reading them back from the highlight groups would return nothing.
local function theme_palette()
  local ok, base46 = pcall(require, 'base46')
  if not ok then
    return {}
  end

  local ok_tb, palette = pcall(base46.get_theme_tb, 'base_30')
  return ok_tb and palette or {}
end

local function resolve_ui_colors()
  local fallback = (_G.config and _G.config.colors) or {}
  local palette = theme_palette()
  local normal = hl 'Normal'
  local normal_float = hl 'NormalFloat'
  local line_nr = hl 'LineNr'
  local comment = hl 'Comment'
  local directory = hl 'Directory'
  local cursor_line_nr = hl 'CursorLineNr'
  local special = hl 'Special'
  local separator = hl 'WinSeparator'
  local error = hl 'DiagnosticSignError'
  local warn = hl 'DiagnosticSignWarn'
  local info = hl 'DiagnosticSignInfo'
  local hint = hl 'DiagnosticSignHint'

  return {
    bg = normal.bg or palette.black or fallback.bg,
    panel = palette.darker_black or normal_float.bg or fallback.panel or normal.bg,
    popup = palette.popup or palette.darker_black or normal_float.bg or fallback.panel or normal.bg,
    surface = palette.black2 or hl('CursorLine').bg or fallback.surface or normal_float.bg or normal.bg,
    -- The window background behind the "islands" (JetBrains Islands): splits are
    -- gaps in this colour and the status bar sits on it.
    frame = palette.statusline_bg or palette.darker_black or fallback.panel or normal.bg,
    border = palette.one_bg3 or separator.fg or fallback.subtle,
    selection = palette.selection or palette.black2 or hl('CursorLine').bg,
    vcs_added = hl('Added').fg or fallback.success,
    vcs_modified = hl('Changed').fg or fallback.warning,
    vcs_untracked = palette.baby_pink or fallback.error,
    -- Not WinSeparator: that is painted in the frame colour below, so reading it
    -- back would make guides and borders vanish into the frame.
    subtle = palette.one_bg2 or separator.fg or fallback.subtle or comment.fg,
    fg = normal.fg or fallback.fg,
    muted = comment.fg or fallback.muted or line_nr.fg,
    primary = palette.accent or cursor_line_nr.fg or directory.fg or fallback.primary,
    secondary = special.fg or hint.fg or fallback.secondary,
    success = hl('String').fg or fallback.success,
    warning = warn.fg or fallback.warning,
    error = error.fg or fallback.error,
    info = info.fg or fallback.info,
    line_number = line_nr.fg or fallback.line_number,
  }
end

_G.get_ui_colors = resolve_ui_colors

local function set_hl(name, value)
  pcall(vim.api.nvim_set_hl, 0, name, value)
end

-- base46's own themes plus ours in lua/themes/.
local function base46_theme_names()
  local names = {}
  for _, dir in ipairs { vim.fn.stdpath 'data' .. '/lazy/base46/lua/base46/themes', vim.fn.stdpath 'config' .. '/lua/themes' } do
    for _, file in ipairs(vim.fn.readdir(dir)) do
      if file:sub(-4) == '.lua' then
        names[#names + 1] = file:gsub('%.lua$', '')
      end
    end
  end

  table.sort(names)
  return names
end

local function persist_base46_theme(theme)
  local path = vim.fn.stdpath 'config' .. '/lua/nvconfig.lua'
  local lines = vim.fn.readfile(path)

  for i, line in ipairs(lines) do
    if line:match '^%s*theme%s*=%s*[\'"].-[\'"],?%s*$' then
      lines[i] = line:gsub('([\'"]).-%1', string.format("'%s'", theme), 1)
      break
    end
  end

  vim.fn.writefile(lines, path)
end

local function apply_base46_theme(theme, opts)
  if not theme or theme == '' then
    return
  end

  opts = opts or {}

  local ok, nvconfig = pcall(require, 'nvconfig')
  if not ok then
    return
  end

  nvconfig.base46.theme = theme
  if opts.persist then
    persist_base46_theme(theme)
  end
  _G.refresh_theme_ui()
  require('config.theme_sync').request_sync()
  if opts.notify then
    vim.notify('Theme switched to ' .. theme, vim.log.levels.INFO, { title = 'base46' })
  end
end

local function apply_ui_highlights()
  local colors = resolve_ui_colors()
  local transparent = _G.config and _G.config.theme and _G.config.theme.transparent_background
  -- Floating windows (pickers, which-key, notifications, ...) must stay opaque even
  -- when the editor background is transparent, otherwise the text behind them shows
  -- through. Only splits (explorer, statusline, winbar, signs) follow the transparency.
  local panel_bg = colors.popup
  local float_bg = colors.popup
  local surface_bg = colors.surface

  -- Islands: the panels (editor, project view) are solid, everything between
  -- them is the terminal's own background, which Ghostty draws frosted
  -- (background-opacity + blur; theme_sync tints it with the frame colour).
  -- So Normal has no background and editor windows get theirs from
  -- IslandsEditor through 'winhighlight' (config/options.lua).
  local highlights = {
    Normal = { fg = colors.fg, bg = 'NONE' },
    IslandsEditor = { fg = colors.fg, bg = transparent and 'NONE' or colors.bg },
    -- The sticky context is a float over the editor; it takes the editor colour, not glass.
    TreesitterContext = { bg = transparent and 'NONE' or colors.bg },
    TreesitterContextLineNumber = { fg = colors.line_number, bg = transparent and 'NONE' or colors.bg },
    NormalFloat = { bg = float_bg, fg = colors.fg },
    FloatBorder = { bg = float_bg, fg = colors.border },
    FloatTitle = { bg = float_bg, fg = colors.primary, bold = true },
    -- The winbar is the tab strip, part of the editor island.
    WinBar = { bg = transparent and 'NONE' or colors.bg, fg = colors.muted },
    WinBarNC = { bg = transparent and 'NONE' or colors.bg, fg = colors.line_number },
    -- Splits are a one-column gap of glass (fillchars vert/horiz are blank).
    WinSeparator = { fg = colors.subtle, bg = 'NONE' },
    StatusLine = { fg = colors.muted, bg = 'NONE' },
    StatusLineNC = { fg = colors.line_number, bg = 'NONE' },

    -- Project view (snacks explorer): a solid panel on the glass.
    IslandsFrame = { bg = 'NONE' },
    IslandsPanel = { fg = colors.fg, bg = transparent and 'NONE' or colors.panel },
    IslandsGap = { bg = 'NONE' },
    IslandsTitleBar = { fg = colors.fg, bg = 'NONE', bold = true },
    IslandsTitleBarMuted = { fg = colors.muted, bg = 'NONE' },
    -- File tabs (utils/tabs.lua): the current one is a pill.
    IslandsTab = { fg = colors.muted, bg = transparent and 'NONE' or colors.bg },
    IslandsTabActive = { fg = colors.fg, bg = colors.selection, bold = true },
    IslandsTabClose = { fg = colors.muted, bg = colors.selection },
    IslandsTabCap = { fg = colors.selection, bg = transparent and 'NONE' or colors.bg },
    -- Breadcrumbs in the statusline
    IslandsCrumb = { fg = colors.muted, bg = 'NONE' },
    IslandsCrumbFile = { fg = colors.fg, bg = 'NONE' },
    IslandsCrumbSep = { fg = colors.line_number, bg = 'NONE' },
    SnacksPickerChevron = { fg = colors.muted },
    TabLineFill = { bg = 'NONE' },
    IslandsTitle = { fg = colors.fg, bg = transparent and 'NONE' or colors.panel, bold = true },
    SnacksPickerTree = { fg = colors.surface },
    SnacksPickerPathHidden = { fg = colors.muted },
    SnacksPickerPathIgnored = { fg = colors.line_number },
    -- Inlay hints sit on a faint chip, like JetBrains parameter hints.
    LspInlayHint = { fg = colors.muted, bg = transparent and 'NONE' or colors.surface, italic = true },
    SnacksIndent = { fg = colors.subtle, nocombine = true },
    SnacksIndentScope = { fg = colors.line_number, nocombine = true },

    WhichKey = { fg = colors.primary, bg = float_bg },
    WhichKeyNormal = { fg = colors.fg, bg = float_bg },
    WhichKeyFloat = { bg = float_bg },
    WhichKeyBorder = { fg = colors.border, bg = float_bg },
    WhichKeyTitle = { fg = colors.primary, bg = float_bg, bold = true },
    WhichKeyGroup = { fg = colors.secondary, bold = true },
    WhichKeyDesc = { fg = colors.fg },
    WhichKeySeparator = { fg = colors.subtle },
    WhichKeyValue = { fg = colors.muted },
    WhichKeyIcon = { fg = colors.primary },

    SnacksPicker = { fg = colors.fg, bg = float_bg },
    SnacksPickerBox = { bg = panel_bg },
    SnacksPickerList = { fg = colors.fg, bg = panel_bg },
    SnacksPickerListCursorLine = { bg = colors.selection },
    SnacksPickerPreview = { fg = colors.fg, bg = panel_bg },
    SnacksPickerPreviewCursorLine = { bg = surface_bg },
    SnacksPickerInput = { fg = colors.fg, bg = panel_bg },
    SnacksPickerInputSearch = { fg = colors.warning, bg = panel_bg, bold = true },
    SnacksPickerPrompt = { fg = colors.primary, bg = panel_bg },
    SnacksPickerSpinner = { fg = colors.secondary, bg = panel_bg },
    SnacksPickerTotals = { fg = colors.muted, bg = panel_bg },
    -- Plain titles in the border, like JetBrains popups (base46 paints them as chips).
    SnacksTitle = { fg = colors.fg, bg = float_bg, bold = true },
    SnacksPickerTitle = { fg = colors.fg, bg = float_bg, bold = true },
    SnacksPickerInputTitle = { fg = colors.fg, bg = float_bg, bold = true },
    SnacksPickerListTitle = { fg = colors.fg, bg = float_bg, bold = true },
    SnacksPickerPreviewTitle = { fg = colors.muted, bg = float_bg },
    SnacksPickerBoxTitle = { fg = colors.fg, bg = float_bg, bold = true },
    SnacksPickerToggle = { fg = colors.secondary, bg = panel_bg },
    SnacksPickerMatch = { fg = colors.warning, bold = true },
    SnacksPickerSearch = { fg = colors.warning, bold = true },
    SnacksPickerDir = { fg = colors.muted },
    SnacksPickerDirectory = { fg = colors.fg },
    SnacksPickerFile = { fg = colors.fg },
    SnacksPickerDimmed = { fg = colors.muted },
    SnacksPickerDelim = { fg = colors.subtle },
    SnacksPickerComment = { fg = colors.muted, italic = true },
    SnacksPickerGitStatusAdded = { fg = colors.vcs_added },
    SnacksPickerGitStatusModified = { fg = colors.vcs_modified },
    SnacksPickerGitStatusDeleted = { fg = colors.error },
    SnacksPickerGitStatusRenamed = { fg = colors.vcs_modified },
    SnacksPickerGitStatusStaged = { fg = colors.info },
    SnacksPickerGitStatusUntracked = { fg = colors.vcs_untracked },
    SnacksPickerGitStatusIgnored = { fg = colors.muted },
    SnacksPickerGitStatusUnmerged = { fg = colors.error },

    DiagnosticSignError = { fg = colors.error, bg = transparent and 'NONE' or colors.bg },
    DiagnosticSignWarn = { fg = colors.warning, bg = transparent and 'NONE' or colors.bg },
    DiagnosticSignInfo = { fg = colors.info, bg = transparent and 'NONE' or colors.bg },
    DiagnosticSignHint = { fg = colors.secondary, bg = transparent and 'NONE' or colors.bg },
  }

  -- snacks.notifier draws toasts on the editor background; give them the float
  -- background so they match pickers, which-key and dropbar menus.
  for _, level in ipairs { 'Trace', 'Debug', 'Info', 'Warn', 'Error' } do
    highlights['SnacksNotifier' .. level] = { fg = colors.fg, bg = float_bg }
  end
  highlights.SnacksNotifierHistory = { fg = colors.fg, bg = float_bg }

  -- Project badges in the title bar (utils/titlebar.lua): a rounded square with a letter.
  for i, colour in ipairs { colors.primary, colors.success, colors.warning, colors.secondary, colors.info, colors.error } do
    highlights['IslandsBadge' .. i] = { fg = '#FFFFFF', bg = colour, bold = true }
    highlights['IslandsBadge' .. i .. 'Cap'] = { fg = colour, bg = 'NONE' }
  end

  for group, value in pairs(highlights) do
    set_hl(group, value)
  end
end

-- Stamp of what the compiled base46 cache was built for (theme, transparency,
-- integration list, and the edit time of our own theme file in lua/themes/).
-- Kept outside the cache directory because every file in there is sourced at startup.
local function theme_stamp()
  local base46 = require('nvconfig').base46
  local own_theme = vim.uv.fs_stat(vim.fn.stdpath 'config' .. '/lua/themes/' .. base46.theme .. '.lua')
  return table.concat({
    base46.theme,
    tostring(_G.config.theme.transparent_background),
    table.concat(base46.integrations, ','),
    own_theme and tostring(own_theme.mtime.sec) or '',
  }, '|')
end

local function stamp_path()
  return vim.fn.stdpath 'state' .. '/base46.stamp'
end

local function cache_is_fresh()
  if not vim.uv.fs_stat(vim.g.base46_cache .. 'defaults') then
    return false
  end

  local ok, lines = pcall(vim.fn.readfile, stamp_path())
  return ok and lines[1] == theme_stamp()
end

-- Cheap, idempotent: restyles the UI on top of whatever base46 highlights are loaded.
-- The transparent.nvim plugin is only loaded when transparency is actually wanted.
local function apply_theme_overrides()
  if _G.config.theme.transparent_background or vim.g.transparent_enabled then
    local ok, transparent = pcall(require, 'transparent')
    if ok then
      vim.g.transparent_enabled = _G.config.theme.transparent_background
      if _G.config.theme.transparent_background then
        transparent.clear()
        return
      end
    end
  end

  apply_ui_highlights()
end

-- Expensive: recompiles every base46 highlight file and reloads them. Only needed
-- when the theme/transparency changes or the cache is missing -- not on every start.
local function refresh_theme_ui()
  require('nvconfig').base46.transparency = _G.config.theme.transparent_background
  require('base46').load_all_highlights()
  pcall(vim.fn.writefile, { theme_stamp() }, stamp_path())
  apply_theme_overrides()
end

-- Cheap startup path: source the compiled cache. A file that fails to load is a
-- corrupt cache, so say so and rebuild it instead of starting half-themed.
local function load_theme_cache()
  for _, name in ipairs(vim.fn.readdir(vim.g.base46_cache)) do
    local ok, err = pcall(dofile, vim.g.base46_cache .. name)
    if not ok then
      vim.notify(('base46 cache file %q is corrupt, rebuilding it:\n%s'):format(name, err), vim.log.levels.ERROR)
      refresh_theme_ui()
      return
    end
  end
  apply_theme_overrides()
end

_G.apply_ui_highlights = apply_ui_highlights
_G.apply_theme_overrides = apply_theme_overrides
_G.refresh_theme_ui = refresh_theme_ui
_G.set_base46_theme = function(theme)
  apply_base46_theme(theme, { persist = true, notify = true })
end
_G.pick_base46_theme = function()
  local themes = base46_theme_names()
  local original = require('nvconfig').base46.theme
  local previewed = original
  local preview_timer = assert(vim.uv.new_timer())

  local function stop_preview_timer()
    if not preview_timer:is_closing() then
      preview_timer:stop()
    end
  end

  local function schedule_preview(theme)
    if not theme or theme == previewed then
      return
    end

    stop_preview_timer()
    preview_timer:start(
      120,
      0,
      vim.schedule_wrap(function()
        if theme ~= previewed then
          apply_base46_theme(theme, { persist = false, notify = false })
          previewed = theme
        end
      end)
    )
  end

  require('snacks').picker.select(themes, {
    prompt = 'Base46 Theme',
    format_item = function(item)
      return item
    end,
    snacks = {
      on_change = function(_, item)
        schedule_preview(item and item.item)
      end,
    },
  }, function(choice)
    stop_preview_timer()
    if not preview_timer:is_closing() then
      preview_timer:close()
    end

    if choice then
      apply_base46_theme(choice, { persist = true, notify = true })
    elseif previewed ~= original then
      apply_base46_theme(original, { persist = false, notify = false })
    end
  end)
end

return {
  {
    'xiyaowong/transparent.nvim',
    -- Only needed while transparency is on; apply_theme_overrides() requires it on demand.
    lazy = not _G.config.theme.transparent_background,
    priority = 900,
    config = function()
      require('transparent').setup {
        -- Floating windows are deliberately NOT listed: they must stay opaque.
        extra_groups = {
          'WinBar',
          'WinBarNC',
          'StatusLine',
          'StatusLineNC',
        },
        on_clear = function()
          local transparent = require 'transparent'
          transparent.clear_prefix 'lualine'
          if _G.apply_ui_highlights then
            vim.schedule(_G.apply_ui_highlights)
          end
        end,
      }
      vim.g.transparent_enabled = _G.config.theme.transparent_background
    end,
  },
  {
    'NvChad/base46',
    lazy = false,
    priority = 1000,
    build = function()
      refresh_theme_ui()
    end,
    config = function()
      vim.api.nvim_create_autocmd('User', {
        group = vim.api.nvim_create_augroup('DynamicBase46Ui', { clear = true }),
        pattern = 'NvThemeReload',
        callback = function()
          if not _G.config.theme.transparent_background then
            apply_ui_highlights()
          end
          require('config.theme_sync').request_sync()
        end,
      })

      if cache_is_fresh() then
        load_theme_cache()
      else
        refresh_theme_ui()
      end
      require('config.theme_sync').setup()
    end,
  },
}

-- vim: ts=2 sts=2 sw=2 et
