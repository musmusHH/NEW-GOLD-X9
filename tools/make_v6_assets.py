#!/usr/bin/env python3
"""BUILD 6.01 — V6 vivid theme assets (24-bit BMP, no alpha).

Generates every skinnable piece the V6 layout needs:
  v6_logo.bmp           40x36  the ORIGINAL gold X9 monogram (cropped)
  ico_balance|equity|floating|today.bmp  16x16 gold glyphs
  v6_tile.bmp           28x28  rounded tile background (9-slice source)
  v6_pill_on|off.bmp    46x22  timeframe pills
  v6_btn_gold|green|red|violet|neutral.bmp  92x22 buttons
  v6_bias_up|down|flat.bmp  12x12 arrows
  v6_edge.bmp           12x12 1px card border tile
"""
import importlib.util, sys
from PIL import Image, ImageDraw

spec = importlib.util.spec_from_file_location("aui", "tools/make_ui_assets.py")
U = importlib.util.module_from_spec(spec); sys.modules["aui"] = U; spec.loader.exec_module(U)

OUT = "assets/bmp/"
PAGE   = (6, 10, 18)
CARD   = (16, 31, 54)
CARD2  = (12, 24, 44)
TILE   = (19, 36, 62)
EDGE   = (58, 96, 140)
EDGE_S = (40, 68, 100)
GOLD   = (255, 199, 51)
GOLD_D = (214, 160, 30)
CYAN   = (34, 236, 214)
PURPLE = (166, 107, 255)
GREEN  = (32, 224, 106)
RED    = (255, 76, 76)
TXT    = (240, 246, 255)
MUT    = (162, 182, 212)


def save(im, name):
    im.convert("RGB").save(OUT + name)


def canvas(w, h, bg):
    return Image.new("RGB", (w, h), bg)


# ---------------------------------------------------------------- logo (original asset)
lg = Image.open("assets/ui/logo_option.png").convert("RGB").crop((330, 170, 1290, 1035))
lg = lg.resize((40, 36), Image.LANCZOS)
save(lg, "v6_logo.bmp")

# ---------------------------------------------------------------- KPI glyphs 16x16
for name, kind in (("ico_balance", "coins"), ("ico_equity", "trend"),
                   ("ico_floating", "wave"), ("ico_today", "cal")):
    im = canvas(16, 16, CARD); d = ImageDraw.Draw(im)
    if kind == "coins":
        d.ellipse([2, 3, 13, 9], outline=GOLD, width=1)
        d.ellipse([2, 7, 13, 13], outline=GOLD, width=1)
    elif kind == "trend":
        d.line([(2, 12), (6, 6), (9, 9), (13, 3)], fill=GOLD, width=2)
        d.line([(10, 3), (13, 3), (13, 6)], fill=GOLD, width=2)
    elif kind == "wave":
        d.arc([1, 4, 15, 13], 200, 340, fill=GOLD, width=2)
        d.arc([1, 7, 15, 16], 200, 340, fill=GOLD, width=2)
    else:
        d.rectangle([2, 3, 13, 13], outline=GOLD, width=1)
        d.line([(2, 6), (13, 6)], fill=GOLD, width=1)
        d.line([(5, 1), (5, 4)], fill=GOLD, width=1)
        d.line([(10, 1), (10, 4)], fill=GOLD, width=1)
    save(im, name + ".bmp")

# ---------------------------------------------------------------- tile + edge + pills
im = canvas(28, 28, PAGE)
U.rrect(im, (0, 0, 27, 27), 5, TILE, CARD2, EDGE_S, 1, gloss=False)
save(im, "v6_tile.bmp")

im = canvas(12, 12, CARD)
d = ImageDraw.Draw(im)
d.rectangle([0, 0, 11, 11], outline=EDGE, width=1)
save(im, "v6_edge.bmp")

for name, on in (("v6_pill_on", True), ("v6_pill_off", False)):
    im = canvas(46, 22, CARD)
    U.rrect(im, (0, 0, 45, 21), 4, (22, 40, 66) if on else CARD2, CARD2,
            GOLD if on else EDGE_S, 1, gloss=False)
    save(im, name + ".bmp")

# ---------------------------------------------------------------- buttons 92x22
for name, col in (("v6_btn_gold", GOLD), ("v6_btn_green", GREEN), ("v6_btn_red", RED),
                  ("v6_btn_violet", PURPLE), ("v6_btn_neutral", GOLD_D)):
    im = canvas(92, 22, CARD)
    U.rrect(im, (0, 0, 91, 21), 4, (26, 44, 70), (16, 28, 46), col, 1, gloss=False)
    d = ImageDraw.Draw(im)
    d.line([(6, 20), (86, 20)], fill=tuple(int(c * 0.55) for c in col), width=1)
    save(im, name + ".bmp")

# ---------------------------------------------------------------- bias arrows 12x12
for name, kind in (("v6_bias_up", "up"), ("v6_bias_down", "down"), ("v6_bias_flat", "flat")):
    im = canvas(12, 12, CARD2); d = ImageDraw.Draw(im)
    if kind == "up":
        d.line([(1, 9), (6, 2), (10, 9)], fill=GREEN, width=2)
    elif kind == "down":
        d.line([(1, 3), (6, 10), (10, 3)], fill=RED, width=2)
    else:
        d.line([(1, 6), (10, 6)], fill=GOLD, width=2)
    save(im, name + ".bmp")

print("V6 assets written to", OUT)
