# ble.sh user configuration (sourced when ble.sh loads)

# System bash-completion before fzf integration (required by ble.sh)
if ! declare -F _init_completion >/dev/null 2>&1; then
    if [[ -r /usr/share/bash-completion/bash_completion ]]; then
        source /usr/share/bash-completion/bash_completion
    elif [[ -r /etc/profile.d/bash_completion.sh ]]; then
        source /etc/profile.d/bash_completion.sh
    fi
fi

# fzf integration for ble.sh (do not also run `fzf --bash` while ble.sh is active)
ble-import -d integration/fzf-completion
ble-import -d integration/fzf-key-bindings

# Lazy-load Atuin after the first prompt; it registers its ble autocomplete source when loaded
ble/util/idle.push '_bash_cached_init atuin atuin init bash'
