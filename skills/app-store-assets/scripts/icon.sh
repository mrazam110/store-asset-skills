#!/usr/bin/env bash
# App Store icon master check / fix.  usage: icon.sh <in.png> <out.png> [bg_hex_no_hash]
# Official: single 1024x1024 image feeds all variants (Xcode docs); square, unmasked art. The App Store (light/"Any") icon must be OPAQUE:
# a build with an alpha channel in it fails upload with ITMS-90717 "Invalid large app icon" (Apple Developer Forums threads 795411, 798597).
# Only the optional Dark variant is supposed to have a transparent background; Tinted must be grayscale.
# This script scales to 1024x1024 (Lanczos) and flattens onto a solid background so no alpha channel remains, then verifies.
set -euo pipefail
IN=${1:?in.png}; OUT=${2:?out.png}; BG=${3:-ffffff}
ffmpeg -nostdin -loglevel error -y -i "$IN" -filter_complex "color=c=0x$BG:s=1024x1024[bg];[0:v]scale=1024:1024:flags=lanczos,format=rgba[fg];[bg][fg]overlay=format=auto,format=rgb24" -frames:v 1 "$OUT"
w=$(sips -g pixelWidth "$OUT" | awk '/pixelWidth/{print $2}'); h=$(sips -g pixelHeight "$OUT" | awk '/pixelHeight/{print $2}'); a=$(sips -g hasAlpha "$OUT" | awk '/hasAlpha/{print $2}')
echo "$OUT ${w}x${h} alpha=$a"; [ "$w" = 1024 ] && [ "$h" = 1024 ] && [ "$a" = no ] && echo "OK: 1024x1024, opaque" || { echo "FAIL"; exit 1; }
echo "Reminder: do not pre-round corners or bake shadows/glows; keep key content centred. Ship it in the Xcode asset catalog (iOS 1024pt well) or Icon Composer file."
