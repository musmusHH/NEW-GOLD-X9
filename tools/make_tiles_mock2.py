#!/usr/bin/env python3
"""
GOLD X9 - STRATEGY MATRIX, revision 2 of the approval mockup.

Adds what was asked:
  * a pair tag that says what the pending pair really is  (BUY+SELL / BUY+BUY / SELL+SELL)
  * one line per order:  [BUY] entry        <- order 1
                         SL .. TP ..
                         [SELL] entry       <- order 2
                         SL .. TP ..
  * the same frame for a single open order, with the live trailing stop

Tile is 118 x 70 (was 118 x 50).
"""
import os
import sys
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_ui_assets as M
from make_ui_assets import OUT, BLD, F, SANS, SANS_B, MONO, MONO_B

CHART_BG = (19, 23, 34)
CARD     = (17, 27, 44)
CARD_HI  = (24, 36, 57)
BORDER   = (33, 51, 78)
TXT      = (232, 240, 252)
MUTED    = (140, 155, 180)
CYAN     = (34, 211, 238)
GREEN    = (34, 197, 94)
RED      = (239, 68, 68)
AMBER    = (245, 158, 11)
VIOLET   = (139, 92, 246)
LIME     = (163, 230, 53)
WHITE    = (255, 255, 255)

STATE = {
    "BUY":   dict(bg=(20, 44, 42), bd=(34, 120, 96),  ac=GREEN, txt="BUY"),
    "SELL":  dict(bg=(52, 26, 34), bd=(150, 56, 68),  ac=RED,   txt="SELL"),
    "PEND":  dict(bg=(44, 36, 24), bd=(134, 102, 38), ac=AMBER, txt="PEND(2)"),
    "TRAIL": dict(bg=(24, 50, 40), bd=(58, 160, 84),  ac=LIME,  txt="TRAIL"),
    "OFF":   dict(bg=(15, 22, 36), bd=(40, 45, 60),   ac=MUTED, txt="OFF"),
}
SIDE = {"BUY": (GREEN, (14, 40, 32)), "SELL": (RED, (46, 20, 26))}

CHIPS = {k: Image.open(os.path.join(OUT, "tf_%s.png" % k)).convert("RGBA")
         for k in ("d1", "4h", "1h", "15m")}

TW, TH = 118, 70


def side_chip(canvas, d, x, y, s, side, w=21, h=9):
    col, bg = SIDE[side]
    P = lambda v: int(round(v * s))
    d.rounded_rectangle([x, y, x + P(w), y + P(h)], P(2.5), fill=bg + (255,), outline=col + (200,), width=1)
    f = F(SANS_B, P(5.6))
    tw = d.textlength(side, font=f)
    d.text((x + (P(w) - tw) / 2, y + P(1.2)), side, font=f, fill=col)


