# Module: dotfiles
# Copies configuration files to home directory with backups

install_dotfiles() {
    log "Installing dotfiles..."

    local files=(
        "gitconfig:.gitconfig"
        "gitignore:.gitignore"
        "pdbrc:.pdbrc"
        "pypirc:.pypirc"
        "tmux.conf:.tmux.conf"
        "vimrc:.vimrc"
        "Rprofile:.Rprofile"
        "ripgreprc:.ripgreprc"
    )

    for mapping in "${files[@]}"; do
        local src="${mapping%%:*}"
        local dst="${mapping##*:}"
        _copy_dotfile "$src" "$dst"
    done

    _install_zshrc
    _install_zsh_aliases
    _install_ghostty_config
    _install_glow_config
    _install_starship_config
}

_install_starship_config() {
    local src_path="$SCRIPT_DIR/starship/starship.toml"
    local dst_path="$HOME/.config/starship.toml"

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would copy: starship/starship.toml -> $dst_path"
        return
    fi

    mkdir -p "$HOME/.config"
    backup_file "$dst_path"
    cp "$src_path" "$dst_path"
    log_success "Installed: starship config"
}

_install_glow_config() {
    local src_path="$SCRIPT_DIR/glow/github-dark.json"
    local dst_dir config_path style_path

    if [[ "$OS" == "macos" ]]; then
        dst_dir="$HOME/Library/Preferences/glow"
    else
        dst_dir="$HOME/.config/glow"
    fi
    config_path="$dst_dir/glow.yml"
    style_path="$dst_dir/github-dark.json"

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install glow config and GitHub Dark style to $dst_dir"
        return
    fi

    mkdir -p "$dst_dir"
    backup_file "$config_path"
    backup_file "$style_path"
    cp "$src_path" "$style_path"
    cat >"$config_path" <<EOF
# GitHub Dark-inspired Glow configuration
style: "$style_path"
pager: false
width: 0
all: false
showLineNumbers: false
preserveNewLines: true
EOF
    log_success "Installed glow config and GitHub Dark style"
}

_copy_dotfile() {
    local src="$1"
    local dst="$2"
    local src_path="$SCRIPT_DIR/$src"
    local dst_path="$HOME/$dst"

    backup_file "$dst_path"

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would copy: $src -> $dst"
    else
        cp "$src_path" "$dst_path"
        log_success "Installed: $dst"
    fi
}

_install_zshrc() {
    local zshrc_dst="$HOME/.zshrc"
    local os_marker="# === OS-SPECIFIC CONFIG ==="

    backup_file "$zshrc_dst"

    # Always keep a .zshrc.pre-bootstrap copy for easy rollback
    if [[ -f "$zshrc_dst" && ! -L "$zshrc_dst" ]]; then
        if [[ "$DRY_RUN" == "true" ]]; then
            log_dry "Would backup: $zshrc_dst -> $zshrc_dst.pre-bootstrap"
        else
            cp -p "$zshrc_dst" "$zshrc_dst.pre-bootstrap"
            log_success "Backed up: .zshrc -> .zshrc.pre-bootstrap"
        fi
    fi

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would create: .zshrc (with OS-specific config)"
        return
    fi

    cp "$SCRIPT_DIR/zshrc" "$zshrc_dst"

    # Append OS-specific config only if marker not present (idempotency)
    if ! grep -q "$os_marker" "$zshrc_dst" 2>/dev/null; then
        {
            echo ""
            echo "$os_marker"
            if [[ "$OS" == "macos" ]]; then
                cat "$SCRIPT_DIR/zshrc.osx"
            elif [[ "$OS" == "linux" ]]; then
                cat "$SCRIPT_DIR/zshrc.linux"
            fi
        } >> "$zshrc_dst"
    fi

    log_success "Installed: .zshrc"
}

_install_ghostty_config() {
    local src_path="$SCRIPT_DIR/ghostty/config"

    local dst_dir
    if [[ "$OS" == "macos" ]]; then
        dst_dir="$HOME/Library/Application Support/com.mitchellh.ghostty"
    else
        dst_dir="$HOME/.config/ghostty"
    fi
    local dst_path="$dst_dir/config"

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would copy: ghostty/config -> $dst_path"
        return
    fi

    mkdir -p "$dst_dir"
    backup_file "$dst_path"
    cp "$src_path" "$dst_path"
    log_success "Installed: ghostty config"
}

_install_zsh_aliases() {
    local src_dir="$SCRIPT_DIR/zsh/plugins"
    local dst_dir="$HOME/.zsh/aliases"

    if [[ ! -d "$src_dir" ]]; then
        log_warning "zsh alias files not found in repo"
        return
    fi

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would copy zsh alias files to $dst_dir"
        return
    fi

    mkdir -p "$dst_dir"
    local count=0
    for file in "$src_dir"/*.zsh; do
        [[ -f "$file" ]] || continue
        backup_file "$dst_dir/$(basename "$file")"
        cp "$file" "$dst_dir/"
        count=$((count + 1))
    done
    log_success "Installed $count zsh alias files to $dst_dir"
}
