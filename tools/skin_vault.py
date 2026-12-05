#!/usr/bin/env python3
"""VAULT skin — concept C.

Regenerates the whole bitmap set with the raised/neumorphic language while
keeping the original palette. Works by wrapping the single surface primitive
(`rrect`) of tools/make_ui_assets.py, so every card, button, tile, pill and
panel inherits the bevel — no layout code is touched.

Pipeline:
    python3 tools/skin_vault.py          # PNG masters -> assets/ui
    python3 tools/make_tf_icons.py       # timeframe chips
    python3 tools/make_bmp.py            # PNG -> 24-bit BMP -> assets/bmp
    python3 tools/apply_brand_header.py  # bake the Z9 DZ-Trader PRO brand
"""
import importlib.util
import sys

from PIL import Image, ImageDraw

spec = importlib.util.spec_from_file_location("ui", "tools/make_ui_assets.py")
U = importlib.util.module_from_spec(spec)
sys.modules["ui"] = U
spec.loader.exec_module(U)

HI = (74, 102, 148)      # top bevel highlight
LO = (7, 10, 17)         # bottom bevel shadow
_orig_rrect = U.rrect


def vault_rrect(canvas, box, r, top, bot, border=None, bw=1, gloss=True):
    """a gently raised plaque: deeper gradient + 1 px light top + 1 px dark base"""
    t2 = tuple(max(0, min(255, int(c * 1.05) + 7)) for c in top)
    b2 = tuple(max(0, min(255, int(c * 0.84))) for c in bot)
    _orig_rrect(canvas, box, r, t2, b2, border, bw, gloss)

    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    if w < 6 or h < 6:
        return
    def edge(colour, frac_from, frac_to):
        layer = Image.new("RGB", (w, h), colour)
        band = Image.new("L", (w, h), 0)
        bd = ImageDraw.Draw(band)
        bd.rectangle([0, int(h * frac_from), w, int(h * frac_to)], fill=255)
        ring = Image.new("L", (w, h), 0)
        ImageDraw.Draw(ring).rounded_rectangle([0, 0, w - 1, h - 1], r, outline=255, width=1)
        canvas.paste(layer, (x0, y0), Image.composite(ring, Image.new("L", (w, h), 0), band))

    edge(HI, 0.0, 0.45)      # light rim on the upper half
    edge(LO, 0.55, 1.0)      # dark rim on the lower half


def state_icon(canvas, key, colour, x, y, size=11):
    """small solid glyph per tile state (arrow / clock / trail / exit / dash)"""
    d = ImageDraw.Draw(canvas, "RGBA")
    c = colour + (255,)
    edge = (max(0, colour[0] - 60), max(0, colour[1] - 60), max(0, colour[2] - 60), 255)
    s = size
    if key in ("buy", "be"):
        d.polygon([(x + s / 2, y), (x + s, y + s * 0.6), (x + s * 0.62, y + s * 0.6),
                   (x + s * 0.62, y + s), (x + s * 0.38, y + s), (x + s * 0.38, y + s * 0.6),
                   (x, y + s * 0.6)], fill=c, outline=edge)
    elif key in ("sell", "salv"):
        d.polygon([(x + s / 2, y + s), (x + s, y + s * 0.4), (x + s * 0.62, y + s * 0.4),
                   (x + s * 0.62, y), (x + s * 0.38, y), (x + s * 0.38, y + s * 0.4),
                   (x, y + s * 0.4)], fill=c, outline=edge)
    elif key == "trail":
        d.line([(x, y + s * 0.42), (x + s / 2, y + 1), (x + s, y + s * 0.42)], fill=c, width=2)
        d.line([(x, y + s * 0.58), (x + s / 2, y + s - 1), (x + s, y + s * 0.58)], fill=c, width=2)
    elif key in ("pend", "wait"):
        d.ellipse([x, y, x + s, y + s], outline=c, width=2)
        d.line([(x + s / 2, y + s * 0.28), (x + s / 2, y + s * 0.55)], fill=c, width=1)
        d.line([(x + s / 2, y + s * 0.55), (x + s * 0.72, y + s * 0.7)], fill=c, width=1)
    else:                                     # off
        d.line([(x, y + s / 2), (x + s, y + s / 2)], fill=(90, 104, 128, 255), width=2)


_orig_make_cell = U.make_cell
def make_cell(key, top, bg0, bg1, border, w=118, h=50, r=11):
    c = _orig_make_cell(key, top, bg0, bg1, border, w, h, r)
    sy = 15 if h < 60 else 17                 # mirrors state_y in the EA
    state_icon(c, key, top, 7, sy - 1, 11)
    return c

U.make_cell = make_cell
U.rrect = vault_rrect

if __name__ == "__main__":
    U.main()
    print("VAULT surfaces written to assets/ui")
