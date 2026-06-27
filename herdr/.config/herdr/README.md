# Herdr Configuration

[Herdr](https://github.com/nicbn/herdr) is a terminal multiplexer and AI agent workspace manager. This config uses `Ctrl-a` as the prefix key.

> Config is managed via GNU Stow from `~/dotfiles/herdr/`.

---

## Keybindings Reference

**Prefix = `Ctrl-a`** — press `Ctrl-a`, release, then press the binding key.

### 📄 Pane Operations

| Binding | Action |
|---------|--------|
| `Ctrl-a` `v` | Split vertical (left/right) |
| `Ctrl-a` `-` | Split horizontal (top/bottom) |
| `Ctrl-a` `h` | Focus pane left |
| `Ctrl-a` `j` | Focus pane down |
| `Ctrl-a` `k` | Focus pane up |
| `Ctrl-a` `l` | Focus pane right |
| `Ctrl-a` `x` | Close pane |
| `Ctrl-a` `z` | Zoom / fullscreen pane |
| `Ctrl-a` `Tab` | Cycle to next pane |
| `Ctrl-a` `Shift+Tab` | Cycle to previous pane |
| `Ctrl-a` `r` | Enter resize mode (then `h/j/k/l` to resize, `Esc` to exit) |
| `Ctrl-a` `e` | Edit scrollback (opens in editor) |
| `Ctrl-a` `Shift+p` | Rename pane |

### 📑 Tab Operations (tabs ≈ tmux windows)

| Binding | Action |
|---------|--------|
| `Ctrl-a` `c` | New tab |
| `Ctrl-a` `n` | Next tab |
| `Ctrl-a` `p` | Previous tab |
| `Ctrl-a` `1..9` | Switch to tab 1–9 |
| `Ctrl-a` `Shift+t` | Rename tab |
| `Ctrl-a` `Shift+x` | Close tab |

### 🗂️ Workspace Operations (workspaces ≈ tmux sessions)

| Binding | Action |
|---------|--------|
| `Ctrl-a` `w` | Workspace picker (fuzzy find) |
| `Ctrl-a` `Shift+n` | New workspace |
| `Ctrl-a` `Shift+w` | Rename workspace |
| `Ctrl-a` `Shift+d` | Close workspace |
| `Ctrl-a` `Shift+g` | New git worktree |
| `Ctrl-a` `g` | Goto / navigate mode |

### 🔧 Utility

| Binding | Action |
|---------|--------|
| `Ctrl-a` `?` | Help (show all bindings in-app) |
| `Ctrl-a` `s` | Settings |
| `Ctrl-a` `q` | Detach from session |
| `Ctrl-a` `o` | Open notification target |
| `Ctrl-a` `b` | Toggle sidebar |
| `Ctrl-a` `Shift+r` | Reload config |

### 🧭 Navigate Mode (press `Ctrl-a` `g` to enter)

| Key | Action |
|-----|--------|
| `h` | Focus pane left |
| `j` | Focus pane down |
| `k` | Focus pane up |
| `l` | Focus pane right |
| `Up` | Switch to workspace above |
| `Down` | Switch to workspace below |
| `Esc` / `Enter` | Exit navigate mode |

---

## Key Syntax

| Notation | Meaning |
|----------|---------|
| `prefix+key` | Press prefix first, then key |
| `Shift+key` | Hold shift (`Shift+d` = `D`) |
| `Ctrl+key` | Hold control |
| `Alt+key` | Hold alt |

---

## Custom Commands

You can add popup-style commands to `config.toml`:

```toml
[[keys.command]]
key = "prefix+alt+g"
type = "pane"
command = "lazygit"

[[keys.command]]
key = "prefix+ctrl+y"
type = "pane"
command = "yazi"
```

- `type = "pane"` — opens a temporary pane, closes when command exits
- `type = "shell"` — runs detached in the background

---

## Active Config Settings

Currently customized from defaults:
- `prefix = "ctrl+a"` (default is `ctrl+b`)
- `onboarding = false`
- `pane_history = false`

---

## Install via Stow

```bash
cd ~/dotfiles
stow herdr
```

This symlinks `~/.config/herdr/` → `~/dotfiles/herdr/.config/herdr/`.
