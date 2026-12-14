# dotfiles

Here is my config for MacOS and Archlinux. Some are common, some are specific.

## MacOS

https://github.com/user-attachments/assets/ebc9aa01-1a14-4ff1-9889-726ef9c63a0c

[OmniWM](https://omniwm.app)
Tiling window manager, Dwindle (BSP) layout, with its built-in workspace bar
(workspaces + app icons, next to the notch) and focus borders. Config is Luau:
`macos/config/omniwm/settings.luau` (layout, workspaces, app rules, bar, borders)
and `init.luau` (all shortcuts, ctrl-cmd scheme). Saved edits reload live.

The previous stack — [AeroSpace](https://github.com/nikitabobko/AeroSpace),
[SketchyBar](https://github.com/FelixKratz/SketchyBar) with
[SbarLua](https://github.com/FelixKratz/SbarLua), and
[JankyBorders](https://github.com/FelixKratz/JankyBorders) — is kept for
rollback: `scripts/wm-switch.sh aerospace` (and `wm-switch.sh omniwm` back).

[Karabiner-Elements](https://karabiner-elements.pqrs.org/)
Caps Lock as Hyper/Escape, and the keyboard media keys drive Spotify only
(play/pause launches it if closed) instead of whatever is playing in a browser

[Kitty](https://sw.kovidgoyal.net/kitty/)
Terminal

[zsh](https://www.zsh.org/)
Shell, on both machines. `macos/config/zsh/zshrc` (or `archlinux/config/zsh/zshrc`)
is symlinked to `~/.zshrc` and sources the portable modules in `common/config/zsh/`.
On Arch: `pacman -S zsh zsh-autosuggestions zsh-syntax-highlighting zsh-completions
starship fzf zoxide eza bat ripgrep`, clone fzf-tab as in `install.sh`, then `chsh -s /usr/bin/zsh`. Previously nushell, dropped
because its non-POSIX syntax broke most commands copied from docs or colleagues,
and bash-only integrations such as RVM had to be reimplemented by hand.

[zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
Fish-style greyed-out inline suggestion, accepted with `->`

[zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)
Colours the command line as you type

[fzf](https://github.com/junegunn/fzf) + [fzf-tab](https://github.com/Aloxaf/fzf-tab)
Fuzzy finder, and Tab completion driven by it with directory/file previews

[zoxide](https://github.com/ajeetdsouza/zoxide)
`z <partial-name>` jumps to the matching directory you use most

[eza](https://github.com/eza-community/eza) and [bat](https://github.com/sharkdp/bat)
Modern `ls` and `cat`

[Starship](https://starship.rs/)
Nice prompt for many shells — `gruvbox-rainbow` preset, shared with the Arch box
through `common/config/starship/starship.toml`

### Keys

Editing keys follow the macOS convention rather than the Linux one. kitty
translates them into standard emacs-mode control sequences, so they behave the
same in zsh, bash, psql, python and over ssh.

| Key | Does |
| --- | --- |
| `cmd+c` / `cmd+v` | copy / paste |
| `ctrl+c` | cancel (SIGINT) |
| `alt+left` / `alt+right` | previous / next word |
| `cmd+left` / `cmd+right` | start / end of line |
| `alt+bksp` / `cmd+bksp` | delete previous word / whole line |
| `up` / `down` | history filtered by what is already typed |
| `ctrl+r` / `ctrl+t` | fuzzy history / file search |
| `ctrl+x ctrl+e` | edit the current line in `$EDITOR` |

### Window manager keys

| Key | Does |
| --- | --- |
| `ctrl+cmd+arrows` / `+shift` | focus / move window |
| `ctrl+cmd+1..9` / `+shift` | go to workspace / send window there and follow |
| `ctrl+cmd+tab` | previous workspace |
| `ctrl+cmd+/` / `ctrl+cmd+,` | toggle split orientation / swap split |
| `ctrl+cmd+-` / `ctrl+cmd+=` | shrink / grow window |
| `ctrl+cmd+shift+f` | fullscreen |
| `ctrl+cmd+t` / `b` / `m` | kitty / Brave / Spotify |
| `ctrl+cmd+shift+;` then `r` / `f` / `bksp` / `ctrl+cmd+shift+hjkl` | service mode: balance sizes / float-tile / close all but current / open next window on that side |

### Secrets

No secret is committed. Tokens live in the macOS Keychain and are read on first
use by the `secret` helper in `common/config/zsh/secrets.zsh`. Per machine:

```sh
security add-generic-password -s jira-pat -a "$USER" -w   # prompts for the value
```

### Installation

There is a `install.sh` under `dotfiles/macos`. It will:
- install all requirements listed above
- backup your config files if existing
- create symlink to config files (feel free to remove the symlink and do a copy and change the config files as you wish)
- start the apps
- set zsh as the default shell, and remind you to add the Jira token to the Keychain


## Archlinux

[i3-wm](https://i3wm.org/) Window manager

![image](https://github.com/user-attachments/assets/9ad1dd5b-405b-4fdf-944f-b68078d6d566)

[i3-status & bar](https://i3wm.org/docs/i3status.html) Status bar for i3

[keyd](https://github.com/rvaiya/keyd) key remapping, lightweight, operate at very low level

![image](https://github.com/user-attachments/assets/574e7dcd-9589-4482-a791-d4e5f3b30007)


[i3-workspace-names-daemon](https://github.com/alexandre-thauvin/i3-workspace-names-daemon) Custom dynamic workspaces reflected in status bar

![image](https://github.com/user-attachments/assets/a375cda4-cb2b-4f89-b30e-c0d614d7860c)


## Scripts

There is some diverses scripts such as:
- Show running activities on any android devices connected through ADB
- A script to take screenshot
- Restart pulseaudio
- i3 special lock via [i3lock](https://i3wm.org/i3lock/)
- Superfind, powerful find
- Superkill, powerful kill
- setRandomWallpapers


