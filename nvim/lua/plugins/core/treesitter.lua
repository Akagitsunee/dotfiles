return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false, -- nvim-treesitter does not support lazy-loading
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
      local parsers = require 'utils.treesitter'
      vim.schedule(parsers.install_missing)

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('TreesitterAttach', { clear = true }),
        callback = function(args)
          parsers.attach(args.buf, vim.treesitter.language.get_lang(args.match) or args.match)
        end,
      })

      require('nvim-treesitter-textobjects').setup {
        select = {
          lookahead = true,
          selection_modes = {
            ['@parameter.outer'] = 'v',
            ['@function.outer'] = 'V',
            ['@class.outer'] = 'V',
          },
        },
        move = { set_jumps = true },
      }
      require('nvim-treesitter-textobjects.shared').find_best_range = require('utils.injected_textobjects').find_best_range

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
