#!/usr/bin/env bash
# Switch the macOS tiling WM stack, both ways.
#
#   wm-switch.sh omniwm     AeroSpace + SketchyBar + JankyBorders  ->  OmniWM (own bar + borders)
#   wm-switch.sh aerospace  rollback to the previous stack
#   wm-switch.sh restart    restart whichever stack is active
#
# OmniWM and AeroSpace refuse to manage windows side by side, so the switch is
# all-or-nothing. Configs for both stacks stay in macos/config/.
set -euo pipefail

UID_GUI="gui/$(id -u)"
AGENTS="$HOME/Library/LaunchAgents"
DOT="$HOME/dotfiles/macos/config"
WATCHDOG=com.alexandrethauvin.sketchybar-watchdog

menubar_autohide() { # menubar_autohide true|false -- applies live, unlike `defaults write`
  osascript -e "tell application \"System Events\" to set autohide menu bar of dock preferences to $1" >/dev/null
}

login_item() { # login_item add|remove <AppName>
  local action=$1 app=$2
  osascript -e "tell application \"System Events\" to delete (every login item whose name is \"$app\")" >/dev/null 2>&1 || true
  if [ "$action" = add ]; then
    osascript -e "tell application \"System Events\" to make login item at end with properties {path:\"/Applications/$app.app\", hidden:true}" >/dev/null
  fi
}

stop_aerospace_stack() {
  launchctl bootout "$UID_GUI/$WATCHDOG" 2>/dev/null || true
  rm -f "$AGENTS/$WATCHDOG.plist"
  brew services stop borders >/dev/null 2>&1 || true
  launchctl bootout "$UID_GUI/homebrew.mxcl.borders" 2>/dev/null || true
  pkill -x borders 2>/dev/null || true
  rm -f "$AGENTS/homebrew.mxcl.borders.plist"
  pkill -x AeroSpace 2>/dev/null || true
  pkill -x sketchybar 2>/dev/null || true
  pkill -f 'aerospace list-' 2>/dev/null || true   # CLI calls stuck on a dead socket
  # AeroSpace's start-at-login is an SMAppService entry that only the app can
  # drop, so uninstall it; rollback reinstalls it (config stays in dotfiles).
  brew uninstall --cask aerospace >/dev/null 2>&1 || true
  login_item remove AeroSpace
}

start_omniwm() {
  [ -d /Applications/OmniWM.app ] || brew install --cask omniwm
  [ -L "$HOME/.config/omniwm" ] || ln -sfn "$DOT/omniwm" "$HOME/.config/omniwm"
  # OmniShell (OmniWM's built-in bar: apple/app menus, workspaces, media,
  # battery, wifi, clock...) replaces the macOS menu bar, which stays hidden.
  menubar_autohide true
  login_item add OmniWM
  open -a OmniWM
}

stop_omniwm() {
  osascript -e 'quit app "OmniWM"' >/dev/null 2>&1 || pkill -x OmniWM 2>/dev/null || true
  login_item remove OmniWM
}

start_aerospace_stack() {
  [ -d /Applications/AeroSpace.app ] || brew install --cask nikitabobko/tap/aerospace
  brew list borders >/dev/null 2>&1 || brew install FelixKratz/formulae/borders
  brew list sketchybar >/dev/null 2>&1 || brew install sketchybar lua@5.4
  brew services start borders >/dev/null
  cp "$DOT/launchd/$WATCHDOG.plist" "$AGENTS/"
  launchctl bootstrap "$UID_GUI" "$AGENTS/$WATCHDOG.plist" 2>/dev/null || true
  menubar_autohide true   # SketchyBar draws over the hidden menu bar
  open -a AeroSpace   # starts sketchybar via after-startup-command; start-at-login re-registers itself
}

case "${1:-}" in
  omniwm)    stop_aerospace_stack; start_omniwm ;;
  aerospace) stop_omniwm; start_aerospace_stack ;;
  restart)
    if pgrep -xq OmniWM; then stop_omniwm; sleep 0.5; start_omniwm
    else pkill -x AeroSpace || true; pkill -x sketchybar || true; sleep 0.2; open -na AeroSpace
    fi ;;
  *) echo "usage: $0 omniwm|aerospace|restart" >&2; exit 2 ;;
esac
