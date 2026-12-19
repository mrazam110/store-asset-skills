#!/usr/bin/env bash
# Validate Google Play assets against the official rules (see references/official-specs.md, verified 2026-11-21).
# usage: validate.sh <dir>   Name files by role so the right rule applies:
#   feature*.{jpg,png}  1024x500, no alpha          icon*.png  512x512 PNG, <=1024KB (alpha allowed)
#   tablet*/large*      each side 1080-7680, 16:9 or 9:16, no alpha, <=8MB
#   foldable*           each side 960-3840, no alpha, <=8MB
#   anything else       phone: each side 320-3840, long side <= 2.3x short side, no alpha, <=8MB
# Warnings (not failures): phone shots under 1080x1920 / 1920x1080 are not eligible for recommendation surfaces.
set -uo pipefail
bad=0
for f in "${1:?dir}"/*.png "$1"/*.jpg "$1"/*.jpeg; do
  [ -f "$f" ] || continue
  b=$(basename "$f"); w=$(sips -g pixelWidth "$f" | awk '/pixelWidth/{print $2}'); h=$(sips -g pixelHeight "$f" | awk '/pixelHeight/{print $2}')
  alpha=$(sips -g hasAlpha "$f" | awk '/hasAlpha/{print $2}'); kb=$(( $(stat -f%z "$f") / 1024 ))
  s=$((w<h?w:h)); l=$((w>h?w:h)); msg=""; warn=""
  case "$b" in
    feature*) { [ "$w" = 1024 ] && [ "$h" = 500 ]; } || msg="feature graphic must be exactly 1024x500"; [ "$alpha" = yes ] && msg="$msg has alpha (use JPEG or 24-bit PNG)";;
    icon*)    { [ "$w" = 512 ] && [ "$h" = 512 ]; } || msg="icon must be 512x512"; case "$b" in *.png) ;; *) msg="$msg icon must be PNG";; esac; [ "$alpha" = yes ] || msg="$msg not 32-bit (needs an alpha channel; use icon.sh)"; [ "$kb" -le 1024 ] || msg="$msg >1024KB";;
    tablet*|large*) { [ "$s" -ge 1080 ] && [ "$l" -le 7680 ]; } || msg="side outside 1080-7680"
        { [ $((w*9)) = $((h*16)) ] || [ $((w*16)) = $((h*9)) ]; } || msg="$msg not 16:9 / 9:16"
        [ "$alpha" = yes ] && msg="$msg has alpha"; [ "$kb" -le 8192 ] || msg="$msg >8MB";;
    foldable*) { [ "$s" -ge 960 ] && [ "$l" -le 3840 ]; } || msg="side outside 960-3840"; [ "$alpha" = yes ] && msg="$msg has alpha"; [ "$kb" -le 8192 ] || msg="$msg >8MB";;
    *) { [ "$s" -ge 320 ] && [ "$l" -le 3840 ]; } || msg="side outside 320-3840"
       [ $((l*10)) -le $((s*23)) ] || msg="$msg long side more than 2.3x short side"
       [ "$alpha" = yes ] && msg="$msg has alpha (flatten it)"; [ "$kb" -le 8192 ] || msg="$msg >8MB"
       { [ "$s" -ge 1080 ] && [ "$l" -ge 1920 ]; } || warn="below 1080x1920: not eligible for recommendation surfaces";;
  esac
  if [ -n "$msg" ]; then echo "FAIL $f ${w}x${h}:$msg"; bad=1; else echo "ok   $f ${w}x${h} ${kb}KB ${warn:+(warn: $warn)}"; fi
done
echo "Reminders: tagline block <=20% of image; no fingers; device frames are discouraged, not banned; no rank/award/price/CTA text; clean status bar; alt text <=140 chars per asset; video: YouTube, ads off, public/unlisted, not age-restricted."
exit $bad
