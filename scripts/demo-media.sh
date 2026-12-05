#!/bin/bash
# Records the README media with demo data: preview.png (4 tiles) or demo.gif.
#   scripts/demo-media.sh preview   writes preview.png
#   scripts/demo-media.sh video     writes demo.gif
#   scripts/demo-media.sh calibrate one screenshot to check the coordinates
# Needs: grim, wtype, ffmpeg, python3, the fonts listed in CLAUDE.md.
# Takes over the screen for 1-2 minutes: switches theme, font, workspace,
# moves the cursor and types into the panel. Hands off mouse and keyboard.
# Restores theme, font, workspace, cursor, notifications and shell.json afterwards.
# Records on the first workspace 1-10 without windows; aborts if there is none.
#
# Coordinates are logical pixels for a 1512x982 display (scale 2); the script
# puts the widget first in the right bar section, so the x values depend on the
# widgets after it. `demo-media.sh calibrate` writes one screenshot with the
# panel open (calibrate.png in the work folder) to check them against.
set -u
MODE=${1:?usage: demo-media.sh preview|video|calibrate}
REPO=$(cd "$(dirname "$0")/.." && pwd)
W=${OMAHOURS_MEDIA_DIR:-$(mktemp -d)}
mkdir -p "$W/frames"
SHELL_JSON=~/.config/omarchy/shell.json
FONTS_CONF=~/.config/fontconfig/fonts.conf
ID=io.github.duderik.omahours

GEOM="1045,0 467x400"              # video region (bar section + panel)
CROP="934:664:2090:0"              # preview tile, physical pixels
TIMER="1383 16"; NEW="1106 275"; ROW5_Y=275; ROW1_Y=75
CHECK_X=1407; PENCIL_X=1435; PLAY_X=1401; PARK="1300 250"

# --- state -------------------------------------------------------------------
cp "$SHELL_JSON" "$W/shell.json.before"
cp "$FONTS_CONF" "$W/fonts.conf.before" 2>/dev/null || true
PREV_WS=$(hyprctl activeworkspace -j | python3 -c "import json,sys;print(json.load(sys.stdin)['id'])")
PREV_THEME=$(omarchy theme current)
PREV_FONT=$(omarchy-font-current)
PREV_CUR=$(hyprctl cursorpos)
PREV_DND=$(omarchy-shell notifications isDnd 2>/dev/null || echo off)
GRAB=
omarchy-shell -q notifications setDnd on   # no notification cards in the shots

demo_data() {
  cat > "$W/demo.json" <<'EOF'
{"version":1,"last":"AI slop coding","projects":[{"name":"AI slop coding","ms":1380000,"since":0},{"name":"Ricing Hyprland","ms":79320000,"since":0},{"name":"Endless Zoom Calls","ms":151980000,"since":0},{"name":"Doomscrolling","ms":2400000,"since":0}]}
EOF
}

# Demo settings: theme's own bar background, dataFile on the demo file, and
# the widget moved from whichever section it sits in to the front of "right".
demo_settings() {
  python3 - "$SHELL_JSON" "$W/demo.json" "$ID" <<'EOF'
import json,sys
p,demo,wid=sys.argv[1:]
d=json.load(open(p)); d.setdefault('bar',{}).pop('background',None); found=[]
lay=d['bar'].setdefault('layout',{})
for sec in lay.values():
    found+=[w for w in sec if w.get('id')==wid]
    sec[:]=[w for w in sec if w.get('id')!=wid]
if len(found)!=1: sys.exit("widget not found once in bar layout")
found[0]['dataFile']=demo
lay.setdefault('right',[]).insert(0,found[0])   # where the coordinates expect it
open(p,'w').write(json.dumps(d,indent=2,ensure_ascii=False)+'\n')
EOF
}

# Writes fonts.conf with the given monospace family (what `omarchy font set`
# does for the shell, without touching terminal configs or sending notices).
set_font() {
  mkdir -p "$(dirname "$FONTS_CONF")"
  cat > "$FONTS_CONF" <<EOF
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "fonts.dtd">
<fontconfig>
  <match target="pattern">
    <test name="family" qual="any">
      <string>monospace</string>
    </test>
    <edit name="family" mode="prepend_first" binding="strong">
      <string>$1</string>
    </edit>
  </match>
</fontconfig>
EOF
}

