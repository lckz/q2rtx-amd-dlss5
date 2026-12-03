#!/usr/bin/env bash
# Build mstewart248/Q2RTX-MOD ("Quake II RTX Overdrive") on Linux for AMD (RADV/AMDVLK).
#
# Layout (everything next to this script):
#   Q2RTX-MOD/        the fork (build dir MUST be Q2RTX-MOD/build)
#   DLSS/             NVIDIA DLSS SDK headers - needed only to COMPILE (DLSS.h includes
#                     nvsdk_ngx_*.h unconditionally). DLSS is never active on AMD at run time.
#
# Usage: ./build_q2rtx_amd.sh [--clean] [--debug]
#   --clean   wipe Q2RTX-MOD/build first
#   --debug   RelWithDebInfo instead of Release
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
REPO="$ROOT/Q2RTX-MOD"
BUILD="$REPO/build"
BUILD_TYPE=Release

for a in "$@"; do
  case "$a" in
    --clean) rm -rf "$BUILD" ;;
    --debug) BUILD_TYPE=RelWithDebInfo ;;
    *) echo "unknown arg: $a" >&2; exit 2 ;;
  esac
done

[[ -d "$REPO/.git" ]] || { echo "missing $REPO (git clone --recursive https://github.com/mstewart248/Q2RTX-MOD.git)" >&2; exit 1; }
[[ -f "$ROOT/DLSS/include/nvsdk_ngx.h" ]] || { echo "missing DLSS SDK (git clone --depth 1 https://github.com/NVIDIA/DLSS.git $ROOT/DLSS)" >&2; exit 1; }
for t in cmake ninja gcc g++; do command -v "$t" >/dev/null || { echo "missing tool: $t" >&2; exit 1; }; done

export DLSS_SDK2_PATH="$ROOT/DLSS"

# DLSS 5 on AMD RDNA3 (mauri870/DLSSNR-RDNA3, MIT). Optional: without the checkout the build has no
# AMD DLSS 5. Its data (shaders + model from your own nvngx_dlssnr.dll) goes in Q2RTX-MOD/dlssnr-amd/.
[[ -f "$ROOT/DLSSNR-RDNA3/linux/src/core/nr_runtime.hpp" ]] && export DLSSNR_AMD_PATH="$ROOT/DLSSNR-RDNA3"

# gcc >= 14 made -Wincompatible-pointer-types an error. The vendored SDL2 2.26.1
# PipeWire backend trips it against current libpipewire headers. Demote it to a warning.
# gcc >= 15 defaults to C23 (bool/true/false are keywords) -> old C in SDL2 breaks. Pin gnu17.
GCC_COMPAT_CFLAGS="-std=gnu17 -Wno-error=incompatible-pointer-types"
# gcc >= 13 libstdc++ no longer pulls <cstdint> in transitively -> vendored openal-soft
# (alc/alu.h uses uint8_t) fails. Force-include it for C++.
GCC_COMPAT_CXXFLAGS="-include cstdint"

# Make sure submodules match the checked-out commit (cheap no-op if they already do).
git -C "$REPO" submodule update --init --recursive

cmake -S "$REPO" -B "$BUILD" -G Ninja \
  -DCMAKE_BUILD_TYPE="$BUILD_TYPE" \
  -DCMAKE_C_FLAGS="$GCC_COMPAT_CFLAGS" \
  -DCMAKE_CXX_FLAGS="$GCC_COMPAT_CXXFLAGS" \
  -DCONFIG_VKPT_RENDERER=ON \
  -DCONFIG_GL_RENDERER=ON \
  -DCONFIG_D3D12_RENDERER=OFF \
  -DCONFIG_USE_DLSS=ON

cmake --build "$BUILD" -j"$(nproc)"

echo
echo "Build OK ($BUILD_TYPE). Binary and game lib:"
ls -la "$REPO/q2rtx" "$REPO/baseq2/"game*.so 2>/dev/null || find "$REPO" -maxdepth 3 -name 'q2rtx' -o -maxdepth 3 -name 'gamex86_64.so'
echo "Next: ./install_assets.sh (once), then: cd $REPO && mangohud ./q2rtx"
