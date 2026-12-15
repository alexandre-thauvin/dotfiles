#!/usr/bin/env bash
# One-shot migration of a Mac to the OmniWM desktop stack from these dotfiles:
# OmniWM (tiling WM + OmniShell bar) + Karabiner (Caps Lock -> Ctrl+Cmd hyper).
# Retires AeroSpace/SketchyBar/JankyBorders if present (configs stay in the repo).
#
#   curl -fsSL https://raw.githubusercontent.com/alexandre-thauvin/dotfiles/master/scripts/omniwm-migrate.sh | bash
#   or: ~/dotfiles/scripts/omniwm-migrate.sh
#
# Idempotent: safe to re-run after fixing whatever it reported. Every step is
# logged to ~/Library/Logs/omniwm-migrate.log. Undo: scripts/wm-switch.sh aerospace
set -uo pipefail

DOTFILES="${DOTFILES:-$HOME/dotfiles}"
REPO="${DOTFILES_REPO:-https://github.com/alexandre-thauvin/dotfiles.git}"
LOG="$HOME/Library/Logs/omniwm-migrate.log"
BACKUP="$HOME/.config/backup/omniwm-migrate-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$(dirname "$LOG")"
exec > >(tee -a "$LOG") 2>&1

ok()   { printf '\033[32m✔\033[0m %s\n' "$*"; }
warn() { printf '\033[33m!\033[0m %s\n' "$*"; WARNINGS+=("$*"); }
die()  { printf '\033[31m✘ %s\033[0m\nLog: %s\n' "$*" "$LOG"; exit 1; }
WARNINGS=()

echo "== OmniWM migration $(date) =="
[ "$(uname)" = Darwin ] || die "macOS only."

# 1. Homebrew
if ! command -v brew >/dev/null; then
  [ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
fi
command -v brew >/dev/null || die "Homebrew missing. Install it first: https://brew.sh then re-run."
ok "Homebrew $(brew --version | head -1)"

# 2. Dotfiles (clone or fast-forward; never touch local changes)
if [ -d "$DOTFILES/.git" ]; then
  if [ -z "$(git -C "$DOTFILES" status --porcelain)" ]; then
    git -C "$DOTFILES" pull --ff-only -q && ok "dotfiles updated" || warn "dotfiles pull failed, using the local copy"
  else
    warn "dotfiles has local changes, not pulling (using the local copy)"
  fi
else
  git clone -q "$REPO" "$DOTFILES" || die "git clone $REPO failed (network/proxy?)."
  ok "dotfiles cloned to $DOTFILES"
fi
CFG="$DOTFILES/macos/config"
[ -f "$CFG/omniwm/settings.luau" ] || die "$CFG/omniwm/settings.luau missing; repo layout changed?"

# 3. Apps
for cask in omniwm karabiner-elements font-hack-nerd-font font-sf-pro sf-symbols; do
  if brew list --cask "$cask" >/dev/null 2>&1; then ok "$cask already installed"
  else brew install --cask "$cask" >/dev/null && ok "$cask installed" || warn "brew install --cask $cask failed (company policy? install it manually)"
  fi
done
[ -d /Applications/OmniWM.app ] || die "OmniWM.app not installed; cannot continue."

# 4. Configs: back up anything that isn't already our symlink, then link
link() { # link <target-in-repo> <path-in-home>
  local src=$1 dst=$2
  if [ "$(readlink "$dst" 2>/dev/null)" = "$src" ]; then ok "$dst already linked"; return; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mkdir -p "$BACKUP" && mv "$dst" "$BACKUP/" && ok "backed up old $dst -> $BACKUP/"
  fi
  mkdir -p "$(dirname "$dst")" && ln -s "$src" "$dst" && ok "linked $dst"
}
link "$CFG/omniwm"    "$HOME/.config/omniwm"
link "$CFG/karabiner" "$HOME/.config/karabiner"

# 5. Switch the stack (retires AeroSpace stack, menu-bar autohide, login item, starts OmniWM)
"$DOTFILES/scripts/wm-switch.sh" omniwm || warn "wm-switch.sh omniwm reported an error (see log)"
open -a "Karabiner-Elements" 2>/dev/null || true

# 6. Verify
sleep 3
pgrep -xq OmniWM && ok "OmniWM is running" || warn "OmniWM is not running: open it from /Applications"
if log show --last 1m --predicate 'process == "OmniWM"' --style compact 2>/dev/null | grep -i 'OmniWM:config' | grep -iq error; then
  warn "OmniWM reported a config error:"; log show --last 1m --predicate 'process == "OmniWM"' --style compact | grep -i 'OmniWM:config' | tail -5
fi
if command -v omniwmctl >/dev/null && omniwmctl query workspaces >/dev/null 2>&1; then
  ok "omniwmctl answers: OmniWM is managing windows"
else
  warn "omniwmctl not available yet (normal on first run, see step C below)"
fi

cat <<'EOF'

== Manual steps (macOS requires a click for these) ==
 A. System Settings > Privacy & Security > Accessibility: enable OmniWM.
    Same under Input Monitoring. Screen Recording is optional (skip it).
 B. Karabiner-Elements: allow its system extension + Input Monitoring when asked
    (Caps Lock becomes Ctrl+Cmd, which all OmniWM shortcuts use).
 C. OmniWM menu-bar icon > "Install CLI to PATH".
 D. Test: Caps Lock + 2 should jump to workspace 2.
    Full-screen apps live outside OmniWM: un-fullscreen them.

Something wrong?  Re-run this script (safe), check the log, or roll back:
  ~/dotfiles/scripts/wm-switch.sh aerospace
EOF
if [ ${#WARNINGS[@]} -gt 0 ]; then
  echo; echo "== ${#WARNINGS[@]} warning(s) =="; printf ' - %s\n' "${WARNINGS[@]}"
fi
echo "Log: $LOG"
