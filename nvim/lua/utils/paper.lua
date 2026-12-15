local M = {}

local ns = vim.api.nvim_create_namespace 'paper'
local page = '#FFFFFF'
local ink = '#222222'
local quiet = '#ABABAB'
local faint = '#D6D6D6'
local link = '#2F6FB5'

---Prose groups styled after a plain light Markdown preview; everything else is the dark theme remapped.
local style = {
  Normal = { fg = ink, bg = page },
  NormalNC = { fg = ink, bg = page },
  EndOfBuffer = { fg = page },
  NonText = { fg = faint },
  Whitespace = { fg = faint },
  Conceal = { fg = quiet },
  CursorLine = { bg = '#F5F5F5' },
  Visual = { bg = '#DCE6F2' },
  ['@markup.heading'] = { fg = ink, bold = true },
  ['@markup.strong'] = { fg = ink, bold = true },
  ['@markup.italic'] = { fg = ink, italic = true },
  ['@markup.raw'] = { fg = ink },
  ['@markup.list'] = { fg = quiet },
  ['@markup.list.checked'] = { fg = quiet },
  ['@markup.list.unchecked'] = { fg = quiet },
  ['@markup.quote'] = { fg = '#5C5C5C' },
  ['@markup.link'] = { fg = link },
  ['@markup.link.label'] = { fg = link },
  ['@markup.link.url'] = { fg = link, underline = true },
  ['@punctuation.special'] = { fg = quiet },
  ['@label'] = { fg = '#8A8A8A' },
  RenderMarkdownBullet = { fg = quiet },
  ColorColumn = { bg = '#F4F4F4' },
  RenderMarkdownDash = { fg = faint },
  RenderMarkdownQuote = { fg = faint },
  RenderMarkdownLink = { fg = link },
  RenderMarkdownTableHead = { fg = faint },
  RenderMarkdownTableRow = { fg = faint },
  DiagnosticOk = { fg = '#1A7F37' },
  DiagnosticInfo = { fg = '#0969DA' },
  DiagnosticHint = { fg = '#8250DF' },
  DiagnosticWarn = { fg = '#9A6700' },
  DiagnosticError = { fg = '#CF222E' },
}
for level = 1, 6 do
  style['@markup.heading.' .. level .. '.markdown'] = { fg = ink, bold = true }
  style['RenderMarkdownH' .. level] = { fg = quiet }
  style['RenderMarkdownH' .. level .. 'Bg'] = { bg = page }
end
local cursor_shapes = 'n-v-c-sm:block-PaperCursor,i-ci-ve:ver25-PaperCursor,r-cr-o:hor20-PaperCursor'

local function clamp(x, lo, hi)
  return math.max(lo, math.min(hi, x))
end

local function to_hsl(rgb)
  local r, g, b = bit.rshift(rgb, 16) / 255, bit.band(bit.rshift(rgb, 8), 255) / 255, bit.band(rgb, 255) / 255
  local max, min = math.max(r, g, b), math.min(r, g, b)
  local l = (max + min) / 2
  if max == min then
    return 0, 0, l
  end
  local d = max - min
  local s = l > 0.5 and d / (2 - max - min) or d / (max + min)
  local h = max == r and (g - b) / d + (g < b and 6 or 0) or max == g and (b - r) / d + 2 or (r - g) / d + 4
  return h / 6, s, l
end

local function to_hex(h, s, l)
  local function channel(t)
    local q = l < 0.5 and l * (1 + s) or l + s - l * s
    local p = 2 * l - q
    t = t % 1
    local v = t < 1 / 6 and p + (q - p) * 6 * t or t < 1 / 2 and q or t < 2 / 3 and p + (q - p) * (2 / 3 - t) * 6 or p
    return math.floor(v * 255 + 0.5)
  end
  return ('#%02X%02X%02X'):format(channel(h + 1 / 3), channel(h), channel(h - 1 / 3))
end

local page_h, page_s, page_l = to_hsl(tonumber(page:sub(2), 16))

local function warm_if_grey(h, s)
  if s < 0.12 then
    return page_h, page_s
  end
  return h, s
end

---@param dark_page_l number lightness of the dark theme's Normal background
local function surface(rgb, dark_page_l)
  local h, s, l = to_hsl(rgb)
  h, s = warm_if_grey(h, s)
  if l > 0.5 then
    return to_hex(h, s, 0.8)
  end
  return to_hex(h, s, clamp(page_l - (l - dark_page_l) * 0.8, 0.6, 0.98))
