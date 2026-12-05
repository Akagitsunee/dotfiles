-- ============================================================================
-- Navigation: Snacks picker + explorer, flash
-- ============================================================================
-- Pickers and the explorer open at the project root: the git root of the
-- current file, else the cwd. The cwd itself never changes behind your back.

local function project_root()
  return Snacks.git.get_root() or vim.uv.cwd()
end

local function pick(source, in_project)
  return function()
    Snacks.picker[source](in_project and { cwd = project_root() } or nil)
  end
end

return {
  {
    'folke/snacks.nvim',
    ---@type snacks.Config
    opts = {
      -- JetBrains-style project view; also opens for `nvim .` and directories.
      explorer = { enabled = true, replace_netrw = true },
      picker = {
        enabled = true, -- also takes over vim.ui.select (code actions, ...)
        -- Popups float over the editor without dimming it, as in JetBrains.
        layout = { layout = { backdrop = false } },
        -- Indentation without guide lines and outline folders, as in the JetBrains project view.
        icons = {
          tree = { vertical = '  ', middle = '  ', last = '  ' },
          files = { dir = '󰉖 ', dir_open = '󰷏 ' },
        },
        layouts = {
          -- JetBrains Islands project view: a darker panel set off from the window
          -- by background alone, with no drawn border. Its "border" is blank cells:
          -- a gap column on the left (frame colour) and a header row on top
          -- (panel colour) that carries the title. The search row only shows
          -- while focused (/ opens it, like speed search).
          islands_sidebar = {
            preview = 'main',
            layout = {
              backdrop = false,
              width = 34,
              min_width = 34,
              height = 0,
              position = 'left',
              border = 'none',
              box = 'vertical',
              wo = { winhighlight = 'Normal:IslandsFrame,NormalFloat:IslandsFrame' },
              {
                box = 'vertical',
                border = { { ' ', 'IslandsGap' }, { ' ', 'IslandsPanel' }, '', '', '', '', '', { ' ', 'IslandsGap' } },
                title = '{title}',
                title_pos = 'left',
                wo = { winhighlight = 'NormalFloat:IslandsPanel,FloatTitle:IslandsTitle' },
                { win = 'input', height = 1, border = 'bottom' },
                { win = 'list', border = 'none' },
              },
              { win = 'preview', title = '{preview}', height = 0.4, border = 'rounded' },
            },
          },
        },
        -- fd/rg already skip .gitignore'd files; dotfiles stay visible like in JetBrains.
        sources = {
          files = { hidden = true },
          grep = { hidden = true },
          explorer = {
            hidden = true,
            title = 'Project',
            -- A › / ⌄ chevron before folders; files get the same space, so all
            -- icons line up, like the JetBrains project view.
            format = function(item, picker)
              local ret = Snacks.picker.format.file(item, picker)
              local chevron = item.dir and { item.open and ' ' or ' ', 'SnacksPickerChevron' } or { '  ' }
              local after_tree = 1
              for i, chunk in ipairs(ret) do
                if chunk[2] == 'SnacksPickerTree' then
                  after_tree = i + 1
                end
              end
              table.insert(ret, after_tree, chevron)
              return ret
            end,
            layout = { preset = 'islands_sidebar', preview = false, auto_hide = { 'input' } },
            -- snacks ignores win.list.wo.winhighlight and restores the list window's
            -- options from the layout's saved copy on every update, so recolour
            -- that copy and the live window once the explorer is shown.
            on_show = function(picker)
              local saved = picker.layout.win_opts and picker.layout.win_opts.list
              for _, opts in ipairs { picker.list.win.opts, saved } do
                opts.wo.winhighlight = opts.wo.winhighlight:gsub('NormalFloat:SnacksPickerList', 'NormalFloat:IslandsPanel')
              end
              if picker.list.win:valid() then
                local win = picker.list.win.win
                vim.wo[win].winhighlight = vim.wo[win].winhighlight:gsub('NormalFloat:SnacksPickerList', 'NormalFloat:IslandsPanel')
              end
            end,
            win = {
              input = {
                wo = { winhighlight = 'Normal:IslandsPanel,NormalFloat:IslandsPanel,FloatBorder:IslandsPanel' },
              },
              list = {
                keys = {
                  -- Leave <C-j>/<C-k> to vim-tmux-navigator.
                  ['<c-j>'] = false,
                  ['<c-k>'] = false,
                },
              },
            },
          },
        },
        exclude = { '.DS_Store' },
      },
    },
    keys = {
      {
        '<leader>e',
        function()
          Snacks.explorer { cwd = project_root() }
        end,
        desc = 'Explorer (project)',
      },
      -- JetBrains "Search Everywhere": open buffers, recent and project files.
      { '<leader><space>', pick('smart', true), desc = 'Search everywhere' },
      { '<leader>/', pick('grep', true), desc = 'Grep in project' },

      -- Find
      { '<leader>ff', pick('files', true), desc = 'Files' },
      { '<leader>fg', pick('grep', true), desc = 'Grep' },
      { '<leader>fw', pick('grep_word', true), mode = { 'n', 'x' }, desc = 'Word or selection' },
      { '<leader>fb', pick 'buffers', desc = 'Buffers' },
      { '<leader>fr', pick 'recent', desc = 'Recent files' },
      { '<leader>fs', pick 'lsp_symbols', desc = 'Symbols (file)' },
      { '<leader>fS', pick 'lsp_workspace_symbols', desc = 'Symbols (project)' },
      { '<leader>fu', pick 'undo', desc = 'Local history (undo tree)' },
      { '<leader>fc', pick 'commands', desc = 'Commands' },
      { '<leader>fk', pick 'keymaps', desc = 'Keymaps' },
      { '<leader>fh', pick 'help', desc = 'Help pages' },
      { '<leader>fR', pick 'resume', desc = 'Resume last picker' },

      -- Search
      { '<leader>ss', pick 'lines', desc = 'Lines in buffer' },
    },
  },

  -- ⚡ Flash - Enhanced Navigation
  {
    'folke/flash.nvim',
    event = 'VeryLazy',
    opts = {
      -- Use global design system
      modes = {
        search = {
          enabled = true,
        },
        char = {
          enabled = true,
          -- Jump to unique chars automatically
          autohide = false,
          jump_labels = true,
          multi_line = true,
        },
      },
      -- Consistent with global theme
      prompt = {
        enabled = true,
        prefix = { { '⚡', 'FlashPromptIcon' } },
      },
    },
    specs = {
      {
        'folke/snacks.nvim',
        opts = {
          picker = {
            win = {
              input = {
                keys = {
                  ['<a-s>'] = { 'flash', mode = { 'n', 'i' } },
                  ['s'] = { 'flash' },
                },
              },
            },
            actions = {
              flash = function(picker)
                require('flash').jump {
                  pattern = '^',
                  label = { after = { 0, 0 } },
                  search = {
                    mode = 'search',
                    exclude = {
                      function(win)
                        return vim.bo[vim.api.nvim_win_get_buf(win)].filetype ~= 'snacks_picker_list'
                      end,
                    },
                  },
                  action = function(match)
                    local idx = picker.list:row2idx(match.pos[1])
                    picker.list:_move(idx, true, true)
                  end,
                }
              end,
            },
          },
        },
      },
    },
    keys = {
      {
        's',
        function()
          require('flash').jump()
        end,
        mode = { 'n', 'x', 'o' },
        desc = 'Flash jump',
      },
      {
        'S',
        function()
          require('flash').treesitter()
        end,
        mode = { 'n', 'x', 'o' },
        desc = 'Flash select syntax node',
      },
      {
        'r',
        function()
          require('flash').remote()
        end,
        mode = 'o',
        desc = 'Remote flash',
      },
      {
        'R',
        function()
          require('flash').treesitter_search()
        end,
        mode = { 'o', 'x' },
        desc = 'Flash syntax search',
      },
      {
        '<c-s>',
        function()
          require('flash').toggle()
        end,
        mode = 'c',
        desc = 'Toggle flash in / search',
      },
    },
  },
}

-- vim: ts=2 sts=2 sw=2 et
