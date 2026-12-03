#!/usr/bin/env bash
# SPAQ - Single Player Action Quake 2 (Paril's spaq2-pe, built for Q2RTX Overdrive): the Quake II
# campaign with AQ2's weapons, location damage and bleeding, path traced, FSR + DLSS 5 on AMD.
#   ./play_spaq.sh            # from the start (base1)
#   ./play_spaq.sh base3      # jump to a map
#   SKILL=2 ./play_spaq.sh    # 0 easy, 1 medium (default), 2 hard, 3 nightmare
# Settings live in ~/.quake2rtx/spaq/ (q2config.cfg; your AQ2 binds in l.cfg - its `hand 2` hides the gun,
# use `hand 0` to see it). Saves work as in Quake II.
set -euo pipefail
MAP=${1:-base1}
cd "$(dirname "$0")/Q2RTX-MOD"
exec env VK_DRIVER_FILES=/usr/share/vulkan/icd.d/radeon_icd.json mangohud ./q2rtx \
    +set game spaq +set deathmatch 0 +set coop 0 +set skill "${SKILL:-1}" +map "$MAP"
