# dotfiles

Personal macOS/Linux shell and terminal setup with a single bootstrap command.

## Install

Fresh machine:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Akagitsunee/dotfiles/master/bootstrap.sh)"
```

That script will:

- clone this repo to `~/dev/dotfiles` if it is not there yet
- update it if it already exists
- run `install.sh`

If you already have the repo locally:

```bash
cd ~/dev/dotfiles
./install.sh
```

## Installing only parts

Both scripts accept component names (`core zsh nvim tmux terminal firefox`); without arguments all of those are handled. `core` always runs first, and components run in a fixed order whatever order you name them in.

Two opt-in components install language toolchains and only run when named:

- `go`: the Go toolchain (`go` / `go` / `golang-go` / `golang` for brew / pacman / apt / dnf)
- `java`: a JDK 21 (Temurin 21 cask on macOS, `jdk21-openjdk` / `openjdk-21-jdk` / `java-21-openjdk-devel` on Linux), which jdtls and kotlin-lsp need

They run before `nvim`, so the editor's post-install step can build the Go and Java tools.

```bash
./install.sh --list          # opt-in components are marked "(opt-in)"
./install.sh nvim tmux
./install.sh go java nvim    # add toolchains, then let nvim install their tools
./uninstall.sh tmux
```

Links live in one table, `LINKS` in [`lib/common.sh`](lib/common.sh), shared by both scripts.

## Machine-specific config

`zsh/environment.zsh` holds per-machine settings (work, private, ...). It is git-ignored; `install.sh` creates an empty stub if missing and links it to `~/.config/zsh/environment.zsh`, and `.zshrc` sources it when present. `uninstall.sh` removes the link but keeps the file.

## What `install.sh` does

The installer is idempotent. Running it again updates plugin repos and refreshes links.

It will:

- back up existing files before replacing them
- install or update `oh-my-zsh` in `~/.oh-my-zsh`
- install or update `nvm` (cloned from GitHub, not Homebrew) and, if nvm has no Node yet, the current Node LTS (see [Node](#node) below)
- install or update the required Oh My Zsh custom plugins
- install the core CLI tools when missing: `rg`, `fd`, `eza`, `lazygit`, `uv`, `pnpm`, `tree-sitter` (brew, pacman, apt or dnf). Where the package manager has no usable package, it uses the official release instead: the uv and pnpm installers (with their shell-config edits turned off, since `.zshrc` already sets PATH) or the lazygit and tree-sitter GitHub release binaries in `~/.local/bin`. A tool that still fails only warns.
- run nvim headless once after linking its config: `Lazy! install` (plugins at the tracked `nvim/lazy-lock.json` commits), `MasonToolsInstallSync` (language servers and tools) and the treesitter parsers. Only blink's prebuilt libraries download on the first real start. A Mason tool that fails to install warns and the install carries on; nvim turns features off when their tool or runtime is missing.
- on macOS with Homebrew, install `ghostty`, `starship`, `borders`, and the JetBrainsMono Nerd Font if missing
- install or update tmux plugins in `~/.config/tmux/plugins`
- sync the ShyFox theme into the Firefox profile and link `user.js` (see [Browser](#browser))
- create the git-ignored `zsh/environment.zsh` stub if it is missing (see [Machine-specific config](#machine-specific-config))
- symlink the configs from this repo into `~` and `~/.config`
- only handle the components you name, if you name any (see [Installing only parts](#installing-only-parts))

### Prerequisites not automated

- **Homebrew itself** — `install.sh` uses it to install other tools but does not install it. On a fresh Mac, install it first from [brew.sh](https://brew.sh).
- **AeroSpace** — window manager the `aerospace/` config targets; install manually (`brew install --cask nikitabobko/tap/aerospace`).
- **Fonts for `wezterm/`** — if you go back to using wezterm, its fallback list expects several Nerd Fonts beyond the JetBrainsMono one `install.sh` installs for ghostty (FiraCode, CaskaydiaCove, SauceCodePro, CommitMono, RobotoMono); install what you need manually.

Backups are stored in:

```bash
~/.dotfiles-backups/<timestamp>/
```

## Files

This repo only keeps personal config and custom files. Third-party dependencies are installed by the bootstrap scripts.

### Shell

- `zsh/.zprofile` -> `~/.zprofile`
- `zsh/.zshenv` -> `~/.zshenv`
- [`zsh/.zshrc`](zsh/.zshrc) -> `~/.config/zsh/.zshrc`
- zsh modules in [`zsh/`](zsh) -> `~/.config/zsh/`
- `oh-my-zsh` -> `~/.oh-my-zsh`
- Oh My Zsh custom plugins -> `~/.oh-my-zsh/custom/plugins/`
- CLI tools used by the shell config: `zoxide`, `eza`, `bat`, `fd`, `fzf`, `rg`
- `.zshrc` pins `SSH_AUTH_SOCK` to the static socket `~/.ssh/ssh-agent.sock`, starts an agent there if none answers, and loads keys from the macOS keychain; `tmux.conf` points tmux at the same socket so every pane shares one agent
- `MANPAGER` pipes through `col -bx` before `bat` so man pages render without backspace overstrike; `~/.local/bin` is prepended last in `.zshenv`, so it wins over the other PATH entries
- Debian/Ubuntu package names are normalized when needed by linking `batcat` -> `bat` and `fdfind` -> `fd` in `~/.local/bin`

#### Aliases

[`zsh/aliases.zsh`](zsh/aliases.zsh) deliberately overrides several commands:

- `ls` / `tree` -> `eza`, `grep` -> `rg`, `vim` -> `nvim`
- `npm` -> `pnpm`, `npx` -> `pnpm dlx`
- `python` / `python3` -> `uv run python`, `pip` / `pip3` -> `uv pip`
- `stim` -> `caffeinate -dimsu` (macOS: keep display, system and disks awake and simulate user activity)

#### Node

`install.sh` clones `nvm` from GitHub into `~/.local/share/nvm` (not the Homebrew formula, which nvm's own docs advise against) and `.zshenv`/`.zshrc` load it from there. If nvm has no Node version yet, it installs the current LTS and makes it the default, so Mason's npm-based language servers work on the first start. Add other versions with `nvm install <version>`.

`pnpm` comes from the `core` tools (package manager, or pnpm's official installer into `~/.local/share/pnpm`), not from corepack: Node 25 and later no longer bundle corepack. Projects still pin their pnpm version through `packageManager` in `package.json`.

### Terminal and prompt

- [`ghostty/`](ghostty) -> `~/.config/ghostty/` — the terminal actually in use; `install.sh` installs it via Homebrew cask on macOS if missing
- nvim's theme sync mirrors the editor palette into the terminal while nvim runs. It only writes generated, git-ignored files that the tracked configs include: `ghostty/nvim-sync.conf` (an optional `config-file` in `ghostty/config`, applied when Ghostty reloads its config) and `~/.config/tmux/powerline_colors.sh` (read by the `dynamic_bubble` tmux-powerline theme). The last nvim to exit deletes them.
- [`starship/starship.toml`](starship/starship.toml) -> `~/.config/starship.toml` — auto-installed via Homebrew on macOS if missing
- [`wezterm/`](wezterm) -> `~/.config/wezterm/`
- [`wezterm/wezterm.lua`](wezterm/wezterm.lua) -> `~/.wezterm.lua`
  - kept for reference but no longer the daily driver; config is symlinked but not auto-installed

### Editor

- [`nvim/`](nvim) -> `~/.config/nvim/`
- `nvim` itself is auto-installed (as `neovim`) by `install.sh` if missing
- everything Mason installs is a prebuilt binary or an npm package (Node comes from nvm), except Java's `jdtls`, whose launcher needs `python3` (preinstalled on macOS with the Xcode Command Line Tools)
- Go tooling is gated on `go`: `gopls`, `goimports`, `gofumpt`, `golangci-lint` and `delve` are only installed by Mason when `go` is on `$PATH`, so nvim works on a fresh machine without the Go SDK (see [`nvim/README.md`](nvim/README.md#requirements))
- Go and Java support come from the opt-in `go` and `java` components (see [Installing only parts](#installing-only-parts))
- `render-markdown.nvim` renders Markdown in the buffer, Obsidian-style (callouts, task states, tables, code blocks); the cursor line shows the raw text
- not yet automated: a C compiler and `make` (Xcode Command Line Tools on macOS, `build-essential` or equivalent on Linux), which tree-sitter needs to build parsers — see [`nvim/README.md`](nvim/README.md#requirements)

### Tmux

- [`tmux/tmux.conf`](tmux/tmux.conf) -> `~/.config/tmux/tmux.conf`
- [`tmux/onedark-theme.conf`](tmux/onedark-theme.conf) -> `~/.config/tmux/onedark-theme.conf`
- [`tmux/nord-theme.conf`](tmux/nord-theme.conf) -> `~/.config/tmux/nord-theme.conf`
- `tmux` itself is auto-installed by `install.sh` if missing (ghostty launches straight into it, so this matters)
- tmux plugins -> `~/.config/tmux/plugins/`
- [`tmux/tmux-cheatsheet.md`](tmux/tmux-cheatsheet.md) lists the key bindings (prefix `Ctrl+Space`, `Ctrl+h/j/k/l` navigation shared with nvim)
- `tmux.conf` enables `focus-events` and `extended-keys` and advertises Ghostty's features (true colour, hyperlinks), so nvim's focus autocmds and modified keys work inside tmux; `ghostty/config` sets `macos-option-as-alt = true`
- [`tmux-powerline/`](tmux-powerline) -> `~/.config/tmux-powerline/`

### Browser

- [`firefox/chrome/`](firefox/chrome) is **synced (copied), not symlinked**, into `<Firefox profile>/chrome/` — the ShyFox userChrome theme (auto-hiding toolbars/urlbar, plus a Sidebery skin). Firefox refuses to apply `userContent.css`'s `@-moz-document` rule targeting Sidebery's `moz-extension://` sidebar page when the source resolves outside the profile directory via a symlink (confirmed by reproducing it twice); a real copy inside the profile works fine. This means editing the theme requires re-running `install.sh` to push changes into the live profile — it won't reflect instantly like a symlink would.
- [`firefox/user.js`](firefox/user.js) -> `<Firefox profile>/user.js` — still a normal symlink, since it's just a prefs file and unaffected by the above restriction. Sets `toolkit.legacyUserProfileCustomizations.stylesheets` (required for the theme to load at all) and `sidebar.revamp=false` (reverts Firefox 154+'s new native sidebar default, which otherwise breaks Sidebery's and ShyFox's sidebar layout).
- the profile path is resolved at install/uninstall time by globbing `*.default-release` under the platform's Firefox profiles directory (macOS: `~/Library/Application Support/Firefox/Profiles`, Linux: `~/.mozilla/firefox`), since the profile folder name includes a random per-install prefix; if none or more than one match is found, linking/syncing is skipped with a logged message rather than guessing
- requires the **Userchrome Toggle Extended** and **Sidebery** Firefox addons, installed manually via Firefox's Add-ons Manager — neither the addons nor Userchrome Toggle Extended's Style 1/2/3 toggle state are portable, so re-enable/re-toggle them by hand after a fresh install

