#!/usr/bin/env bash
# DLSS 5 on AMD for Q2RTX-MOD (branch dlssnr-amd): (re)build <game>/dlssnr-amd/ from
#   DLSSNR-RDNA3/            mauri870's RDNA3 port (MIT) - network shaders, built with its pinned glslang 16.5.0
#   nvidia-dlss5/            your nvngx_dlssnr.dll 310.9.16 (from your own Portal with RTX install)
# The model files are NVIDIA's weights: local use only, never commit or share them.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
NR="$ROOT/DLSSNR-RDNA3"; DLL="$ROOT/nvidia-dlss5/nvngx_dlssnr.dll"; OUT="$ROOT/Q2RTX-MOD/dlssnr-amd"
[[ -x "$NR/toolchain/glslang/bin/glslang" ]] || { echo "missing $NR/toolchain/glslang (glslang 16.5.0, see fetch_deps.sh)" >&2; exit 1; }
[[ -f "$DLL" ]] || { echo "missing $DLL" >&2; exit 1; }
(cd "$NR" && python3 linux/build/build_network.py rdna3 --out build/linux/rdna3/network)
[[ -f "$ROOT/nvidia-dlss5/dlssnr-small.bin" ]] || bash "$NR/linux/package/model-tools/extract_model.sh" "$DLL" "$ROOT/nvidia-dlss5"
rm -rf "$OUT/shaders"; mkdir -p "$OUT"
cp -r "$NR/build/linux/rdna3/network" "$OUT/shaders"
cp -u "$ROOT/nvidia-dlss5/dlssnr-small.bin" "$ROOT/nvidia-dlss5/dlssnr.bin" "$OUT/"
grep -qx 'dlssnr-amd/' "$ROOT/Q2RTX-MOD/.git/info/exclude" || echo 'dlssnr-amd/' >> "$ROOT/Q2RTX-MOD/.git/info/exclude"
echo "Done: $OUT  (in game: Video -> DLSS 5 Neural Rendering (AMD), or pt_dlss5 1)"
