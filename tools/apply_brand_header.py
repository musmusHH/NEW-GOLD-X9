#!/usr/bin/env python3
"""Bake the Z9 DZ-Trader PRO brand into the HUD skin bitmaps.

Same method the original skin used: the emblem is an image pasted on the header
band and the wordmark is typeset with the skin's own font (DejaVu Sans Bold,
17 px, 1.2 px tracking, gold #E9C46A). Nothing else in the bitmaps is touched.

Run:  python3 tools/make_logo_z9.py && python3 tools/apply_brand_header.py
"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter

FB = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
GOLD = (233, 196, 106)
BLUE = (37, 99, 235)
BLUE_EDGE = (96, 165, 250)
YAZ = "\u2d63"

TARGETS = [
    "hud.bmp", "hud_big.bmp", "hud_halt.bmp", "hud_halt_big.bmp",
    "hud_top.bmp", "hud_top_big.bmp", "hud_halt_top.bmp", "hud_halt_top_big.bmp",
]


def patch(path, emblem):
    im = Image.open(path).convert("RGB")
    W, H = im.size
    if H < 300:                      # slices / caps carry no brand
        return False
    # 1. wipe the old emblem + wordmark with a clean slice of the same band
    clean = im.crop((199, 5, 204, 45)).resize((205, 40), Image.BILINEAR)
    im.paste(clean, (5, 5))
    # 2. emblem, edges feathered into the band so no plate seam is visible
    mask = Image.new("L", emblem.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, emblem.size[0] - 1, emblem.size[1] - 1],
                                           radius=6, fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(1.4))
    im.paste(emblem, (7, 4), mask)
    # 3. wordmark + PRO chip, identical metrics to the original lockup
    d = ImageDraw.Draw(im)
    f = ImageFont.truetype(FB, 17)
    x, y = 57, 15
    for ch in YAZ + "9":
        d.text((x, y), ch, font=f, fill=GOLD)
        x += d.textlength(ch, font=f) + 1.2
    x += 7
    for ch in "DZ-Trader":
        d.text((x, y), ch, font=f, fill=GOLD)
        x += d.textlength(ch, font=f) + 1.2
    cx, cy, cw, chh = int(x) + 7, 16, 33, 16
    d.rounded_rectangle([cx, cy, cx + cw, cy + chh], radius=8, fill=BLUE, outline=BLUE_EDGE, width=1)
    fp = ImageFont.truetype(FB, 10)
    pw = d.textlength("PRO", font=fp)
    d.text((cx + (cw - pw) / 2, cy + 4), "PRO", font=fp, fill=(255, 255, 255))
    im.save(path)
    return True


if __name__ == "__main__":
    emblem = Image.open("build/emblem_44_hdr.png").convert("RGB")
    done = [t for t in TARGETS if patch("assets/bmp/" + t, emblem)]
    # keep the PNG masters in step so the preview matches the chart
    for t in TARGETS:
        png = "assets/ui/" + t.replace(".bmp", ".png")
        import os
        if os.path.exists(png):
            patch(png, emblem)
    print("branded:", done)
