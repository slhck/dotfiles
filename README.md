# Dotfiles

My dotfiles and macOS / Linux setup scripts.

## Quick Start

```bash
# Clone the repo
git clone https://github.com/slhck/dotfiles ~/dotfiles
cd ~/dotfiles

# Preview what will be installed
./bootstrap.sh -n

# Install everything
./bootstrap.sh

# Set zsh as default shell
chsh -s $(which zsh)
```

## Usage

```bash
./bootstrap.sh [OPTIONS] [COMPONENTS...]
```

### Options

| Option          | Description                                    |
| --------------- | ---------------------------------------------- |
| `-n, --dry-run` | Preview changes without applying               |
| `-v, --verbose` | Show commands being executed                   |
| `-a, --all`     | Install all components including optional ones |
| `-l, --list`    | List available components                      |
| `-h, --help`    | Show help                                      |

### Components

**Default** (installed with `./bootstrap.sh`):

| Component    | Description                                      |
| ------------ | ------------------------------------------------ |
| `packages`   | System packages (Homebrew/apt)                   |
| `dotfiles`   | Config files (.zshrc, .gitconfig, etc.)          |
| `shell`      | Starship prompt + zsh plugins                    |
| `vim`        | Vim + ctrlp plugin                               |
| `tmux`       | Tmux + TPM                                       |
| `python`     | Pyenv + Python                                   |
| `node`       | NVM + Node.js + yarn + cf                        |
| `ruby`       | Rbenv + Ruby                                     |
| `scripts`    | Custom scripts to ~/.bin                         |
| `ssh`        | SSH key generation                               |
| `safe-chain` | Supply chain security (Aikido)                   |
| `agents`     | AI coding agents + shared skills                 |

**Optional** (use `-a` or specify by name):

| Component | Description                      |
| --------- | -------------------------------- |
| `docker`  | Docker daemon setup (Linux only) |

### Examples

```bash
# Full setup
./bootstrap.sh

# Dry-run first
./bootstrap.sh -n

# Install only specific components
./bootstrap.sh dotfiles shell

# Install with optional components
./bootstrap.sh -a

# Custom Python version
PYTHON_VERSION=3.12.0 ./bootstrap.sh python

# Custom Ruby version
RUBY_VERSION=3.3.0 ./bootstrap.sh ruby
```

## Environment Variables

| Variable         | Default  | Description                         |
| ---------------- | -------- | ----------------------------------- |
| `PYTHON_VERSION` | `latest` | Python version to install via pyenv |
| `NODE_VERSION`   | `lts/*`  | Node.js version to install via nvm  |
| `RUBY_VERSION`   | `latest` | Ruby version to install via rbenv   |

## Structure

```
dotfiles/
├── bootstrap.sh          # Main entry point
├── Brewfile              # Homebrew packages (macOS)
├── zshrc                 # Main zsh config
├── zshrc.osx             # macOS-specific zsh config
├── zshrc.linux           # Linux-specific zsh config
├── gitconfig, vimrc, ... # Other config files
├── installers/           # Modular installer scripts
│   ├── packages.sh       # Homebrew/apt
│   ├── dotfiles.sh       # Config deployment + zsh alias files
│   ├── shell.sh          # Starship + zsh plugins
│   ├── editors.sh        # Vim, tmux
│   ├── languages.sh      # Python, Node, Ruby
│   ├── extras.sh         # SSH, scripts, docker
│   └── agents.sh         # AI coding agents + skills
├── scripts/              # Custom utility scripts
│   └── sync-omz-aliases.sh  # Update aliases from oh-my-zsh upstream
└── zsh/plugins/          # Standalone zsh alias files (generated)
    ├── git.zsh           # Git aliases + helper functions
    ├── docker.zsh        # Docker aliases
    ├── docker-compose.zsh # Docker Compose aliases
    └── macos.zsh         # macOS Finder/terminal utilities
```

## Features

- **Idempotent**: Safe to re-run anytime
- **Backups**: Existing configs saved to `~/.dotfiles-backup/`
- **Dry-run**: Preview all changes before applying
- **Selective**: Install only what you need
- **Cross-platform**: Works on macOS and Linux

## Shell Setup

