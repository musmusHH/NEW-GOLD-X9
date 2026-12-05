#!/usr/bin/env python3
"""Z9 DZ-Trader PRO — brand generator.

Draws the monogram (Tifinagh yaz interlocked with the digit 9) the same way the
original GOLD X9 skin drew its emblem: a dark plate with a teal glow, gold
gradient strokes, a seam where the two signs cross, and the small dashed accent.

Outputs
    build/logo_z9_512.png      512 x 512 mark
    build/emblem_44.png        44 x 44 emblem for the HUD header
    brand/z9_dztrader_logo.png lockup: emblem + wordmark + PRO chip
"""
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

FB = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
YAZ = "\u2d63"

TEAL = (14, 124, 134)
GOLD_TOP = (255, 242, 198)
GOLD_MID = (233, 196, 106)
GOLD_BOT = (196, 150, 64)
PLATE = (9, 17, 28)
CHIP = (37, 99, 235)
CHIP_EDGE = (96, 165, 250)


def plate(size, bg=PLATE):
    """dark rounded plate with the teal radial glow of the original emblem"""
    img = Image.new("RGB", (size, size), bg)
    d = ImageDraw.Draw(img, "RGBA")
    d.rounded_rectangle([0, 0, size - 1, size - 1], radius=int(size * 0.11), fill=bg + (255,))
    g = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(g)
    cx, cy, r = size * 0.5, size * 0.74, size * 0.66
    for i in range(30, 0, -1):
        a = int(6 + 50 * (1 - i / 30.0) ** 1.5)
        rr = r * i / 30.0
        gd.ellipse([cx - rr, cy - rr * 0.8, cx + rr, cy + rr * 0.8],
                   fill=(TEAL[0], TEAL[1], TEAL[2], a))
    g = g.filter(ImageFilter.GaussianBlur(size * 0.02))
    return Image.alpha_composite(img.convert("RGBA"), g).convert("RGB")


def gold_gradient(size):
    grad = Image.new("RGB", (size, size))
    gd = ImageDraw.Draw(grad)
    for y in range(size):
        t = y / max(1, size - 1)
        if t < 0.42:
            k = t / 0.42
            c = tuple(int(GOLD_TOP[i] + (GOLD_MID[i] - GOLD_TOP[i]) * k) for i in range(3))
        else:
            k = (t - 0.42) / 0.58
            c = tuple(int(GOLD_MID[i] + (GOLD_BOT[i] - GOLD_MID[i]) * k) for i in range(3))
        gd.line([(0, y), (size, y)], fill=c)
    return grad


def glyph_mask(ch, size, font_size, cx, cy):
    m = Image.new("L", (size, size), 0)
    ImageDraw.Draw(m).text((cx, cy), ch, font=ImageFont.truetype(FB, font_size), fill=255, anchor="mm")
    return m


def shift(mask, dx, dy):
    out = Image.new("L", mask.size, 0)
    out.paste(mask, (int(dx), int(dy)))
    return out


def monogram(size=512, bg=PLATE, accent=True):
    S = size
    img = plate(S, bg)
    fs = int(S * 0.56)
    dx = int(S * 0.112)
    yaz = glyph_mask(YAZ, S, fs, int(S * 0.5) - dx, int(S * 0.5))
    nine = glyph_mask("9", S, fs, int(S * 0.5) + dx, int(S * 0.5))

    union = Image.new("L", (S, S), 0)
    union.paste(yaz, (0, 0))
    union.paste(nine, (0, 0))
    bb = union.getbbox()
    sw, sh = bb[2] - bb[0], bb[3] - bb[1]
    # centre the pair, leave 14% margin at the bottom for the dashed accent
    ox = (S - sw) / 2.0 - bb[0]
    oy = (S * 0.46) - sh / 2.0 - bb[1]
    yaz = shift(yaz, ox, oy)
    nine = shift(nine, ox, oy)

    union = Image.new("L", (S, S), 0)
    union.paste(yaz, (0, 0))
    union.paste(nine, (0, 0))
    grad = gold_gradient(S)

    shadow = union.filter(ImageFilter.GaussianBlur(S * 0.012)).point(lambda v: int(v * 0.55))
    img.paste(Image.new("RGB", (S, S), (0, 0, 0)), (int(S * 0.006), int(S * 0.010)), shadow)

    img.paste(grad, (0, 0), yaz)
    seam = nine.filter(ImageFilter.MaxFilter(7)).point(lambda v: 255 if v > 40 else 0)
    seam = Image.composite(seam, Image.new("L", (S, S), 0), yaz)
    img.paste(Image.new("RGB", (S, S), (11, 17, 27)), (0, 0), seam)
    img.paste(grad, (0, 0), nine)

    if not accent:
        return img
    d = ImageDraw.Draw(img, "RGBA")
    y = int(bb[3] + oy + S * 0.055)
    step = max(3, S // 70)
    for x in range(int(S * 0.29), int(S * 0.71), step * 2):
        d.rectangle([x, y, x + step, y + max(1, S // 190)], fill=(150, 120, 48, 235))
    return img


def lockup(mark, path):
    W, H = 1000, 260
    c = Image.new("RGB", (W, H), (16, 27, 46))
    d = ImageDraw.Draw(c, "RGBA")
    d.rectangle([0, 0, W, 3], fill=(34, 211, 238))
    em = monogram(224, bg=(16, 27, 46), accent=False).resize((112, 112), Image.LANCZOS)
    mask = Image.new("L", (112, 112), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, 111, 111], radius=14, fill=255)
    c.paste(em, (44, 74), mask.filter(ImageFilter.GaussianBlur(1.5)))
    f = ImageFont.truetype(FB, 40)
    x, y = 182, 110
    for ch in YAZ + "9":
        d.text((x, y), ch, font=f, fill=GOLD_MID)
        x += d.textlength(ch, font=f) + 2.8
    x += 16
    for ch in "DZ-Trader":
        d.text((x, y), ch, font=f, fill=GOLD_MID)
        x += d.textlength(ch, font=f) + 2.8
    cx, cy, cw, chh = int(x) + 18, 112, 78, 38
    d.rounded_rectangle([cx, cy, cx + cw, cy + chh], radius=19, fill=CHIP, outline=CHIP_EDGE, width=2)
    fp = ImageFont.truetype(FB, 22)
    pw = d.textlength("PRO", font=fp)
    d.text((cx + (cw - pw) / 2, cy + 8), "PRO", font=fp, fill=(255, 255, 255))
    c.save(path)


if __name__ == "__main__":
    os.makedirs("build", exist_ok=True)
    os.makedirs("brand", exist_ok=True)
    mark = monogram(512)
    mark.save("build/logo_z9_512.png")
    mark.resize((44, 44), Image.LANCZOS).save("build/emblem_44.png")
    monogram(176, bg=(19, 29, 47), accent=False).resize((44, 44), Image.LANCZOS).save("build/emblem_44_hdr.png")
    lockup(mark, "brand/z9_dztrader_logo.png")
    print("ok: build/logo_z9_512.png  build/emblem_44.png  brand/z9_dztrader_logo.png")
