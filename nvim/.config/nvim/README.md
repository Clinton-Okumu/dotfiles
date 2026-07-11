# Neovim Keybinds Documentation

This document provides a simple and organized overview of all the custom keybinds defined in my Neovim configuration.

## General Keybinds

| Mode | Key             | Action                                                                                      |
|------|-----------------|---------------------------------------------------------------------------------------------|
| `n`  | `<leader>cd`    | Open Ex mode (`:Ex`)                                                                        |
| `n`  | `J`             | Join lines while keeping the cursor in place                                                |
| `n`  | `<C-d>`         | Scroll half-page down and keep the cursor centered                                          |
| `n`  | `<C-u>`         | Scroll half-page up and keep the cursor centered                                            |
|k`n`  | `n`             | Move to next search result and keep it centered                                             |
| `n`  | `N`             | Move to previous search result and keep it centered                                         |
| `n`  | `Q`             | Disable Ex mode                                                                             |
| `n`  | `<C-k>`         | Jump to next quickfix entry and keep it centered                                            |
| `n`  | `<C-j>`         | Jump to previous quickfix entry and keep it centered                                        |
| `n`  | `<leader>k`     | Jump to next location entry and keep it centered                                            |
| `n`  | `<leader>j`     | Jump to previous location entry and keep it centered                                        |
| `i`  | `<C-c>`         | Exit insert mode (acts like `Esc`)                                                          |
| `n`  | `<leader>x`     | Make current file executable (`chmod +x`)                                                   |
| `n`  | `<leader>u`     | Toggle Undotree                                                                             |
| `n`  | `<leader>rl`    | Reload the Neovim config (`~/.config/nvim/init.lua`)                                        |
| `n`  | `<leader><leader>` | Source the current file (`:so`)                                                          |

---

## Visual Mode Keybinds

| Mode | Key             | Action                                                                                      |
|------|-----------------|---------------------------------------------------------------------------------------------|
| `v`  | `J`             | Move selected block down                                                                    |
| `v`  | `K`             | Move selected block up                                                                      |
| `x`  | `<leader>p`     | Paste without overwriting clipboard                                                         |
| `v`  | `<leader>y`     | Yank into system clipboard (even on SSH)                                                    |

---

## Linting and Formatting

| Mode | Key             | Action                                                                                      |
|------|-----------------|---------------------------------------------------------------------------------------------|
| `n`  | `<leader>cc`    | Run `php-cs-fixer` to lint and format PHP files                                             |
| `n`  | `<F3>`          | Format code (`LSP`)                                                                         |

---

## Telescope Keybinds

| Mode | Key             | Action                                                                                      |
|------|-----------------|---------------------------------------------------------------------------------------------|
| `n`  | `<leader>ff`    | Find files                                                                                  |
| `n`  | `<leader>fg`    | Find git-tracked files                                                                      |
| `n`  | `<leader>fo`    | Open recent files                                                                           |
| `n`  | `<leader>fq`    | Open quickfix list                                                                          |
| `n`  | `<leader>fh`    | Open help tags                                                                              |
| `n`  | `<leader>fb`    | Open buffer list                                                                            |
| `n`  | `<leader>fs`    | Grep current string                                                                         |
| `n`  | `<leader>fc`    | Grep instances of the current file name without the extension                               |
| `n`  | `<leader>fi`    | Find files in Neovim configuration directory (`~/.config/nvim/`)                            |

---

## Harpoon Integration

| Mode | Key             | Action                                                                                      |
|------|-----------------|---------------------------------------------------------------------------------------------|
| `n`  | `<leader>a`     | Add current file to Harpoon list                                                            |
| `n`  | `<C-e>`         | Toggle Harpoon quick menu                                                                   |
| `n`  | `<leader>fl`    | Open Harpoon window with Telescope                                                          |
| `n`  | `<C-p>`         | Go to previous Harpoon mark                                                                 |
| `n`  | `<C-n>`         | Go to next Harpoon mark                                                                     |

---

## LSP Keybinds

| Mode      | Key        | Action                                                                                      |
|-----------|------------|---------------------------------------------------------------------------------------------|
| `n`       | `K`        | Show hover information                                                                      |
| `n`       | `gd`       | Go to definition                                                                            |
| `n`       | `gD`       | Go to declaration                                                                           |
| `n`       | `gi`       | Go to implementation                                                                        |
| `n`       | `go`       | Go to type definition                                                                       |
| `n`       | `gr`       | Show references                                                                             |
| `n`       | `gs`       | Show signature help                                                                         |
| `n`       | `gl`       | Show diagnostics in a floating window                                                       |
| `n`       | `<F2>`     | Rename symbol                                                                               |
| `n`, `x`  | `<F3>`     | Format code asynchronously                                                                 |
| `n`       | `<F4>`     | Show code actions                                                                           |

---

## Miscellaneous

