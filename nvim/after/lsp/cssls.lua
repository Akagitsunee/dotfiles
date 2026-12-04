-- Tailwind and PostCSS at-rules (@apply, @tailwind, ...) are not errors.
local lint = { lint = { unknownAtRules = 'ignore' } }

return {
  settings = { css = lint, scss = lint, less = lint },
}
