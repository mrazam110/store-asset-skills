#!/usr/bin/env bash
# Validate App Store assets against the official specs (see references/official-specs.md, verified 2026-11-21).
# usage: validate.sh <dir>
# Screenshots: exact accepted size (portrait or landscape), PNG/JPEG, no alpha.
# Previews (.mov/.m4v/.mp4): accepted resolution, 15-30 s, <=500 MB, <=30 fps, H.264 (or ProRes in .mov), AAC audio 44.1/48 kHz present.
set -uo pipefail
SHOT=" 1260x2736 1290x2796 1320x2868 1179x2556 1206x2622 1284x2778 1242x2688 1170x2532 1125x2436 1080x2340 1242x2208 750x1334 640x1096 640x1136 640x920 640x960 1398x2034 2007x2853 2064x2752 2048x2732 1488x2266 1512x2316 1668x2420 1668x2388 1640x2360 1668x2224 1536x2008 1536x2048 "
PREV=" 886x1920 1080x1920 750x1334 1200x1600 900x1200 "
swap(){ echo "${1#*x}x${1%x*}"; }
bad=0
for f in "${1:?dir}"/*; do
  [ -f "$f" ] || continue
  case "$f" in
   */icon*.png)
     w=$(sips -g pixelWidth "$f" | awk '/pixelWidth/{print $2}'); h=$(sips -g pixelHeight "$f" | awk '/pixelHeight/{print $2}'); a=$(sips -g hasAlpha "$f" | awk '/hasAlpha/{print $2}')
     m=""; { [ "$w" = 1024 ] && [ "$h" = 1024 ]; } || m="icon must be 1024x1024"; [ "$a" = yes ] && m="$m has alpha (ITMS-90717 on upload; flatten with icon.sh; only a Dark variant may be transparent)"
     [ -n "$m" ] && { echo "FAIL $f: $m"; bad=1; } || echo "ok   $f 1024x1024 opaque";;
   *.png|*.jpg|*.jpeg)
     w=$(sips -g pixelWidth "$f" | awk '/pixelWidth/{print $2}'); h=$(sips -g pixelHeight "$f" | awk '/pixelHeight/{print $2}'); a=$(sips -g hasAlpha "$f" | awk '/hasAlpha/{print $2}')
     m=""; d="${w}x${h}"; [[ "$SHOT" == *" $d "* || "$SHOT" == *" $(swap $d) "* ]] || m="$d is not an accepted screenshot size"; [ "$a" = yes ] && m="$m has alpha (flatten)"
     [ -n "$m" ] && { echo "FAIL $f: $m"; bad=1; } || echo "ok   $f $d";;
   *.mov|*.mp4|*.m4v)
     d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$f")
     IFS=, read -r codec w h fr < <(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name,width,height,r_frame_rate -of csv=p=0 "$f")
     IFS=, read -r acodec ar < <(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name,sample_rate -of csv=p=0 "$f")
     mb=$(( $(stat -f%z "$f")/1048576 )); res="${w}x${h}"; m=""
     python3 -I -c "import sys;d=float('$d');sys.exit(0 if 15<=d<=30 else 1)" || m="duration ${d}s outside 15-30"
     [[ "$PREV" == *" $res "* || "$PREV" == *" $(swap $res) "* ]] || m="$m $res is not an accepted preview resolution"
     python3 -I -c "import sys;n,d=('$fr/1').split('/')[:2];sys.exit(0 if float(n)/float(d)<=30.01 else 1)" || m="$m frame rate $fr > 30"
     case "$codec" in h264) ;; prores) case "$f" in *.mov) ;; *) m="$m ProRes must be .mov";; esac;; *) m="$m codec $codec not H.264/ProRes";; esac
     [ -z "$acodec" ] && m="$m no audio track (add a silent one)" || { [ "$ar" = 44100 ] || [ "$ar" = 48000 ] || m="$m audio sample rate $ar not 44.1/48 kHz"; }
     [ "$mb" -le 500 ] || m="$m >500MB"
     [ -n "$m" ] && { echo "FAIL $f:$m"; bad=1; } || echo "ok   $f $res ${d%.*}s $codec/$acodec";;
  esac
done
echo "Reminders: previews = app footage only (no people/fingers), no prices/seasonal text, disclose IAP/subscription/login; previews autoplay muted; <=3 per size/language; <=10 screenshots per size."
exit $bad
