# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

Personal dotfiles repo with a modular bootstrap system for macOS and Linux. No build system or tests to run — changes are applied by copying files to `$HOME`.

## Applying Changes

```bash
# Full install (default components)
./bootstrap.sh

# Dry-run to preview
./bootstrap.sh -n

# Specific components only
./bootstrap.sh dotfiles shell

# All components including optional ones
./bootstrap.sh -a
```

After editing `zshrc`, deploy to the live config:
```bash
cp zshrc ~/.zshrc && echo -e "\n# === OS-SPECIFIC CONFIG ===" >> ~/.zshrc && cat zshrc.linux >> ~/.zshrc  # Linux
cp zshrc ~/.zshrc && echo -e "\n# === OS-SPECIFIC CONFIG ===" >> ~/.zshrc && cat zshrc.osx >> ~/.zshrc    # macOS
```

## Architecture

**Bootstrap system:** `bootstrap.sh` orchestrates modular installers from `installers/`. Each installer is a standalone script sourced by bootstrap. Components: `packages`, `dotfiles`, `shell`, `vim`, `tmux`, `python`, `node`, `ruby`, `scripts`, `ssh`, `safe-chain`, `agents`. Optional: `docker`.

**Zshrc is three layers:** Base `zshrc` is copied to `~/.zshrc`, then OS-specific config (`zshrc.osx` or `zshrc.linux`) is appended after a `# === OS-SPECIFIC CONFIG ===` marker. User overrides go in `~/.zshrc.local` (not tracked).

**Dotfiles are copied, not symlinked.** The `dotfiles` installer uses `cp`, with automatic backups to `~/.dotfiles-backup/YYYYMMDD-HHMMSS/`. This means edits to repo files must be re-deployed.

**Oh-my-zsh aliases are extracted, not loaded via framework.** `scripts/sync-omz-aliases.sh` extracts plugin files into `zsh/plugins/*.zsh`, which get copied to `~/.zsh/aliases/`. A GitHub Actions workflow runs this weekly and creates a PR. Don't manually edit files in `zsh/plugins/` — they're auto-generated.

**Scripts in `scripts/`** are copied to `~/.bin` by the `scripts` installer.

**Global Claude config lives in `claude/`.** The `agents` installer deploys it to `~/.claude/`:

- `claude/CLAUDE.md` → `~/.claude/CLAUDE.md` (global instructions). User-authored, so it's a plain copy with a backup — edit the repo copy and re-run `agents` to update.
- `claude/hooks/` → `~/.claude/hooks/`, registered idempotently in `~/.claude/settings.json`.
- `claude/mods/<name>/` → `~/.claude/skills/<name>/`, which Claude Code loads as a plugin in every session. Replaced on each run, so edit the repo copy.
- `claude/settings.json` plus the macOS overlay → `~/.claude/settings.json` via `claude/install-settings.py`. Shared defaults override matching settings; private company-specific permissions and additional hooks survive the merge. Changed settings are backed up.
- `claude/statusline-command.sh` → `~/.claude/statusline-command.sh`. Uses Bash, jq, and Git on both platforms.

Keep company-specific `autoMode` permission context out of the tracked settings. herdr manages its own integration hook. To apply settings alone, run `python3 claude/install-settings.py --os macos` or `--os linux`.

The `agents` installer also copies `codex/AGENTS.md` to `~/.codex/AGENTS.md` with a backup; both global instruction files include the `kitten icat` image preview command. macOS gets `kitten` from the Kitty cask in the Brewfile, while Linux installs the pinned standalone binary into `~/.local/bin`.

Herdr desktop app config lives in `herdr-app/`. The `agents` installer copies `settings.json` and `keys.json` to `~/.config/herdr-app/` with backups and copies the tracked `layouts/` and replaces only the tracked mod folders under `~/.config/herdr-app/mods/`. Herdr's shipped mods and layouts are read-only: change them by cloning (`herdr-app do mod.clone` / `layout.clone`) and tracking the clone, as `main-custom` and `changes-vscode` do.

Rex config lives in `rex/init.lua`; the `agents` installer copies it to `~/.config/rex/init.lua` with a backup. Rex for Mac runs actions from the Mac's own `init.lua`, even for remote sessions, so key bindings such as Cmd-Shift-R (open the focused terminal's directory in VS Code, over Remote-SSH for remote hosts) take effect on the Mac. Apply with `rex config reload` there.

Global Codex defaults live in `codex/`. The `agents` installer uses `uv run codex/install-settings.py --os macos` (or `--os linux`) to merge `config.toml` and the OS overlay into `~/.codex/config.toml`, preserving comments and making a backup before changes. Keep project trust, company-specific permissions, notification paths, MCP servers, installed plugins, and app-managed state out of the shared defaults. herdr manages Codex integration hooks.

## Key Conventions

- All installers are idempotent — safe to re-run
- `run()` helper respects `DRY_RUN` and `VERBOSE` flags
- `is_installed()` checks command availability before installing
- OS detection: `detect_os()` returns "macos" or "linux"
- Language versions use version managers: pyenv, nvm, rbenv
- NVM is sourced directly (not lazy-loaded) to avoid conflicts with safe-chain wrappers
- `safe-chain` (Aikido) wraps npm/npx/pip etc. for supply chain security — defined in `~/.safe-chain/scripts/init-posix.sh`, sourced after NVM in zshrc
