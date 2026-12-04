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

W, H = 38, 15
S = 4                      # supersample factor
CW, CH = W * S, H * S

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


def make_chip(label, col, kind):
    top    = lerp((10, 14, 24), col, 0.30)
    bot    = lerp((10, 14, 24), col, 0.14)
    chip   = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
    body   = vgrad(CW, CH, top, bot).convert("RGB")
    chip.paste(body, (0, 0), mask_rr(CW, CH, 4 * S))
    d = ImageDraw.Draw(chip, "RGBA")

    # 3D bevel + neon border
    d.rounded_rectangle([1, 1, CW - 2, CH - 2], 4 * S - 1, outline=lerp(col, (255, 255, 255), 0.35) + (150,), width=2)
    d.line([(4 * S, 2), (CW - 4 * S, 2)], fill=(255, 255, 255, 46), width=2)
    d.line([(4 * S, CH - 3), (CW - 4 * S, CH - 3)], fill=lerp(col, (0, 0, 0), 0.5) + (110,), width=2)

    glyph(d, 3 * S + 1, 2 * S - 1, 8 * S, lerp(col, (255, 255, 255), 0.55), kind)

    f = F(SANS_B, 8 * S)
    tw = d.textlength(label, font=f)
    d.text((CW - 4 * S - tw, CH / 2 - 5.2 * S), label, font=f, fill=(236, 244, 255, 255))

    return chip.resize((W, H), Image.LANCZOS)


def main():
    out = []
    for key, label, col, kind in SPEC:
        chip = make_chip(label, col, kind)
        path = os.path.join(OUT, "tf_%s.png" % key)
        chip.save(path)
        out.append((label, chip))
        print("saved", path)

    # one 4x strip for the approval mockup
    row = Image.new("RGBA", (4 * (W * 4 + 30), H * 4 + 8), (0, 0, 0, 0))
    x = 0
    for key, label, col, kind in SPEC:
        big = make_chip(label, col, kind).resize((W * 4, H * 4), Image.LANCZOS)
        row.alpha_composite(big, (x, 4))
        x += W * 4 + 30
    p = os.path.join(BLD, "tf_icons_row.png")
    row.save(p)
    print("saved", p)


if __name__ == "__main__":
    main()