The shell runs without oh-my-zsh. Git, Docker, Docker Compose, and macOS aliases are extracted from oh-my-zsh upstream into standalone `.zsh` files in `zsh/plugins/`. These are committed to the repo and copied to `~/.zsh/aliases/` during install.

To update the alias files from the latest oh-my-zsh:

```bash
./scripts/sync-omz-aliases.sh
```

This shallow-clones oh-my-zsh, extracts the plugin content, and writes the updated files. Review and commit the changes.

Plugins installed at runtime (not in the repo):

- [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) — cloned to `~/.zsh/plugins/`
- [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) — cloned to `~/.zsh/plugins/`
- [Starship](https://starship.rs) — installed via Homebrew (macOS) or curl (Linux)
- [Forgit](https://github.com/wfxr/forgit) — interactive Git commands powered by fzf. `glo` opens a searchable commit list with a diff preview; `gd` opens an interactive diff. Installed via Homebrew on macOS and from tag `26.10.0` into `~/.zsh/plugins/forgit` on Linux.
- [Delta](https://github.com/dandavison/delta) — syntax highlighting for `git diff` and Forgit previews. Installed via Homebrew on macOS and from release `0.20.1` into `~/.local/bin` on Linux, matching the current macOS setup. The Linux `shell` and `agents` components both install it.

Apply the Git tools and shell config with `./bootstrap.sh shell dotfiles`, then open a new shell. Running `dotfiles` also refreshes `.gitconfig`; existing configs are backed up.

### Zsh config layering

The zsh configuration loads in three layers:

- `zshrc` — shared base config: environment, keybindings, completions, options, aliases, functions. Sets `EDITOR=vim` as the universal CLI default.
- `zshrc.osx` / `zshrc.linux` — OS-specific tools and paths, appended automatically during install.
- `~/.zshrc.local` — machine-local overrides, never tracked by the repo. Use this for per-machine settings like a GUI editor override (`EDITOR="code --wait"`), tool paths, or anything else that shouldn't be shared across machines.

The base `zshrc` sources `~/.zshrc.local` at the very end, so local settings take precedence over everything else.

Example `~/.zshrc.local`:

```bash
# GUI editor override (only on machines with VS Code)
EDITOR="code --wait"
export EDITOR

# iTerm2 shell integration hooks
if [[ "$TERM_PROGRAM" == "iTerm.app" ]]; then
  # ...
fi

# Machine-specific PATH additions
export PATH=/some/local/tool:$PATH
```

## AI Coding Agents

The `agents` component sets up AI coding tools:

- **Claude Code** — installed via `curl -fsSL https://claude.ai/install.sh | bash` (handled by the `agents` component)
- **Codex** — installed via `curl -fsSL https://chatgpt.com/codex/install.sh | sh` (handled by the `agents` component)
- **Codex settings** — merges `codex/config.toml` plus `codex/config.macos.toml` on macOS into `~/.codex/config.toml`, with a backup before changes. Shared model, reasoning, feature, and status-line preferences override matching keys. Project trust, permissions, notification commands, MCP servers, plugin installations, and app-managed state stay local. The status line shows model with reasoning, directory, thread name, cumulative session tokens, and context-window capacity. Codex’s native session counter differs from Claude’s current-context token count. The macOS overlay carries desktop appearance preferences. Apply settings alone with `uv run codex/install-settings.py --os macos` (`--os linux` on Linux); the `agents` component runs this when `uv` is available.
- **pi-coding-agent** — installed via `curl -fsSL https://pi.dev/install.sh | sh` (handled by the `agents` component)
- **herdr** (terminal agent multiplexer) — installed via `curl -fsSL https://herdr.dev/install.sh | sh` (handled by the `agents` component)
- **Terminal image previews** — `kitten icat image.png` in Herdr; macOS installs the Kitty cask from the Brewfile, and Linux installs standalone kitten 0.49.2 into `~/.local/bin`.
- **herdr plugins** — installs [`persiyanov/herdr-reviewr`](https://github.com/persiyanov/herdr-reviewr), [`smarzban/herdr-file-viewer`](https://github.com/smarzban/herdr-file-viewer), and [`thanhdat77/herdr-navigator`](https://github.com/thanhdat77/herdr-navigator) via `herdr plugin install`; Navigator is pinned to v0.3.3
- **herdr config** — assembles `~/.config/herdr/config.toml` (with a backup) from `herdr/config.toml` plus the OS overlay (`herdr/config.osx.toml` or `herdr/config.linux.toml`), the same way `.zshrc` is put together. It carries the theme and UI settings and binds the plugins to the herdr prefix: `f` toggles the file viewer, `d` toggles reviewr, and `t` opens Navigator. The installer also copies `herdr/reviewr.toml` to reviewr's global plugin config, including the self-hosted GitLab hostname. herdr rewrites its main config when settings change in its UI, so mirror such changes back into the repo copy; edit the repo copy and re-run `agents` (which reloads a running server), or `herdr server reload-config`
- **Herdr app** (desktop app for terminals and agents) — installed via `curl -fsSL https://releases.herdr.dev/app/install.sh | sh` (handled by the `agents` component)
- **Herdr app config** — copies `herdr-app/settings.json` and `herdr-app/keys.json` to `~/.config/herdr-app/` (with backups) copies the tracked layouts and replaces the tracked mods. Settings brighten the muted and dim UI text; keys make Ctrl+Tab / Ctrl+Shift+Tab cycle panes in the current tab (`pane-next`, `pane-prev`) and add the [tmux-prefix](https://herdr.dev/mods/herdrdev/tmux-prefix) mod (Ctrl+B, then a tmux-style key). The `main-custom` layout is a clone of Herdr's `main` that swaps the Changes panel for `changes-vscode`, which adds an Open in VS Code button (Remote-SSH for spaces on another machine). Switch layouts with Ctrl+Shift+L; the clones don't get Herdr's updates to `main` and `changes`. The app rewrites `settings.json` when changed in its UI, so mirror such changes back into the repo copy
- **herdr renderers** — the file viewer styles diffs with `delta` and code with `bat` (plain-text fallback otherwise; markdown rendering via `glow`). On macOS these come from the Brewfile; on Linux the installer downloads the Delta release binary, while `bat` is expected from `apt`
- **Gemini CLI** — installed via Homebrew on macOS (in the Brewfile, handled by the `packages` component) and via npm on Linux
- **Gemini API CLI** (`gemini-api`) — installed via the [gemini-api-cli](https://github.com/google-gemini/gemini-api-cli) install script into `~/.local/bin` (handled by the `agents` component)
- **Agent skills** — installs [slhck/agent-skills](https://github.com/slhck/agent-skills) globally via `npx skills` for claude-code, gemini-cli, codex, pi, and opencode
- **Global Claude instructions** — copies `claude/CLAUDE.md` to `~/.claude/CLAUDE.md` (with a backup), so the same house rules apply on every machine. This file is user-authored; edit the repo copy and re-run `agents` to update.
- **Global Codex instructions** — copies `codex/AGENTS.md` to `~/.codex/AGENTS.md` with a backup, including the same image preview guidance as Claude.
- **Claude Code hooks** — copies `claude/hooks/` to `~/.claude/hooks/` and registers the `block-rg-replace.py` hook, which prevents accidental use of ripgrep’s replace flag for recursion.
- **Claude Code settings and status line** — merges `claude/settings.json` plus `claude/settings.macos.json` on macOS into `~/.claude/settings.json`, with a backup before changes. Shared defaults take precedence; private settings such as company-specific `autoMode` permissions and additional hooks are retained. The status line shows model, directory, Git branch, current context tokens (including cached input), and available rate limits. Edit the repo defaults and re-run `agents`, or run `python3 claude/install-settings.py --os macos` (`--os linux` on Linux) to apply settings alone. AVEQ permission context stays outside this repo; herdr manages its own integration hook.

Shell aliases (defined in `zshrc`):

- `cl` — `claude --permission-mode auto`
- `cx` — `codex --full-auto`

On machines with a GUI editor, set `EDITOR="code --wait"` in `~/.zshrc.local` and tools like Claude Code will pick it up automatically.

## Syncing Software

- **iTerm 2**: Export/Import settings, Colors: `OceanicNext`

## Brewfile

To update the Brewfile from currently installed packages:

```bash
brew bundle dump --force --describe
```

## License

MIT License.

Scripts by Evan Hahn from https://codeberg.org/EvanHahn/dotfiles/ under public domain.
