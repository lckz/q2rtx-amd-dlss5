#!/usr/bin/env bash
# Action Quake 2 single player (you + bots) in Q2RTX Overdrive: path traced, FSR, DLSS 5 on AMD.
# The game library is AQ2:TNG built for this engine (downloads/aq2-tng, branch q2rtx-overdrive);
# the content is AQtion v1.3.8's (official actionquake/distrib release). Settings: ~/.quake2rtx/action/.
#
#   ./play_aq2.sh                     # urbanjungle, 6 bots, teamplay
#   ./play_aq2.sh terminal 8          # map, bot count
#   MODE=dm ./play_aq2.sh beer 5      # free-for-all deathmatch instead of teams
# Maps with bot navigation: urbanjungle beer bwcity2 terminal wfall, and the classic urban urban2 urban3
# actcity3 country2 tokyo airport (aq2-classic-maps.pkz). Others work, bots roam less well.
# In game: TAB opens the team/weapon menu. Your binds come from ~/.quake2rtx/action/l.cfg.
set -euo pipefail
MAP=${1:-urbanjungle}; BOTS=${2:-6}
TEAM=1; [[ "${MODE:-teams}" == dm ]] && TEAM=0
cd "$(dirname "$0")/Q2RTX-MOD"
exec env VK_DRIVER_FILES=/usr/share/vulkan/icd.d/radeon_icd.json mangohud ./q2rtx \
    +set game action +set deathmatch 1 +set teamplay "$TEAM" +set maxclients $((BOTS + 2)) \
    +map "$MAP" +wait 100 +"sv addbots $BOTS"
