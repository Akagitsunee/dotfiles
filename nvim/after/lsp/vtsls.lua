-- TypeScript / JavaScript, and the <script> part of Vue files.
local toolchain = require 'utils.toolchain'

-- vue_ls v3 only handles templates and styles and forwards TypeScript requests
-- to vtsls, which needs the plugin shipped with Mason's vue-language-server.
local vue_plugin = toolchain.mason_path('packages', 'vue-language-server', 'node_modules', '@vue', 'language-server')
local has_vue = vim.uv.fs_stat(vue_plugin) ~= nil

local inlay_hints = {
  parameterNames = { enabled = 'literals', suppressWhenArgumentMatchesName = false },
  parameterTypes = { enabled = true },
  variableTypes = { enabled = false },
  propertyDeclarationTypes = { enabled = false },
  functionLikeReturnTypes = { enabled = false },
  enumMemberValues = { enabled = true },
}

return {
  filetypes = has_vue and { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'vue' } or nil,
  -- vtsls asks the client to run this after organizing imports; a no-op outside VS Code.
  commands = {
    ['_typescript.didOrganizeImports'] = function() end,
  },
  settings = {
    vtsls = {
      autoUseWorkspaceTsdk = true,
      -- At most 100 completion items, fuzzy-matched by the server; blink asks again
      -- as you type and vtsls re-filters its cached list. Unlimited, each word start
      -- sent ~540 KB of global names, and decoding that froze typing for ~20 ms.
      experimental = { completion = { enableServerSideFuzzyMatch = true, entriesLimit = 100 } },
      tsserver = {
        globalPlugins = has_vue and {
          {
            name = '@vue/typescript-plugin',
            location = vue_plugin,
            languages = { 'vue' },
            configNamespace = 'typescript',
            enableForWorkspaceTypeScriptVersions = true,
          },
        } or nil,
      },
    },
    typescript = {
      inlayHints = inlay_hints,
      preferences = { quotePreference = 'auto', importModuleSpecifierEnding = 'auto' },
    },
    javascript = { inlayHints = inlay_hints },
  },
}
