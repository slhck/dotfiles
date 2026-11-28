# -----------------------------------------------
# Set up the Environment
# -----------------------------------------------

EDITOR=vim
PAGER=less
COLORTERM=yes
if [[ "$TERM_PROGRAM" == "ghostty" ]]; then
    TERM=xterm-256color
fi
PATH=/opt/homebrew/bin:$HOME/bin:$HOME/.bin:$HOME/.local/bin:/usr/local/bin:/usr/local/sbin:/usr/texbin:/usr/bin:/usr/sbin:/bin:/sbin:$PATH
# de-dupe path, https://unix.stackexchange.com/a/149054/5893
PATH="$(perl -e 'print join(":", grep { not $seen{$_}++ } split(/:/, $ENV{PATH}))')"

HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
RIPGREP_CONFIG_PATH=$HOME/.ripgreprc

export TERM EDITOR PAGER DISPLAY LS_COLORS COLORTERM PATH HISTFILE HISTSIZE SAVEHIST RIPGREP_CONFIG_PATH

# set locale if needed
export LC_ALL=en_US.UTF-8
export LANG=en_US.UTF-8

# (plugins and aliases are loaded after compinit — see below)

# -----------------------------------------------
#  Keybindings
# -----------------------------------------------

# Force emacs keymap (zsh defaults to vi when EDITOR contains 'vi')
bindkey -e

