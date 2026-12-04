#!/usr/bin/env python3
"""Convert the PNG skin assets to 24-bit BMP (the only bitmap format MT4's
OBJ_BITMAP_LABEL accepts). Output: assets/bmp/*.bmp"""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC  = os.path.join(ROOT, "assets", "ui")
DST  = os.path.join(ROOT, "assets", "bmp")
os.makedirs(DST, exist_ok=True)

n = 0
tot = 0
for f in sorted(os.listdir(SRC)):
    if not f.endswith(".png") or f.endswith("_option.png") or f.startswith("logo_option"):
        continue
    im = Image.open(os.path.join(SRC, f)).convert("RGB")
    out = os.path.join(DST, f[:-4] + ".bmp")
    im.save(out, "BMP")
    n += 1
    tot += os.path.getsize(out)
print(f"{n} BMP files, {tot/1048576:.2f} MB -> {DST}")
