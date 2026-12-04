-- Schemas from SchemaStore (GitHub workflows, compose, ...) plus Kubernetes
-- for manifests in the usual places.
local kubernetes = {
  '*.k8s.yaml',
  '*.k8s.yml',
  'k8s/**/*.yaml',
  'k8s/**/*.yml',
  'kubernetes/**/*.yaml',
  'kubernetes/**/*.yml',
  'manifests/**/*.yaml',
  'manifests/**/*.yml',
}

return {
  before_init = function(_, config)
    config.settings.yaml.schemas = vim.tbl_extend('force', require('schemastore').yaml.schemas(), {
      kubernetes = kubernetes,
    })
  end,
  settings = {
    redhat = { telemetry = { enabled = false } },
    yaml = {
      -- SchemaStore.nvim provides the catalog; the built-in download would duplicate it.
      schemaStore = { enable = false, url = '' },
      validate = true,
      keyOrdering = false,
    },
  },
}
