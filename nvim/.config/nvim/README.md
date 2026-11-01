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
| `n`  | `<leader>ff`    | Find files (including hidden)                                                               |
| `n`  | `<leader>fa`    | Find all files (including hidden & gitignored, e.g. `.env`)                                 |
| `n`  | `<leader>fg`    | Live grep (search text inside files)                                                        |
| `n`  | `<leader>fG`    | Find git-tracked files                                                                      |
| `n`  | `<leader>fo`    | Open recent files                                                                           |
| `n`  | `<leader>fq`    | Open quickfix list                                                                          |
| `n`  | `<leader>fh`    | Open help tags                                                                              |
| `n`  | `<leader>fb`    | Open buffer list                                                                            |
| `n`  | `<leader>fs`    | Grep current string                                                                         |
| `n`  | `<leader>fc`    | Grep instances of the current file name without the extension                               |
| `n`  | `<leader>fi`    | Find files in Neovim configuration directory (`~/.config/nvim/`)                            |
| `n`  | `<leader>fk`    | Search all keybindings in a floating window prompt                                          |
| `n`  | `<leader>?`     | Search all keybindings in a floating window prompt                                          |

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
| `n`       | `[d`       | Jump to previous diagnostic                                                                 |
| `n`       | `]d`       | Jump to next diagnostic                                                                     |
| `n`       | `<leader>th` | Toggle inlay hints (types & parameter names)                                              |

---

## Treesitter Textobjects

| Mode    | Key     | Action                                                                                      |
|---------|---------|---------------------------------------------------------------------------------------------|
| `o`, `x`| `af`    | Select around function                                                                      |
| `o`, `x`| `if`    | Select inside function                                                                      |
| `o`, `x`| `ac`    | Select around class / struct                                                                |
| `o`, `x`| `ic`    | Select inside class / struct                                                                |
| `o`, `x`| `aa`    | Select around argument / parameter                                                          |
| `o`, `x`| `ia`    | Select inside argument / parameter                                                          |
| `n`     | `]m`    | Jump to start of next function / method                                                     |
| `n`     | `[m`    | Jump to start of previous function / method                                                 |
| `n`     | `]M`    | Jump to end of next function / method                                                       |
| `n`     | `[M`    | Jump to end of previous function / method                                                   |

---

## Miscellaneous

| Mode | Key             | Action                                                                                      |
|------|-----------------|---------------------------------------------------------------------------------------------|
| `n`  | `<leader>dg`    | Run `DogeGenerate` (comment documentation generation)                                       |
| `n`  | `<leader>s`     | Flash jump (instant 2-char jump)                                                            |
| `n`  | `<leader>sw`    | Replace all instances of the word under the cursor on the current line                      |
| `n`  | `<leader>da`    | Delete whole file contents safely                                                           |
| `n`  | `<leader>ft`    | Toggle floating terminal                                                                    |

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

[Pi](https://pi.dev) is a terminal coding agent. Open it in a side panel beside your file.

| Mode   | Keybinding   | Action                                        |
|--------|--------------|-----------------------------------------------|
| Normal | `<leader>pt` | Toggle pi side panel (vertical split beside file) |

- Press `<leader>pt` to open pi in a vertical split on the right.
- Press `<leader>pt` again to close it.
- Use `Alt+h/l` to move between your file and the pi panel.
- When in the pi terminal, press `Esc` twice to leave terminal mode.

### Configuration

The integration is defined in `lua/config/pi.lua`.

```lua
local config = {
    pi_cmd = "pi",   -- pi command path
}
```

---

## Which-Key (Floating Keybindings Helper)

A floating popup guide that displays available keybindings interactively.

| Mode | Key          | Action                                                                                      |
|------|--------------|---------------------------------------------------------------------------------------------|
| `n`  | `<leader>`   | Press `<leader>` and pause to reveal available keybindings in a floating window             |
| `n`  | `<leader>wk` | Show buffer-local keymaps                                                                   |

---

## Codestral AI Autocompletion (minuet-ai.nvim)

Inline code completion powered by Mistral's **Codestral** model using Fill-in-the-Middle (FIM).

> **Manual Trigger Only**: Automatic suggestions while typing are disabled. Completions are requested on-demand only when triggered via keybinding.

### Keybindings

| Mode     | Keybinding   | Action                                                                                |
|----------|--------------|---------------------------------------------------------------------------------------|
| `i`      | `<A-i>`      | **Prompt Codestral AI suggestion** (generates inline ghost text)                      |
| `n`      | `<leader>ai` | **Prompt Codestral AI suggestion** (enters insert mode & triggers prompt)             |
| `i`      | `<A-y>`      | Accept entire suggestion                                                              |
| `i`      | `<A-l>`      | Accept single line of suggestion                                                      |
| `i`      | `<A-]>`      | Cycle to next suggestion (or trigger suggestion if none active)                       |
| `i`      | `<A-[>`      | Cycle to previous suggestion                                                          |
| `i`      | `<A-e>`      | Dismiss suggestion                                                                    |

### Environment Variable Setup

Add your API key to your shell configuration (`~/.zshrc` or `~/.bashrc`):

```bash
export CODESTRAL_API_KEY="your-api-key-here"
# or
export MISTRAL_API_KEY="your-api-key-here"
```

---

Let me know if you want to modify or add descriptions for any specific keybinds!
