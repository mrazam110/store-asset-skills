#!/usr/bin/env bash
# Compose marketing screenshots from raw device captures.
# Env: FRAME=phone|none (default phone). Google Play advises against device imagery, so FRAME=none is the safe choice there.
# usage: compose.sh <WxH> <out_dir> <screens.tsv> [b1] [b2] [accent] [fg]
#   screens.tsv columns (tab separated, no header): raw_png <TAB> headline <TAB> subline(optional) <TAB> badge(optional)
#   e.g. 6.9" iPhone: 1320x2868   13" iPad: 2064x2752   Play phone: 1080x1920 (or 1080x2160)
set -euo pipefail
SIZE=${1:?size WxH}; OUT=${2:?out dir}; TSV=${3:?tsv}
B1=${4:-%231b1146}; B2=${5:-%230a0a1f}; ACC=${6:-%237c5cff}; FG=${7:-%23ffffff}
FRAME=${FRAME:-phone}; MODE=${MODE:-}
W=${SIZE%x*}; H=${SIZE#*x}
CHROME=${CHROME:-"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"}
HERE=$(cd "$(dirname "$0")/../templates" && pwd)
mkdir -p "$OUT"; i=0
enc(){ python3 -I -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$1"; }
while IFS=$'\t' read -r RAW HEAD SUB BADGE || [ -n "${RAW:-}" ]; do
  [ -z "${RAW:-}" ] && continue; i=$((i+1))
  ABS=$(cd "$(dirname "$RAW")" && pwd)/$(basename "$RAW")
  URL="file://$HERE/shot.html?w=$W&h=$H&img=$(enc "file://$ABS")&head=$(enc "$HEAD")&sub=$(enc "${SUB:-}")&badge=$(enc "${BADGE:-}")&b1=$B1&b2=$B2&accent=$ACC&fg=$FG&frame=$FRAME&mode=$MODE"
  F=$(printf "%s/%02d.png" "$OUT" "$i")
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
    --allow-file-access-from-files --virtual-time-budget=4000 \
    --window-size="$W,$H" --screenshot="$F" "$URL" >/dev/null 2>&1
  echo "wrote $F"
done < "$TSV"
echo "Verify: sips -g pixelWidth -g pixelHeight $OUT/*.png  (must equal ${W}x${H}; headless Chrome can be a few px short on height)"
