#!/usr/bin/env bash
# Deterministic image-quality capture: spawn on a map without moving, let the
# temporal filters settle for N frames, take an engine PNG screenshot, quit.
#
# Usage: ./shot.sh <name> <map> [extra +set args...]
#   ./shot.sh base1_fsr50 base1 +set viewsize 50 +set flt_fsr_enable 1
# Output: ~/.quake2rtx/baseq2/screenshots/<name>.png
#         engine log ~/.quake2rtx/baseq2/logs/<name>.log
set -euo pipefail
NAME=$1; MAP=$2; shift 2
ROOT="$(cd "$(dirname "$0")" && pwd)"
FRAMES=${FRAMES:-900}
GS=(); [[ "${HEADLESS:-0}" = 1 ]] && GS=(gamescope --backend headless -W 5120 -H 2160 -w 5120 -h 2160 --)
# The game saves every archived cvar to q2config.cfg when it quits, +set overrides included:
# keep the player's own settings out of the benchmark's reach.
CFG="$HOME/.quake2rtx/baseq2/q2config.cfg"
if [[ -f "$CFG" ]]; then cp -p "$CFG" "$CFG.bench-save"; trap 'mv -f "$CFG.bench-save" "$CFG"' EXIT; fi
cd "$ROOT/Q2RTX-MOD"
timeout -s INT 180 "${GS[@]}" ./q2rtx \
  +set logfile_name "$NAME" +set logfile 2 \
  +set vid_fullscreen 1 +set vid_vsync 0 +set drs_enable 0 +set cl_showfps 0 +set scr_draw2d 0 \
  "$@" +map "$MAP" +wait "$FRAMES" +screenshotpng "$NAME" +wait 10 +quit >/dev/null 2>&1 || true
ls -la "$HOME/.quake2rtx/baseq2/screenshots/$NAME.png"
