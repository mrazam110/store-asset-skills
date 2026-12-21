#!/usr/bin/env bash
# iOS Simulator capture helpers. usage: capture.sh <cmd> [args]
#   boot <udid|name>          boot + open Simulator
#   status-bar                9:41, full battery, full wifi/cell, no carrier text
#   status-bar-clear
#   appearance light|dark
#   shot <name>               PNG -> raw/<name>.png (native device resolution)
#   rec-start <name>          H.264 video -> raw/<name>.mov  (stop with rec-stop)
#   rec-stop
#   seed <dir>                add every photo/video in <dir> to the Photos library
#   devices                   list available iPhone 6.9"/iPad 13" simulators
# Target device: $SIM (default "booted"). Output dir: ${RAW_DIR:-raw}
set -euo pipefail
if [ "$(uname -s)" != Darwin ]; then
  echo "capture.sh drives the iOS Simulator, which only runs on macOS. Capture on a Mac, copy the PNG/video files here, then use compose.sh, panorama.sh, promo-video.sh and validate.sh." >&2; exit 2
fi
SIM=${SIM:-booted}; RAW=${RAW_DIR:-raw}; mkdir -p "$RAW"
case "${1:-}" in
  boot) xcrun simctl boot "${2:?udid}" 2>/dev/null || true; open -a Simulator; xcrun simctl bootstatus "$2" -b ;;
  status-bar) xcrun simctl status_bar "$SIM" override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4 --operatorName "" ;;
  status-bar-clear) xcrun simctl status_bar "$SIM" clear ;;
  appearance) xcrun simctl ui "$SIM" appearance "${2:?light|dark}" ;;
  shot) xcrun simctl io "$SIM" screenshot --type=png "$RAW/${2:?name}.png"; echo "$RAW/$2.png" ;;
  rec-start) xcrun simctl io "$SIM" recordVideo --codec=h264 --force "$RAW/${2:?name}.mov" & echo $! > "$RAW/.recpid"; echo recording ;;
  rec-stop) kill -INT "$(cat "$RAW/.recpid")"; sleep 2; echo stopped ;;
  seed) xcrun simctl addmedia "$SIM" "${2:?dir}"/* ;;
  devices) xcrun simctl list devices available | grep -E "iPhone 1[5-9]|iPad Pro 1[13]" ;;
  *) sed -n '2,15p' "$0"; exit 1 ;;
esac
