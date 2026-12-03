#!/usr/bin/env python3
"""Summarise the newest MangoHud CSV in a folder: avg FPS, 1% low, 0.1% low, frametime p99."""
import csv, glob, os, sys

files = [f for f in glob.glob(os.path.join(sys.argv[1], "*.csv")) if not f.endswith("_summary.csv")]
if not files:
    sys.exit(f"no MangoHud log in {sys.argv[1]}")
f = max(files, key=os.path.getmtime)
rows = list(csv.reader(open(f)))
# MangoHud CSV: 2 lines of system info, then a header line containing 'fps' and 'frametime'.
hi = next(i for i, r in enumerate(rows) if "frametime" in r)
hdr = rows[hi]
ft = sorted(float(r[hdr.index("frametime")]) for r in rows[hi + 1:] if len(r) == len(hdr))
n = len(ft)
if n == 0:
    sys.exit(f"{f}: no samples")
avg_fps = 1000.0 * n / sum(ft)
def low(p):  # average FPS of the slowest p% of frames
    k = max(1, int(n * p / 100))
    worst = ft[-k:]
    return 1000.0 * k / sum(worst)
print(f"{os.path.basename(f)}  frames={n}  avg={avg_fps:.1f}  1%low={low(1):.1f}  0.1%low={low(0.1):.1f}  "
      f"ft_p99={ft[int(n*0.99)-1]:.2f}ms  ft_max={ft[-1]:.2f}ms")