| Mode | Key             | Action                                                                                      |
|------|-----------------|---------------------------------------------------------------------------------------------|
| `n`  | `<leader>dg`    | Run `DogeGenerate` (comment documentation generation)                                       |
| `n`  | `<leader>s`     | Replace all instances of the word under the cursor on the current line                      |

---
### CodeCompanion configs

# 🚀 CodeCompanion Keybindings (Gemini Adapter)

| Keybinding     | Mode     | Action                                      | Description                                                       |
|----------------|----------|---------------------------------------------|-------------------------------------------------------------------|
| `<leader>cc`   | Normal   | `codecompanion.chat()`                      | Open a chat window with the default prompt                        |
| `<leader>ce`   | Normal   | `codecompanion.inline_edit()`              | Edit selected code inline using the LLM (Gemini)                  |
| `<leader>cv`   | Visual   | `codecompanion.visual_chat()`              | Open chat based on visually selected code                         |
| `<leader>cs`   | Normal   | `codecompanion.chat({ system = ... })`     | Open a chat with a custom system prompt (senior dev helper role) |
| `<leader>cx`   | Normal   | `vim.cmd("close")`                         | (Optional) Close the CodeCompanion floating chat window           |

---
### Yazi configs

| Mode(s)  | Keybinding   | Action         | Description                            |
| -------- | ------------ | -------------- | -------------------------------------- |
| `n`, `v` | `<leader>cd` | `:Yazi`        | Open Yazi at the current file          |
| `n`      | `<leader>cw` | `:Yazi cwd`    | Open Yazi at current working directory |
| `n`      | `<C-Up>`     | `:Yazi toggle` | Resume last Yazi session               |

---

### supermaven configs

| Mode | Keybinding | Action            | Description                              |
| ---- | ---------- | ----------------- | ---------------------------------------- |
| `i`  | `<Tab>`    | Accept Suggestion | Inserts the current AI suggestion        |
| `i`  | `<C-j>`    | Accept Word       | Accepts only the next word of suggestion |
| `i`  | `<C-]>`    | Clear Suggestion  | Dismisses the current suggestion         |


## Opencode
## Keybindings

| Mode   | Keybinding   | Action                                    |
|--------|--------------|-------------------------------------------|
| Normal | `<leader>ot` | Toggle embedded opencode                  |
| Normal | `<leader>oa` | Ask opencode about **cursor**              |
| Visual | `<leader>oa` | Ask opencode about **selection**           |
| Normal | `<leader>op` | Select prompt                             |
| Visual | `<leader>op` | Select prompt                             |
| Normal | `<leader>on` | New session                               |
| Normal | `<leader>oy` | Copy last message                         |
| Normal | `<S-C-u>`    | Scroll messages up (half page)            |
| Normal | `<S-C-d>`    | Scroll messages down (half page)          |

---

## Pi Integration

[Pi](https://pi.dev) is a terminal coding agent. This integration lets you interact with pi directly from Neovim.

### Keybindings

| Mode   | Keybinding   | Action                                         |
|--------|--------------|------------------------------------------------|
| Normal | `<leader>pt` | Toggle pi side panel (vertical split beside file) |
| Normal | `<leader>pa` | Ask pi a question (prompts for input)          |
| Normal | `<leader>pf` | Ask pi about current file                      |
| Visual | `<leader>ps` | Ask pi about visual selection                  |
| Normal | `<leader>pr` | Review/audit current file with pi              |

### Usage

- **Side panel** (`<leader>pt`): Opens an interactive pi session in a vertical split to the right of your current file. Toggle on/off.
- **Quick ask** (`<leader>pa`): Prompts for a question and runs `pi -p` asynchronously. Output appears in a floating scratch buffer.
- **File context** (`<leader>pf`): Sends the current buffer content along with your question to pi.
- **Selection** (`<leader>ps`): In visual mode, sends the selected code to pi with your question.
- **Code review** (`<leader>pr`): Sends the entire file to pi for a structured review covering bugs, security, performance, style, and suggestions.

### Split Window Navigation

When pi is open in a side panel (`<leader>pt`), use these keys to move between windows:

| Mode       | Key      | Action                    |
|------------|----------|---------------------------|
| Normal     | `Alt+h`  | Move to left window       |
| Normal     | `Alt+j`  | Move to window below      |
| Normal     | `Alt+k`  | Move to window above      |
| Normal     | `Alt+l`  | Move to right window      |
| Terminal   | `Alt+h`  | Move to left window       |
| Terminal   | `Alt+j`  | Move to window below      |
| Terminal   | `Alt+k`  | Move to window above      |
| Terminal   | `Alt+l`  | Move to right window      |

When in the pi terminal, press `Esc` twice to leave terminal mode, then use the navigation keys above.

### Configuration

The integration is defined in `lua/config/pi.lua`. Key settings you can tweak:

```lua
local config = {
    pi_cmd = "pi",   -- pi command path
}
```

---

Let me know if you want to modify or add descriptions for any specific keybinds!
