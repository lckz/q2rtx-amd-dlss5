#!/usr/bin/env bash
# Quake II campaigns in Q2RTX Overdrive (path traced, FSR + DLSS 5 on AMD).
#   ./play_q2.sh                 # classic Quake II (base1) - or pick from the menu
#   ./play_q2.sh xatrix          # The Reckoning (1998)       - starts at xswamp
#   ./play_q2.sh rogue           # Ground Zero (1998)         - starts at rmine1
#   ./play_q2.sh rerelease       # the 2023 remaster: Single player menu offers Quake II, Call of the Machine,
#                                #   The Reckoning, Ground Zero, Quake II 64 and bot match
#   ./play_q2.sh <campaign> <map>
# Each campaign keeps its own settings in ~/.quake2rtx/<campaign>/q2config.cfg.
set -euo pipefail
GAME=${1:-baseq2}
case "$GAME" in
  baseq2|q2) GAME=baseq2; MAP=${2:-} ;;
  xatrix)    MAP=${2:-xswamp} ;;
  rogue)     MAP=${2:-rmine1} ;;
  rerelease) MAP=${2:-} ;;
  *) echo "campaigns: baseq2 xatrix rogue rerelease" >&2; exit 2 ;;
esac
cd "$(dirname "$0")/Q2RTX-MOD"
ARGS=(+set game "$([[ $GAME == baseq2 ]] && echo '' || echo "$GAME")" +set deathmatch 0)
[[ -n "$MAP" ]] && ARGS+=(+map "$MAP")
exec env VK_DRIVER_FILES=/usr/share/vulkan/icd.d/radeon_icd.json mangohud ./q2rtx "${ARGS[@]}"