look() { set_font "$2"; omarchy theme set "$1" >/dev/null 2>&1; sleep 2; omarchy restart shell >/dev/null 2>&1; sleep 5; }
is_demo() { omarchy-shell omahours status | grep -q "\"file\":\"$W/demo.json\""; }
running() { omarchy-shell omahours status | grep -q '"since":[1-9]'; }

restore() {
  # Stop the frame loop first: left running after an abort it fills /tmp.
  if [ -n "$GRAB" ]; then touch "$W/frames/stop"; kill "$GRAB" 2>/dev/null; wait "$GRAB" 2>/dev/null; fi
  omarchy-shell omahours close >/dev/null 2>&1
  if [ -f "$W/fonts.conf.before" ]; then cp "$W/fonts.conf.before" "$FONTS_CONF"; else set_font "$PREV_FONT"; fi
  cp "$W/shell.json.before" "$SHELL_JSON"
  omarchy theme set "$PREV_THEME" >/dev/null 2>&1; sleep 2
  omarchy restart shell >/dev/null 2>&1; sleep 4
  hyprctl dispatch "hl.dsp.focus({ workspace = \"$PREV_WS\" })" >/dev/null
  hyprctl dispatch "hl.dsp.cursor.move({ x = ${PREV_CUR%%,*}, y = ${PREV_CUR##*, } })" >/dev/null
  omarchy-shell -q notifications setDnd "$PREV_DND"
  # Raw frames run to several GB and fill /tmp; kept only with OMAHOURS_MEDIA_DIR.
  [ -n "${OMAHOURS_MEDIA_DIR:-}" ] || rm -rf -- "$W"
}
trap restore EXIT

start_demo() {
  is_demo || { echo "demo file not active, abort" >&2; exit 1; }
  ws_empty || { echo "windows on the demo workspace, abort" >&2; exit 1; }
  running || omarchy-shell omahours toggle >/dev/null
}

# First workspace 1-10 without windows; pinned windows show on every one.
free_ws() {
  hyprctl clients -j | python3 -c "
import json,sys
cs=json.load(sys.stdin)
if any(c.get('pinned') for c in cs): sys.exit(1)
used={c['workspace'].get('id') for c in cs}
print(next((i for i in range(1,11) if i not in used),''))"
}
ws_empty() {
  [ "$(hyprctl activeworkspace -j | python3 -c "import json,sys;print(json.load(sys.stdin)['windows'])")" = 0 ]
}

DEMO_WS=$(free_ws) && [ -n "$DEMO_WS" ] || { echo "no empty workspace (or a pinned window), abort" >&2; exit 1; }
demo_data
demo_settings || exit 1
hyprctl dispatch "hl.dsp.focus({ workspace = \"$DEMO_WS\" })" >/dev/null
hyprctl dispatch "hl.dsp.cursor.move({ x = 1250, y = 900 })" >/dev/null

# --- calibrate ---------------------------------------------------------------
if [ "$MODE" = calibrate ]; then
  omarchy theme set "Tokyo Night" >/dev/null 2>&1; sleep 2
  omarchy restart shell >/dev/null 2>&1; sleep 5
  start_demo
  omarchy-shell omahours open >/dev/null; sleep 1.5
  grim -c "${OMAHOURS_CALIBRATE_OUT:-$W/calibrate.png}"
  exit 0
fi

# --- preview -----------------------------------------------------------------
if [ "$MODE" = preview ]; then
  i=1
  for pair in "Tokyo Night|JetBrainsMono Nerd Font" "Everforest|Monaspace Radon" \
              "Gruvbox|BlexMono Nerd Font" "Catppuccin Latte|SpaceMono Nerd Font"; do
    look "${pair%%|*}" "${pair#*|}"
    start_demo
    omarchy-shell omahours open >/dev/null; sleep 1.5
    grim "$W/full-$i.png"
    omarchy-shell omahours close >/dev/null; i=$((i+1))
  done
  ffmpeg -loglevel error -y -i "$W/full-1.png" -i "$W/full-2.png" -i "$W/full-3.png" -i "$W/full-4.png" \
    -filter_complex "[0]crop=$CROP[a];[1]crop=$CROP[b];[2]crop=$CROP[c];[3]crop=$CROP[d];[a][b]hstack[t];[c][d]hstack[u];[t][u]vstack" \
    "$REPO/preview.png"
  echo "preview.png written"
  exit 0
