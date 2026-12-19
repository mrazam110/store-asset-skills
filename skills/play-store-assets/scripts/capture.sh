#!/usr/bin/env bash
# Android capture helpers. usage: capture.sh <cmd> [args]
#   demo-on            clean status bar (12:00, full battery/wifi, no notifications)
#   demo-off
#   shot <name>        screencap -> raw/<name>.png
#   rec-start <name>   screenrecord (max 180s/segment) -> raw/<name>.mp4 (pulled by rec-stop)
#   rec-stop
#   theme light|dark   system dark mode
#   info               size/density/api of the target device
# Honour ANDROID_SERIAL. Output dir: ${RAW_DIR:-raw}
set -euo pipefail
S=(); [ -n "${ANDROID_SERIAL:-}" ] && S=(-s "$ANDROID_SERIAL")
A(){ adb "${S[@]}" "$@"; }
RAW=${RAW_DIR:-raw}; mkdir -p "$RAW"
case "${1:-}" in
  demo-on)
    A shell settings put global sysui_demo_allowed 1
    A shell am broadcast -a com.android.systemui.demo -e command enter >/dev/null
    A shell am broadcast -a com.android.systemui.demo -e command clock -e hhmm 1200 >/dev/null
    A shell am broadcast -a com.android.systemui.demo -e command battery -e level 100 -e plugged false >/dev/null
    A shell am broadcast -a com.android.systemui.demo -e command network -e wifi show -e level 4 -e mobile show -e datatype none -e level 4 >/dev/null
    A shell am broadcast -a com.android.systemui.demo -e command notifications -e visible false >/dev/null ;;
  demo-off) A shell am broadcast -a com.android.systemui.demo -e command exit >/dev/null ;;
  shot) A exec-out screencap -p > "$RAW/${2:?name}.png"; echo "$RAW/$2.png" ;;
  rec-start) A shell rm -f /sdcard/_rec.mp4; (A shell screenrecord --bit-rate 16000000 /sdcard/_rec.mp4 & echo $! > "$RAW/.recpid"); echo "$2" > "$RAW/.recname"; echo recording ;;
  rec-stop) A shell pkill -INT screenrecord || true; sleep 2; N=$(cat "$RAW/.recname"); A pull /sdcard/_rec.mp4 "$RAW/$N.mp4" >/dev/null; echo "$RAW/$N.mp4" ;;
  theme) A shell cmd uimode night $([ "${2:-light}" = dark ] && echo yes || echo no) ;;
  info) A shell wm size; A shell wm density; A shell getprop ro.build.version.sdk ;;
  *) sed -n '2,12p' "$0"; exit 1 ;;
esac
