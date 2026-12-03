# Quake II RTX Overdrive + DLSS 5 on AMD (Linux, RX 7900 XTX)

This runs [Quake II RTX Overdrive](https://github.com/mstewart248/Q2RTX-MOD) natively on Linux with an AMD Radeon
RX 7900 XTX (RDNA3, Mesa RADV). It adds:

- **DLSS 5 Neural Rendering on AMD.** NVIDIA's DLSS 5 network runs on the game's own Vulkan device through
  [mauri870/DLSSNR-RDNA3](https://github.com/mauri870/DLSSNR-RDNA3). It uses **your own** copy of NVIDIA's DLL,
  taken from a game you own (see [Getting the DLSS 5 model](#getting-the-dlss-5-model-legally-from-a-game-you-own)).
- **Frame reuse for DLSS 5.** The network runs only every Nth frame, and its edit is carried along the motion
  vectors in between. This takes demo1 from 57 to 75 FPS.
- **AMD FidelityFX FSR 1** (EASU + RCAS) is restored. It runs after tone mapping.
- **Build fixes** for current toolchains (gcc 16, CMake 4, C23 defaults).
- **Action Quake 2** (with bots), **single-player Action Quake 2 (SPAQ)**, the **mission packs** and the
  **2023 remaster**, all on the same RTX engine.

> This repository holds **no NVIDIA binaries, no model weights, no DLSS SDK and no game data**. Everything
> proprietary is copied from installs you own, on your own machine, by the scripts below.

![DLSS 5 off vs on](docs/screenshots/dlss5-off-vs-on.jpg)
*Top: DLSS 5 off. Bottom: DLSS 5 on (AMD, Small model), RX 7900 XTX.*

---

## Screenshots

| | |
|---|---|
| ![base1](docs/screenshots/q2-base1.jpg) | ![frame reuse](docs/screenshots/dlss5-frame-reuse.jpg) |
| Quake II, base1, path traced | DLSS 5 with frame reuse (`pt_dlss5_amd_reuse 2`) |
| ![AQ2 urban](docs/screenshots/aq2-urban.jpg) | ![AQ2 urbanjungle](docs/screenshots/aq2-urbanjungle.jpg) |
| Action Quake 2, *urban* | Action Quake 2, *urbanjungle* with bots |
| ![AQ2 tequila](docs/screenshots/aq2-tequila.jpg) | ![SPAQ](docs/screenshots/spaq-base1.jpg) |
| Action Quake 2, *tequila* | SPAQ: the Quake II campaign with AQ2 weapons |
| ![mission packs](docs/screenshots/mission-packs.jpg) | ![blood cull](docs/screenshots/blood-near-cull.jpg) |
| The Reckoning (xatrix), Ground Zero (rogue), 2023 remaster | `pt_blood_near_cull`: no blood droplets in front of the eye |

![upscalers](docs/screenshots/upscalers-native-taau-fsr.jpg)
*Native vs TAAU vs restored FSR 1 at 67% and 50% render scale (5120x2160 crop).*

---

## Performance (RX 7900 XTX, RADV, demo1)

| Setting | FPS |
|---|---|
| 2560x1080, DLSS 5 off | 102.9 |
| 2560x1080, DLSS 5 on (Small model, +13.3 ms) | 43.5 |
| 42% scale + FSR 1 + DLSS 5 | 57.3 |
| 42% scale + FSR 1 + DLSS 5, reuse 2 | **74.9** |
| 50% scale + FSR 1 + DLSS 5 -> reuse 2 | 42.4 -> 54.6 |

DLSS 5 network alone (Small model on this card): 9.8 / 16.0 / 36.2 ms at 1080p / 1440p / 4K. Output matches
NVIDIA's reference within 49.4-50.6 dB PSNR.

---

## What is where

| Piece | Where |
|---|---|
| Engine changes (9 commits) | [`lckz/Q2RTX-MOD`, branch `dlssnr-amd`](https://github.com/lckz/Q2RTX-MOD/tree/dlssnr-amd) on top of mstewart248/Q2RTX-MOD `864b7032` |
| Same changes as mailable patch series | [`patches/`](patches/README.md) (also patches for AQ2:TNG and spaq2-pe) |
| Build / asset / play / benchmark scripts | this repo's root |
| ABI checker for game libraries | [`tools/abi/`](tools/abi) |

---

## Setup

### 1. Clone everything next to each other

```bash
git clone https://github.com/lckz/q2rtx-amd-dlss5.git q2-rtx && cd q2-rtx
git clone --recursive -b dlssnr-amd https://github.com/lckz/Q2RTX-MOD.git
git clone --depth 1 https://github.com/NVIDIA/DLSS.git                    # SDK headers, needed only to compile
git clone https://github.com/mauri870/DLSSNR-RDNA3.git && git -C DLSSNR-RDNA3 checkout a2b4ede
(cd DLSSNR-RDNA3 && ./fetch_deps.sh)                                       # its pinned glslang 16.5.0
```

`DLSS/` provides headers only, because `DLSS.h` includes them unconditionally. NVIDIA's DLSS (1-4) never runs on AMD.

### 2. Build

```bash
./build_q2rtx_amd.sh            # --clean, --debug
```

Tested on Arch with gcc 16.2.1, CMake 4.5, Ninja and Mesa RADV 26.2.7. The script adds the flags today's compilers need:

| Failure | Fix |
|---|---|
| `SDL_pipewire.c: incompatible pointer type` (gcc >= 14) | `-Wno-error=incompatible-pointer-types` |
| `SDL_hidapi_steam.c: cannot use keyword 'false'` (gcc >= 15, C23) | `-std=gnu17` |
| openal-soft `'CompatFlags' has not been declared` | `-include cstdint` |
| `blood_skin.c: implicit declaration of 'Sys_Milliseconds'` | fixed in the branch |

### 3. Game data (from your own Steam copies)

You need **Quake II** (the full game, which includes the 2023 remaster) and **Quake II RTX** (free on Steam, for its RTX media).

```bash
./install_assets.sh                                   # default Steam library: ~/.local/share/Steam
STEAM_LIBRARY=/games/steam ./install_assets.sh        # or point at another library
```

The script copies (it does not link) `pak0-2`, the music, video and remaster from *Quake 2*, plus the RTX media
from *Quake II RTX*. The pak0 in *Quake II RTX* is the shareware demo, so the full one comes from *Quake 2*. Nothing it
copies is tracked by git.

### 4. Getting the DLSS 5 model (legally, from a game you own)

DLSS 5 Neural Rendering ships inside `nvngx_dlssnr.dll`. It is NVIDIA's proprietary runtime, and it contains
the network weights. **It is not in this repo and must never be committed or shared.** You copy it from a game you own that ships it.
We used **Portal with RTX** (Steam app 2012840, free for anyone who owns Portal):

1. Install Portal with RTX through Steam. Proton is fine, and you don't need to run it.
2. Copy the DLL from its install:
   ```bash
   mkdir -p nvidia-dlss5
   cp "$STEAM_LIBRARY/steamapps/common/Portal with RTX/bin/.trex/nvngx_dlssnr.dll" nvidia-dlss5/
   ```
   Version 310.9.16.0 (Steam build 26118380) is the one we tested. It carries both networks: preset 1
   "Original" and preset 2 "Small", the faster default. Any game that ships DLSS 5 Neural Rendering
   has the same file.
3. Build the shaders and extract the model on your machine:
   ```bash
   ./install_dlssnr_amd.sh
   ```
   This runs DLSSNR-RDNA3's `extract_model.sh`. It hash-checks every entry and writes `dlssnr.bin` and
   `dlssnr-small.bin` to `nvidia-dlss5/`, then copies them plus the compiled shaders to `Q2RTX-MOD/dlssnr-amd/`.
   Git ignores both folders.

`tools/peversion.py nvidia-dlss5/nvngx_dlssnr.dll` prints the DLL's version, so you can check that you have the right file.

### 5. Play

```bash
./play_q2rtx.sh                       # 2560x1080 in gamescope, integer-scaled to a 5120x2160 monitor
./play_q2.sh [baseq2|xatrix|rogue|rerelease] [map]
./play_aq2.sh [map] [bots]            # Action Quake 2 with LTK bots (MODE=dm for free-for-all)
./play_spaq.sh [map]                  # single-player Action Quake 2 (SKILL=0..3)
```

In game: **Video -> DLSS 5 Neural Rendering (AMD)**, or `pt_dlss5 1`. To tune it, use **DLSS 5 settings...**:

| Cvar | Meaning |
|---|---|
| `pt_dlss5 1` | DLSS 5 on (AMD only; the option is hidden on other GPUs) |
| `pt_dlss5_amd_reuse N` | run the network every Nth frame; in between, the last edit is warped along the motion vectors |
| `pt_dlss5_amd_reuse_gate px` | always run the network when the picture moves more than this |
| `pt_blood_near_cull` | hide airborne blood droplets that would cover the camera |
| `cl_blood_spheres 1` | Overdrive's blood (off by default) |

Config, saves and logs go to `~/.quake2rtx/`.

---

## Action Quake 2 / SPAQ

Q2RTX Overdrive extends the game API 3 structs (`entity_state_t` oldEffects/scale/alpha, `game_export_t`
GetWaterLevel). Because of that, neither AQtion's API-4 library nor a stock API-3 game library loads safely. Both mods are
built from source with an ABI patch (`patches/aq2-tng`, `patches/spaq2-pe`, `tools/abi/patch_tng_for_q2rtx.py`), and
`tools/abi/` checks that all 75 shared field offsets match the engine.

- **AQ2**: content is [AQtion v1.3.8](https://github.com/actionquake/distrib) and the game library is
  [actionquake/aq2-tng](https://github.com/actionquake/aq2-tng) `aqtion-alpha`. Maps with bot navigation:
  urbanjungle, beer, bwcity2, terminal, wfall.
- **SPAQ**: [Paril/spaq2-pe](https://github.com/Paril/spaq2-pe). It plays the Quake II campaign with AQ2 weapons, location damage
  and bleeding. Never put AQtion's full pak0 in a game dir that loads Quake II maps: its textures replace Quake II's.

---

## Benchmarking

```bash
./bench.sh <tag> demo1 +set drs_enable 0          # MangoHud, warm-up + 60 s log, summary via mh_summary.py
HEADLESS=1 ./bench.sh <tag> demo1 ...             # gamescope headless, no monitor needed
```

---

## Credits and licences

This repo's scripts, tools and patches are licensed under the [GNU General Public License v2.0](LICENSE),
the same licence as the engine.

- [mstewart248/Q2RTX-MOD](https://github.com/mstewart248/Q2RTX-MOD) (Quake II RTX Overdrive), from
  [NVIDIA/Q2RTX](https://github.com/NVIDIA/Q2RTX): GPL-2.0
- [mauri870/DLSSNR-RDNA3](https://github.com/mauri870/DLSSNR-RDNA3) (MIT), the RDNA3/Linux port of
  [mochizuki0323/DLSSNR-AMD](https://gitlab.com/mochizuki0323/DLSSNR-AMD)
- AMD FidelityFX FSR 1: MIT
- AQ2:TNG / AQtion, Paril's spaq2-pe: GPL-2.0
- DLSS, DLSS 5 and `nvngx_dlssnr.dll` are NVIDIA's. Quake II is id Software / Bethesda's. None of their files are here.

This is an unofficial hobby project and has no affiliation with NVIDIA, AMD, id Software or Bethesda.
