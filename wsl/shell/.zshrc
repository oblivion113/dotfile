# ~/.zshrc — WSL-only interactive settings.
# OS-independent tool setup (fzf, zoxide, starship, conda, thefuck, ...)
# lives in shell/common and is sourced at the end.

# ---- History ----
HISTFILE=~/.zsh_history
HISTSIZE=2000
SAVEHIST=2000
setopt APPEND_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE

# ---- Completion ----
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select

# Terminal window title: user@host: dir
precmd() { print -Pn "\e]0;%n@%m: %~\a" }

# ---- Colors & aliases ----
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

# ---- WSL interop ----
# Open a file/URL with the Windows default app.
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

# Convert a Markdown file to .docx with the schoolwork report template.
# Usage: md2docx <file.md>  ->  $WIN/tmp/<file>.docx
md2docx() {
  [[ -f $1 ]] || { echo "usage: md2docx <file.md>" >&2; return 1; }
  local out="${WIN:-/mnt/c/Users/Yolan}/tmp/${${1:t}%.*}.docx"
  pandoc "$1" -o "$out" --reference-doc="$HOME/schoolwork/module_1.dotx" && echo "-> $out"
}

# ---- Node ----
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # loads nvm
# nvm's bash_completion is bash-only and intentionally not loaded.

# OS-independent setup
source "$HOME/.config/zsh/common.zsh"

# CP2K 2026.2 (local CPU build)
source "$HOME/software/cp2k-2026.2/install/cp2k_env"
# Keep total CP2K threads within the 10 physical cores for one or two MPI ranks.
export OMP_NUM_THREADS=4
# Avoid nested BLAS threading; CP2K supplies the outer parallelism.
export OPENBLAS_NUM_THREADS=1
