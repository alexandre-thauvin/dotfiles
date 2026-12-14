# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

Personal dotfiles for two machines: a macOS laptop (actively used) and an Arch Linux box.
There is no build, no test suite and no CI — the "product" is a set of config files that get
symlinked into `~/.config`. Correctness is verified by reloading the affected app.

The repo is expected to live at `~/dotfiles`. `macos/install.sh` hardcodes that path in every
`ln -s`, and `macos/config/zsh/zshrc` defaults `$DOTFILES` to it.

## Layout

```
common/config/<app>/     shared between macOS and Arch (zsh modules, starship)
macos/config/<app>/      macOS-only (zsh entry point, omniwm, kitty, karabiner; aerospace/sketchybar/borders kept for rollback)
archlinux/config/<app>/  Arch-only (i3, i3blocks, keyd, kitty, ulauncher, zsh)
scripts/                 standalone helper scripts; on $PATH via zshrc
macos/install.sh         the only installer (there is none for Arch)
```

Anything portable belongs in `common/`; anything that names a Homebrew path, `launchctl`,
`osascript`, `/usr/libexec/java_home` or the Keychain belongs under `macos/`.

## Applying changes

Only these paths are symlinked, so edits to them take effect without reinstalling:

| Repo file | Target |
| --- | --- |
| `macos/config/zsh/zshrc` | `~/.zshrc` |
| `macos/config/omniwm/` (whole dir) | `~/.config/omniwm` |
| `macos/config/kitty/kitty.conf` | `~/.config/kitty/kitty.conf` |
| `macos/config/karabiner/` (whole dir) | `~/.config/karabiner` |
| `common/config/starship/starship.toml` | `~/.config/starship.toml` |

`common/config/zsh/*.zsh` is not symlinked — it is sourced directly out of the repo by `zshrc`.

```sh
exec zsh                          # reload shell config (aliased to `reload`)
scripts/wm-switch.sh restart      # restart the active WM stack (OmniWM reloads its .luau on save anyway)
scripts/wm-switch.sh aerospace    # roll back to AeroSpace + SketchyBar + borders 
scripts/wm-switch.sh omniwm       # and forward again
```

kitty reloads its config with `ctrl+cmd+,` or on restart.

## zsh configuration

`macos/config/zsh/zshrc` is the entry point: it sets macOS-specific environment (JAVA_HOME by
globbing the JVM directories, `ANDROID_HOME`, `$path`, lazy RVM, Swissquote timesheet
aliases/functions), then sources the portable modules from `common/config/zsh/`.

**The source order at the bottom of `zshrc` is load-bearing and failures are silent:**
`cache → history → aliases → secrets → completion → plugins → keybindings → prompt`.
`cache.zsh` defines `zsh_eval_cache`, which `plugins.zsh` and `prompt.zsh` both call.
`completion.zsh` must run `compinit` before `plugins.zsh` sources fzf-tab (fzf-tab wraps the
completion system), and `keybindings.zsh` must run after plugins so its `bindkey` calls win.

Inside `plugins.zsh` the order is also load-bearing: fzf → fzf-tab → zsh-autosuggestions →
zoxide → **zsh-syntax-highlighting last**, because it wraps every ZLE widget that exists when it
is sourced.

### Startup time

A shell start is ~70ms; it was ~145ms before the caching below, and regressions are easy to
introduce because everything here is optional and silent. What keeps it down:

- **No process spawns in the rc path.** `zsh_eval_cache` (`cache.zsh`) stores what
  `starship init zsh` and `zoxide init zsh` print under `~/.cache/zsh`, zcompiled, and sources
  that; JAVA_HOME comes from a glob rather than `/usr/libexec/java_home`. Anything new that
  wants `eval "$(tool init zsh)"` should go through `zsh_eval_cache` instead. The caches are
  keyed on the tool's binary, so a `brew upgrade` refreshes them but changed *arguments* do not
  — `rm -rf ~/.cache/zsh` after editing a call.
- **`compinit -C` on the fast path.** `completion.zsh` runs the full audit at most once a day
  and has to `touch` the dump itself to keep that promise, since compinit only rewrites it when
  fpath actually changed.
- **The prompt is the other half of the budget.** Every prompt runs `starship prompt`, and
  starship's own modules shell out for versions — see the `[custom.java]` note in
  `starship.toml` for why the stock `[java]` module is disabled.

Measure with `for i in $(seq 10); do /usr/bin/time zsh -l -i -c exit; done` (kitty starts *login*
shells, so `-l` matters — that is what runs `~/.zlogin`, where RVM installs an eager
`source ~/.rvm/scripts/rvm` that undoes the lazy wrappers in `zshrc`), and profile with
`zmodload zsh/zprof` at the top of a throwaway `$ZDOTDIR/.zshrc` plus `zprof` at the bottom.
zprof only sees functions, so time command substitutions with
`PS4='+%D{%s%6.}|%N:%i> ' zsh -i -x -c exit` instead.

### Guard everything

The same config is shared across machines that do not all have Maven, RVM, the Android SDK or
the Swissquote CA bundle. Every optional thing is behind `(( $+commands[foo] ))`, `[[ -d ... ]]`
or `[[ -f ... ]]`, and `$path` is built by filtering candidates through `[[ -d ]]`. Follow this
when adding anything: an unconditional export of a missing path is worse than nothing
(`SSL_CERT_FILE` pointing at a missing file breaks *every* HTTPS request; a bad `JAVA_HOME`
aborts Gradle/Maven outright).

### eza flags

Always write `--icons=auto` (or `--icons=always` in fzf-tab previews), never a bare `--icons`.
Since eza 0.19 the flag takes an optional value, so a trailing bare `--icons` swallows the next
positional argument.

