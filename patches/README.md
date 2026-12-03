# Upstream-ready patches (nothing pushed)

Apply with `git am <dir>/*.patch` on the named base. Each series is independent unless noted.

| Series | Base | For | Notes |
|---|---|---|---|
| `q2rtx-mod/1-linux-build` | mstewart248/Q2RTX-MOD master 864b7032 | the fork | gcc 16 build fix (blood_skin.c include). Toolchain flags are in our build script, not the fork |
| `q2rtx-mod/2-fsr1-viewsize` | after 1 | the fork | viewsize reset to 100 on every launch; FSR 1 restored after tone mapping |
| `q2rtx-mod/3-dlss5-amd` | after 2 | the fork, if they want it | needs DLSSNR-RDNA3 (MIT) at build time and the player's own DLL at run time. Ships no NVIDIA data |
| `spaq2-pe/` | Paril/spaq2-pe master | Paril | the Makefile part (27 single-player objects, -lm, limits.h) is useful to any Linux build; the ABI part is Overdrive-only |
| `aq2-tng/` | actionquake/aq2-tng aqtion-alpha | Overdrive users only | ABI patch for this fork - not for TNG upstream |
