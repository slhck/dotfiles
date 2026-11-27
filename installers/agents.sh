# Module: agents
# Installs AI coding agents and shared agent skills

install_agents() {
    log "Installing AI coding agents..."

    # Claude Code, Codex, pi, and herdr are installed via their official
    # install scripts (not Homebrew or npm) on both macOS and Linux.
    _install_claude_code
    _install_claude_md
    _install_claude_hooks
    _install_claude_mods
    _install_claude_settings
    _install_codex
    _install_codex_settings
    _install_codex_md
    _install_pi_agent
    _install_herdr
    _install_herdr_plugins
    _install_herdr_renderers
    _install_kitten
    _install_herdr_config
    _install_herdr_app
    _install_herdr_app_config

    # Gemini CLI has no Homebrew cask on Linux, so install it via npm there.
    # On macOS it comes from the Brewfile (packages component).
    if [[ "$OS" == "linux" ]]; then
        _install_gemini_cli
    fi

    _install_agent_skills
}

_install_claude_code() {
    if is_installed claude; then
        log_success "Claude Code already installed"
        return
    fi

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install Claude Code via install script"
    else
        curl -fsSL https://claude.ai/install.sh | bash
        log_success "Claude Code installed"
    fi
}

# Deploys the global Claude instructions (CLAUDE.md) to ~/.claude. This file is
# user-authored — Claude doesn't write to it — so a plain copy with a backup is
# fine. Edit the repo copy (claude/CLAUDE.md) and re-run to update.
_install_claude_md() {
    local src="$SCRIPT_DIR/claude/CLAUDE.md"
    local dst="$HOME/.claude/CLAUDE.md"

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install global Claude instructions: CLAUDE.md -> $dst"
        return
    fi

    mkdir -p "$HOME/.claude"
    backup_file "$dst"
    cp "$src" "$dst"
    log_success "Installed global Claude instructions: CLAUDE.md"
}

