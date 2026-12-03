#!/usr/bin/env bash
# RADV vs amdgpu-pro, headless 5120x2160. A run that ends early is recorded as a
# crash and the matrix carries on; touch STOP to abort.
set -u
cd "$(dirname "$0")"
export HEADLESS=1
for d in demo1 demo2; do
  for m in "native 100 0" "fsr50 50 1"; do
    set -- $m
    for icd in radv pro; do
      [[ -e STOP ]] && { echo "STOP file - aborting"; exit 3; }
      tag=drv_${icd}_${d}_$1
      echo "== $tag"
      out=$(ICD=$icd ./bench.sh "$tag" "$d" +set drs_enable 0 +set viewsize $2 +set flt_fsr_enable $3 2>&1)
      rc=$?
      echo "$out" | grep -E 'frames=' || echo "NO RESULT (rc=$rc): $(echo "$out" | tail -2 | tr '\n' ' ')"
      grep -m1 -E 'Physical device 0' ~/.quake2rtx/baseq2/logs/$tag.log
      grep -iE 'device lost|VK_ERROR|fatal|crash' ~/.quake2rtx/baseq2/logs/$tag.log | grep -v 'validation layer 1 16' | head -3
    done
  done
done