# Treat /, ., and - as word separators so Option-Left/Right stops at
# each component of URLs and file paths
WORDCHARS=${WORDCHARS//[\/.-]}

bindkey '^[[1;9C' forward-word
bindkey '^[[1;9D' backward-word
bindkey '^[[1;3C' forward-word
bindkey '^[[1;3D' backward-word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^W' vi-backward-kill-word
bindkey '^f' vi-forward-word
bindkey '^b' vi-backward-word

# -----------------------------------------------
# Load zsh modules
# -----------------------------------------------

# Cache brew prefix to avoid repeated slow calls
if type brew &>/dev/null; then
  HOMEBREW_PREFIX="${HOMEBREW_PREFIX:-$(brew --prefix)}"
  FPATH=$HOMEBREW_PREFIX/share/zsh/site-functions:$FPATH
fi
# llm completions (if installed)
[[ -f ~/.zsh/llm-zsh-plugin/llm.plugin.zsh ]] && source ~/.zsh/llm-zsh-plugin/llm.plugin.zsh
[[ -d ~/.zsh/llm-zsh-plugin/completions ]] && FPATH=~/.zsh/llm-zsh-plugin/completions:$FPATH
# zmv is a batch file rename tool; e.g. zmv '(*).text' '$1.txt'
autoload zmv

# -----------------------------------------------
# Completions (must come after all FPATH modifications)
# -----------------------------------------------

autoload -Uz compinit
zmodload zsh/complist
# Only regenerate .zcompdump once a day for speed
if [[ -n ~/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu select

# -----------------------------------------------
# Aliases from oh-my-zsh plugins (standalone)
# -----------------------------------------------

[[ -f ~/.zsh/aliases/git.zsh ]] && source ~/.zsh/aliases/git.zsh
[[ -f ~/.zsh/aliases/docker.zsh ]] && source ~/.zsh/aliases/docker.zsh
[[ -f ~/.zsh/aliases/docker-compose.zsh ]] && source ~/.zsh/aliases/docker-compose.zsh

# -----------------------------------------------
# Set up zsh autocompletions
# -----------------------------------------------

# Case-insensitive completion
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# General completion technique
zstyle ':completion:*' completer _complete _correct _approximate _prefix
zstyle ':completion::prefix-1:*' completer _complete
zstyle ':completion:incremental:*' completer _complete _correct
zstyle ':completion:predict:*' completer _complete

# Completion caching
zstyle ':completion::complete:*' use-cache 1
zstyle ':completion::complete:*' cache-path ~/.zsh/cache/$HOST

# Expand partial paths
zstyle ':completion:*' expand 'yes'
zstyle ':completion:*' squeeze-slashes 'yes'

# Don't complete backup files as executables
zstyle ':completion:*:complete:-command-::commands' ignored-patterns '*\~'

# Separate matches into groups
zstyle ':completion:*:matches' group 'yes'

# Describe each match group.
zstyle ':completion:*:descriptions' format "%B%d%b"

# Messages/warnings format
zstyle ':completion:*:messages' format '%B%U%d%u%b'
zstyle ':completion:*:warnings' format '%B%Uno match for: %d%u%b'

# Describe options in full
zstyle ':completion:*:options' description 'yes'
zstyle ':completion:*:options' auto-description '%d'

# History
zstyle ':completion:*:history-words' stop yes
zstyle ':completion:*:history-words' remove-all-dups yes
zstyle ':completion:*:history-words' list false
zstyle ':completion:*:history-words' menu yes

# -----------------------------------------------
# Set zsh options
# -----------------------------------------------

setopt \
  auto_cd \
  no_beep \
  correct \
  auto_list \
  auto_menu \
  auto_pushd \
  complete_in_word \
  extended_glob \
  extended_history \
  hist_expire_dups_first \
  hist_ignore_dups \
  hist_ignore_space \
  share_history \
  zle

unsetopt \
  correct_all \
  hist_verify

# Ununsed
# glob_complete \
# setopt complete_aliases

# -----------------------------------------------
# Shell Aliases
# -----------------------------------------------

## Directory Navigation
alias ...='cd ../..'
alias ....='cd ../../..'

## Command Aliases
alias x=exit
alias c=clear
alias s=screen
alias t=tmux
alias ta='tmux a'
alias tls='tmux ls'
alias vi='vim'
#alias ls='ls --color=auto -F'
#alias l='ls -lAF --color=auto'
alias zrc='vim ~/.zshrc'
alias e='smartextract'
alias pie='perl -pi -e'

## Listings
alias ll='ls -l'
alias la='ls -a'
alias lla='ls -la'
alias llha='ls -lha'

## ZMV-specific
alias zcp='zmv -C'
alias zln='zmv -L'
alias mmv='noglob zmv -W'

## Pipe Aliases (Global)
alias -g L='|less'
alias -g G='|grep'
alias -g T='|tail'
alias -g H='|head'
alias -g W='|wc -l'
alias -g S='|sort'

## Special Root Aliases
[ $UID = 0 ] && \
  alias m='make' && \
  alias mi='make install' && \
  alias rm='rm -i' && \
  alias mv='mv -i' && \
  alias cp='cp -i'

## Git
alias gcam='git add -A && git commit -m "update" && git pull --rebase && git push --all'
alias gups='git submodule update --rebase --remote --init --recursive'
alias gcane='git add -A && git commit --amend --no-edit'
alias gpa='git push --all && git push --tags'
alias git-update-fork='git fetch upstream && git checkout master && git merge upstream/master'
alias grsh='git reset --soft "HEAD^"'

# Agents
alias cx='codex --sandbox danger-full-access --ask-for-approval on-request --add-dir "$PWD/.git" --add-dir "$HOME/Library/Caches/Yarn" --add-dir "$HOME/.yarn" -c sandbox_workspace_write.network_access=true -c approvals_reviewer=auto_review'
alias cl='claude --permission-mode auto'

# -----------------------------------------------
#  User-defined Functions
# -----------------------------------------------

# Run Google Workspace CLI with isolated personal credentials.
gwsp() {
  GOOGLE_WORKSPACE_CLI_CONFIG_DIR="$HOME/.config/gws-personal" command gws "$@"
}

# check the weather
weather() {
  curl v2.wttr.in
}
# mkdir and cd there
mc() {
  mkdir -p "$*" && cd "$*" || return
}

# Usage: smartextract <file>
# Description: extracts archived files / mounts disk images
# Note: .dmg/hdiutil is Mac OS X-specific.
smartextract () {
    if [ -f "$1" ]; then
        case $1 in
            *.tar.bz2)  tar -jxvf "$1"        ;;
            *.tar.gz)   tar -zxvf "$1"        ;;
            *.tar.xz)   tar -Jxvf "$1"        ;;
            *.bz2)      bunzip2 "$1"          ;;
            *.dmg)      hdiutil mount "$1"    ;;
            *.gz)       gunzip "$1"           ;;
            *.rar)      unrar x "$1"          ;;
            *.tar)      tar -xvf "$1"         ;;
            *.tbz2)     tar -jxvf "$1"        ;;
            *.tgz)      tar -zxvf "$1"        ;;
            *.zip)      unzip "$1"            ;;
            *.Z)        uncompress "$1"       ;;
            *.7z)       7z x "$1"             ;;
            *)          echo "'$1' cannot be extracted/mounted via smartextract()" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

