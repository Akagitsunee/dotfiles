-- ============================================================================
-- Islands Dark: JetBrains' default dark look since 2025.3, as a base46 theme
-- ============================================================================
-- Colours come from JetBrains' own sources (intellij-community,
-- platform/platform-resources/src/themes/islands): ManyIslandsDark.theme.json
-- for the UI and IslandSchemeDark.xml for the editor.
--
-- Surfaces, darkest first (checked against a running IntelliJ):
--   #191A1C  tool windows such as the project view
--   #1E1F22  editor
--   #26282C  main window behind the islands, status bar, caret row; with the
--            frosted frame this is Ghostty's background tint, not a cell colour
--   #2B2D30  popups and inline surfaces (code blocks, breadcrumb hover)
--   #393B40  borders, folded text, inlay hints
local M = {}

M.base_30 = {
  white = '#DFE1E5',
  darker_black = '#191A1C', -- tool windows (project view)
  black = '#1E1F22', -- editor background
  black2 = '#2B2D30',
  one_bg = '#26282C',
  one_bg2 = '#33353B',
  one_bg3 = '#393B40',
  grey = '#4B5059', -- line numbers
  grey_fg = '#6F737A',
  grey_fg2 = '#7A7E85', -- comments
  light_grey = '#868A91',
  red = '#F75464',
  baby_pink = '#FA6675',
  pink = '#C77DBB',
  line = '#26282C', -- splits: a gap in the main window colour, not a drawn line
  green = '#6AAB73',
  vibrant_green = '#73BD79',
  nord_blue = '#3871E1',
  blue = '#56A8F5',
  yellow = '#F2C55C',
  sun = '#D5B778',
  purple = '#C77DBB',
  dark_purple = '#967BEF',
  teal = '#2FBAA3',
  orange = '#CF8E6D',
  cyan = '#2AACB8',
  statusline_bg = '#26282C', -- main window colour: status bar and the gaps between islands
  lightbg = '#33353B',
  pmenu_bg = '#2A4371',
  folder_bg = '#9FA2A8',
  -- Not base46 keys: colorscheme.lua reads them for focused list rows, the
  -- accent (statusline mode, titles) and popups, which JetBrains draws lighter
  -- than the editor.
  selection = '#2A4371',
  popup = '#2B2D30',
  accent = '#548AF7',
}

M.base_16 = {
  base00 = '#1E1F22',
  base01 = '#26282C',
  base02 = '#2B2D30',
  base03 = '#4B5059',
  base04 = '#868A91',
  base05 = '#BCBEC4', -- text; JetBrains leaves types, parameters and punctuation in it
  base06 = '#CED0D6',
  base07 = '#DFE1E5',
  base08 = '#C77DBB', -- fields, properties, constants
  base09 = '#2AACB8', -- numbers
  base0A = '#BCBEC4', -- types
  base0B = '#6AAB73', -- strings
  base0C = '#2FBAA3', -- special
  base0D = '#56A8F5', -- functions and methods
  base0E = '#CF8E6D', -- keywords
  base0F = '#BCBEC4', -- delimiters
}

local text = '#BCBEC4'
local keyword = '#CF8E6D'
local field = '#C77DBB'

