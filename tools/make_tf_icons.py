#!/usr/bin/env python3
"""
GOLD X9 - timeframe chips (D1 / 4H / 1H / 15M)

Drawn at 4x and downsampled, so the 1x bitmap that goes into MT4 keeps clean
edges (MT4 never scales bitmaps, the chips are pasted 1:1 at 38x15 px).

Output
  assets/ui/tf_d1.png  tf_4h.png  tf_1h.png  tf_15m.png   (38x15)
  build/tf_icons_row.png                                  (4x, for previews)
"""
import os
import sys
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_ui_assets import OUT, BLD, F, SANS_B

W, H = 38, 15              # tile chip (70 px tiles)
SW, SH = 34, 13            # compact chip (50 px tiles)
S = 4                      # supersample factor

SPEC = [
    # key,    label, colour,                    glyph
    ("d1",  "D1",  (139, 92, 246),  "cal"),
    ("4h",  "4H",  (59, 130, 246),  "bars"),
    ("1h",  "1H",  (34, 211, 238),  "clock"),
    ("15m", "15M", (245, 158, 11),  "bolt"),
]


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def vgrad(w, h, top, bot):
    im = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(im)
    for y in range(h):
        d.line([(0, y), (w, y)], fill=lerp(top, bot, y / max(1, h - 1)))
    return im


def mask_rr(w, h, r):
    m = Image.new("L", (w, h), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, w - 1, h - 1], r, fill=255)
    return m


def glyph(d, x, y, size, col, kind):
    """Tiny vector glyph, drawn at 4x."""
    c = col + (255,)
    if kind == "cal":
        d.rounded_rectangle([x, y + 4, x + size, y + size], 2, outline=c, width=3)
        d.rectangle([x + 3, y + 4, x + size - 3, y + 9], fill=c)
        d.rectangle([x + 4, y, x + 7, y + 5], fill=c)
        d.rectangle([x + size - 7, y, x + size - 4, y + 5], fill=c)
        d.rectangle([x + 7, y + 12, x + 10, y + 15], fill=c)
        d.rectangle([x + 14, y + 12, x + 17, y + 15], fill=c)
    elif kind == "bars":
        bw = max(3, size // 5)
        for i, hh in enumerate((9, 15, 21, 27)):
            bx = x + i * (bw + 2)
            d.rectangle([bx, y + size - hh, bx + bw, y + size], fill=c)
    elif kind == "clock":
        d.ellipse([x, y, x + size, y + size], outline=c, width=3)
        cx, cy = x + size // 2, y + size // 2
        d.line([(cx, cy), (cx, cy - size // 3)], fill=c, width=3)
        d.line([(cx, cy), (cx + size // 4, cy)], fill=c, width=3)
    elif kind == "bolt":
        d.polygon([(x + size // 2 + 2, y), (x + 2, y + size // 2 + 2),
                   (x + size // 2 - 1, y + size // 2 + 2), (x + size // 2 - 2, y + size),
                   (x + size - 1, y + size // 2 - 2), (x + size // 2 + 1, y + size // 2 - 2)],
                  fill=c)


def make_chip(label, col, kind, w=W, h=H):
    """Chip drawn at 4x for the requested final size, then downsampled."""
    cw, ch = w * S, h * S
    k  = h / 15.0                       # everything scales with the height
    top = lerp((10, 14, 24), col, 0.30)
    bot = lerp((10, 14, 24), col, 0.14)
    chip = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    body = vgrad(cw, ch, top, bot).convert("RGB")
    rad  = max(3, int(round(4 * S * k)))
    chip.paste(body, (0, 0), mask_rr(cw, ch, rad))
    d = ImageDraw.Draw(chip, "RGBA")

    # 3D bevel + neon border
    d.rounded_rectangle([1, 1, cw - 2, ch - 2], max(2, rad - 1),
                        outline=lerp(col, (255, 255, 255), 0.35) + (150,), width=2)
    d.line([(rad, 2), (cw - rad, 2)], fill=(255, 255, 255, 46), width=2)
    d.line([(rad, ch - 3), (cw - rad, ch - 3)], fill=lerp(col, (0, 0, 0), 0.5) + (110,), width=2)

    pad  = 3 * S * k
    isz  = 8 * S * k
    glyph(d, int(pad + 1), int(2 * S * k - 1), int(isz), lerp(col, (255, 255, 255), 0.55), kind)

    f = F(SANS_B, int(round(8 * S * k)))
    tw = d.textlength(label, font=f)
    d.text((cw - pad - tw - 1, ch / 2 - 5.2 * S * k), label, font=f, fill=(236, 244, 255, 255))

    return chip.resize((w, h), Image.LANCZOS)


def main():
    for key, label, col, kind in SPEC:
        chip = make_chip(label, col, kind, W, H)
        chip.save(os.path.join(OUT, "tf_%s.png" % key))
        small = make_chip(label, col, kind, SW, SH)
        small.save(os.path.join(OUT, "tfc_%s.png" % key))
        print("saved tf_%s (%dx%d) + tfc_%s (%dx%d)" % (key, W, H, key, SW, SH))

    # one 4x strip for the approval mockup (big + compact)
    row = Image.new("RGBA", (4 * (W * 4 + 60) + 160, H * 4 + 8), (0, 0, 0, 0))
    x = 0
    for key, label, col, kind in SPEC:
        big = make_chip(label, col, kind, W, H).resize((W * 4, H * 4), Image.LANCZOS)
        row.alpha_composite(big, (x, 4))
        x += W * 4 + 30
    for key, label, col, kind in SPEC:
        big = make_chip(label, col, kind, SW, SH).resize((SW * 4, SH * 4), Image.LANCZOS)
        row.alpha_composite(big, (x, 8))
        x += SW * 4 + 24
    p = os.path.join(BLD, "tf_icons_row.png")
    row.save(p)
    print("saved", p)


if __name__ == "__main__":
    main()
