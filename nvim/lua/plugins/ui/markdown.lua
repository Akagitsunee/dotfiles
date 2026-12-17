return {
  {
    'MeanderingProgrammer/render-markdown.nvim',
    ft = { 'markdown' },
    dependencies = {
      'nvim-treesitter/nvim-treesitter',
      'nvim-tree/nvim-web-devicons',
    },
    ---@module 'render-markdown'
    ---@type render.md.UserConfig
    opts = {
      file_types = { 'markdown' },
      render_modes = { 'n', 'c', 't' },
      sign = { enabled = false },
      latex = { enabled = false },
      anti_conceal = {
        enabled = true,
        ignore = { code_background = true, indent = true, sign = true, virtual_lines = true },
      },
      completions = { lsp = { enabled = true } },
      on = {
        render = function(ctx)
          require('utils.paper').sync(ctx.win)
        end,
      },

      heading = {
        position = 'inline',
        icons = { '󰲡 ', '󰲣 ', '󰲥 ', '󰲧 ', '󰲩 ', '󰲫 ' },
        width = 'block',
        min_width = 50,
        left_pad = 1,
        right_pad = 2,
      },

      code = {
        width = 'block',
        min_width = 60,
        left_pad = 2,
        language_pad = 1,
        border = 'thin',
      },

      bullet = { icons = { '●', '○', '◆', '◇' } },
      checkbox = {
        unchecked = { icon = '󰄱 ' },
        checked = { icon = '󰱒 ', scope_highlight = '@markup.strikethrough' },
        custom = {
          todo = { raw = '[-]', rendered = '󰜺 ', highlight = 'RenderMarkdownTodo', scope_highlight = '@markup.strikethrough' },
          progress = { raw = '[/]', rendered = '󰦕 ', highlight = 'RenderMarkdownWarn' },
          forward = { raw = '[>]', rendered = '󰒊 ', highlight = 'RenderMarkdownInfo' },
          important = { raw = '[!]', rendered = '󰀦 ', highlight = 'RenderMarkdownError' },
          question = { raw = '[?]', rendered = '󰘥 ', highlight = 'RenderMarkdownHint' },
        },
      },

      pipe_table = { preset = 'round' },
    },
  },
}