end

local function text(rgb, dark_page_l)
  local h, s, l = to_hsl(rgb)
  if l < 0.3 then
    return surface(rgb, dark_page_l)
  end
  h, s = warm_if_grey(h, s * 0.6)
  return to_hex(h, s, clamp(1 - l, 0.12, 0.42))
end

local translated = {} ---@type table<string, true>

---The definition the paper window ends up using: its own namespace first, then global, following links.
local function resolve(name)
  for _ = 1, 20 do
    local hl = vim.api.nvim_get_hl(ns, { name = name })
    if vim.tbl_isempty(hl) then
      hl = vim.api.nvim_get_hl(0, { name = name })
    end
    if not hl.link then
      return hl
    end
    name = hl.link
  end
  return {}
end

---render-markdown's combined groups copy colours from other groups, so recompute them from the paper ones.
local function combined(name)
  local source = name:match '^RenderMarkdown_(.+)_bg_as_fg$'
  if source then
    return { fg = resolve(source).bg }
  end
  local fg, bg = name:match '^RenderMarkdown_([^_]+)_([^_]+)$'
  if fg then
    return { fg = resolve(fg).fg, bg = resolve(bg).bg }
  end
end

---@param name string
---@param hl vim.api.keyset.get_hl_info
local function translate(name, hl, dark_page_l)
  translated[name] = true
  if hl.link then
    return
  end
  local combo = combined(name)
  if combo then
    vim.api.nvim_set_hl(ns, name, combo)
    return
  end
  local def = vim.deepcopy(hl)
  def.fg = hl.fg and text(hl.fg, dark_page_l)
  def.bg = hl.bg and surface(hl.bg, dark_page_l)
  def.sp = hl.sp and text(hl.sp, dark_page_l)
  pcall(vim.api.nvim_set_hl, ns, name, def)
end

local function dark_page_lightness()
  local normal = vim.api.nvim_get_hl(0, { name = 'Normal', link = false })
  return normal.bg and select(3, to_hsl(normal.bg)) or 0.12
end

local function build()
  translated = {}
  local dark_page_l = dark_page_lightness()
  local groups = vim.api.nvim_get_hl(0, {})
  for name, hl in pairs(groups) do
    if not name:match '^RenderMarkdown_' then
      translate(name, hl, dark_page_l)
    end
  end
  for name, def in pairs(style) do
    vim.api.nvim_set_hl(ns, name, def)
  end
  for name, hl in pairs(groups) do
    if name:match '^RenderMarkdown_' then
      translate(name, hl, dark_page_l)
    end
  end
  vim.api.nvim_set_hl(0, 'PaperCursor', { fg = page, bg = ink })
end

---render-markdown creates combined groups while it draws; translate the new ones.
function M.sync(win)
  if not M.is_on(win) then
    return
  end
  local dark_page_l
  for name, hl in pairs(vim.api.nvim_get_hl(0, {})) do
    if not translated[name] then
      dark_page_l = dark_page_l or dark_page_lightness()
      translate(name, hl, dark_page_l)
    end
  end
end

function M.is_on(win)
  return vim.api.nvim_get_hl_ns { winid = win == 0 and vim.api.nvim_get_current_win() or win } == ns
end

local default_guicursor = vim.o.guicursor

local function update_cursor()
  vim.o.guicursor = M.is_on(0) and cursor_shapes or default_guicursor
end

---Turns the light page on or off for the current buffer in the current window.
function M.set(on)
  if on then
    build()
  end
  vim.b.paper = on
  vim.api.nvim_win_set_hl_ns(0, on and ns or 0)
  update_cursor()
end

local group = vim.api.nvim_create_augroup('Paper', { clear = true })
vim.api.nvim_create_autocmd('BufWinEnter', {
  group = group,
  desc = 'Keep the light page on the buffer that asked for it',
  callback = function()
    local want = vim.b.paper == true
    if want ~= M.is_on(0) then
      M.set(want)
    end
  end,
})
vim.api.nvim_create_autocmd('ColorScheme', {
  group = group,
  desc = 'Rebuild the light page from the new theme',
  callback = function()
    if next(translated) then
      build()
    end
  end,
})
vim.api.nvim_create_autocmd('WinEnter', {
  group = group,
  desc = 'Dark cursor on the light page',
  callback = update_cursor,
})

return M
