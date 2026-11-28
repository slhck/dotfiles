# Module: shell
# Installs starship prompt, zsh plugins, and shell tools

install_shell() {
    log "Installing shell environment..."

    _install_starship
    _install_zsh_plugins
    _cleanup_ohmyzsh

    if [[ "$OS" == "linux" ]]; then
        _install_fzf
        _install_forgit
        _install_delta
        _install_zoxide
    fi
}

_install_starship() {
    if is_installed starship; then
        log_success "Starship already installed"
        return
    fi

    if [[ "$OS" == "macos" ]]; then
        # Installed via Brewfile
        log_warning "Starship not found — run 'packages' component first (brew install starship)"
        return
    fi

    # Linux: install via official installer to ~/.local/bin
    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install Starship to ~/.local/bin"
    else
        mkdir -p "$HOME/.local/bin"
        curl -sS https://starship.rs/install.sh | sh -s -- --yes --bin-dir "$HOME/.local/bin"
        log_success "Starship installed to ~/.local/bin"
    fi
}

_install_zsh_plugins() {
    local plugins_dir="$HOME/.zsh/plugins"

    # zsh-autosuggestions
    local autosuggestions_dir="$plugins_dir/zsh-autosuggestions"
    if [[ -d "$autosuggestions_dir" ]]; then
        log_success "zsh-autosuggestions already installed"
    elif [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install zsh-autosuggestions"
    else
        mkdir -p "$plugins_dir"
        git clone https://github.com/zsh-users/zsh-autosuggestions "$autosuggestions_dir"
        log_success "zsh-autosuggestions installed"
    fi

    # zsh-syntax-highlighting
    local highlighting_dir="$plugins_dir/zsh-syntax-highlighting"
    if [[ -d "$highlighting_dir" ]]; then
        log_success "zsh-syntax-highlighting already installed"
    elif [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install zsh-syntax-highlighting"
    else
        mkdir -p "$plugins_dir"
        git clone https://github.com/zsh-users/zsh-syntax-highlighting "$highlighting_dir"
        log_success "zsh-syntax-highlighting installed"
    fi
}

_cleanup_ohmyzsh() {
    local zsh_dir="$HOME/.oh-my-zsh"

    if [[ ! -d "$zsh_dir" ]]; then
        return
    fi

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would remove $zsh_dir (no longer needed)"
    else
        rm -rf "$zsh_dir"
        log_success "Removed $zsh_dir (migrated to standalone setup)"
    fi
}

_install_fzf() {
    if [[ -d "$HOME/.fzf" ]]; then
        log_success "FZF already installed"
        return
    fi

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install FZF"
    else
        git clone --depth 1 https://github.com/junegunn/fzf.git "$HOME/.fzf"
        "$HOME/.fzf/install" --completion --key-bindings --no-update-rc --no-bash --no-fish
        log_success "FZF installed"
    fi
}

_install_zoxide() {
    if is_installed zoxide; then
        log_success "zoxide already installed"
        return
    fi

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install zoxide"
    else
        curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
        log_success "zoxide installed"
    fi
}

# Match the Homebrew version used on macOS.
_install_forgit() {
    local version="26.10.0"
    local plugin_dir="$HOME/.zsh/plugins/forgit"
    if [[ -f "$plugin_dir/forgit.plugin.zsh" ]]; then
        log_success "Forgit already installed"
    elif [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install Forgit $version to $plugin_dir"
    else
        mkdir -p "$(dirname "$plugin_dir")"
        git clone --depth 1 --branch "$version" https://github.com/wfxr/forgit.git "$plugin_dir"
        log_success "Forgit $version installed"
    fi
}

# Used by the shell and agents components; no sudo required.
_install_delta() {
    local version="0.20.1"
    local delta_bin
    delta_bin="$(command -v delta 2>/dev/null || true)"
    [[ -z "$delta_bin" && -x "$HOME/.local/bin/delta" ]] && delta_bin="$HOME/.local/bin/delta"
    if [[ -n "$delta_bin" ]] && [[ "$("$delta_bin" --version 2>/dev/null)" == "delta $version" ]]; then
        log_success "delta $version already installed"
        return
    fi
    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install delta $version to ~/.local/bin"
        return
    fi

    # Debian's git-extras also has a git-delta command; it is not this pager.
    local target archive url tmpdir
    case "$(uname -m)" in
        x86_64) target="x86_64-unknown-linux-musl" ;;
        aarch64) target="aarch64-unknown-linux-gnu" ;;
        *) log_error "Unsupported delta architecture: $(uname -m)"; return 1 ;;
    esac
    archive="delta-$version-$target"
    url="https://github.com/dandavison/delta/releases/download/$version/$archive.tar.gz"
    tmpdir="$(mktemp -d)"
    if curl -fsSL "$url" -o "$tmpdir/delta.tar.gz" && tar xzf "$tmpdir/delta.tar.gz" -C "$tmpdir"; then
        mkdir -p "$HOME/.local/bin"
        # Remove old symlinks rather than following them during installation.
        [[ -L "$HOME/.local/bin/delta" ]] && rm "$HOME/.local/bin/delta"
        install -m 755 "$tmpdir/$archive/delta" "$HOME/.local/bin/delta"
        rm -rf "$tmpdir"
        log_success "delta $version installed to ~/.local/bin"
    else
        rm -rf "$tmpdir"
        log_error "Could not install delta $version"
        return 1
    fi
}
