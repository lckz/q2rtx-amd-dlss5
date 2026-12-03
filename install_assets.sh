#!/usr/bin/env bash
# Copy game data into the Q2RTX-MOD checkout so the build runs on its own,
# with no dependency on either Steam install (both can be deleted afterwards).
#
# Sources (Steam):
#   Quake 2        = $STEAM_LIBRARY/steamapps/common/Quake 2     (full Quake II + 2023 remaster)
#   Quake II RTX   = $STEAM_LIBRARY/steamapps/common/Quake II RTX (RTX media; its pak0 is the DEMO)
#
# What goes where (destination = Q2RTX-MOD/):
#   baseq2/pak0.pak pak1.pak pak2.pak  <- Quake 2/baseq2        full game (pak0 = 183,997,730 B)
#   baseq2/video/                      <- Quake 2/baseq2/video  original cinematics
#   baseq2/q2rtx_media.pkz             <- Quake II RTX/baseq2   RTX textures/materials/env
#   baseq2/blue_noise.pkz              <- Quake II RTX/baseq2   path tracer noise tables
#   rerelease/Q2Game.kpf               <- Quake 2/rerelease     remaster localisation
#   rerelease/baseq2/{pak0.pak,music,video} <- Quake 2/rerelease/baseq2   remaster content
#
# NOT copied on purpose:
#   Quake II RTX/baseq2/pak0.pak       shareware demo pak, would shadow nothing useful
#   Quake II RTX/baseq2/shaders.pkz    the build compiles its own shaders (baseq2/shader_vkpt)
#   Quake II RTX/baseq2/gamex86_64.so  the build produces its own game lib
#   Quake 2/rerelease/*.exe *.dll, rerelease/baseq2/game_x64.dll   Windows binaries, ignored by the engine
#
# All copied files are git-ignored: *.pak/*.pkz by the fork's .gitignore, and rerelease/Q2Game.kpf,
# rerelease/baseq2/, baseq2/video/ via Q2RTX-MOD/.git/info/exclude. Re-running is safe (cp -u).
# A sha256 manifest is written to ASSETS.sha256 next to this script.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
DST="$ROOT/Q2RTX-MOD"
STEAM="${STEAM_LIBRARY:-$HOME/.local/share/Steam}/steamapps/common"
Q2="${Q2_DIR:-$STEAM/Quake 2}"
RTX="${Q2RTX_DIR:-$STEAM/Quake II RTX}"

need() { [[ -e "$1" ]] || { echo "missing source: $1" >&2; exit 1; }; }
need "$Q2/baseq2/pak0.pak"; need "$RTX/baseq2/q2rtx_media.pkz"; need "$RTX/baseq2/blue_noise.pkz"

size=$(stat -c %s "$Q2/baseq2/pak0.pak")
(( size > 150000000 )) || { echo "$Q2/baseq2/pak0.pak is $size bytes - that is the demo, not the full game" >&2; exit 1; }

mkdir -p "$DST/baseq2" "$DST/rerelease/baseq2"

cp -uv "$Q2/baseq2/"pak{0,1,2}.pak "$DST/baseq2/"
[[ -d "$Q2/baseq2/video" ]] && cp -ruv "$Q2/baseq2/video" "$DST/baseq2/"
cp -uv "$RTX/baseq2/q2rtx_media.pkz" "$RTX/baseq2/blue_noise.pkz" "$DST/baseq2/"

if [[ -f "$Q2/rerelease/baseq2/pak0.pak" ]]; then
  cp -uv "$Q2/rerelease/Q2Game.kpf" "$DST/rerelease/"
  cp -uv "$Q2/rerelease/baseq2/pak0.pak" "$DST/rerelease/baseq2/"
  for d in music video; do
    [[ -d "$Q2/rerelease/baseq2/$d" ]] && cp -ruv "$Q2/rerelease/baseq2/$d" "$DST/rerelease/baseq2/"
  done
else
  echo "no remaster found in $Q2/rerelease - skipping (classic Quake II still works)"
fi

( cd "$DST" && sha256sum baseq2/pak?.pak baseq2/*.pkz rerelease/Q2Game.kpf rerelease/baseq2/pak0.pak 2>/dev/null ) > "$ROOT/ASSETS.sha256"
echo "Done. Manifest: $ROOT/ASSETS.sha256"