psgrep() {
    if [ ! -z $1 ] ; then
        echo "Grepping for processes matching $1..."
        ps aux | grep $1 | grep -v grep
    else
        echo "!! Need name to grep for"
    fi
}

embed-fonts() {
  # http://stackoverflow.com/q/2670809/
  if [ "$#" -ne 2 ]; then
    echo "Usage: embed-fonts <input> <output>" && return
  fi
  gs \
   -dCompatibilityLevel=1.4 \
   -dPDFSETTINGS=/default \
   -dCompressFonts=true \
   -dSubsetFonts=true \
   -dNOPAUSE \
   -dBATCH \
   -dQUIET \
   -sDEVICE=pdfwrite \
   -sOutputFile="$2" \
   -c "<</NeverEmbed [ ]>> setdistillerparams" \
   -f "$1"
}

compress-pdf() {
  # /screen selects low-resolution output similar to the Acrobat Distiller "Screen Optimized" setting.
  # /ebook selects medium-resolution output similar to the Acrobat Distiller "eBook" setting.
  # /printer selects output similar to the Acrobat Distiller "Print Optimized" setting.
  # /prepress selects output similar to Acrobat Distiller "Prepress Optimized" setting.
  # /default selects output intended to be useful across a wide variety of uses, possibly at the expense of a larger output file.
  #
  # You can add this as a macOS Automator action, see "workflows/Compress PDF"
  if [ "$#" -ne 3 ]; then
    echo "Usage: compress-pdf <input> <preset> <output>"
    echo ""
    echo "<preset>: one of [screen|ebook|printer|prepress|default]"
    return
  fi
  gs \
  -dCompatibilityLevel=1.4 \
  -dPDFSETTINGS=/"$2" \
  -dNOPAUSE \
  -dBATCH \
  -dQUIET \
  -sDEVICE=pdfwrite \
  -sOutputFile="$3" \
  -f "$1"
}

doc-to-json() {
  # convert a document to a valid JSON string in GFM format
  pandoc "$1" -t gfm-raw_html --wrap=preserve -o - | python -c 'import json; import sys; print(json.dumps(sys.stdin.read()))'
}

# select a directory and cd to it upon exit
# based on: https://news.ycombinator.com/item?id=32106770
fcd() {
  local dir;

  while true; do
    # exit with ^D
    dir="$(ls -a1p | grep '/$' | grep -v '^./$' | fzf --reverse --no-multi --preview 'pwd' --preview-window=up,1,border-none --no-info)"
    if [[ -z "${dir}" ]]; then
      break
    else
      cd "${dir}"
    fi
  done
}

# fco - checkout git branch/tag
fco() {
  local tags branches target
  branches=$(
    git --no-pager branch --all \
      --format="%(if)%(HEAD)%(then)%(else)%(if:equals=HEAD)%(refname:strip=3)%(then)%(else)%1B[0;34;1mbranch%09%1B[m%(refname:short)%(end)%(end)" \
    | sed '/^$/d') || return
  tags=$(
    git --no-pager tag | awk '{print "\x1b[35;1mtag\x1b[m\t" $1}') || return
  target=$(
    (echo "$branches"; echo "$tags") |
    fzf --no-hscroll --no-multi -n 2 \
        --ansi) || return
  git checkout $(awk '{print $2}' <<<"$target" )
}

