# ~/.zshrc — interactive zsh configuration for WSL.

# History
HISTFILE=~/.zsh_history
HISTSIZE=2000
SAVEHIST=2000
setopt APPEND_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE

# Completion
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select

# Terminal window title: user@host: dir
precmd() { print -Pn "\e]0;%n@%m: %~\a" }

# Colors & aliases
if [ -x /usr/bin/dircolors ]; then
  test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
  alias ls='ls --color=auto'
  alias grep='grep --color=auto'
  alias fgrep='fgrep --color=auto'
  alias egrep='egrep --color=auto'
  zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
fi
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# WSL interop: open a file or URL with the Windows default app.
# Usage: winopen report.pdf  |  winopen img.png https://example.com
winopen() {
  if [ $# -eq 0 ]; then
    echo "usage: winopen <file-or-url>..." >&2
    return 1
  fi
  local f win
  for f in "$@"; do
    # wslpath converts Linux paths; URLs/Windows paths pass through unchanged
    win="$(wslpath -w "$f" 2>/dev/null || printf '%s' "$f")"
    cmd.exe /c start "" "$win" >/dev/null 2>&1
  done
}

# Windows host details, e.g. the $WIN shortcut to the Windows user profile
[ -f "$HOME/.config/secrets/windows.sh" ] && source "$HOME/.config/secrets/windows.sh"

# Node
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
# nvm's bash_completion is bash-only and intentionally not loaded.

# fzf
export FZF_DEFAULT_OPTS_FILE="$HOME/.config/fzf/fzfrc"
export FZF_DEFAULT_COMMAND="fd --type file --hidden --color never --ignore-file '$HOME/.config/search/ignore'"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type directory --hidden --color never --ignore-file '$HOME/.config/search/ignore'"
source <(fzf --zsh)

# ripgrep: include hidden files by default (still respects .gitignore)
alias rgp='rg --hidden'

# zoxide
eval "$(zoxide init zsh)"
alias j=z

# starship
eval "$(starship init zsh)"

# conda: source the static shell script instead of the `conda init` hook —
# faster at startup and does not activate base (auto_activate is false).
source "$HOME/miniconda3/etc/profile.d/conda.sh"

# thefuck
eval "$(thefuck --alias)"

# API keys live outside the repo in ~/.config/secrets/
[ -f "$HOME/.config/secrets/keys.sh" ] && source "$HOME/.config/secrets/keys.sh"

# Shared uv-managed venv, Agents' default python (must follow conda so it
# wins over the base environment).
export PATH="$HOME/.agents/venv/bin:$PATH"
