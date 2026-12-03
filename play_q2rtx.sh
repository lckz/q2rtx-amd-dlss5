#!/usr/bin/env bash
# Play Q2RTX-MOD at a lower internal resolution, fullscreen on the 5120x2160 monitor.
# KDE Wayland only offers the monitor's native mode to games, so gamescope gives the game a
# virtual display of WIDTH x HEIGHT and scales it up to the monitor.
#
#   ./play_q2rtx.sh                    # 2560x1080 (exactly half of 5120x2160), integer 2x scaling
#   ./play_q2rtx.sh 2160 1080          # any size; non-21:9 sizes get black bars
#   FILTER=fsr ./play_q2rtx.sh         # gamescope's own FSR upscale instead of crisp 2x pixels
#
# In the game, for DLSS 5 at this size: Video -> fixed resolution scale 100%, AMD FSR 1.0 off,
# DLSS 5 Neural Rendering (AMD) on (measured ~43 FPS at 2560x1080 on the RX 7900 XTX).
# Quit the game normally; gamescope closes with it.
set -euo pipefail
W=${1:-2560}; H=${2:-1080}
OUT_W=${OUT_W:-5120}; OUT_H=${OUT_H:-2160}
FILTER=${FILTER:-nearest}            # nearest (+integer scaler) = sharp 2x; fsr / linear = smoothed
SCALER=${SCALER:-integer}
[[ "$FILTER" != nearest ]] && SCALER=${SCALER_OVERRIDE:-fit}
cd "$(dirname "$0")/Q2RTX-MOD"
exec gamescope -W "$OUT_W" -H "$OUT_H" -w "$W" -h "$H" -f -S "$SCALER" -F "$FILTER" -- \
    env VK_DRIVER_FILES=/usr/share/vulkan/icd.d/radeon_icd.json \
    mangohud ./q2rtx +set vid_fullscreen 1 "${@:3}"
