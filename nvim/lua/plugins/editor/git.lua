-- ============================================================================
-- Git: gitsigns in the gutter, diffview for merges/history, lazygit
-- ============================================================================

-- Runs fn with the current file's repository root (like the other pickers, not
-- the cwd). Outside a repository the git keys say so instead of an error toast.
---@param fn fun(root: string)
local function in_repo(fn)
  return function()
    local root = Snacks.git.get_root()
    if root then
      fn(root)
    else
      vim.notify('Not in a git repository', vim.log.levels.INFO, { title = 'Git' })
    end
  end
end

return {
  -- --------------------------------------------------------------------------
  -- gitsigns: hunk signs, staging and blame (keys only in git-tracked buffers)
  -- --------------------------------------------------------------------------
  {
    'lewis6991/gitsigns.nvim',
    event = { 'BufNewFile', 'BufReadPre' },
    -- on_attach maps the hunk keys per buffer; elsewhere they would fall through
    -- to Vim (<Space> then gs sleeps, gr replaces a character), so say why instead.
    init = function()
      local note = in_repo(function()
        vim.notify('Git signs are off for this buffer', vim.log.levels.INFO, { title = 'Git' })
      end)
      for _, lhs in ipairs { 'gs', 'gr', 'gS', 'gR', 'gp', 'gb', 'gB', 'gw' } do
        vim.keymap.set({ 'n', 'x' }, '<leader>' .. lhs, note, { desc = 'Git hunk key (not a git buffer)' })
      end
    end,
    opts = {
      signs = {
        add = { text = _G.config.icons.git.added },
        change = { text = _G.config.icons.git.modified },
        delete = { text = '󰍵' },
        topdelete = { text = '‾' },
        changedelete = { text = '󱕖' },
        untracked = { text = _G.config.icons.git.untracked },
      },
      signs_staged = {
        add = { text = _G.config.icons.git.staged },
        change = { text = _G.config.icons.git.staged },
        delete = { text = '󰍵' },
        topdelete = { text = '‾' },
        changedelete = { text = '󱕖' },
      },
      attach_to_untracked = true,
      current_line_blame_opts = { delay = 300 },
      current_line_blame_formatter = '<author>, <author_time:%Y-%m-%d> - <summary>',
      update_debounce = 100,
      max_file_length = 40000,
      preview_config = { border = _G.config.ui.border },
      on_attach = function(buf)
        local gs = require 'gitsigns'
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = buf, silent = true, desc = desc })
        end
        local function selection()
          return { vim.fn.line '.', vim.fn.line 'v' }
        end

        -- ]c / [c keep their diff-mode meaning inside :diffthis and diffview.
        map('n', ']c', function()
          if vim.wo.diff then
            vim.cmd.normal { ']c', bang = true }
          else
            gs.nav_hunk 'next'
          end
        end, 'Next git hunk')
        map('n', '[c', function()
          if vim.wo.diff then
            vim.cmd.normal { '[c', bang = true }
          else
            gs.nav_hunk 'prev'
          end
        end, 'Previous git hunk')

        -- stage_hunk on a staged hunk unstages it.
        map('n', '<leader>gs', gs.stage_hunk, 'Stage / unstage hunk')
        map('n', '<leader>gr', gs.reset_hunk, 'Reset hunk')
        map('x', '<leader>gs', function()
          gs.stage_hunk(selection())
        end, 'Stage / unstage lines')
        map('x', '<leader>gr', function()
          gs.reset_hunk(selection())
        end, 'Reset lines')
        map('n', '<leader>gS', gs.stage_buffer, 'Stage file')
        map('n', '<leader>gR', gs.reset_buffer, 'Reset file')
        map('n', '<leader>gp', gs.preview_hunk_inline, 'Preview hunk')
        map('n', '<leader>gb', function()
          gs.blame_line { full = true }
        end, 'Blame line')
        map('n', '<leader>gB', gs.toggle_current_line_blame, 'Toggle inline blame')
        map('n', '<leader>gw', gs.toggle_word_diff, 'Toggle word diff')
        map({ 'o', 'x' }, 'ih', gs.select_hunk, 'Git hunk')
      end,
    },
  },

  -- --------------------------------------------------------------------------
  -- diffview: JetBrains-style changes view, 3-way merge and file history
  -- --------------------------------------------------------------------------
  {
    'sindrets/diffview.nvim',
    cmd = { 'DiffviewOpen', 'DiffviewClose', 'DiffviewFileHistory' },
    keys = {
      {
        '<leader>gd',
        function()
          -- Toggle: a second press closes the view again.
          if require('diffview.lib').get_current_view() then
            vim.cmd 'DiffviewClose'
          else
            in_repo(function()
              vim.cmd.DiffviewOpen()
            end)()
          end
        end,
        desc = 'Changes / merge conflicts (diffview)',
      },
      {
        '<leader>gh',
        in_repo(function()
          vim.cmd 'DiffviewFileHistory %'
        end),
        desc = 'File history',
      },
      { '<leader>gh', ":'<,'>DiffviewFileHistory<cr>", mode = 'x', desc = 'Selection history' },
      {
        '<leader>gH',
        in_repo(function()
          vim.cmd.DiffviewFileHistory()
        end),
        desc = 'Branch history',
      },
    },
    opts = {
      enhanced_diff_hl = true,
      -- Conflicts: ours and theirs side by side above the result; g<C-x> cycles layouts.
      view = { merge_tool = { layout = 'diff3_mixed' } },
      keymaps = {
        view = { { 'n', 'q', '<cmd>DiffviewClose<cr>', { desc = 'Close diffview' } } },
        file_panel = { { 'n', 'q', '<cmd>DiffviewClose<cr>', { desc = 'Close diffview' } } },
        file_history_panel = { { 'n', 'q', '<cmd>DiffviewClose<cr>', { desc = 'Close diffview' } } },
      },
    },
  },

  -- --------------------------------------------------------------------------
  -- Snacks: lazygit, git pickers, open in browser
  -- --------------------------------------------------------------------------
  {
    'folke/snacks.nvim',
    keys = {
      {
        '<leader>gg',
        function()
          if vim.fn.executable 'lazygit' == 0 then
            vim.notify('lazygit is not installed (brew install lazygit)', vim.log.levels.WARN)
            return
          end
          Snacks.lazygit()
        end,
        desc = 'Lazygit',
      },
      {
        '<leader>gc',
        in_repo(function(root)
          Snacks.picker.git_status { cwd = root }
        end),
        desc = 'Changed files',
      },
      {
        '<leader>gl',
        in_repo(function(root)
          Snacks.picker.git_log { cwd = root }
        end),
        desc = 'Log',
      },
      {
        '<leader>go',
        in_repo(function()
          Snacks.gitbrowse()
        end),
        mode = { 'n', 'x' },
        desc = 'Open in browser',
      },
    },
  },
}

-- vim: ts=2 sts=2 sw=2 et
