local lint = { lint = { unknownAtRules = 'ignore' } }

return {
  settings = { css = lint, scss = lint, less = lint },
}
