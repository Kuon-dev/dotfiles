#!/bin/bash
# What's playing, from any app that tells macOS about it (Kanade, browsers,
# Spotify...). Needs media-control; without it the bar just shows no song.
#
#   now_playing.sh watch   tell the bar about every change, until stopped
#   now_playing.sh stop    stop watching
#   now_playing.sh get     the current track as JSON, or null
#   now_playing.sh cover   save the cover, print its path if there is one
#   now_playing.sh open    bring the player to the front
cache="$HOME/.cache/sketchybar-ma"
pid_file="$cache/watch.pid"
command -v media-control >/dev/null || exit 0
mkdir -p "$cache"

stop() {
  local old
  old="$(cat "$pid_file" 2>/dev/null)" || return 0
  # The file could be out of date, so make sure it's really our watcher
  if ps -o command= -p "$old" 2>/dev/null | grep -q 'now_playing.sh watch'; then
    kill "$old"
  fi
  rm -f "$pid_file"
}

case "$1" in
  watch)
    stop
    echo $$ > "$pid_file"
    # media-control starts a helper that outlives it, so run them as one
    # process group and stop the whole group
    set -m
    media-control stream --no-artwork --debounce=80 | while read -r _; do
      sketchybar --trigger ma_now_playing || exit
    done &
    group="$(jobs -p)"
    trap 'kill -- "-$group" 2>/dev/null' EXIT
    trap 'exit 0' TERM INT HUP
    wait
    ;;
  stop) stop ;;
  get)
    track="$(media-control get --no-artwork --now)"
    pid="$(jq -r '.processIdentifier? // empty' <<< "$track")"
    # Skip browsers without a window: those are automated tests
    case "$(ps -o comm= -p "${pid:-0}" 2>/dev/null)" in
      *headless*) echo null ;;
      *) printf '%s\n' "$track" ;;
    esac
    ;;
  cover)
    raw="$cache/raw.$$" small="$cache/small.$$.png"
    trap 'rm -f "$raw" "$small"' EXIT
    media-control get | jq -r '.artworkData? // empty' | base64 -d > "$raw" 2>/dev/null
    [ -s "$raw" ] || exit 0
    # Cut a square out of the middle (video thumbnails are wide)
    side="$(sips -g pixelWidth -g pixelHeight "$raw" 2>/dev/null | awk '/pixel/ {print $2}' | sort -n | head -1)"
    [ -n "$side" ] || exit 0
    sips -s format png -c "$side" "$side" "$raw" --out "$small" >/dev/null 2>&1 || exit 0
    sips -z 44 44 "$small" >/dev/null 2>&1
    sips -s format bmp -z 8 8 "$small" --out "$cache/colors.bmp" >/dev/null 2>&1
    mv "$small" "$cache/cover.png" && echo "$cache/cover.png"
    ;;
  open)
    track="$(media-control get --no-artwork)"
    app="$(jq -r '.parentApplicationBundleIdentifier? // .bundleIdentifier? // empty' <<< "$track")"
    pid="$(jq -r '.processIdentifier? // empty' <<< "$track")"
    if [ -n "$app" ]; then
      open -b "$app"
    elif [ -n "$pid" ]; then
      # Not an installed app, so find its window by process
      osascript -l JavaScript -e "ObjC.import('AppKit'); \$.NSRunningApplication.runningApplicationWithProcessIdentifier($pid).activateWithOptions(1)" >/dev/null
    fi
    ;;
esac
