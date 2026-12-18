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
      explorer = { enabled = true, replace_netrw = true },
      picker = {
        enabled = true,
        layout = { layout = { backdrop = false } },
        icons = {
          tree = { vertical = '  ', middle = '  ', last = '  ' },
          files = { dir = '󰉖 ', dir_open = '󰷏 ' },
        },
        layouts = {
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
        sources = {
          files = { hidden = true },
          grep = { hidden = true },
          explorer = {
            hidden = true,
            title = 'Project',
            -- 📁 Compact folders: folders that only hold one other folder share a row
            -- (src/main/java), like JetBrains' "Compact Middle Packages".
            finder = function(opts, ctx)
              return require('utils.explorer_compact').finder(opts, ctx)
            end,
            actions = {
              -- `h`: close the folder, or the row above when it is already closed
              explorer_close = function(picker, item)
                require('utils.explorer_compact').close(picker, item)
              end,
            },
            format = function(item, picker)
              local ret = Snacks.picker.format.file(item, picker)
              local chevron = item.dir and { item.open and ' ' or ' ', 'SnacksPickerChevron' } or { '  ' }
              local after_tree = 1
              for i, chunk in ipairs(ret) do
                if chunk[2] == 'SnacksPickerTree' then
                  after_tree = i + 1
                end
                -- Show the whole chain on a compact row, not just its deepest folder.
                if chunk.field == 'file' and item.compact_name then
                  chunk[1] = item.compact_name
                end
                -- Overlaid icons stick to the window edge when the list scrolls sideways.
                chunk.virtual = nil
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
              require('utils.explorer_scroll').attach(picker.list)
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
      { '<leader><space>', pick('smart', true), desc = 'Search everywhere' },
      { '<leader>/', pick('grep', true), desc = 'Grep in project' },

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

      { '<leader>ss', pick 'lines', desc = 'Lines in buffer' },
    },
  },

  -- ⚡ Flash - Enhanced Navigation
  {
    'folke/flash.nvim',
    event = 'VeryLazy',
    opts = {
      -- Per-mode settings: / search and the f/t/F/T char jumps
      modes = {
        search = {
          -- Off: its jump labels take letters away from the search. Typing /za with no visible
          -- "za" read the a as a label, jumped there and ended the search.
          -- <c-s> while searching switches the labels on and off.
          enabled = false,
        },
        char = {
          enabled = true,
          -- Hide the char-jump UI after a jump when no jump labels are used
          autohide = false,
          jump_labels = true,
          multi_line = true,
          -- Labels wait for another key, so after an operator dfx would change nothing until then.
          config = function(opts)
            local operator_pending = vim.fn.mode(true):find 'no' ~= nil
            opts.autohide = opts.autohide or (operator_pending and vim.v.operator == 'y')
            opts.jump_labels = opts.jump_labels and not operator_pending and vim.v.count == 0 and vim.fn.reg_executing() == '' and vim.fn.reg_recording() == ''
          end,
        },
      },
      -- Prompt line shown while typing a flash jump, with the ⚡ icon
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