### Window management

- [`aerospace/aerospace.toml`](aerospace/aerospace.toml) -> `~/.config/aerospace/aerospace.toml` — requires AeroSpace itself, installed manually (see prerequisites above)
- `borders` (JankyBorders) draws the active-window border AeroSpace triggers on startup; `install.sh` installs it via Homebrew (`FelixKratz/formulae` tap) on macOS if missing

## Notes

- Existing files are moved out of the way before links are created.
- The bootstrap command needs `git` and network access.
- `DOTFILES_BACKUP_DIR` overrides where backups go; `bootstrap.sh` sets `DOTFILES_SKIP_PULL=1` so the repo isn't pulled a second time by `install.sh`.
- Shared helpers (paths, logging, the link table, Firefox profile lookup) live in [`lib/common.sh`](lib/common.sh).
- `DOTFILES_DIR`, `DOTFILES_REPO_URL`, and `DOTFILES_BRANCH` can be set before running `bootstrap.sh`.

## Uninstall

```bash
cd ~/dev/dotfiles
./uninstall.sh
```

Pass component names to remove only those links (`./uninstall.sh tmux`). This removes symlinks created by the repo. It does not remove `~/.oh-my-zsh`, installed CLI tools or toolchains, downloaded tmux plugins, your `zsh/environment.zsh`, or the copied Firefox `chrome/` directory.
