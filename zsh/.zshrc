# =========================================================
# Shell History & Behavior Settings
# =========================================================
HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=100000
SAVEHIST=100000

# History rules
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS

# Navigation behavior
setopt AUTOCD

# =========================================================
# Fuzzy finder
# =========================================================

# macOS / Homebrew (Apple Silicon)
if [[ -f /opt/homebrew/opt/fzf/shell/key-bindings.zsh ]]; then
  source /opt/homebrew/opt/fzf/shell/key-bindings.zsh
  source /opt/homebrew/opt/fzf/shell/completion.zsh
fi

# macOS / Homebrew (Intel)
if [[ -f /usr/local/opt/fzf/shell/key-bindings.zsh ]]; then
  source /usr/local/opt/fzf/shell/key-bindings.zsh
  source /usr/local/opt/fzf/shell/completion.zsh
fi

# Arch
if [[ -f /usr/share/fzf/key-bindings.zsh ]]; then
  source /usr/share/fzf/key-bindings.zsh
  source /usr/share/fzf/completion.zsh
fi

# Ubuntu
if [[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]]; then
  source /usr/share/doc/fzf/examples/key-bindings.zsh
  source /usr/share/doc/fzf/examples/completion.zsh
fi

# =========================================================
# Load Modular Configuration Files
# =========================================================
source "$ZDOTDIR/plugins.zsh"
source "$ZDOTDIR/fzf.zsh"
source "$ZDOTDIR/aliases.zsh"
source "$ZDOTDIR/bindings.zsh"
source "$ZDOTDIR/prompt.zsh"
# Per environment config (privat, work and co) - not pushed
[[ -f "$ZDOTDIR/environment.zsh" ]] && source "$ZDOTDIR/environment.zsh"

# =========================================================
# IDE Shell Integrations
# =========================================================
if [ "$TERM_PROGRAM" = "vscode" ] && command -v code >/dev/null 2>&1; then
  . "$(code --locate-shell-integration-path zsh)"
fi

# =========================================================
# Node / NVM
# =========================================================

# NVM_DIR is set in .zshenv (XDG-compliant path)
[ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && source "$NVM_DIR/bash_completion"

# pnpm
export PNPM_HOME="$XDG_DATA_HOME/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# =========================================================
# mise (java, maven, node per project; see mise.toml)
# =========================================================
# Activated after nvm/pnpm/Homebrew PATH setup so mise-managed tools win.
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi

# =========================================================
# Enterprise SSH Agent Fix (Static Socket Configuration)
# =========================================================
# Force a unified, static socket location for all tmux windows/panes
export SSH_AUTH_SOCK="$HOME/.ssh/ssh-agent.sock"

# Verify if the agent is actively responding on this socket
if ! ssh-add -l >/dev/null 2>&1; then
    # Clean up broken/stale sockets and start a fresh agent instance
    rm -f "$SSH_AUTH_SOCK"
    ssh-agent -a "$SSH_AUTH_SOCK" >/dev/null 2>&1
fi

# Link with macOS Keychain to pull your client passphrase securely
if [[ "$OSTYPE" == "darwin"* ]]; then
    # Automatically add your local private keys to the running agent
    ssh-add --apple-load-keychain >/dev/null 2>&1
fi
