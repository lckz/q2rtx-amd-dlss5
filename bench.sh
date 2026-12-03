#!/usr/bin/env bash
# Repeatable path-tracer benchmark: loops a built-in demo (real-time playback, deterministic
# camera) fullscreen at desktop res, and lets MangoHud log 60 s after a warm-up.
#
# Usage: ./bench.sh <tag> <demo> [extra +set args...]
#   ./bench.sh radv_drs0 demo1 +set drs_enable 0
#   ICD=pro ./bench.sh pro_drs0 demo1 +set drs_enable 0
# Logs: ~/mh_logs/<tag>/   engine console: ~/.quake2rtx/baseq2/<tag>.log
set -euo pipefail
TAG=$1; DEMO=$2; shift 2
ROOT="$(cd "$(dirname "$0")" && pwd)"
WARMUP=${WARMUP:-20}     # seconds before MangoHud starts logging (load + shader warm-up)
DUR=${DUR:-60}
OUT="$HOME/mh_logs/$TAG"; mkdir -p "$OUT"

# Vulkan driver for the GAME only (gamescope keeps the system default):
#   ICD=radv (default) | ICD=pro (vulkan-amdgpu-pro)
case "${ICD:-radv}" in
  radv) DRV=(env VK_DRIVER_FILES=/usr/share/vulkan/icd.d/radeon_icd.json) ;;
  pro)  DRV=(env VK_DRIVER_FILES=/usr/share/vulkan/icd.d/amd_pro_icd64.json) ;;
  *)    echo "unknown ICD=$ICD" >&2; exit 2 ;;
esac

export MANGOHUD_CONFIG="output_folder=$OUT,log_duration=$DUR,autostart_log=$WARMUP,fps,frametime,gpu_stats,vram,resolution"

# The game saves every archived cvar to q2config.cfg when it quits, +set overrides included:
# keep the player's own settings out of the benchmark's reach.
CFG="$HOME/.quake2rtx/baseq2/q2config.cfg"
if [[ -f "$CFG" ]]; then cp -p "$CFG" "$CFG.bench-save"; trap 'mv -f "$CFG.bench-save" "$CFG"' EXIT; fi
cd "$ROOT/Q2RTX-MOD"
# No monitor attached? HEADLESS=1 renders into a 5120x2160 gamescope headless output.
GS=(); [[ "${HEADLESS:-0}" = 1 ]] && GS=(gamescope --backend headless -W "${W:-5120}" -H "${H:-2160}" -w "${W:-5120}" -h "${H:-2160}" --)
[[ -e "$ROOT/STOP" ]] && { echo "STOP file present - not launching"; exit 3; }
START=$(date +%s)
timeout -s INT $((WARMUP + DUR + 15)) "${GS[@]}" "${DRV[@]}" mangohud ./q2rtx \
  +set logfile_name "$TAG" +set logfile 2 \
  +set vid_fullscreen 1 +set vid_vsync 0 \
  +set nextserver "demo $DEMO" \
  "$@" +demo "$DEMO" || true

# The game only exits on its own via the timeout. Exiting before the logging window
# ended means the user quit it: abort, and tell any batch runner to stop too.
if (( $(date +%s) - START < WARMUP + DUR )); then
  echo "game closed early (user quit?) - aborting" >&2; exit 3
fi

python3 -I "$ROOT/mh_summary.py" "$OUT"
