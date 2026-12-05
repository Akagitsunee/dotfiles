-- ============================================================================
-- Bars: lualine statusline with breadcrumbs (dropbar's symbol sources)
-- ============================================================================
return {
  {
    'nvim-lualine/lualine.nvim',
    event = 'VeryLazy',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      local lualine = require 'lualine'

      local function wide(min_width)
        return function()
          return vim.o.columns > min_width
        end
      end

      local function shorten_path(path, target_width)
        if path == '' then
          return '[No Name]'
        end

        local parts = vim.split(path, '/', { plain = true })
        if #parts == 1 then
          return path
        end

        while vim.fn.strdisplaywidth(table.concat(parts, '/')) > target_width and #parts > 2 do
          for i = 1, #parts - 1 do
            if #parts[i] > 1 and parts[i] ~= '…' then
              parts[i] = parts[i]:sub(1, 1)
            end
            if vim.fn.strdisplaywidth(table.concat(parts, '/')) <= target_width then
              break
            end
          end

          if vim.fn.strdisplaywidth(table.concat(parts, '/')) > target_width then
            table.remove(parts, 1)
            table.insert(parts, 1, '…')
          end
        end

        return table.concat(parts, '/')
      end

      -- JetBrains-style breadcrumbs: project › folders › file › symbol › symbol.
      -- Symbols come from dropbar's sources (LSP, else treesitter, markdown
      -- headings for markdown); the path drops leading folders when it is long.
      local function breadcrumbs()
        local win = vim.api.nvim_get_current_win()
        local buf = vim.api.nvim_win_get_buf(win)
        local path = vim.api.nvim_buf_get_name(buf)
        if vim.bo[buf].buftype ~= '' or path == '' then
          return ''
        end
        local root = vim.fs.root(buf, '.git') or vim.uv.cwd() or ''
        local rel = vim.fs.relpath(root, path) or vim.fn.fnamemodify(path, ':~:.')
        local crumbs = vim.split(rel, '/', { plain = true })
        table.insert(crumbs, 1, vim.fs.basename(root))
        while #crumbs > 3 and vim.fn.strdisplaywidth(table.concat(crumbs, ' › ')) > vim.o.columns * 0.35 do
          table.remove(crumbs, 2)
          crumbs[2] = crumbs[2] == '…' and crumbs[2] or '…'
        end

        local esc = function(s)
          return (s:gsub('%%', '%%%%'))
        end
        local sep = '%#IslandsCrumbSep# › '
        local parts = {}
        for i, crumb in ipairs(crumbs) do
          parts[#parts + 1] = (i == #crumbs and '%#IslandsCrumbFile#' or '%#IslandsCrumb#') .. esc(crumb)
        end

        local ok, sources = pcall(require, 'dropbar.sources')
        if ok then
          local cursor = vim.api.nvim_win_get_cursor(win)
          local names = vim.bo[buf].filetype == 'markdown' and { 'markdown' } or { 'lsp', 'treesitter' }
          for _, name in ipairs(names) do
            local got, symbols = pcall(sources[name].get_symbols, buf, win, cursor)
            if got and #symbols > 0 then
              for _, symbol in ipairs(vim.list_slice(symbols, math.max(1, #symbols - 2))) do
                -- Treesitter names can be whole lines ("while vim.fn.strdisplaywidth(...)").
                local name = vim.fn.strcharlen(symbol.name) > 24 and (vim.fn.strcharpart(symbol.name, 0, 23) .. '…') or symbol.name
                parts[#parts + 1] = '%#' .. (symbol.icon_hl or 'IslandsCrumb') .. '#' .. esc(symbol.icon or '') .. '%#IslandsCrumb#' .. esc(name)
              end
              break
            end
          end
        end
        return table.concat(parts, sep)
      end

      local function pretty_filename()
        local path = vim.fn.expand '%:~:.'
        local target_width = math.max(36, math.floor(vim.o.columns * 0.32))
        local modified = vim.bo.modified and (' ' .. _G.config.icons.ui.modified) or ''
        return shorten_path(path, target_width) .. modified
      end

      local function setup_lualine()
        if vim.v.exiting ~= vim.NIL and vim.v.exiting ~= '' then
          return
        end

        local colors = (_G.get_ui_colors and _G.get_ui_colors()) or _G.config.colors
        local transparent = _G.config.theme.transparent_background
        local section_bg = transparent and 'NONE' or colors.surface
        local accent = function(color)
          if transparent then
            return { fg = color, bg = 'NONE', gui = 'bold' }
          end
          return { fg = colors.bg, bg = color, gui = 'bold' }
        end
        local theme = {
          normal = {
            a = accent(colors.primary),
            b = { fg = colors.fg, bg = section_bg },
            c = { fg = colors.muted, bg = 'NONE' },
          },
          insert = {
            a = accent(colors.success),
          },
          visual = {
            a = accent(colors.secondary),
          },
          replace = {
            a = accent(colors.error),
          },
          command = {
            a = accent(colors.warning),
          },
          inactive = {
            a = { fg = colors.line_number, bg = 'NONE' },
            b = { fg = colors.line_number, bg = 'NONE' },
            c = { fg = colors.line_number, bg = 'NONE' },
          },
        }

        lualine.setup {
          options = {
            theme = theme,
            globalstatus = true,
            component_separators = { left = '', right = '' },
            section_separators = transparent and { left = '', right = '' } or { left = '', right = '' },
            disabled_filetypes = { statusline = { 'snacks_dashboard' } },
            always_divide_middle = true,
            -- Redraw on these events (plus a 1 s timer for git/diagnostics), not on
            -- every cursor move: per-move refreshes caused the j/k stutter.
            refresh = {
              events = {
                'WinEnter',
                'BufEnter',
                'BufWritePost',
                'BufModifiedSet',
                'FileChangedShellPost',
                'VimResized',
                'Filetype',
                'ModeChanged',
                'RecordingEnter',
                'RecordingLeave',
                'CursorHold', -- breadcrumbs follow the cursor once it rests
                'LspAttach',
              },
            },
          },
          sections = {
            lualine_a = {
              {
                'mode',
                icon = _G.config.icons.ui.neovim,
                color = accent(colors.primary),
                separator = transparent and nil or { left = '', right = '' },
                padding = { left = 1, right = 1 },
              },
            },
            lualine_b = {
              {
                'diff',
                cond = wide(120),
                symbols = {
                  added = _G.config.icons.git.added,
                  modified = _G.config.icons.git.modified,
                  removed = _G.config.icons.git.removed,
                },
              },
            },
            lualine_c = {
              { breadcrumbs, padding = { left = 1, right = 1 } },
              {
                'diagnostics',
                sources = { 'nvim_diagnostic' },
                symbols = {
                  error = _G.config.icons.diagnostics.error,
                  warn = _G.config.icons.diagnostics.warn,
                  info = _G.config.icons.diagnostics.info,
                  hint = _G.config.icons.diagnostics.hint,
                },
              },
            },
            lualine_x = {
              -- cmdheight=0 hides Neovim's own macro and pending-key indicators.
              {
                function()
                  local reg = vim.fn.reg_recording()
                  return reg ~= '' and ('REC @' .. reg) or ''
                end,
                color = { fg = colors.error },
              },
              { '%S', color = { fg = colors.muted } },
            },
            lualine_y = {
              {
                'filetype',
                fmt = string.upper,
                color = { fg = colors.muted },
              },
            },
            lualine_z = {
              {
                '%l:%c', -- drawn by Neovim itself, so it stays current between refreshes
                color = accent(colors.primary),
                separator = transparent and nil or { left = '', right = '' },
                padding = { left = 1, right = 1 },
              },
            },
          },
          inactive_sections = {
            lualine_a = {},
            lualine_b = {},
            lualine_c = { { pretty_filename, color = { fg = colors.line_number } } },
            lualine_x = { '%l:%c' },
            lualine_y = {},
            lualine_z = {},
          },
          tabline = {},
          extensions = { 'lazy', 'mason', 'quickfix' },
        }
      end

      -- A theme change fires ColorScheme, NvThemeReload and TransparentClear back to
      -- back; coalesce them so the (expensive) setup() runs once.
      local rebuild_pending = false
      local function schedule_setup()
        if rebuild_pending then
          return
        end
        rebuild_pending = true
        vim.schedule(function()
          rebuild_pending = false
          setup_lualine()
        end)
      end

      setup_lualine()
      vim.api.nvim_create_autocmd('ColorScheme', {
        group = vim.api.nvim_create_augroup('DynamicLualineTheme', { clear = true }),
        pattern = '*',
        callback = schedule_setup,
      })
      vim.api.nvim_create_autocmd('User', {
        group = 'DynamicLualineTheme',
        pattern = { 'NvThemeReload', 'TransparentClear' },
        callback = schedule_setup,
      })
    end,
  },

  -- Symbol sources for the breadcrumbs above (LSP document symbols, else
  -- treesitter, markdown headings). Its own winbar is off: the editor's winbar
  -- holds the file tabs (utils/tabs.lua).
  {
    'Bekaboo/dropbar.nvim',
    lazy = false, -- dropbar defers its own setup (plugin/dropbar.lua)
    opts = { bar = { enable = false } },
  },
}

-- vim: ts=2 sts=2 sw=2 et
