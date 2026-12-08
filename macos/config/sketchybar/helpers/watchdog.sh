#!/bin/sh
#
# SketchyBar freeze watchdog (run every minute by launchd, see
# macos/config/launchd/com.alexandrethauvin.sketchybar-watchdog.plist).
#
# SketchyBar draws the bar, but every update -- clock included -- comes from
# the Lua config process, and SketchyBar delivers events to it with a blocking
# mach send. So if a Lua callback ever blocks, SketchyBar's main thread blocks
# with it: the bar stays on screen, frozen, and stops answering queries.
# (Observed 2026-12-08: Lua stuck in read() on the old AeroSpace socket,
# SketchyBar stuck in mach_msg delivering a trigger to it.)
#
# The clock item is the canary: if SketchyBar does not answer within 5s, or the
# label is not the current/previous minute, on two checks in a row, we act.
# We then capture evidence (a `sample` of the hung process + the last log
# lines) and restart the config with `sketchybar --reload`.
#
# Evidence: ~/Library/Logs/sketchybar-watchdog/

set -u
PATH=/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin

LOGDIR="$HOME/Library/Logs/sketchybar-watchdog"
STATE="$LOGDIR/.strikes"
mkdir -p "$LOGDIR"

log() { printf '%s %s\n' "$(date '+%F %T')" "$*" >>"$LOGDIR/watchdog.log"; }

# Not our job to start sketchybar (AeroSpace does); only to unstick it.
pgrep -xq sketchybar || { rm -f "$STATE"; exit 0; }

shown=$(timeout 5 sketchybar --query calendar 2>/dev/null | jq -r '.label.value // empty')
[ -n "$shown" ] || shown="<no answer>"
now=$(date +%H:%M)
prev=$(date -v-1M +%H:%M)

if [ "$shown" = "$now" ] || [ "$shown" = "$prev" ]; then
  rm -f "$STATE"
  exit 0
fi

# Just after wake the clock can lag a few seconds; require two strikes.
strikes=$(( $(cat "$STATE" 2>/dev/null || echo 0) + 1 ))
echo "$strikes" >"$STATE"
[ "$strikes" -ge 2 ] || exit 0
rm -f "$STATE"

stamp=$(date +%Y%m%d-%H%M%S)
# The config process is the lua child of sketchybar (it forks helpers of its own).
lua_pid=$(pgrep -P "$(pgrep -x sketchybar | head -1)" -f 'lua main\.lua' | head -1)

if [ -n "$lua_pid" ]; then
  log "FROZEN: clock shows '$shown' at $now; lua pid $lua_pid alive -> sampling + restart"
  sample "$lua_pid" 3 -file "$LOGDIR/sample-$stamp.txt" >/dev/null 2>&1
  ps -o pid,stat,etime,%cpu,rss,command -p "$lua_pid" >>"$LOGDIR/sample-$stamp.txt" 2>&1
  pkill -f 'lua main\.lua'
else
  log "DEAD: clock shows '$shown' at $now; no lua process -> restart"
fi
tail -n 50 "$HOME/Library/Logs/sketchybar-lua.log" >"$LOGDIR/lua-log-$stamp.txt" 2>/dev/null

# Killing the Lua side unblocks SketchyBar; if it is still wedged, restart it
# outright (AeroSpace only launches it at startup, so we relaunch it ourselves).
sleep 1
if timeout 10 sketchybar --reload; then
  log "reloaded"
else
  log "sketchybar unresponsive after killing lua -> restarting sketchybar"
  pkill -x sketchybar; sleep 1
  nohup sketchybar >/dev/null 2>&1 &
fi

# Keep the evidence folder bounded.
find "$LOGDIR" -name 'sample-*' -mtime +30 -delete
find "$LOGDIR" -name 'lua-log-*' -mtime +30 -delete
