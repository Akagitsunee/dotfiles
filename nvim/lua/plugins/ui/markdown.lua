-- Markdown: Obsidian-style rendering in the buffer (no vault features).
-- Raw markdown shows only on the cursor line; everything else renders.
-- Colours come from base46's render-markdown integration (see nvconfig.lua).
return {
  {
    'MeanderingProgrammer/render-markdown.nvim',
    ft = { 'markdown' },
    dependencies = {
      -- Full spec lives in plugins/core/treesitter.lua; lazy.nvim merges by name.
      'nvim-treesitter/nvim-treesitter',
      'nvim-tree/nvim-web-devicons',
    },
    ---@module 'render-markdown'
    ---@type render.md.UserConfig
    opts = {
      file_types = { 'markdown' },
      render_modes = { 'n', 'c', 't' },
      -- The gutter belongs to diagnostics and git signs.
      sign = { enabled = false },
      -- Needs latex2text/utftex, which a fresh machine lacks; render-markdown warns without them.
      latex = { enabled = false },
      -- Cursor line goes raw, but block backgrounds stay so code blocks don't flicker.
      anti_conceal = {
        enabled = true,
        ignore = { code_background = true, indent = true, sign = true, virtual_lines = true },
      },
      -- Callout and checkbox completions through an in-process LSP; blink picks them up.
      completions = { lsp = { enabled = true } },

      -- Section: headings as full-width tinted bars with level icons
      heading = {
        position = 'inline',
        icons = { '󰲡 ', '󰲣 ', '󰲥 ', '󰲧 ', '󰲩 ', '󰲫 ' },
        width = 'block',
        min_width = 50,
        left_pad = 1,
        right_pad = 2,
      },

      -- Section: code blocks as padded cards with the language on top
      code = {
        width = 'block',
        min_width = 60,
        left_pad = 2,
        language_pad = 1,
        border = 'thin',
      },

      -- Section: lists and Obsidian task states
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

      -- Section: tables with rounded borders
      pipe_table = { preset = 'round' },
    },
  },
}
