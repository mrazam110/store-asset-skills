#!/usr/bin/env bash
# Google Play store icon.  usage: icon.sh <in.png> <out.png> [bg_hex_no_hash]
# Official: 512x512, 32-bit PNG (alpha channel present), <=1024 KB; full-square artwork; no rounded corners, no outer drop shadow
# (Play applies mask and shadow); no text/badges implying rank, price or category. An opaque brand background is preferred
# (transparent areas show the Play UI colour). This script scales to 512x512 and flattens onto bg (default white) but writes RGBA so it is a true 32-bit PNG.
set -euo pipefail
IN=${1:?in.png}; OUT=${2:?out.png}; BG=${3:-ffffff}
ffmpeg -nostdin -loglevel error -y -i "$IN" -filter_complex "color=c=0x$BG:s=512x512[bg];[0:v]scale=512:512:flags=lanczos,format=rgba[fg];[bg][fg]overlay=format=auto,format=rgba" -frames:v 1 -pix_fmt rgba "$OUT"
w=$(sips -g pixelWidth "$OUT" | awk '/pixelWidth/{print $2}'); h=$(sips -g pixelHeight "$OUT" | awk '/pixelHeight/{print $2}'); a=$(sips -g hasAlpha "$OUT" | awk '/hasAlpha/{print $2}'); kb=$(( $(stat -f%z "$OUT")/1024 ))
echo "$OUT ${w}x${h} alpha=$a ${kb}KB"; [ "$w" = 512 ] && [ "$h" = 512 ] && [ "$a" = yes ] && [ "$kb" -le 1024 ] && echo "OK" || { echo "FAIL"; exit 1; }
