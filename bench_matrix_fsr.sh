#!/usr/bin/env bash
# Phase 2 matrix: native vs TAAU vs FSR 1 at fixed scales, and with DRS. Real monitor.
set -u
cd "$(dirname "$0")"
# Quitting the game (or: touch STOP) aborts the whole matrix.
run() { local tag=$1 demo=$2; shift 2; echo "== $tag"
  ./bench.sh "$tag" "$demo" "$@" 2>&1 | tail -1; [[ ${PIPESTATUS[0]} -eq 0 ]] || { echo "aborted at $tag"; exit 3; }; }
for d in ${DEMOS:-demo1 demo2}; do
  run p2_${d}_native  $d +set drs_enable 0 +set viewsize 100 +set flt_fsr_enable 0
  run p2_${d}_taau67  $d +set drs_enable 0 +set viewsize 67  +set flt_fsr_enable 0
  run p2_${d}_fsr67   $d +set drs_enable 0 +set viewsize 67  +set flt_fsr_enable 1
  run p2_${d}_taau50  $d +set drs_enable 0 +set viewsize 50  +set flt_fsr_enable 0
  run p2_${d}_fsr50   $d +set drs_enable 0 +set viewsize 50  +set flt_fsr_enable 1
  run p2_${d}_drs     $d +set drs_enable 1 +set viewsize 100 +set flt_fsr_enable 0
  run p2_${d}_drsfsr  $d +set drs_enable 1 +set viewsize 100 +set flt_fsr_enable 1
done
echo "== screenshots"
for c in "native 100 0" "taau67 67 0" "fsr67 67 1" "taau50 50 0" "fsr50 50 1"; do
  [[ -e STOP ]] && { echo "STOP file - aborting"; exit 3; }
  set -- $c; ./shot.sh "p2_base1_$1" base1 +set viewsize $2 +set flt_fsr_enable $3 | tail -1
done
