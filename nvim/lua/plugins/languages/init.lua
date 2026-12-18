return {
  { 'b0o/SchemaStore.nvim', lazy = true },
  { 'mfussenegger/nvim-jdtls', lazy = true },

  -- ============================================================================
  -- ☕ IntelliJ's language server for Java and Kotlin
  -- ============================================================================
  {
    'JetBrains/intellij-lsp.nvim',
    -- cond, not enabled: switching the flag off leaves the plugin on disk instead of
    -- letting :Lazy clean remove it.
    cond = _G.config.lsp.use_intellij_lsp,
    -- Loaded at startup, not on filetype: `nvim` in a project directory starts the import
    -- from the build file, before any source file is open.
    lazy = false,
    opts = {
      -- ⌨️ Keys: its <leader> maps would shadow <leader>b, <leader>ci, <leader>co, <leader>d*,
      -- <leader>rr and <leader>ts. The global LSP keys already work with any server.
      keymaps = false,
      references = false, -- keep this config's own grr

      -- ✨ Completion and signature help: blink.cmp does both.
      autotrigger = false,
      enter_accepts_completion = false,
      completeopt = false,
      signature_help = false,

      -- 🎨 Look: the theme, the folds and the word highlight (Snacks) are this config's own.
      colorscheme = false,
      folding = false,
      document_highlight = false,
      single_key_select = false, -- vim.ui.select is the Snacks picker

      -- 🔧 Tools: git has gitsigns, diffview and lazygit; nvim-dap-view shows the debug session.
      git = false,
      debug = false,
    },
    config = function(_, opts)
      -- setup() loads nvim-dap during startup, and its config looks up Mason's debug adapters
      -- (JavaScript, Go) once. Without Mason on $PATH by then, those would be missing all session.
      require('utils.toolchain').ensure_mason_on_path()
      require('intellij-lsp').setup(opts)

      -- 🧪 Its own runner replaces neotest in Java and Kotlin files, on the same keys.
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('intellij_lsp.test_keys', { clear = true }),
        pattern = { 'java', 'kotlin' },
        callback = function(args)
          local function map(lhs, command, desc)
            vim.keymap.set('n', lhs, '<cmd>' .. command .. '<cr>', { buffer = args.buf, desc = desc })
          end
          map('<leader>tt', 'IntellijLspTest', 'Run nearest test')
          map('<leader>td', 'IntellijLspTestDebug', 'Debug nearest test')
          map('<leader>tl', 'IntellijLspTestLast', 'Run last')
        end,
      })
    end,
  },
}
