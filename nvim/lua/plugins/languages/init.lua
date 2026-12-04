-- Plugins for specific languages. Server settings are in after/lsp/<name>.lua.
return {
  -- JSON and YAML schemas for jsonls/yamlls, loaded when those servers start.
  { 'b0o/SchemaStore.nvim', lazy = true },
  -- Java: required from after/ftplugin/java.lua when a JDK and jdtls exist.
  { 'mfussenegger/nvim-jdtls', lazy = true },
}
