# Neovim Config

Personal Neovim 0.12 configuration, part of my dotfiles. It aims at a JetBrains-like
workflow (project view, Search Everywhere, refactorings on the familiar keys) while
staying fast and Vim-first. It started from `kickstart.nvim` but no longer follows it.

**Keymaps:** see the cheat sheet in [`doc/keymaps.md`](doc/keymaps.md). In Neovim,
press <kbd>Space</kbd> and wait: which-key lists every group.

## What it uses

- `lazy.nvim` for plugins; Mason for language servers, formatters, linters and debug adapters
- Core 0.12 LSP with buffer-local keys, Snacks pickers and Trouble for the problems list
- `blink.cmp` completion, `conform.nvim` formatting (after save), `nvim-lint`
- Snacks: explorer, pickers, terminal, lazygit, notifications, big-file mode, indent guides
- `oil.nvim` to create, rename and move files by editing a directory as text
- Git: `gitsigns.nvim` in the gutter, `diffview.nvim` for 3-way merges and history, lazygit
- `grug-far.nvim` for project-wide find & replace
- `nvim-dap` debugging, `neotest` tests (Vitest, Jest, Go, JUnit in Java and Kotlin), `overseer.nvim` tasks
- Optional: JetBrains' `intellij-lsp.nvim` for Java and Kotlin ([how to switch it on](#intellijs-language-server-for-java-and-kotlin))
- treesitter (`main` branch) highlighting, folds and text objects
- base46 (NvChad) themes, JetBrains Islands layout (file tabs, title bar, breadcrumbs in lualine), native ui2 messages
- `render-markdown.nvim`: Markdown rendered in the buffer, Obsidian style

## Structure

```text
.
├── init.lua
├── doc/keymaps.md     # keymap cheat sheet
├── lua/config/        # bootstrap, options, keymaps, autocmds, globals, theme sync
├── lua/plugins/core/  # lsp, completion, treesitter, debugging
├── lua/plugins/editor/# navigation (pickers, explorer, flash), files (oil), git, editing, tmux
├── lua/plugins/tools/ # formatting and linting, tests (neotest), tasks (overseer), utilities
├── lua/plugins/ui/    # colorscheme, statusline, notifications, markdown, which-key
├── lua/utils/toolchain/ # which runtimes exist, and which servers/tools that turns on
├── after/lsp/         # per-server settings
└── after/ftplugin/    # filetype-specific overrides
```

## Requirements

Always needed:

- Neovim 0.12, `git`, `ripgrep` (`rg`), `fd`, a Nerd Font
- `make` and a C compiler for native plugins (`blink.cmp`/`blink.pairs` download prebuilt binaries)

Optional. Each one turns features on when it is installed and nothing breaks without it:

| Install | What turns on |
|---|---|
| Node.js + npm (`pnpm` for package.json tooling) | TS/JS/React, Vue, Svelte, Angular, HTML, CSS, JSON, YAML, Bash, Tailwind, GraphQL servers; ESLint/oxlint/Biome; prettierd/oxfmt; JS debugging |
| Go | `gopls`, `goimports`, `gofumpt`, `golangci-lint`, Delve debugging |
| A JDK 21+ (installer component `java`, Temurin 21) and `python3` | Java through `nvim-jdtls`, Kotlin through `kotlin-lsp` (which also runs and debugs Kotlin programs and tests), Java debugging and tests. Mason's `jdtls` launcher is a Python script. Java tests need `:NeotestJava setup` once per machine. |
| `tree-sitter` CLI | building treesitter parsers |
| `lazygit` | <kbd>Space</kbd> <kbd>g</kbd> <kbd>g</kbd> |

Lua, Markdown, TOML, XML, shell and Docker tooling needs no runtime: Mason downloads ready binaries.
`:checkhealth utils.toolchain` shows what was found and what is turned off. After you install
a runtime, restart Neovim: Mason installs the matching servers and tools on its own.

## Install

