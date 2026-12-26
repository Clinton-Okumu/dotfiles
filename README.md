# 🛠️ Clint Okumu's Dotfiles

Personal dotfiles for a customized, productive development setup on a Wayland-based Linux environment (powered by **Niri** and **Dank Material Shell**).

> Designed for minimalism, performance, and efficiency across terminal, code editor, and desktop environment.

---

## 📁 Directory Overview

| Folder         | Description |
|----------------|-------------|
| `backgrounds/` | Wallpaper assets and backgrounds. |
| `dms/`         | [Dank Material Shell](https://github.com/AvengeMedia/DankMaterialShell) (DMS) configuration — Catppuccin and One Dark themes, bar/control-center layout, Firefox Material CSS, and the Pomodoro Timer plugin. |
| `dunst/`       | [Dunst](https://dunst-project.org/) notification daemon configuration and auto-start helper. |
| `fuzzel/`      | [Fuzzel](https://codeberg.org/dnkl/fuzzel) Wayland application launcher with Catppuccin Mocha styling. |
| `herdr/`       | AI agent workspace manager & terminal multiplexer — [herdr](https://github.com/nicbn/herdr). See [`herdr/.config/herdr/README.md`](herdr/.config/herdr/README.md). |
| `kitty/`       | [Kitty](https://sw.kovidgoyal.net/kitty/) GPU-accelerated terminal emulator — JetBrainsMono Nerd Font, DMS theme + powerline tabs, transparency and blur support. |
| `niri/`        | [Niri](https://github.com/YaLTeR/niri) scrollable tiling Wayland compositor configuration — DMS integration, keybindings, input, window rules and animations. See [`niri/README.md`](niri/README.md). |
| `noctalia/`    | Noctalia color palette, shell settings, and wallpaper assets. |
| `nvim/`        | [Neovim](https://neovim.io/) IDE setup — Neovim 0.12 APIs, lazy.nvim, LSP/Mason, Treesitter, formatting, Telescope, AI tooling and more. See [`nvim/.config/nvim/README.md`](nvim/.config/nvim/README.md). |
| `opencode/`    | [OpenCode](https://opencode.ai/) CLI/TUI configuration — MCP servers, prompt/session settings with image previews, agent instructions, skills and status plugins. |
| `pi/`          | Configuration, themes, `AGENTS.md`, and extensions for [pi](https://github.com/earendil-works/pi) AI coding agent (ephemeral project assets, plan/build modes, git helpers, Orca/Herdr status, Firecrawl search, usage/update commands). |
| `scripts/`     | Utility scripts and udev rules — battery plugged handler + rule, and `tmux-sessionizer`. |
| `sddm/`        | SDDM login manager configuration and the Noctalia theme (Rose Pine frosted-glass card, blur, left-handed layout), plus X11/KDE left-handed pointer settings. |
| `starship/`    | [Starship](https://starship.rs/) cross-shell prompt configuration — Catppuccin Mocha palette with directory, git, language and tool modules. |
| `tmux/`        | [tmux](https://github.com/tmux/tmux) configuration — `Ctrl-a` prefix, Catppuccin Mocha status bar, TPM plugins and popups. See [`tmux/README.md`](tmux/README.md). |
| `yazi/`        | [Yazi](https://yazi-rs.github.io/) terminal file manager configuration — Yazi 26.x layout, Catppuccin Macchiato theme, keymaps, previewers and openers. |
| `zshrc/`       | [Zsh](https://www.zsh.org/) shell configuration — Starship, autosuggestions, zoxide, fzf, Atuin, thefuck, nvm, SDKMAN, pnpm, aliases and tmux/Yazi helpers. |

---

## 🧩 Features

### 🖥️ Desktop — Niri + Dank Material Shell
- **Niri compositor** configured for a 1080p laptop (eDP-1) with `Mod` = Super, scrollable tiling, preset column widths (1/3, 1/2, 2/3), rounded corners, blur and three workspaces (`a`, `b`, `c`).
- **DMS-managed includes** (`dms/*.kdl`) for dynamic Material/Catppuccin colors, layout gaps (12px), borders, recent-windows highlight, window rules and wallpaper blur.
- **DMS shell integration** for Spotlight, notifications, control center, clipboard history, power menu, lock screen and Material OSDs for volume/brightness.
- **Laptop hardware handling**: lid close locks the screen, `hypridle` manages idle/power, and startup disables Bluetooth radios.
- **DMS plugins & theming**: custom Catppuccin Mocha and One Dark themes, matugen template generation, Firefox Material CSS, and dankPomodoroTimer with automatic Do Not Disturb.

### 🔐 Login — SDDM Noctalia Theme
- **Noctalia SDDM theme** with Rose Pine palette, frosted-glass card, centered layout and background blur (`blurRadius=20`).
- **Left-handed friendly**: left-handed layout option in the theme, plus left-handed mouse at the Niri compositor, X11/libinput and KDE/SDDM levels.
- Circular password indicators and modern power/session controls.

### 🐚 Shell & Terminal
- **Kitty** with JetBrainsMono Nerd Font 14pt, DMS-generated theme and tab bar, `background_opacity 0.85` for compositor blur, and a brighter `color8` override for legible dim text.
- **Zsh** with cached completion setup, history tuning, `typeset -U` path deduplication, and integrations for Starship, zoxide, fzf, Atuin, thefuck, nvm, SDKMAN and pnpm.
- **Aliases & helpers**: `eza`-based listings, `bat` as `cat`, `nvim` as `vim`, tmux session helpers (`new_tmux`, `tn`/`ta`/`tl`/`tk`/`tks`) and a `y` wrapper that syncs Yazi's cwd back to the shell.
- **Starship prompt** in Catppuccin Mocha with repository-aware directory/git display and right-side language/tool status.
- **Local overrides** loaded from `~/.zshrc.local` when present.

### 🧰 Multiplexers & Workspaces
- **tmux**: `Ctrl-a` prefix, vi copy mode, 50k scrollback, focus events and passthrough; Catppuccin Mocha status bar; plugins for TPM, vim-tmux-navigator, sessionx, resurrect, continuum, catppuccin, online-status and battery; floating popups for Yazi, lazygit, rmpc and quick shell.
- **Herdr**: `Ctrl-a` prefix, pane borders/gaps, sidebar agent labels, in-app toast notifications and agent workspace/status integration.
- **tmux-sessionizer**: fuzzy-jumps to recent zoxide directories or common project roots and creates/attaches the matching tmux session (`Ctrl-a f`).

### 🤖 AI & Editor Tooling
- **Neovim** with `lazy.nvim`, Neovim 0.12 APIs and Python/Ruby/Perl/Node providers disabled for faster startup.
- **LSP & formatting**: Mason + `nvim-lspconfig` with Lua, Go, Python (pyright + ruff), PHP (intelephense), Tailwind, ESLint, oxlint, bash, JSON, YAML, TOML, HTML, CSS, Svelte and Astro; `typescript-tools.nvim` for TS/JS; `rustaceanvim` + `crates.nvim` for Rust; Conform formatting on save (oxfmt/prettier, stylua, goimports/gofumpt, pint/php-cs-fixer, ruff, rustfmt, taplo, shfmt, sqlfluff and whitespace trimming).
- **Editing UX**: Treesitter + textobjects, nvim-cmp, noice + nvim-notify, lualine, snacks, flash, Harpoon, Telescope, which-key, autopairs, autotag, indent-blankline, sleuth, LazyGit, Yazi.nvim and automatic external file reload (autoread/checktime timer).
- **AI in the editor**: embedded `opencode.nvim` (`<leader>ot`), a right-side Pi panel (`<leader>pt`), and on-demand Codestral inline completion via `minuet-ai.nvim` triggered manually with `<A-i>` / `<leader>ai`.
- **React Native keymaps** for Metro bundler, simulator and Jest workflows, plus `vim-doge` docblock generation.
- **Pi agent extensions**: project-local ephemeral skills/prompts/MCP selector (`/ephemeral`), plan/build mode toggle (`Ctrl+Shift+M`, `/mode`, `/plan`, `/build`), diff last-run changed files, git status widget, `lg` git summary, `yeet` commit+push, Firecrawl search/fetch, model categorization, usage/update commands, TPS tracker, Orca and Herdr agent status/title integration. The `pi-mcp` extension is currently disabled and kept under `disabled-extensions/`.

### 📂 Files, Launcher & Notifications
- **Yazi 26.x** with Catppuccin Macchiato theme, custom keymap (including fzf/zoxide jump, linemode, tabs and tasks), and rich previewers/openers for code, media, archives, fonts, PDFs and directories.
- **Fuzzel** as fallback launcher (`Mod+Shift+D`) and clipboard picker backend, with Catppuccin Mocha colors and JetBrainsMono font.
- **Noctalia assets** (`noctalia/`) include a palette/settings backup and separate wallpaper assets.
- **Dunst** config included for standalone notification daemon use, alongside DMS's native notification support.

### 💾 Scripts & Utilities
- **`battery-plugged.sh`** + udev rule: sends a desktop notification when the charger is plugged in, detecting the active graphical session when run as root.
- **`tmux-sessionizer`**: zoxide/fzf-powered tmux session switcher.
- **Backgrounds** collection in `backgrounds/.config/backgrounds/`.

---

## 🎨 Theme Notes

- **Primary theme:** Catppuccin Mocha (`#1e1e2e` base, `#cba6f7` mauve accent) across Niri/DMS, Kitty, Starship, tmux, Fuzzel and Neovim.
- **Yazi:** Catppuccin Macchiato palette.
- **SDDM Noctalia:** Rose Pine palette with a frosted-glass login card.
- **DMS variants:** Catppuccin (Mocha/Latte) and One Dark themes available under `dms/.config/DankMaterialShell/themes/`.

---

## 📦 Setup Notes

Most folders mirror their target locations under `$HOME` (for example `niri/.config/niri` → `~/.config/niri`, `pi/.pi/agent` → `~/.pi/agent`), so they can be linked with GNU Stow or copied manually. System-level files need elevated placement:

- `sddm/etc/...` → `/etc/...`
- `sddm/usr/share/sddm/themes/noctalia` → `/usr/share/sddm/themes/noctalia`
- `sddm/var/lib/sddm/.config/kcminputrc` → `/var/lib/sddm/.config/kcminputrc`
- `scripts/battery-plugged.sh` → `~/.config/scripts/battery-plugged.sh` (update the hardcoded path in the udev rule if your username differs)
- `scripts/99-battery-plugged.rules` → `/etc/udev/rules.d/99-battery-plugged.rules`
- `scripts/tmux-sessionizer` → `~/.local/bin/` (or wherever `PATH` includes)

Key dependencies include Niri, Dank Material Shell, Kitty, Fuzzel, Zsh, Starship, tmux, Herdr, Yazi, Neovim, Pi and the CLI tools referenced by the configs (`zoxide`, `fzf`, `eza`, `bat`, `atuin`, `thefuck`, `grim`, `slurp`, `wl-copy`, `cliphist`, `hypridle`, `hyprlock`/DMS lock, `lazygit`, `rmpc`).

---

## 📚 Documentation

- [`niri/README.md`](niri/README.md) — Niri keybindings, layout and hardware notes
- [`nvim/.config/nvim/README.md`](nvim/.config/nvim/README.md) — Neovim keybindings and plugin notes
- [`tmux/README.md`](tmux/README.md) — tmux keybindings, popups and plugin list
- [`herdr/.config/herdr/README.md`](herdr/.config/herdr/README.md) — Herdr keybindings and configuration
- [`sddm/usr/share/sddm/themes/noctalia/README.md`](sddm/usr/share/sddm/themes/noctalia/README.md) — Noctalia SDDM theme docs