def tile(canvas, x, y, s, t):
    P = lambda v: int(round(v * s))
    st = STATE[t["state"]]

    M.rrect(canvas, (x, y, x + P(TW), y + P(TH)), P(9), M.CARD_HI, st["bg"],
            border=st["bd"], bw=max(1, P(1)))
    d = ImageDraw.Draw(canvas, "RGBA")
    d.rounded_rectangle([x, y, x + P(TW), y + P(2.5)], P(2), fill=st["ac"] + (235,))

    # header ------------------------------------------------------------
    d.text((x + P(7), y + P(4)), t["name"], font=F(SANS_B, P(6.8)), fill=TXT)
    chip = CHIPS[t["tf"]].resize((P(38), P(15)), Image.LANCZOS)
    canvas.paste(chip, (x + P(TW) - P(5) - P(38), y + P(2)), chip)

    # state + pair tag --------------------------------------------------
    d.ellipse([x + P(7), y + P(18), x + P(11), y + P(22)], fill=st["ac"] + (255,))
    d.text((x + P(13), y + P(15)), st["txt"], font=F(SANS_B, P(7)), fill=st["ac"])

    orders = t.get("orders", [])
    if len(orders) >= 2:
        tag = "+".join(o["type"] for o in orders[:2])
        f = F(SANS_B, P(5.8))
        tw = d.textlength(tag, font=f)
        d.rounded_rectangle([x + P(TW) - P(6) - tw - P(5), y + P(14),
                             x + P(TW) - P(6), y + P(23)], P(3),
                            fill=(28, 34, 50, 255), outline=st["ac"] + (150,), width=1)
        d.text((x + P(TW) - P(8) - tw, y + P(15.6)), tag, font=f, fill=st["ac"])
    else:
        pl_f = F(MONO_B, P(7))
        plw = d.textlength(t["pl"], font=pl_f)
        d.text((x + P(TW) - P(6) - plw, y + P(15)), t["pl"], font=pl_f, fill=t["plc"])

    # order blocks ------------------------------------------------------
    yy = 27
    if not orders:
        d.text((x + P(7), y + P(yy)), t.get("note", ""), font=F(MONO, P(6)), fill=MUTED)
        return

    for o in orders[:2]:
        side_chip(canvas, d, x + P(7), y + P(yy), s, o["type"])
        d.text((x + P(31), y + P(yy - 0.5)), o["entry"], font=F(MONO_B, P(6.6)), fill=TXT)
        if o.get("tagonly"):
            d.text((x + P(70), y + P(yy)), o["tagonly"], font=F(MONO_B, P(5.6)), fill=MUTED)
        yy += 9
        d.text((x + P(13), y + P(yy - 0.5)), "SL", font=F(MONO, P(5.6)), fill=MUTED)
        d.text((x + P(23), y + P(yy - 0.5)), o["sl"], font=F(MONO_B, P(6)), fill=o.get("slc", TXT))
        d.text((x + P(58), y + P(yy - 0.5)), "TP", font=F(MONO, P(5.6)), fill=MUTED)
        d.text((x + P(68), y + P(yy - 0.5)), o["tp"], font=F(MONO_B, P(6)), fill=TXT)
        if o.get("arrow"):
            d.polygon([(x + P(52), y + P(yy + 3.4)), (x + P(56), y + P(yy + 1)),
                       (x + P(52), y + P(yy - 1.4))], fill=LIME + (255,))
        yy += 10

    if t.get("lock"):
        d.text((x + P(7), y + P(60)), t["lock"], font=F(MONO_B, P(5.6)), fill=LIME)


def band(canvas, y, h, accent):
    d = ImageDraw.Draw(canvas, "RGBA")
    d.rectangle([0, y, canvas.width, y + h], fill=(15, 20, 32, 255))
    d.rectangle([0, y, 4, y + h], fill=accent + (255,))


