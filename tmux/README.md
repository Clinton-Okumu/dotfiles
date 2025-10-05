# Tmux Configuration

A customized tmux configuration with enhanced keybindings, plugins, and Catppuccin theme.

## Features

- **True Color Support**: Enables 256-color and RGB support for better terminal colors.
- **Custom Prefix**: Uses `Ctrl-a` as the prefix key.
- **Vi Mode**: Copy mode uses vi keybindings.
- **Mouse Support**: Full mouse interaction enabled.
- **Pane Management**: Easy splitting, resizing, and navigation with vim-like keys.
- **Popups**: Floating terminals for yazi, lazygit, music player, and quick shell.
- **Session Management**: Integration with tmux-sessionx for session switching.
- **Persistence**: Automatic session saving and restoration.
- **Theme**: Catppuccin Mocha theme with custom status bar.

## Installation

1. Clone this repository or copy the `.tmux.conf` file to your home directory.
2. Install [Tmux Plugin Manager (TPM)](https://github.com/tmux-plugins/tpm):
   ```bash
   git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
   ```
3. Install plugins by pressing `Ctrl-a` + `I` (capital I) in tmux.
4. Ensure dependencies are installed:
   - [yazi](https://github.com/sxyazi/yazi) for file manager popup
   - [lazygit](https://github.com/jesseduffield/lazygit) for git popup
   - [rmpc](https://github.com/joshkunz/rmpc) for music player popup

## Keybindings

### General
- `Ctrl-a r`: Reload tmux configuration
- `Ctrl-a |`: Split window horizontally
- `Ctrl-a -`: Split window vertically
- `Ctrl-a v`: Enter copy mode
- `Ctrl-a m`: Maximize/restore pane
- `Ctrl-a o`: Open sessionx menu
- `Ctrl-a d`: Open config menu
- `Ctrl-a D`: Detach from session

### Pane Resizing (with repeat)
- `Ctrl-a h/j/k/l`: Resize pane left/down/up/right by 5 units

### Popups
- `Ctrl-a C-y`: Open yazi file manager
- `Ctrl-a C-t`: Open floating terminal
- `Ctrl-a C-g`: Open lazygit
- `Ctrl-a C-m`: Open music player

### Config Menu
- `Ctrl-a d`: Opens a menu to edit common config files (.zshrc, .zprofile, .tmux.conf, nvim config)

## Plugins

- [tpm](https://github.com/tmux-plugins/tpm): Plugin manager
- [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator): Seamless navigation between tmux and vim
- [tmux-sessionx](https://github.com/omerxx/tmux-sessionx): Session manager
- [tmux-resurrect](https://github.com/tmux-plugins/tmux-resurrect): Save and restore tmux sessions
- [tmux-continuum](https://github.com/tmux-plugins/tmux-continuum): Automatic session saving
- [catppuccin/tmux](https://github.com/catppuccin/tmux): Catppuccin theme
- [tmux-online-status](https://github.com/tmux-plugins/tmux-online-status): Online status indicator
- [tmux-battery](https://github.com/tmux-plugins/tmux-battery): Battery status indicator

## Customization

Edit the `.tmux.conf` file to modify settings. The configuration uses Catppuccin Mocha flavor with custom status bar elements showing session name, current path, zoom status, battery, and online status.