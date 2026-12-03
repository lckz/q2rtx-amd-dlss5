#!/usr/bin/env python3
"""Print a Windows PE file's version resource (FileVersion, ProductVersion, strings).
No dependencies: finds VS_FIXEDFILEINFO by its 0xFEEF04BD signature right after the
UTF-16 "VS_VERSION_INFO" key (the bare signature also occurs by chance inside code)."""
import mmap, re, struct, sys

with open(sys.argv[1], "rb") as f, mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ) as m:
    k = m.rfind("VS_VERSION_INFO".encode("utf-16le"))
    i = m.find(struct.pack("<I", 0xFEEF04BD), k, k + 64) if k >= 0 else -1
    if i < 0:
        sys.exit("no VS_FIXEDFILEINFO found")
    _, _, fms, fls, pms, pls = struct.unpack_from("<6I", m, i)
    print(f"FileVersion    {fms >> 16}.{fms & 0xffff}.{fls >> 16}.{fls & 0xffff}")
    print(f"ProductVersion {pms >> 16}.{pms & 0xffff}.{pls >> 16}.{pls & 0xffff}")
    # StringFileInfo entries are UTF-16LE "Key\0...Value\0" shortly after the fixed info
    blob = m[i:i + 4096].decode("utf-16le", errors="ignore")
    for key in ("CompanyName", "FileDescription", "FileVersion", "ProductName", "LegalCopyright"):
        hit = re.search(key + r"\x00+([^\x00]+)", blob)
        if hit:
            print(f"  {key:15s} {hit.group(1)}")