fi

# --- video -------------------------------------------------------------------
[ "$MODE" = video ] || { echo "unknown mode $MODE" >&2; exit 2; }
omarchy theme set "Tokyo Night" >/dev/null 2>&1; sleep 2
omarchy restart shell >/dev/null 2>&1; sleep 5
start_demo

CX=1250; CY=300
move() { hyprctl dispatch "hl.dsp.cursor.move({ x = $1, y = $2 })" >/dev/null; }
glide() {   # glide X Y [steps], ease in and out
  local tx=$1 ty=$2 n=${3:-22}
  for k in $(seq 1 "$n"); do
    read -r x y < <(python3 -c "import math;t=$k/$n;e=(1-math.cos(math.pi*t))/2;print(round($CX+($tx-$CX)*e),round($CY+($ty-$CY)*e))")
    move "$x" "$y"; sleep 0.018
  done
  CX=$tx; CY=$ty
}
typeslow() { wtype -d 90 "$1"; }
# A key that stands for a click. Hyprland hides the cursor on every key press
# (normal while typing); a 1 px nudge brings it back, as after a real click.
click() { wtype "$@"; move $((CX+1)) $CY; move $CX $CY; }
move $CX $CY; sleep 0.5

# Single frames with cursor (grim -c): wf-recorder leaves the cursor out.
# PNG at level 1: fast, and flat UI colours keep each frame small (PPM: ~2 MB).
( while [ ! -f "$W/frames/stop" ]; do grim -c -t png -l 1 -g "$GEOM" "$W/frames/$(date +%s%N).png" || break; sleep 0.03; done ) &
GRAB=$!
sleep 0.3

# Hovering does not select a row, so the keys do; the cursor shows where.
# On the bar timer only briefly: its tooltip appears after a moment.
glide $TIMER; sleep 0.15
omarchy-shell omahours open >/dev/null; sleep 1.3          # click on the timer
glide $NEW; sleep 0.4
click n; sleep 0.7                                          # "+ New"
typeslow "Fanboying"; sleep 0.4
glide $CHECK_X $ROW5_Y; sleep 0.5; click -k Return; sleep 1.0   # check icon
glide $PENCIL_X $ROW5_Y; sleep 0.3
click e; sleep 0.7                                          # edit the new row
typeslow "+22m"; sleep 0.4
glide $CHECK_X $ROW5_Y; sleep 0.5; click -k Return; sleep 1.0   # check icon: 22m00s
glide $PLAY_X $ROW5_Y; sleep 0.3
click -k Return; sleep 3.0                                  # Fanboying runs
glide $PLAY_X $ROW1_Y; sleep 0.3
click k k k k -k Return; sleep 2.5                          # back to AI slop coding
click -k Return; sleep 1.5                                  # pause it: red
glide $TIMER; sleep 0.15
omarchy-shell omahours close >/dev/null; sleep 0.2          # click on the timer
glide $PARK 10; sleep 1.5      # away before the tooltip; ends on the red, paused time

touch "$W/frames/stop"; wait $GRAB; GRAB=

python3 - "$W/frames" <<'EOF'
import os,sys
d=sys.argv[1]; fs=sorted(f for f in os.listdir(d) if f.endswith('.png')); ts=[int(f[:-4]) for f in fs]
with open(os.path.join(d,'list.txt'),'w') as o:
    for i,f in enumerate(fs):
        o.write(f"file '{f}'\nduration {((ts[i+1]-ts[i])/1e9 if i+1<len(fs) else 0.5):.4f}\n")
    o.write(f"file '{fs[-1]}'\n")
EOF
ffmpeg -loglevel error -y -f concat -safe 0 -i "$W/frames/list.txt" \
  -vf "fps=15,scale=700:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128:stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle" \
  "$REPO/demo.gif"
echo "demo.gif written"