# Deploys Claude Code hooks tracked in the repo and registers them in the
# global settings. Currently just block-rg-replace.py, which stops Claude from
# misusing `rg -r` (ripgrep's replace flag) when it means recursion.
_install_claude_hooks() {
    local hooks_src="$SCRIPT_DIR/claude/hooks"
    local hooks_dst="$HOME/.claude/hooks"
    local settings="$HOME/.claude/settings.json"
    local hook_cmd="~/.claude/hooks/block-rg-replace.py"

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install Claude Code hook: block-rg-replace.py -> $hooks_dst"
        log_dry "Would register hook in $settings (PreToolUse / Bash)"
        return
    fi

    mkdir -p "$hooks_dst"
    cp "$hooks_src/block-rg-replace.py" "$hooks_dst/block-rg-replace.py"
    chmod +x "$hooks_dst/block-rg-replace.py"
    log_success "Installed Claude Code hook: block-rg-replace.py"

    if ! is_installed jq; then
        log_warning "jq not available — skipped registering hook in settings.json (add it manually)"
        return
    fi

    # Start from an empty object if there are no settings yet
    [[ -f "$settings" ]] || echo '{}' > "$settings"

    # Idempotently add the hook to the PreToolUse "Bash" matcher group without
    # touching any other settings (model, plugins, etc. are managed by Claude).
    local tmp
    tmp="$(mktemp)"
    if jq --arg cmd "$hook_cmd" '
        .hooks //= {}
        | .hooks.PreToolUse //= []
        | (if any(.hooks.PreToolUse[]; .matcher == "Bash") then .
           else .hooks.PreToolUse += [{matcher: "Bash", hooks: []}] end)
        | .hooks.PreToolUse |= map(
            if .matcher == "Bash" then
              .hooks = ((.hooks // [])
                        | if any(.[]; .command == $cmd) then .
                          else . + [{type: "command", command: $cmd}] end)
            else . end)
    ' "$settings" > "$tmp" 2>/dev/null; then
        mv "$tmp" "$settings"
        log_success "Registered block-rg-replace hook in settings.json"
    else
        rm -f "$tmp"
        log_warning "Could not update settings.json automatically (left unchanged)"
    fi
}

# Deploys Claude Code mods from claude/mods/ to ~/.claude/skills/<name>, where
# Claude Code loads them as plugins in every session. Currently just no-email
# (vendored from github.com/AlexErrant/claude-code-no-email at 06ddeb6), which
# removes the user's email address from the context Claude Code attaches.
_install_claude_mods() {
    local mods_src="$SCRIPT_DIR/claude/mods"
    local skills_dst="$HOME/.claude/skills"
    local mod name

    for mod in "$mods_src"/*/; do
        name="$(basename "$mod")"
        if [[ "$DRY_RUN" == "true" ]]; then
            log_dry "Would install Claude Code mod: $name -> $skills_dst/$name"
            continue
        fi

        mkdir -p "$skills_dst"
        rm -rf "$skills_dst/$name"
        cp -R "$mod" "$skills_dst/$name"
        log_success "Installed Claude Code mod: $name"
    done
}

_install_claude_settings() {
    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would merge shared Claude settings and install the status line"
        return
    fi

    if ! is_installed python3; then
        log_warning "python3 not available — skipped installing Claude settings"
        return
    fi

    python3 "$SCRIPT_DIR/claude/install-settings.py" --os "$OS"
}

_install_gemini_cli() {
    if is_installed gemini; then
        log_success "Gemini CLI already installed"
        return
    fi

    if ! is_installed npm; then
        log_warning "npm not available — install Node.js first (run 'node' component), then re-run 'agents'"
        return
    fi

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install Gemini CLI globally via npm"
    else
        npm install -g @google/gemini-cli
        log_success "Gemini CLI installed"
    fi
}

_install_codex_settings() {
    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would merge shared Codex settings and the OS overlay"
        return
    fi

    if ! is_installed uv; then
        log_warning "uv not available — skipped installing Codex settings"
        return
    fi

    uv run "$SCRIPT_DIR/codex/install-settings.py" --os "$OS"
}

# Deploy global Codex instructions with the same backup policy as Claude.
_install_codex_md() {
    local src="$SCRIPT_DIR/codex/AGENTS.md"
    local dst="$HOME/.codex/AGENTS.md"

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install global Codex instructions: AGENTS.md -> $dst"
        return
    fi

    mkdir -p "$HOME/.codex"
    backup_file "$dst"
    cp "$src" "$dst"
    log_success "Installed global Codex instructions: AGENTS.md"
}

# macOS gets kitten from the Kitty cask; Linux uses the standalone executable.
_install_kitten() {
    if is_installed kitten || [[ -x "$HOME/.local/bin/kitten" ]]; then
        log_success "kitten already installed"
        return
    fi

    if [[ "$OS" == "macos" ]]; then
        log_warning "kitten not found — install the Kitty cask via the packages component"
        return
    fi

    local arch version="0.49.2" tmpfile
    case "$(uname -m)" in
        x86_64) arch="amd64" ;;
        aarch64|arm64) arch="arm64" ;;
        *) log_warning "Unsupported architecture for kitten: $(uname -m)"; return ;;
    esac

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install standalone kitten $version ($arch) to ~/.local/bin"
        return
    fi

    tmpfile="$(mktemp)"
    if curl -fsSL "https://github.com/kovidgoyal/kitty/releases/download/v${version}/kitten-linux-${arch}" -o "$tmpfile"; then
        mkdir -p "$HOME/.local/bin"
        if install -m 755 "$tmpfile" "$HOME/.local/bin/kitten"; then
            log_success "kitten $version installed to ~/.local/bin"
        else
            log_warning "Could not install kitten"
        fi
    else
        log_warning "kitten download failed"
    fi
    rm -f "$tmpfile"
}

_install_codex() {
    if is_installed codex; then
        log_success "Codex already installed"
        return
    fi

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install Codex via install script"
    else
        curl -fsSL https://chatgpt.com/codex/install.sh | sh
        log_success "Codex installed"
    fi
}

_install_pi_agent() {
    if is_installed pi; then
        log_success "pi-coding-agent already installed"
        return
    fi

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install pi-coding-agent via install script"
    else
        curl -fsSL https://pi.dev/install.sh | sh
        log_success "pi-coding-agent installed"
    fi
}

_install_herdr() {
    if is_installed herdr; then
        log_success "herdr already installed"
        return
    fi

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install herdr via install script"
    else
        curl -fsSL https://herdr.dev/install.sh | sh
        log_success "herdr installed"
    fi
}

# Resolve the herdr binary even before ~/.local/bin is on PATH (herdr's
# installer drops it there). Prints nothing if herdr can't be found.
_herdr_bin() {
    command -v herdr 2>/dev/null && return
    [[ -x "$HOME/.local/bin/herdr" ]] && echo "$HOME/.local/bin/herdr"
}

# Installs the herdr plugins we rely on: the reviewr sidebar, the git-aware file
# viewer, and the workspace navigator. `plugin install` is idempotent — it
# re-syncs an existing plugin.
_install_herdr_plugins() {
    local herdr_bin plugin
    herdr_bin="$(_herdr_bin)"
    if [[ -z "$herdr_bin" ]]; then
        log_warning "herdr not found — skipping herdr plugins"
        return
    fi

    for plugin in persiyanov/herdr-reviewr smarzban/herdr-file-viewer; do
        if [[ "$DRY_RUN" == "true" ]]; then
            log_dry "Would install herdr plugin: $plugin"
        elif "$herdr_bin" plugin install "$plugin" --yes; then
            log_success "herdr plugin installed: $plugin"
        else
            log_warning "herdr plugin install failed: $plugin"
        fi
    done

    plugin="thanhdat77/herdr-navigator"
    if [[ "$DRY_RUN" == "true" ]]; then
        if ! is_installed cargo && [[ ! -x "$HOME/.cargo/bin/cargo" ]]; then
            log_dry "Would install the minimal Rust toolchain for $plugin"
        fi
        log_dry "Would install herdr plugin: $plugin (v0.3.3)"
        return
    fi

    # Navigator is distributed as source and Herdr builds it during installation.
    # Keep the agents component self-contained on Linux hosts where the default
    # package set does not provide Cargo.
    if ! is_installed cargo && [[ ! -x "$HOME/.cargo/bin/cargo" ]]; then
        if curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal; then
            log_success "Installed minimal Rust toolchain for $plugin"
        else
            log_warning "Rust installation failed — skipping $plugin"
            return
        fi
    fi
    [[ -d "$HOME/.cargo/bin" ]] && export PATH="$HOME/.cargo/bin:$PATH"

    if "$herdr_bin" plugin install "$plugin" --ref v0.3.3 --yes; then
        log_success "herdr plugin installed: $plugin (v0.3.3)"
    else
        log_warning "herdr plugin install failed: $plugin"
    fi
}

# The herdr-file-viewer plugin renders markdown with glow, diffs with delta, and
# code with bat when they're on PATH, and falls back to plain text otherwise.
_install_herdr_renderers() {
    if [[ "$OS" == "macos" ]]; then
        # glow, git-delta (provides `delta`), and bat come from the Brewfile.
        log_success "herdr renderers (glow/delta/bat) come from the Brewfile on macOS"
        return
    fi

    # Linux, no sudo required. Careful: /usr/bin/git-delta on Debian belongs to
    # git-extras — a script that lists files differing from a branch, NOT the
    # delta pager. The real pager isn't packaged in Debian stable, so install
    # the static musl build from GitHub releases into ~/.local/bin.

    # Clean up the bad bridge from an earlier version of this installer, which
    # symlinked delta -> git-extras' git-delta. That made `git diff` pipe into
    # a script that never reads stdin: blank screen, hung pager.
    if [[ -L "$HOME/.local/bin/delta" ]] && [[ "$(readlink "$HOME/.local/bin/delta")" == *git-delta* ]]; then
        rm -f "$HOME/.local/bin/delta"
        log_warning "Removed bad delta symlink (pointed at git-extras' git-delta)"
    fi

    # ~/.local/bin may not be on PATH yet during bootstrap — check it directly.
    local delta_bin
    delta_bin="$(command -v delta 2>/dev/null || true)"
    [[ -z "$delta_bin" && -x "$HOME/.local/bin/delta" ]] && delta_bin="$HOME/.local/bin/delta"
    if [[ -n "$delta_bin" ]] && "$delta_bin" --version 2>/dev/null | grep -q "^delta "; then
        log_success "delta already installed"
    elif [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install delta from GitHub releases"
    else
        local arch tag url tmpdir
        arch="$(uname -m)"  # x86_64 and aarch64 both have musl builds
        tag="$(curl -fsSL https://api.github.com/repos/dandavison/delta/releases/latest | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p')"
        if [[ -z "$tag" ]]; then
            log_warning "Could not resolve latest delta release — skipping delta install"
        else
            url="https://github.com/dandavison/delta/releases/download/${tag}/delta-${tag}-${arch}-unknown-linux-musl.tar.gz"
            tmpdir="$(mktemp -d)"
            if curl -fsSL "$url" | tar xz -C "$tmpdir"; then
                mkdir -p "$HOME/.local/bin"
                install -m 755 "$tmpdir/delta-${tag}-${arch}-unknown-linux-musl/delta" "$HOME/.local/bin/delta"
                log_success "delta ${tag} installed to ~/.local/bin"
            else
                log_warning "delta download failed — git pager and herdr diff rendering unavailable"
            fi
            rm -rf "$tmpdir"
        fi
    fi

    # bat is expected from the distro package manager; the viewer degrades
    # gracefully if it — or any renderer — is missing.
    if ! is_installed bat && ! is_installed batcat; then
        log_warning "bat not found — 'apt install bat' for syntax highlighting in the herdr file viewer"
    fi
}

# Deploys the herdr config (theme, UI, and the plugin keybindings) and the
# reviewr plugin config. Like CLAUDE.md these are user-editable, so they are plain
# copies with backups — edit the repo copies and re-run. herdr itself rewrites its
# main config when a setting changes in its UI, so mirror any such change back
# into the repo copy or the next run will overwrite it.
_install_herdr_config() {
    local src="$SCRIPT_DIR/herdr/config.toml"
    local dst="$HOME/.config/herdr/config.toml"
    local reviewr_src="$SCRIPT_DIR/herdr/reviewr.toml"
    local reviewr_dst="$HOME/.config/herdr/plugins/config/persiyanov.reviewr/config.toml"
    local os_marker="# === OS-SPECIFIC CONFIG ==="
    local os_src=""

    if [[ "$OS" == "macos" ]]; then
        os_src="$SCRIPT_DIR/herdr/config.osx.toml"
    elif [[ "$OS" == "linux" ]]; then
        os_src="$SCRIPT_DIR/herdr/config.linux.toml"
    fi

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install herdr config: config.toml (+ OS overlay) -> $dst"
        log_dry "Would install reviewr config: reviewr.toml -> $reviewr_dst"
        return
    fi

    mkdir -p "$HOME/.config/herdr"
    backup_file "$dst"
    cp "$src" "$dst"

    # No marker check needed for idempotency: the copy above starts from a clean file.
    if [[ -n "$os_src" && -f "$os_src" ]]; then
        {
            echo ""
            echo "$os_marker"
            cat "$os_src"
        } >>"$dst"
    fi
    log_success "Installed herdr config: config.toml"

    mkdir -p "$(dirname "$reviewr_dst")"
    backup_file "$reviewr_dst"
    cp "$reviewr_src" "$reviewr_dst"
    log_success "Installed reviewr config: reviewr.toml"

    # Apply immediately if a herdr server is already running (no-op otherwise).
    local herdr_bin
    herdr_bin="$(_herdr_bin)"
    [[ -n "$herdr_bin" ]] && "$herdr_bin" server reload-config >/dev/null 2>&1
    return 0
}

_install_herdr_app() {
    if is_installed herdr-app || [[ -x "$HOME/.local/bin/herdr-app" ]]; then
        log_success "Herdr app already installed"
        return
    fi

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install Herdr app via install script"
    else
        curl -fsSL https://releases.herdr.dev/app/install.sh | sh
        log_success "Herdr app installed"
    fi
}

# Herdr desktop app: settings, key bindings, our own layouts and mods.
# Shipped layouts and mods are left alone; only tracked ones are replaced.
_install_herdr_app_config() {
    local src="$SCRIPT_DIR/herdr-app"
    local dst="$HOME/.config/herdr-app"
    local file mod name

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install Herdr app settings, keys, layouts and mods -> $dst"
        return
    fi

    mkdir -p "$dst/mods"
    for file in settings.json keys.json; do
        backup_file "$dst/$file"
        cp "$src/$file" "$dst/$file"
    done
    for mod in "$src/mods"/*/; do
        name="$(basename "$mod")"
        rm -rf "$dst/mods/$name"
        cp -R "$mod" "$dst/mods/$name"
    done
    mkdir -p "$dst/layouts"
    for file in "$src/layouts"/*.json; do
        backup_file "$dst/layouts/$(basename "$file")"
        cp "$file" "$dst/layouts/"
    done
    log_success "Installed Herdr app settings, keys, layouts and mods"
}

_install_agent_skills() {
    if ! is_installed npx; then
        log_warning "npx not available — install Node.js first (run 'node' component), then re-run 'agents'"
        return
    fi

    if [[ "$DRY_RUN" == "true" ]]; then
        log_dry "Would install agent-skills via npx"
    else
        npx --yes skills add https://github.com/slhck/agent-skills --global --skill '*' --agent 'claude-code' --agent 'gemini-cli' --agent 'codex' --agent 'pi' --agent 'opencode' -y
        log_success "agent-skills installed"
    fi
}
