# ~/.zshrc — interactive zsh configuration for macOS.

# system
alias ls='ls -G'
alias ll='ls -lh'

# Create and edit prompt.txt in the current directory
pt() {
    touch prompt.txt && nvim prompt.txt
}

# Homebrew
eval "$(/opt/homebrew/bin/brew shellenv zsh)"

# Roundtable UI shortcut
rtui() {
    conda activate roundtable && roundtable-ui
}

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

# neovim
alias v=nvim
alias vi=nvim
alias vim=nvim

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

# terminal proxy toggle (proxy on / proxy off)
[ -f "$HOME/code/sorting_hat/proxy-lab/proxy.sh" ] && source "$HOME/code/sorting_hat/proxy-lab/proxy.sh"