M.polish_hl = {
  defaults = {
    LineNr = { fg = '#4B5059' },
    CursorLineNr = { fg = '#A1A3AB' },
    CursorLine = { bg = '#26282E' },
    Visual = { bg = '#214283' },
    Search = { fg = 'NONE', bg = '#114957' },
    IncSearch = { fg = '#1E1F22', bg = '#BA9752' },
    CurSearch = { fg = '#1E1F22', bg = '#BA9752' },
    MatchParen = { bg = '#43454A', bold = true },
    Folded = { fg = '#868991', bg = '#393B40' },
    NonText = { fg = '#6F737A' },
    Whitespace = { fg = '#6F737A' },
    Directory = { fg = text },
    Title = { fg = '#DFE1E5', bold = true },
    Pmenu = { fg = text, bg = '#26282C' },
    PmenuSel = { fg = '#DFE1E5', bg = '#2A4371' },
    PmenuSbar = { bg = '#26282C' },
    PmenuThumb = { bg = '#4C4F56' },
    -- JetBrains VCS colours (file status in trees, change bars in the gutter)
    Added = { fg = '#73BD79' },
    Changed = { fg = '#70AEFF' },
    Removed = { fg = '#6F737A' },
    DiffAdd = { bg = '#294436' },
    DiffChange = { bg = '#25324D' },
    DiffDelete = { bg = '#484A4A' },
    DiffText = { bg = '#2E436E' },
  },
  syntax = {
    Boolean = { fg = keyword },
    Include = { fg = keyword }, -- import, export, from
    Constant = { fg = field },
    Identifier = { fg = text },
    Repeat = { fg = keyword },
    StorageClass = { fg = keyword },
    Statement = { fg = keyword },
    PreProc = { fg = keyword },
    Tag = { fg = '#D5B778' },
    Label = { fg = '#32B8AF' },
    Special = { fg = keyword },
    SpecialChar = { fg = keyword },
  },
  treesitter = {
    ['@variable'] = { fg = text },
    ['@variable.parameter'] = { fg = text },
    ['@variable.builtin'] = { fg = keyword }, -- this, self
    ['@variable.member'] = { fg = field },
    ['@variable.member.key'] = { fg = field },
    ['@property'] = { fg = field },
    ['@module'] = { fg = text },
    ['@constant'] = { fg = field, italic = true },
    ['@constant.builtin'] = { fg = keyword }, -- nil, null, undefined
    ['@constant.macro'] = { fg = field },
    ['@boolean'] = { fg = keyword },
    ['@string.escape'] = { fg = keyword },
    ['@string.regexp'] = { fg = '#42C3D4' },
    ['@string.special.url'] = { fg = '#548AF7', underline = true },
    ['@character'] = { fg = '#6AAB73' },
    ['@keyword.repeat'] = { fg = keyword },
    ['@keyword.storage'] = { fg = keyword },
    ['@keyword.exception'] = { fg = keyword },
    ['@keyword.directive'] = { fg = keyword },
    ['@type'] = { fg = text },
    ['@type.builtin'] = { fg = keyword }, -- string, number, int: keywords in JetBrains
    ['@type.definition'] = { fg = text },
    ['@constructor'] = { fg = text },
    ['@attribute'] = { fg = '#B3AE60' }, -- decorators and annotations
    ['@function.macro'] = { fg = '#56A8F5' },
    ['@label'] = { fg = '#32B8AF' },
    ['@tag'] = { fg = '#D5B778' },
    ['@tag.builtin'] = { fg = '#D5B778' },
    ['@tag.delimiter'] = { fg = '#D5B778' },
    ['@tag.attribute'] = { fg = text },
    ['@punctuation.special'] = { fg = keyword }, -- ${ } in template strings
    ['@comment.documentation'] = { fg = '#5F826B', italic = true },
    ['@markup.heading'] = { fg = keyword, bold = true },
    ['@markup.raw'] = { fg = text },
    ['@markup.link.label'] = { fg = '#56A8F5' },
    ['@markup.link.url'] = { fg = '#548AF7', underline = true },
    ['@markup.list'] = { fg = '#7A7E85' },
  },
  semantic_tokens = {
    ['@lsp.type.parameter'] = { fg = text },
    ['@lsp.type.variable'] = { fg = text },
    ['@lsp.type.property'] = { fg = field },
    ['@lsp.type.enumMember'] = { fg = field, italic = true },
    ['@lsp.type.class'] = { fg = text },
    ['@lsp.type.interface'] = { fg = text },
    ['@lsp.type.type'] = { fg = text },
    ['@lsp.type.typeParameter'] = { fg = '#16BAAC' },
    ['@lsp.type.namespace'] = { fg = text },
    ['@lsp.type.decorator'] = { fg = '#B3AE60' },
    ['@lsp.type.boolean'] = { fg = keyword },
    ['@lsp.type.selfKeyword'] = { fg = keyword },
    ['@lsp.typemod.variable.static'] = { fg = field, italic = true },
    ['@lsp.typemod.variable.defaultLibrary'] = { fg = field, italic = true }, -- console, vim
  },
}

M.type = 'dark'

M = require('base46').override_theme(M, 'islands_dark')

return M

-- vim: ts=2 sts=2 sw=2 et