## Key bindings: kitty and zsh are one contract

`macos/config/kitty/kitty.conf` maps macOS-convention keys (`cmd+left`, `alt+bksp`, …) to the
standard emacs-mode control sequences, and `common/config/zsh/keybindings.zsh` binds those
sequences to ZLE widgets. **Changing one without the other breaks the key.** Both files carry the
same table in comments; keep them in sync, and keep the README's key table in sync too.

`ctrl+c` is deliberately unmapped in kitty so it reaches the tty as SIGINT.
`ctrl+alt+left/right` cycles kitty tabs and `ctrl+alt+up/down` cycles splits — plain `alt+arrow`
stays word movement.

## Secrets

Nothing secret is committed. `common/config/zsh/secrets.zsh` exposes `secret <service-name>`,
which reads the macOS Keychain (`security`) or libsecret (`secret-tool`). The `jira` wrapper
resolves `JIRA_API_TOKEN` lazily on first call so no shell startup pays for a Keychain read or
an unlock prompt. Add new secrets the same way — a lazy wrapper around `secret`, never an export
at startup and never a value in the repo.

## OmniWM (current window manager)

`settings.luau` holds only overrides of OmniWM's defaults and returns an `OmniWMSettings` table;
the types live in `/Applications/OmniWM.app/Contents/Resources/OmniWM_OmniWM.bundle/Contents/Resources/omniwm-config.d.luau`
(check field names there — the app rejects unknown keys). `hotkeys = {}` deliberately clears every
default shortcut (Option+digits/arrows break typing on a Swiss layout); all bindings are in
`init.luau`. Workspace and app-rule `id`s are stable UUIDs: never regenerate them. The bar is
OmniShell (default widgets copied to `~/.config/omniwm/shell/default/`, not in dotfiles); it
replaces the macOS menu bar, which stays auto-hidden under both stacks. Chord key names: use
`Delete` (not `Backspace`) — an invalid chord makes OmniWM drop the whole init.luau, so check
`log show --last 2m --predicate 'process == "OmniWM"' | grep OmniWM:config` after edits. IPC (`ipcEnabled`) is on for `omniwmctl`.

## SketchyBar (rollback stack only, not running)

Lua config driven by [SbarLua](https://github.com/FelixKratz/SbarLua), whose native module is
loaded from `~/.local/share/sketchybar_lua/` by `helpers/init.lua`.

Startup chain:

1. `sketchybarrc` → `require("helpers")` → `helpers/init.lua` sets `package.cpath` and runs
   `(cd helpers && make)`, so the C helpers are **rebuilt on every sketchybar start**.
2. `init.lua` constructs the AeroSpace client and blocks until its socket answers, then
   `require`s `bar` → `default` → `items` inside `sbar.begin_config()`/`end_config()` and enters
   `sbar.event_loop()`.

Pieces:

- `aerospace.lua` — hand-rolled client speaking AeroSpace's JSON protocol over the unix socket
  `/tmp/bobko.aerospace-$USER.sock`. Exposed to items as `sbar.aerospace`.
- `items/init.lua` — the registry; a new item must be `require`d there to appear.
- `items/widgets/*.lua` — right-side widgets. `cpu.lua` and the network widget `sbar.exec` their
  C event provider (`helpers/event_providers/{cpu_load,network_load}/bin/…`), which pushes custom
  events (`cpu_update`, …) on a timer.
- `helpers/menus/menus.c` — native macOS menu-bar reader used by `items/menus.lua`.
- `colors.lua` (Sonokai palette), `settings.lua`, `icons.lua` — shared styling. The palette is
  also mirrored in `plugins.zsh` (`ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#7f8490'` is
  `colors.grey`); keep them consistent.

Requires `luarocks install lua-cjson luaposix` — `aerospace.lua` needs both.

## AeroSpace ↔ SketchyBar coupling (rollback stack)

`aerospace.toml` drives the bar: `after-startup-command` launches `sketchybar`, and
`exec-on-workspace-change` fires `sketchybar --trigger aerospace_workspace_change`, which
`items/spaces.lua` subscribes to. `gaps.outer.top = 60` is what leaves room for the bar — changing
the bar height in `bar.lua` means changing that gap too.

## scripts/

On `$PATH` via `zshrc`. Mixed provenance: several (`mr_clean`, `superfind`, `superkill`,
`show_running_activities.sh`, `restart_pulseaudio.sh`) have
`#!/usr/bin/env fish` shebangs and use fish `$argv` syntax, and some are Linux-only
(`lock.sh` uses i3lock, `setRandomWallpapers.sh` uses feh, with hardcoded `/home/toto` paths).
Don't assume a script is portable or POSIX — read the shebang before editing.

## Arch Linux side

Config only, no installer; apply by copying or symlinking by hand. The shell is zsh, same as
macOS: `archlinux/config/zsh/zshrc` is symlinked to `~/.zshrc` and sources the same `common/`
modules. Those modules must therefore never assume a Homebrew path — `plugins.zsh` looks each
plugin up through `_zsh_plugin_find` (Homebrew first, then pacman's `/usr/share/...`), and a new
plugin needs both locations listed.

## Conventions

- Comments explain *why*, especially when a line exists to work around a specific failure —
  most non-obvious lines here carry that history, and it is worth preserving when refactoring.
- Commit messages are short imperative sentences ("Pin kitty's shell to /bin/zsh"). Work lands
  on `master`, occasionally via a PR from a `feat/…` branch.
- The README documents installed tools, the key table and the secrets step; update it when
  adding a tool to `install.sh` or changing a key binding.
