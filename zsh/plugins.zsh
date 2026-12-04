# Fix Oh My Zsh security warnings
ZSH_DISABLE_COMPFIX=true

# List of frameworks plugins
plugins=(
  git docker brew node git-auto-fetch npm
  git-flow-completion zsh-completions enhancd k
  zsh-autosuggestions zsh-syntax-highlighting tmux
  tmux-cssh tmuxinator zoxide
)

# Initialize framework core
if [ -f "$ZSH/oh-my-zsh.sh" ]; then
  source "$ZSH/oh-my-zsh.sh"
fi

# Oh My Zsh above already ran compinit (with ZSH_COMPDUMP), so compdef exists.
# Do NOT call compinit again here: a second run re-scans every fpath file
# (about 1,200 files; very slow when an endpoint scanner inspects each read).
# Only if oh-my-zsh is missing, fall back to one cached compinit (-C skips the scan).
if ! (( $+functions[compdef] )); then
  autoload -Uz compinit && compinit -C -d "$XDG_CACHE_HOME/zsh/zcompdump"
fi

# Safely load the Bash transition layer on top of it
autoload -U +X bashcompinit && bashcompinit

# Enable interactive completion menu selection (arrow keys)
zstyle ':completion:*' menu select

# Make completion case-insensitive (e.g., "doc" completes to "Documents")
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
