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


U.rrect = vault_rrect

if __name__ == "__main__":
    U.main()
    print("VAULT surfaces written to assets/ui")
