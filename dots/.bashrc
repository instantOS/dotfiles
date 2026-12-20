#!/usr/bin/env bash
# ~/.bashrc — Bash counterpart of ~/.zshrc

export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"

# Cargo bin is added to PATH below (the .zshenv equivalent)
export OPENCODE_ENABLE_EXA=1

_path_prepend() {
    case ":$PATH:" in
        *":$1:"*) ;;
        *) PATH="$1${PATH:+:$PATH}" ;;
    esac
}
_path_prepend "$HOME/.cargo/bin"
_path_prepend "$HOME/.local/bin"
_path_prepend "$HOME/node_modules/.bin"
# Tool shims make managed commands available before mise activation.
_path_prepend "$HOME/.local/share/mise/shims"
export PATH

export FZF_DEFAULT_OPTS=" \
--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 \
--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 \
--color=selected-bg:#45475a \
--multi"

set -o emacs

export EDITOR=nvim
export ANSIBLE_VAULT_PASSWORD_FILE="/tmp/ansible-vault-pass.$USER"

alias anspass="bash $HOME/.paperbenni/ansible-vault-agent.sh"
alias g=git
alias i=ins
alias j=just
alias lg=lazygit
alias open="xdg-open"
alias v=nvim
alias vv="nvim ."

alias hr="herdr"
alias hrr='herdr --remote'
alias oc="opencode2"

# yazi wrapper which keeps cwd
y() {
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

# bun
export BUN_INSTALL="$HOME/.bun"
_path_prepend "$BUN_INSTALL/bin"
export PATH
unset -f _path_prepend

command_not_found_handle() {
    if command -v commandfinder >/dev/null 2>&1; then
        commandfinder "$@"
    else
        printf "bash: %s: command not found\n" "$1" >&2
        return 127
    fi
}

# Cache tool-generated init scripts (Bash counterpart of _zsh_cached_init).
_bash_cached_init() {
    local name=$1 executable
    local cache_dir=${XDG_CACHE_HOME:-$HOME/.cache}/bash/init
    local cache=$cache_dir/$name.bash
    local tool_config=${XDG_CONFIG_HOME:-$HOME/.config}/$name/config.toml
    local tool_config_flat=${XDG_CONFIG_HOME:-$HOME/.config}/$name.toml
    # Hot path: source the cached script without forking anything.
    if [[ -s $cache && $cache -nt ${BASH_SOURCE[0]} \
       && ( ! -e $tool_config || $cache -nt $tool_config ) \
       && ( ! -e $tool_config_flat || $cache -nt $tool_config_flat ) ]]; then
        source "$cache"
        return
    fi
    executable=$(type -P -- "$2") || return 127
    shift 2
    if [[ $executable == "$HOME/.local/share/mise/shims/"* ]]; then
        executable=$(command mise which "$name") || return
    fi
    executable=$(readlink -f -- "$executable") || return
    command mkdir -p "$cache_dir" || return
    local tmp=$cache.$$.tmp
    if "$executable" "$@" >| "$tmp" 2>/dev/null && [[ -s $tmp ]]; then
        command mv -f "$tmp" "$cache" || return
    else
        command rm -f -- "$tmp"
        return 1
    fi
    source "$cache"
}

# If not running interactively, don't do anything else
[[ $- != *i* ]] && return

# ble.sh: install via mise if missing, source early (attach at end of file)
_ble_sh="$HOME/.local/share/mise/installs/http-ble-sh/latest/ble.sh"
if [[ ! -r $_ble_sh ]]; then
    echo "ble.sh not found. Installing via mise..."
    mise use -g "http:ble.sh[url=https://github.com/akinomyoga/ble.sh/releases/download/nightly/ble-nightly.tar.xz]@nightly"
fi
[[ -r $_ble_sh ]] && source -- "$_ble_sh" --attach=none
unset _ble_sh

# History: append per prompt and share between sessions.
# PROMPT_COMMAND drops SteamOS's holo payload so it cannot overwrite Starship's PS1 after ble.sh PRECMD hooks.
shopt -s histappend checkwinsize
HISTCONTROL=ignoreboth
HISTSIZE=100000
HISTFILESIZE=200000
PROMPT_COMMAND="history -a"

# Readline fallback settings (ble.sh has its own keymaps and completion)
if [[ -z ${BLE_VERSION-} ]]; then
    bind 'set show-all-if-ambiguous on'
    bind 'set completion-ignore-case on'
    bind 'set colored-stats on'
    bind '"\e[A": history-search-backward'
    bind '"\e[B": history-search-forward'
fi

# Sheldon plugin manager (Bash config; zsh uses plugins.toml)
if ! command -v sheldon >/dev/null 2>&1; then
    echo "Sheldon not found. Installing via mise..."
    mise use -g sheldon
    eval "$(mise env --shell bash)"
fi
export SHELDON_CONFIG_FILE="$HOME/.config/sheldon/plugins.bash.toml"
export SHELDON_DATA_DIR="$HOME/.local/share/sheldon-bash"
_sheldon_cache="$HOME/.config/sheldon/source.bash"
if [[ ! -s "$_sheldon_cache" \
   || "$SHELDON_CONFIG_FILE" -nt "$_sheldon_cache" \
   || "$SHELDON_DATA_DIR/plugins.lock" -nt "$_sheldon_cache" ]]; then
    _sheldon_tmp=$(mktemp)
    if sheldon --quiet source >| "$_sheldon_tmp" && [[ -s "$_sheldon_tmp" ]]; then
        mv -f "$_sheldon_tmp" "$_sheldon_cache"
    else
        rm -f -- "$_sheldon_tmp"
    fi
fi
[[ -s "$_sheldon_cache" ]] && source "$_sheldon_cache"
unset _sheldon_cache _sheldon_tmp

# Activate last: PATH is final before mise captures it.
eval "$(mise activate bash)"

# Attach ble.sh after all shell setup (it was sourced with --attach=none above).
[[ ! ${BLE_VERSION-} ]] || ble-attach
