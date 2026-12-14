#!/bin/sh
#
# Spotify control + now-playing helper, shared by the SketchyBar media item
# and the Karabiner media-key rule (keyboard play/pause/next/prev only ever
# drive Spotify, never whatever app macOS thinks is "now playing").
#
#   spotify.sh playpause      toggle; launches Spotify and starts playing if closed
#   spotify.sh next|previous  skip; no-op when Spotify is closed
#   spotify.sh state          JSON {state,name,artist,id} of the current track
#   spotify.sh artwork <uri>  path to a cached cover for a spotify:track: URI
#
# Covers come from Spotify's public oEmbed endpoint, not AppleScript, so the
# bar can show them without any Automation permission.

set -u
APP="Spotify"
CACHE="$HOME/Library/Caches/sketchybar/spotify"

running() { pgrep -xq "$APP"; }

tell() { osascript -e "tell application \"$APP\" to $1" >/dev/null 2>&1; }

case "${1:-}" in
  playpause)
    if running; then
      tell playpause
    else
      open -a "$APP" || exit 1
      # Spotify ignores "play" until its scripting bridge is up.
      i=0
      while [ $i -lt 40 ]; do
        sleep 0.5
        if running && tell play; then
          [ "$(osascript -e "tell application \"$APP\" to player state as string" 2>/dev/null)" = playing ] && exit 0
        fi
        i=$((i + 1))
      done
      exit 1
    fi
    ;;

  next)     running && tell "next track" ;;
  previous) running && tell "previous track" ;;

  state)
    if ! running; then
      echo '{"state":"stopped"}'
      exit 0
    fi
    osascript -l JavaScript -e '
      const s = Application("Spotify");
      const t = s.currentTrack();
      JSON.stringify({ state: s.playerState(), name: t.name(), artist: t.artist(), id: t.id() });
    ' 2>/dev/null || echo '{"state":"unknown"}'
    ;;

  artwork)
    uri="${2:-}"
    id="${uri##*:}"
    case "$id" in ''|*[!A-Za-z0-9]*) exit 1 ;; esac
    file="$CACHE/$id.png"
    if [ ! -s "$file" ]; then
      mkdir -p "$CACHE"
      # Keep the cache small: drop covers untouched for a week.
      find "$CACHE" -type f -mtime +7 -delete 2>/dev/null
      url=$(curl -fsS --max-time 5 "https://open.spotify.com/oembed?url=$uri" \
            | /usr/bin/jq -r '.thumbnail_url // empty') || exit 1
      [ -n "$url" ] || exit 1
      tmp="$file.tmp.$$"
      curl -fsS --max-time 10 -o "$tmp" "$url" \
        && sips -s format png -Z 64 "$tmp" --out "$file" >/dev/null 2>&1
      rm -f "$tmp"
      [ -s "$file" ] || exit 1
    fi
    printf '%s' "$file"
    ;;

  *)
    echo "usage: $0 playpause|next|previous|state|artwork <spotify:track:id>" >&2
    exit 2
    ;;
esac