# Use fd and fzf to get the args to a command.
# Works only with zsh
# Examples:
# f mv          # select files, then add destination
# f wc -l       # command with flags
# f vim -- .ts  # args after -- go to fd (e.g., extension filter)
# fm rm         # non-recursive (current dir only)
f() {
    local cmd_args=()
    while [[ $# -gt 0 && "$1" != "--" ]]; do
        cmd_args+=("$1")
        shift
    done
    [[ "$1" == "--" ]] && shift
    sels=( "${(@f)$(fd "${fd_default[@]}" "$@" | fzf -m)}" )
    test -n "$sels" && print -z -- "${cmd_args[*]} ${sels[@]:q:q}"
}

# Like f, but not recursive.
fm() {
    local cmd_args=()
    while [[ $# -gt 0 && "$1" != "--" ]]; do
        cmd_args+=("$1")
        shift
    done
    f "${cmd_args[@]}" -- --max-depth 1 "$@"
}

# Fuzzy-select one or more files and copy their absolute paths
# (newline-delimited) to the system clipboard. Extra args are passed to fd.
fyp() {
    local sels
    sels=$(fd -a "${fd_default[@]}" "$@" | fzf -m) || return
    [[ -z "$sels" ]] && return
    if command -v pbcopy &>/dev/null; then
        print -r -- "$sels" | pbcopy
    elif command -v wl-copy &>/dev/null; then
        print -r -- "$sels" | wl-copy
    elif command -v xclip &>/dev/null; then
        print -r -- "$sels" | xclip -selection clipboard
    else
        echo "fyp: no clipboard tool found (need pbcopy, wl-copy, or xclip)" >&2
        return 1
    fi
    echo "copied $(print -r -- "$sels" | grep -c .) path(s) to clipboard"
}

# shortcut to bump a file containing just a version number
semver-bump() {
  local file="$1"
  local version=$(cat "$file" | tr -d '[:space:]')
  local bumpType="${2:-patch}"
  semver bump "$bumpType" "$version" > "$file"
}

# generate a random password
pw() {
  pwgen -y 24 -1 "$@"
}

# encrypt a file with AES256 via gpg, producing <file>.gpg
# Uses $GPG_PASSPHRASE if set (non-interactive); otherwise prompts interactively.
encrypt() {
  if [ "$#" -lt 1 ]; then
    echo "Usage: encrypt <file> [<file> ...]" && return 1
  fi
  local f
  for f in "$@"; do
    if [ ! -f "$f" ]; then
      echo "encrypt: '$f' is not a valid file" >&2
      continue
    fi
    if [ -n "$GPG_PASSPHRASE" ]; then
      gpg --batch --yes --pinentry-mode loopback --passphrase-fd 3 \
        --cipher-algo AES256 -c -o "$f.gpg" "$f" 3<<<"$GPG_PASSPHRASE"
    else
      gpg --yes --cipher-algo AES256 -c -o "$f.gpg" "$f"
    fi
  done
}

# -----------------------------------------------
#  Color for ls
# -----------------------------------------------

export CLICOLOR=1
export LS_COLORS='no=00:fi=00:di=00;36:ln=01;36:pi=40;33:so=01;35:bd=40;33;01:cd=40;33;01:or=40;31;01:ex=01;32:*.tar=01;31:*.tgz=01;31:*.bz2=01;31:*.arj=01;31:*.taz=01;31:*.lzh=01;31:*.zip=01;31:*.z=01;31:*.Z=01;31:*.gz=01;31:*.sit=01;31:*.hqx=01;31:*.jpg=01;35:*.png=01;35:*.gif=01;35:*.bmp=01;35:*.tif=01;35:*.tiff=01;35:*.png=01;35:*.mpg=01;35:*.avi=01;35:*.mov=01;35:*.app=01;33:*.c=00;33:*.php=00;33:*.pl=00;33:*.cgi=00;33:'
export LSCOLORS=gxfxbEaEBxxEhEhBaDaCaD

# -----------------------------------------------
#  rbenv
# -----------------------------------------------

if [ -d "$HOME/.rbenv" ]; then
  export PATH="$HOME/.rbenv/bin:$HOME/.rbenv/plugins/ruby-build/bin:$PATH"
  if which rbenv > /dev/null; then eval "$(rbenv init - zsh)"; fi
fi


# -----------------------------------------------
# fzf
# -----------------------------------------------
# Homebrew provides the fzf shell integration on macOS.  Prefer it over the
# legacy ~/.fzf.zsh loader, which is not created by `brew install fzf`.
if [[ -r "${HOMEBREW_PREFIX:-}/opt/fzf/shell/key-bindings.zsh" ]]; then
  [[ $- == *i* ]] && source "${HOMEBREW_PREFIX}/opt/fzf/shell/completion.zsh"
  source "${HOMEBREW_PREFIX}/opt/fzf/shell/key-bindings.zsh"
elif [[ -r ~/.fzf.zsh ]]; then
  source ~/.fzf.zsh
fi

# Forgit overrides the plain Git aliases (glo, gd, etc.).
forgit_rebase=grbi
if [[ -r "${HOMEBREW_PREFIX:-}/share/forgit/forgit.plugin.zsh" ]]; then
  source "${HOMEBREW_PREFIX}/share/forgit/forgit.plugin.zsh"
elif [[ -r "$HOME/.zsh/plugins/forgit/forgit.plugin.zsh" ]]; then
  source "$HOME/.zsh/plugins/forgit/forgit.plugin.zsh"
fi

# -----------------------------------------------
# NVM
# -----------------------------------------------

export NVM_DIR="$HOME/.nvm"
# nvm 0.40.7 strips comments from its alias files with ${line%%#*}. zsh rejects
# that pattern while extended_glob is on (set further up in this file), so
# nvm_alias dies with "bad pattern: #*", nvm never activates a node version, and
# node/npm/yarn are missing from PATH entirely. Load nvm, and call it, with the
# option switched off locally.
if [ -s "$NVM_DIR/nvm.sh" ]; then
  () {
    setopt local_options no_extended_glob
    \. "$NVM_DIR/nvm.sh"
  }
  if (( $+functions[nvm] )); then
    functions[_nvm_real]=$functions[nvm]
    nvm() {
      setopt local_options no_extended_glob
      _nvm_real "$@"
    }
  fi
fi

# -----------------------------------------------
# Homebrew
# -----------------------------------------------

alias bubu='brew update && brew upgrade'

# Remove Git completion that Homebrew ships
[[ -f /usr/local/share/zsh/site-functions/_git ]] && \
  rm  -f /usr/local/share/zsh/site-functions/_git


# -----------------------------------------------
# Pyenv
# -----------------------------------------------

export PATH="${HOME}/.pyenv/bin:$PATH"
if which pyenv > /dev/null; then
    eval "$(pyenv init --path)"
    eval "$(pyenv init -)"
fi

# -----------------------------------------------
# uv fix
# https://github.com/astral-sh/uv/issues/8432#issuecomment-2453494736
# -----------------------------------------------
_uv_run_mod() {
    if [[ "$words[2]" == "run" && "$words[CURRENT]" != -* ]]; then
        _arguments '*:filename:_files'
    else
        _uv "$@"
    fi
}
compdef _uv_run_mod uv

# -----------------------------------------------
# safe-chain (supply chain security)
# -----------------------------------------------

[[ -f ~/.safe-chain/scripts/init-posix.sh ]] && source ~/.safe-chain/scripts/init-posix.sh

# -----------------------------------------------
# Zsh plugins
# -----------------------------------------------

[[ -f ~/.zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && \
  source ~/.zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
# syntax-highlighting must be sourced last
[[ -f ~/.zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
  source ~/.zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# -----------------------------------------------
# Starship prompt
# -----------------------------------------------

command -v starship &>/dev/null && eval "$(starship init zsh)"

# -----------------------------------------------
# direnv (per-project environments)
# -----------------------------------------------

command -v direnv &>/dev/null && eval "$(direnv hook zsh)"

# -----------------------------------------------
# Local overrides (not tracked by dotfiles repo)
# -----------------------------------------------

[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# END: Global configuration file