The normal setup is the top-level [bootstrap command](../README.md#install), which clones to
`~/dev/dotfiles` and symlinks everything, including this directory, into place. To set up just
this piece by hand:

```sh
git clone git@github.com:Akagitsunee/dotfiles.git ~/dev/dotfiles
ln -s ~/dev/dotfiles/nvim ~/.config/nvim
nvim
```

On first start, `lazy.nvim` installs itself and the plugins at the commits in `lazy-lock.json`,
then Mason installs the servers and tools for the runtimes it finds, and treesitter builds its
parsers. Each of the last two reports in one progress notification; failures still show.

## IntelliJ's language server for Java and Kotlin

With an IntelliJ IDEA Ultimate license, one JetBrains server can replace `nvim-jdtls` and
`kotlin-lsp`. Neovim cannot reliably tell whether you have a license, so a flag in
`lua/config/globals.lua` decides. It is off by default. To switch it on:

```lua
lsp = {
  use_intellij_lsp = true,
},
```

Restart Neovim after changing it. On the first start with the flag on:

1. `lazy.nvim` installs [`intellij-lsp.nvim`](https://github.com/JetBrains/intellij-lsp.nvim), which then downloads its server (about 400 MB).
2. The first Java or Kotlin project asks for your region, the server's EULA and data sharing.
3. `:IntellijLspLicense` signs in with your JetBrains Account, or starts the 30-day trial.

| | Flag off | Flag on |
|---|---|---|
| Server | `jdtls` for Java, `kotlin-lsp` for Kotlin | `intellij-server` for both |
| Tests | `neotest` | the plugin's runner on `<leader>tt`, `<leader>td` and `<leader>tl`; failures go to the quickfix list |
| Run or debug a main class | `<F9>` | the Run and Debug code lenses, with `<leader>cc` |

`google-java-format` and `ktlint` format in both cases. `:checkhealth intellij-lsp` shows the server
and license state. The plugin is pre-alpha: when it breaks, set the flag back to `false`.

## Useful commands

- `:Lazy` plugins, `:Mason` servers and tools
- `:checkhealth utils.toolchain` runtimes and what they turn on
- `:Format`, `:FormatToggle`, `:ConformInfo` formatting
- `:LintBuffer`, `:LintInfo` linting for the current file
- `:ToggleTransparency`, `:ThemeInfo` theme

## Notes

- The theme is kept in `lua/nvconfig.lua`. The default, `islands_dark`, is JetBrains' Islands Dark (`lua/themes/islands_dark.lua`, colours from JetBrains' theme files and a running IntelliJ). It is a base46 theme like the others, so `<leader>uc` switches freely. The islands layout follows whichever theme is active. The editor and the project view are solid panels in the theme's `black` and `darker_black`; everything between them (splits, the title bar, the status bar) is the darker frame, the theme's `statusline_bg`. Popups use `popup` (else `darker_black`) and don't dim the editor.
- Rounded panel corners come from a Ghostty shader, `ghostty/shaders/islands.glsl`, which knows only the islands_dark panel colours. With another theme or outside Neovim it changes nothing.
- File tabs sit in each file window's winbar (`lua/utils/tabs.lua`), the title bar (project badge, name, branch) is the tabline (`lua/utils/titlebar.lua`), and the breadcrumbs are in the status bar, fed by dropbar's symbol sources. When the tabs don't fit, `+N` counts the hidden ones; `<leader>fb` lists every buffer.
- The compiled base46 cache (`.base46_cache/`) is rebuilt only when the theme, the transparency, the integration list or a theme file in `lua/themes/` changes (stamp in `$XDG_STATE_HOME/nvim/base46.stamp`), not on every start.
- Floating windows (pickers, Lazy, which-key, completion) always stay opaque. `:ToggleTransparency` makes only the editor background, statusline and winbar transparent.
- Formatting prefers the project's own Prettier, ESLint or Biome config and falls back to `oxfmt` and `oxlint`.
- The terminal has its own matching theme, `Islands Dark` (`ghostty/themes/`), and Claude Code has one in `claude/themes/`. Neovim no longer rewrites the terminal's colours, so shells, tmux and Claude Code look the same whether it runs or not; other Neovim themes keep their own colours inside Neovim only.
- Big or minified files open in Snacks big-file mode: no treesitter, LSP, folds, or formatting and linting on save.
- A parser older than its queries is rebuilt at startup; until then its files keep regex highlighting and warn once.
- LSP and git keys work everywhere: without a capable server or outside a repository they show a note instead of an error.
- On macOS, Ctrl+F2 (stop debugging) is taken by "Move focus to the menu bar"; use `<leader>dt` or turn that shortcut off in System Settings.
- Pickers, the explorer and the terminal open at the git root of the current file; Neovim never changes its working directory on its own.
- Ghostty sends <kbd>Cmd</kbd>+<kbd>Opt</kbd>+<kbd>L</kbd> as <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>L</kbd> (`ghostty/config`), so JetBrains' Reformat Code works inside tmux.

## Using it alongside another config

Use `NVIM_APPNAME` to keep this config separate from your main one:

```sh
alias kitsune='NVIM_APPNAME="kitsune" nvim'
```

Then place this config at `~/.config/kitsune`.