def main():
    W, H = 1560, 1230
    S = 2.4
    canvas = Image.new("RGB", (W, H), CHART_BG)
    d = ImageDraw.Draw(canvas, "RGBA")
    for gx in range(0, W, 40):
        d.line([(gx, 0), (gx, H)], fill=(255, 255, 255, 5))
    for gy in range(0, H, 40):
        d.line([(0, gy), (W, gy)], fill=(255, 255, 255, 5))

    d.rectangle([0, 0, W, 74], fill=(11, 16, 26, 255))
    d.rectangle([0, 72, W, 74], fill=CYAN + (120,))
    d.text((36, 16), "GOLD X9", font=F(SANS_B, 26), fill=WHITE)
    d.text((172, 22), "STRATEGY TILE  -  TWO PENDING ORDERS", font=F(SANS_B, 18), fill=CYAN)
    d.text((36, 46), "each order on its own line:  side - entry - SL - TP      pair tag tells you BUY+SELL / BUY+BUY / SELL+SELL",
           font=F(SANS, 13), fill=MUTED)
    tw = d.textlength("REV 2", font=F(SANS_B, 12))
    d.text((W - 36 - tw, 40), "REV 2", font=F(SANS_B, 12), fill=AMBER)

    tiles = [
        dict(name="STRATEGY 1", tf="d1", state="PEND", pl="--", plc=MUTED,
             orders=[dict(type="BUY",  entry="3710.00", sl="3698.20", tp="3741.90"),
                     dict(type="SELL", entry="3742.00", sl="3755.60", tp="3712.45")]),
        dict(name="STRATEGY 4", tf="4h", state="PEND", pl="--", plc=MUTED,
             orders=[dict(type="BUY",  entry="3708.40", sl="3694.10", tp="3732.60"),
                     dict(type="BUY",  entry="3701.90", sl="3688.00", tp="3726.10")]),
        dict(name="STRATEGY 6", tf="1h", state="PEND", pl="--", plc=MUTED,
             orders=[dict(type="SELL", entry="3736.10", sl="3749.80", tp="3708.70"),
                     dict(type="SELL", entry="3744.50", sl="3758.20", tp="3717.10")]),
        dict(name="STRATEGY 7", tf="4h", state="TRAIL", pl="+$1.62", plc=GREEN,
             orders=[dict(type="BUY", entry="3688.10", sl="3718.40", slc=LIME, tp="3741.90", arrow=True)],
             lock="LOCK +$0.42   PEAK 3725.10"),
        dict(name="STRATEGY 9", tf="15m", state="OFF", pl="--", plc=MUTED,
             orders=[], note="DISABLED IN PROFILE"),
    ]

    band(canvas, 92, 512, CYAN)
    d.text((36, 106), "1   TILE 118 x 70   -   UP TO TWO ORDERS, ONE LINE EACH", font=F(SANS_B, 15), fill=WHITE)
    d.text((560, 108), "the pair tag in the top right corner answers \"what are these two?\" at a glance",
           font=F(SANS, 12), fill=MUTED)

    tw1, gap = int(TW * S), 16
    for i, t in enumerate(tiles):
        tile(canvas, 40 + i * (tw1 + gap), 140, S, t)

    d.text((40, 344), "PAIR TAG", font=F(SANS_B, 12), fill=WHITE)
    ty = 366
    for tag, desc, col in (("BUY+SELL", "one buy stop above the price and one sell stop below  -  breakout both ways", AMBER),
                           ("BUY+BUY",  "two buy orders, different entries  -  staggered longs", GREEN),
                           ("SELL+SELL","two sell orders, different entries  -  staggered shorts", RED)):
        f = F(SANS_B, 9)
        twd = d.textlength(tag, font=f)
        d.rounded_rectangle([40, ty, 40 + twd + 12, ty + 17], 4, fill=(28, 34, 50), outline=col + (180,), width=1)
        d.text((46, ty + 3), tag, font=f, fill=col)
        d.text((160, ty + 2), desc, font=F(SANS, 12), fill=MUTED)
        ty += 25

    d.text((40, 456), "ORDER BLOCK", font=F(SANS_B, 12), fill=WHITE)
    d.text((160, 456), "coloured side chip (BUY green / SELL red) + entry, then SL and TP on the line below it.",
           font=F(SANS, 12), fill=MUTED)
    d.text((40, 482), "TRAILING", font=F(SANS_B, 12), fill=WHITE)
    d.text((160, 482), "a trailed order paints its SL lime, adds the green arrow and prints LOCK $ and PEAK - it never moves down.",
           font=F(SANS, 12), fill=MUTED)

    band(canvas, 616, 150, AMBER)
    d.text((36, 630), "2   REAL SIZE (1x)   -   WHAT YOU WILL ACTUALLY SEE IN MT4", font=F(SANS_B, 15), fill=WHITE)
    d.text((640, 632), "118 x 70 px per tile, 3 x 3 grid", font=F(SANS, 12), fill=MUTED)
    for i, t in enumerate(tiles):
        tile(canvas, 40 + i * (TW + 14), 662, 1, t)

    band(canvas, 776, 250, VIOLET)
    d.text((36, 790), "3   SAME INFORMATION, ZOOMED (3x)", font=F(SANS_B, 12), fill=WHITE)
    for i, t in enumerate(tiles[:3]):
        tile(canvas, 40 + i * (int(TW * 3) + 20), 816, 3, t)

    band(canvas, 1036, 170, GREEN)
    d.text((36, 1050), "SIZE IMPACT", font=F(SANS_B, 13), fill=WHITE)
    d.text((150, 1050), "tile goes 118 x 50  ->  118 x 70  (+20 px).  Three rows: matrix grows 3 x 20 + 2 x 0 = 60 px.",
           font=F(SANS, 12), fill=MUTED)
    d.text((150, 1072), "On a short chart (1366x768) the matrix keeps 118 x 58 and shows one order + a '+1' badge, so nothing overflows.",
           font=F(SANS, 12), fill=MUTED)
    d.text((150, 1094), "New bitmaps: cell_* redrawn at 118 x 70 (and 118 x 58 for compact) - 6 states each, no PNG.",
           font=F(SANS, 12), fill=MUTED)
    d.text((150, 1120), "Everything else (chips, colours, header) stays exactly as approved in rev 1.",
           font=F(SANS, 12), fill=AMBER)

    p = os.path.join(BLD, "v529_tiles_mock2.png")
    canvas.save(p)
    print("saved", p, canvas.size)


if __name__ == "__main__":
    main()
