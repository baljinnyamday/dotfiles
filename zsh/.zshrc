# ~/.zshrc -- symlinked from ~/dotfiles/zsh/.zshrc
# Machine-specific or secret settings (work package index, tokens) go in
# ~/.zshrc.local, which is sourced at the end and never tracked.

# --- PATH ---
typeset -U path fpath                         # drop duplicate entries
if [[ $OSTYPE == darwin* ]]; then
  # .zprofile already runs this for login shells; only needed for non-login shells
  [[ -z $HOMEBREW_PREFIX && -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
  export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
  export PATH="/opt/homebrew/opt/llvm/bin:$PATH"
  export PNPM_HOME="$HOME/Library/pnpm"
else
  export PNPM_HOME="$HOME/.local/share/pnpm"
fi
export PATH="$HOME/.local/bin:$PATH"          # uv, claude, cursor-agent, own scripts
export PATH="$HOME/.opencode/bin:$PATH"

export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# --- Node ---
if (( $+commands[fnm] )); then
  # fnm: cd into a project and Node switches to its .nvmrc (looked up the tree); elsewhere it's
  # `fnm default`. Global npm CLIs (oxlint, mmdc, pyright...) live in one prefix shared by every
  # Node version, so a project pinned to an older Node still has them.
  eval "$(fnm env --use-on-cd --version-file-strategy=recursive --shell zsh)"
  export NPM_CONFIG_PREFIX=$HOME/.local/share/npm-global
  path=($NPM_CONFIG_PREFIX/bin $path)
else
  # nvm (the Mac). Sourcing nvm.sh costs ~1s per shell, so put the default Node on PATH directly
  # and only load nvm itself the first time `nvm` is run.
  export NVM_DIR="$HOME/.nvm"
  () {
    local want=""
    [[ -r $NVM_DIR/alias/default ]] && want=$(<$NVM_DIR/alias/default)
    [[ $want == (node|stable|lts/*) ]] && want=""   # "latest" aliases -> newest installed
    local -a bins=($NVM_DIR/versions/node/v${want#v}*/bin(N/nOn))
    (( $#bins )) && path=($bins[1] $path)
  }
  nvm() {
    unfunction nvm
    # Homebrew, a git clone in ~/.nvm, or the AUR package
    local dir
    for dir in /opt/homebrew/opt/nvm $NVM_DIR /usr/share/nvm; do
      [[ -s $dir/nvm.sh ]] || continue
      . "$dir/nvm.sh"
      [ -s "$dir/etc/bash_completion.d/nvm" ] && . "$dir/etc/bash_completion.d/nvm"
      [ -s "$dir/bash_completion" ] && . "$dir/bash_completion"
      break
    done
    nvm "$@"
  }
fi

# --- History ---
# Big, shared, de-duplicated history; zsh-autosuggestions draws from it
HISTFILE=${ZDOTDIR:-$HOME}/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt extended_history inc_append_history share_history
setopt hist_ignore_all_dups hist_ignore_space hist_reduce_blanks

# --- Completions ---
[ -d "$HOME/.docker/completions" ] && fpath=("$HOME/.docker/completions" $fpath)
# Full compinit scan at most once an hour; otherwise trust the cached dump.
# New tool's completions not showing yet? rm ~/.zcompdump && reload
autoload -Uz compinit
() {
  setopt local_options extended_glob
  local dump=${ZDOTDIR:-$HOME}/.zcompdump
  # compinit leaves an unchanged dump untouched, so touch it or every shell would rescan
  if [[ -n $dump(#qN.mm+60) ]]; then compinit && touch $dump; else compinit -C; fi
}
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
# fzf-tab: Tab shows completions as an fzf list (type to filter). Needs compinit above, and must
# load before the plugins that wrap widgets (autosuggestions, syntax highlighting) further down.
[ -f /usr/share/zsh/plugins/fzf-tab-git/fzf-tab.plugin.zsh ] && source /usr/share/zsh/plugins/fzf-tab-git/fzf-tab.plugin.zsh

# --- Keys ---
# PC-keyboard keys zsh leaves unbound (Home, End, Delete, ctrl+arrows), and Up/Down that search
# history for what's already typed. Each key lists the codes xterm-style terminals send for it.
# Sits before the autosuggestions plugin, which wraps whatever widgets exist when it loads.
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
() {
  local -A keys=(
    '^[[A' up-line-or-beginning-search    '^[OA' up-line-or-beginning-search
    '^[[B' down-line-or-beginning-search  '^[OB' down-line-or-beginning-search
    '^[[H' beginning-of-line  '^[OH' beginning-of-line  '^[[1~' beginning-of-line   # Home
    '^[[F' end-of-line        '^[OF' end-of-line        '^[[4~' end-of-line         # End
    '^[[3~' delete-char       '^[[3;5~' kill-word                                   # Delete, ctrl+Delete
    '^[[1;5C' forward-word    '^[[1;5D' backward-word                               # ctrl+right / left
  )
  local k; for k in ${(k)keys}; do bindkey -M emacs "$k" "${keys[$k]}"; done
}

# --- Shell tools ---
# Prompt lead icon: a duck, or a poop when the last command failed.
# Starship shows it via env_var.PROMPT_ICON.
_prompt_icon() {
  local st=$?
  if (( st )); then PROMPT_ICON=$'\U000F01F7'  # poop
  else PROMPT_ICON=$'\U000F01E5'               # duck
  fi
  export PROMPT_ICON
  return $st
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _prompt_icon
eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
eval "$(direnv hook zsh)"
source <(fzf --zsh)
# After fzf so atuin's Ctrl-R (full-screen history search, synced across machines) wins;
# Up keeps the prefix search bound under Keys; --disable-ai frees `?` for the `??` alias (Claude).
eval "$(atuin init zsh --disable-up-arrow --disable-ai)"

# --- Editor ---
export EDITOR="cursor --wait"
export BAT_THEME="Catppuccin Mocha"   # bat ships it; delta gets the same theme from ~/.gitconfig
export VISUAL="$EDITOR"

# Colima socket (docker-py / testcontainers default to /var/run/docker.sock)
[ -S "$HOME/.colima/default/docker.sock" ] && export DOCKER_HOST="unix://$HOME/.colima/default/docker.sock"

# --- Aliases ---
alias ll="eza -l --icons"
alias la="eza -la --icons"
alias lt="eza -la --icons --sort=age"
alias tree="eza --tree --icons"
alias bta="bat"
alias lg="lazygit"
alias gst="git status"
alias gp="git push"
alias python="python3"
if [[ $OSTYPE == darwin* ]]; then
  alias caff="caffeinate -i"
else
  # caff [cmd...]: keep the machine awake while cmd runs, or until Ctrl-C
  caff() { (( $# )) || set -- sleep infinity; systemd-inhibit --what=idle:sleep --why=caff "$@"; }
  alias zed="zeditor"   # Arch's zed package names the command zeditor
fi
alias cla="claude"
alias zconfig="cursor ~/.zshrc"
alias reload="source ~/.zshrc"
source "${${(%):-%x}:A:h}/aliases.zsh"   # next to the real .zshrc, wherever the repo is cloned

# --- Inline suggestions (Warp/fish-style grey ghost text) ---
# Right arrow or Ctrl+E accepts the whole suggestion.
# History only: the `completion` strategy runs the tab-completer in a pty on every
# keystroke that has no history match, which is what made typing feel laggy.
ZSH_AUTOSUGGEST_STRATEGY=(history)
ZSH_AUTOSUGGEST_MANUAL_REBIND=1   # bind widgets once, not before every prompt
# Homebrew keeps zsh plugins in $HOMEBREW_PREFIX/share/<plugin>, Arch in /usr/share/zsh/plugins/<plugin>
_zsh_plugin() {
  local dir
  for dir in ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/share} /usr/share/zsh/plugins; do
    [ -f "$dir/$1/$1.zsh" ] && { source "$dir/$1/$1.zsh"; return; }
  done
}
_zsh_plugin zsh-autosuggestions

# --- Syntax highlighting: green = command exists, red = it doesn't, underlined = path exists ---
# Must be sourced after every other plugin, which is why it sits here.
ZSH_HIGHLIGHT_MAXLENGTH=300   # it re-parses the whole line per keystroke; skip huge pastes
_zsh_plugin zsh-syntax-highlighting
unfunction _zsh_plugin

# Run a command on launch: open --env AUTORUN=claude -na Ghostty --args --working-directory=DIR
# (Linux: AUTORUN=claude ghostty --working-directory=DIR)
[[ -n "$AUTORUN" ]] && { cmd="$AUTORUN"; unset AUTORUN; eval "$cmd"; }

# --- Machine-specific overrides (not tracked) ---
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"

ccw() { CLAUDE_CONFIG_DIR="$HOME/.ccw" claude "$@"; }

# Dedupe once more: `export PATH=...` lines bypass typeset -U (.zprofile also adds ~/.local/bin)
path=($path)

