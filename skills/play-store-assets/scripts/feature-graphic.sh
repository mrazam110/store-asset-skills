#!/usr/bin/env bash
# 1024x500 Play feature graphic (JPEG, no alpha). usage: feature-graphic.sh <out.jpg> <raw_screenshot.png> "<headline>" ["<sub>"] [b1] [b2] [accent]
# Official rules: no device imagery (frame is off), no badges/awards/rankings/prices/CTA, all text and UI inside Google's safe box (central 15-85% of both axes, from the official cut-off diagram), vibrant background (avoid pure white/black/dark grey),
# do not repeat the short description verbatim, add alt text in Play Console. Headline <= 5 words.
set -euo pipefail
OUT=${1:?out}; RAW=${2:?raw}; HEAD=${3:?headline}; SUB=${4:-}
B1=${5:-%236a4cff}; B2=${6:-%23311b92}; ACC=${7:-%2300d4ff}
T=$(mktemp -d); printf '%s\t%s\t%s\t\n' "$RAW" "$HEAD" "$SUB" > "$T/t.tsv"
# render at 2x for crispness then downscale
MODE=feature FRAME=none "$(dirname "$0")/compose.sh" 2048x1000 "$T" "$T/t.tsv" "$B1" "$B2" "$ACC" >/dev/null
case "$OUT" in
  *.png) ffmpeg -loglevel error -y -i "$T/01.png" -vf "scale=1024:500:flags=lanczos,format=rgb24" -frames:v 1 "$OUT" ;;
  *) ffmpeg -loglevel error -y -i "$T/01.png" -vf "scale=1024:500:flags=lanczos,format=yuvj444p" -q:v 1 "$OUT" ;;
esac
. "$(dirname "$0")/lib.sh"; echo "$OUT"; echo "$(img_w "$OUT")x$(img_h "$OUT")"
