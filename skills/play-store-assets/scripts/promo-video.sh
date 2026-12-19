#!/usr/bin/env bash
# Build a promo/preview video from screen recordings with caption cards.
# usage: promo-video.sh <out.mp4> <WxH> <clips.tsv> [accent_hex_no_hash] [bg_hex_no_hash]
#   clips.tsv (tab sep): recording.mp4 <TAB> caption <TAB> seconds_to_use <TAB> start_offset_seconds(optional)
#   Play: upload to YouTube (public/unlisted, ads off, not age-restricted) and paste the URL. Portrait 1080x1920 or landscape 1920x1080 are both supported;
#   no black side bars on portrait. First 30 s autoplays muted: real app UI within 10 s, captions on.
#   Output is H.264/AAC (YouTube re-encodes).
# Env: CAPFG=hex (caption colour without #, use a dark one on light backgrounds), CAPDIV=20 (caption font = height/CAPDIV; 24 keeps long captions on one line).
# Each clip: caption bar on top (first 2.5s), 0.4s crossfade, silent audio track added (App Store requires an audio track).
set -euo pipefail
OUT=${1:?out}; SIZE=${2:?WxH}; TSV=${3:?tsv}; ACC=${4:-7c5cff}; BG=${5:-0a0a1f}
W=${SIZE%x*}; H=${SIZE#*x}; T=$(mktemp -d); n=0
CHROME=${CHROME:-"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"}
HERE=$(cd "$(dirname "$0")/../templates" && pwd)
while IFS=$'\t' read -r SRC CAP DUR OFF || [ -n "${SRC:-}" ]; do
  [ -z "${SRC:-}" ] && continue; n=$((n+1)); OFF=${OFF:-0}
  CH=$((H*14/100))
  CAPURL="file://$HERE/caption.html?fs=$((H/${CAPDIV:-20}))${CAPFG:+&c=%23$CAPFG}&t=$(python3 -I -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$CAP")"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 --default-background-color=00000000 \
    --virtual-time-budget=2000 --window-size="$W,$CH" --screenshot="$T/cap$n.png" "$CAPURL" >/dev/null 2>&1
  ffmpeg -nostdin -loglevel error -y -ss "$OFF" -t "$DUR" -i "$SRC" -loop 1 -t "$DUR" -i "$T/cap$n.png" -f lavfi -i "anullsrc=r=44100:cl=stereo" -shortest \
    -filter_complex "[0:v]scale=-2:$((H*82/100)):flags=lanczos,pad=$W:$H:(ow-iw)/2:$((H*15/100)):color=0x$BG,fps=30[b];\
[1:v]format=rgba,fade=t=in:st=0.2:d=0.3:alpha=1,fade=t=out:st=2.5:d=0.3:alpha=1[c];[b][c]overlay=0:$((H*3/100)):eof_action=pass,format=yuv420p[v]" \
    -map "[v]" -map 2:a -c:v libx264 -profile:v high -level 4.0 -preset slow -crf 18 -maxrate 12M -bufsize 24M -r 30 -c:a aac -b:a 256k -ar 44100 -ac 2 -t "$DUR" "$T/c$n.mp4"
done < "$TSV"
# concat with crossfades
inputs=(); filt=""; prev="0:v"; acc=0
for i in $(seq 1 $n); do inputs+=(-i "$T/c$i.mp4"); done
if [ $n -eq 1 ]; then cp "$T/c1.mp4" "$OUT"; else
  for i in $(seq 1 $((n-1))); do
    d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$T/c$i.mp4"); acc=$(python3 -I -c "print(round($acc+$d-0.4,3))")
    filt+="[$prev][$i:v]xfade=transition=fade:duration=0.4:offset=$acc[x$i];"; prev="x$i"
  done
  afilt=$(for i in $(seq 0 $((n-1))); do printf "[%d:a]" $i; done)
  ffmpeg -loglevel error -y "${inputs[@]}" -filter_complex "${filt}${afilt}concat=n=$n:v=0:a=1[a]" -map "[$prev]" -map "[a]" \
    -c:v libx264 -profile:v high -level 4.0 -crf 18 -maxrate 12M -bufsize 24M -r 30 -pix_fmt yuv420p -c:a aac -b:a 256k -ar 44100 -ac 2 -shortest -movflags +faststart "$OUT"
fi
echo "$OUT"; ffprobe -v error -show_entries stream=width,height,r_frame_rate,duration -of csv=p=0 "$OUT"
