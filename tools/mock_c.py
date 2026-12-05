#!/usr/bin/env python3
"""Full-screen CONCEPT C mock (VAULT) drawn at the real client size 1362x653.

This is not a mood board: it is the actual dashboard, panel for panel, in the
language of concept C — raised navy plaques, icon chips, violet analyser tab,
KPI card grid, pill row, circular chart buttons.

    python3 tools/mock_c.py   ->  Z9_C_MOCK_1362x653.png
"""
import importlib.util
import sys

from PIL import Image, ImageDraw

spec = importlib.util.spec_from_file_location("ui", "tools/make_ui_assets.py")
U = importlib.util.module_from_spec(spec)
sys.modules["ui"] = U
spec.loader.exec_module(U)

W, H = 1362, 653
PAGE = (19, 23, 34)        # #131722
CARD = (26, 35, 54)        # raised plaque
CARD2 = (31, 42, 64)
EDGE = (44, 63, 96)
TXT = (232, 240, 252)
MUT = (140, 155, 180)
CYAN = (34, 211, 238)
GREEN = (34, 197, 94)
RED = (239, 68, 68)
BLUE = (59, 130, 246)
AMBER = (245, 158, 11)
VIO = (139, 92, 246)
VIO_L = (173, 140, 255)
GOLD = (233, 196, 106)

img = Image.new("RGB", (W, H), PAGE)
d = ImageDraw.Draw(img, "RGBA")


def f(sz, bold=True, mono=False):
    name = "DejaVuSansMono-Bold.ttf" if mono and bold else \
           "DejaVuSansMono.ttf" if mono else \
           "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
    return U.F(name, sz)


def card(box, r=12, top=CARD, bot=CARD2, border=EDGE):
    U.rrect(img, box, r, top, bot, border, 1)


def txt(x, y, s, font, fill, anchor="la"):
    d.text((x, y), s, font=font, fill=fill, anchor=anchor)


def chip(x, y, s, fill, w=None, h=18, sz=9):
    fnt = f(sz)
    tw = d.textlength(s, font=fnt)
    w = w or int(tw + 16)
    U.rrect(img, (x, y, x + w, y + h), h // 2, tuple(min(255, c + 26) for c in fill),
            tuple(int(c * 0.62) for c in fill), None, 1)
    txt(x + w / 2, y + h / 2, s, fnt, (12, 16, 24), anchor="mm")


def vic(cx, cy, kind, colour, s=7):
    """hand-drawn vector icons - no font glyphs, so nothing can fall back to tofu"""
    c = colour + (255,)
    if kind == "up":
        d.polygon([(cx, cy - s), (cx + s * 0.7, cy), (cx + s * 0.24, cy), (cx + s * 0.24, cy + s),
                   (cx - s * 0.24, cy + s), (cx - s * 0.24, cy), (cx - s * 0.7, cy)], fill=c)
    elif kind == "down":
        d.polygon([(cx, cy + s), (cx + s * 0.7, cy), (cx + s * 0.24, cy), (cx + s * 0.24, cy - s),
                   (cx - s * 0.24, cy - s), (cx - s * 0.24, cy), (cx - s * 0.7, cy)], fill=c)
    elif kind == "trail":
        d.line([(cx - s, cy - s * 0.35), (cx, cy - s), (cx + s, cy - s * 0.35)], fill=c, width=2)
        d.line([(cx - s, cy + s * 0.35), (cx, cy + s), (cx + s, cy + s * 0.35)], fill=c, width=2)
    elif kind == "clock":
        d.ellipse([cx - s, cy - s, cx + s, cy + s], outline=c, width=2)
        d.line([(cx, cy - s * 0.45), (cx, cy)], fill=c, width=1)
        d.line([(cx, cy), (cx + s * 0.5, cy + s * 0.35)], fill=c, width=1)
    elif kind == "cal":
        d.rounded_rectangle([cx - s, cy - s * 0.75, cx + s, cy + s], 2, outline=c, width=2)
        d.line([(cx - s, cy - s * 0.2), (cx + s, cy - s * 0.2)], fill=c, width=1)
    elif kind == "plus":
        d.line([(cx - s, cy), (cx + s, cy)], fill=c, width=2)
        d.line([(cx, cy - s), (cx, cy + s)], fill=c, width=2)
    elif kind == "expand":
        for sx, sy in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
            d.line([(cx + sx * s, cy + sy * s * 0.45), (cx + sx * s, cy + sy * s)], fill=c, width=2)
            d.line([(cx + sx * s * 0.45, cy + sy * s), (cx + sx * s, cy + sy * s)], fill=c, width=2)
    elif kind == "gear":
        d.ellipse([cx - s * 0.55, cy - s * 0.55, cx + s * 0.55, cy + s * 0.55], outline=c, width=2)
        for k in range(8):
            import math
            a = k * math.pi / 4
            d.line([(cx + math.cos(a) * s * 0.6, cy + math.sin(a) * s * 0.6),
                    (cx + math.cos(a) * s, cy + math.sin(a) * s)], fill=c, width=2)
    elif kind == "power":
        d.arc([cx - s, cy - s, cx + s, cy + s], 300, 240, fill=c, width=2)
        d.line([(cx, cy - s), (cx, cy + s * 0.1)], fill=c, width=2)
    elif kind == "dash":
        d.line([(cx - s, cy), (cx + s, cy)], fill=c, width=2)


def icon_circle(cx, cy, r, colour, glyph):
    U.rrect(img, (cx - r, cy - r, cx + r, cy + r), r, CARD2, CARD, EDGE, 1)
    d.ellipse([cx - r + 1, cy - r + 1, cx + r - 1, cy + r - 1], outline=colour + (90,), width=1)
    vic(cx, cy, glyph, colour, max(4, r * 0.55))


# ---------------------------------------------------------------- header brand
em = Image.open("build/emblem_44_hdr.png").convert("RGB").resize((40, 40), Image.LANCZOS)
img.paste(em, (10, 4))
txt(56, 9, "9 DZ-Trader", f(17), GOLD)
chip(178, 8, "PRO", BLUE, w=44, h=18, sz=10)
txt(56, 30, "ALMACEN GOLD ENGINE", f(8), MUT)

# ------------------------------------------------------------- LEFT: account
LX, LW = 8, 394
card((LX, 48, LX + LW, 100))
U.icon(img, (LX + 14, 64), 16, CYAN, "card") if hasattr(U, "icon") else None
txt(LX + 40, 58, "ACCOUNT  12345678", f(11), TXT)
txt(LX + 40, 76, "LIVE · USD", f(9), MUT)
chip(LX + LW - 62, 60, "MT4", (90, 104, 128), w=50)

card((LX, 106, LX + LW, 164))
txt(LX + 14, 118, "EQUITY", f(9), MUT)
txt(LX + 14, 132, "$2,152.40", f(17), TXT)
txt(LX + LW - 14, 134, "GROWTH +5.2%", f(10), GREEN, anchor="ra")

card((LX, 170, LX + LW, 218))
txt(LX + 14, 180, "FLOATING P/L", f(9), MUT)
txt(LX + 14, 194, "+$3.57", f(14), GREEN)
txt(LX + LW - 14, 196, "2 / 3 POS", f(9), MUT, anchor="ra")

card((LX, 224, LX + LW, 288))
txt(LX + 14, 232, "DAILY RISK", f(8), MUT)
txt(LX + LW - 14, 232, "1.24% / 10.00%", f(8), GREEN, anchor="ra")
U.rrect(img, (LX + 14, 246, LX + LW - 14, 254), 4, (12, 16, 26), (10, 13, 20), EDGE, 1)
seg = int((LW - 28) * 0.62)
U.rrect(img, (LX + 14, 246, LX + 14 + seg, 254), 4, (52, 211, 153), (16, 150, 110), None, 1)
txt(LX + 14, 262, "HWM 3.10% / 50.00%", f(8), MUT)
U.rrect(img, (LX + 14, 274, LX + LW - 14, 280), 3, (12, 16, 26), (10, 13, 20), EDGE, 1)
U.rrect(img, (LX + 14, 274, LX + 14 + int((LW - 28) * 0.2), 280), 3, (96, 165, 250), (40, 100, 200), None, 1)

# ---------------------------------------------------------- LEFT: 3x3 tiles
TW, TH, GAP = 122, 64, 6
states = [("BUY", GREEN, 1), ("TRAIL", CYAN, 2), ("SELL", RED, 3),
          ("PEND", AMBER, 4), ("BE", BLUE, 5), ("WAIT", MUT, 6),
          ("BUY", GREEN, 7), ("TRAIL", GREEN, 8), ("OFF", MUT, 9)]
for i, (st, col, n) in enumerate(states):
    cx = LX + 2 + (i % 3) * (TW + GAP)
    cy = 296 + (i // 3) * (TH + GAP)
    card((cx, cy, cx + TW, cy + TH), r=10, top=(22, 30, 47), bot=(16, 22, 36),
         border=tuple(int(c * 0.55) for c in col))
    d.rectangle([cx + 1, cy + 1, cx + TW - 1, cy + 3], fill=col + (200,))
    icon_circle(cx + 18, cy + 20, 10, col, "up" if st == "BUY" else "down" if st == "SELL" else
                "trail" if st == "TRAIL" else "clock" if st in ("PEND", "WAIT") else "up" if st == "BE" else "dash")
    txt(cx + 33, cy + 13, st, f(11), col)
    txt(cx + TW - 8, cy + 13, "%dH" % (6 - n % 5), f(9), BLUE, anchor="ra")
    if st == "OFF":
        txt(cx + 10, cy + 38, "no setup", f(9), MUT)
    else:
        txt(cx + 10, cy + 36, "Long @ 1.050", f(9), TXT)
        txt(cx + 10, cy + 49, "Stop: 1.045", f(9), MUT)

# ------------------------------------------------------- LEFT: order buttons
btn = [("PAUSE", AMBER), ("LVLS ON", (52, 211, 153)), ("CLS BUY", BLUE), ("CLS SELL", RED),
       ("DEL PEND", AMBER), ("CLOSE ALL", RED), ("BE ALL", GREEN), ("TRAIL", CYAN),
       ("RESET HALT", (52, 211, 153)), ("SAVE HTML", AMBER), ("REFRESH", (96, 165, 250))]
BW, BH = 92, 24
txt(LX + 4, 508, "ORDER EXECUTION", f(10), VIO_L)
for i, (lab, col) in enumerate(btn):
    bx = LX + 2 + (i % 4) * (BW + 6)
    by = 524 + (i // 4) * (BH + 6)
    U.rrect(img, (bx, by, bx + BW, by + BH), 7,
            tuple(min(255, c + 30) for c in col), tuple(int(c * 0.45) for c in col), col, 1)
    txt(bx + BW / 2, by + BH / 2, lab, f(9), (14, 18, 26), anchor="mm")
txt(LX + 4, 626, "MAGIC 909090   ·   LOT 0.01   ·   DAILY DD 1.24% / 10.00%", f(8), MUT)

# ------------------------------------------------------------ CENTRE: chart
CX0, CX1 = 410, 900
card((CX0, 8, CX1, 52), r=10)
txt(CX0 + 16, 16, "Date, Nov 2026", f(11), TXT)
txt(CX0 + 16, 31, "09:03 AM", f(9), MUT)
for i, g in enumerate(["clock", "cal", "plus", "expand", "gear", "power"]):
    icon_circle(CX1 - 26 - (5 - i) * 32, 30, 13, MUT if i < 2 else CYAN, g)

card((CX0, 58, CX1, 392), r=10, top=(15, 20, 31), bot=(12, 16, 26))
seed = 12345
py = 250
candles = []
for i in range(58):
    seed = (seed * 1103515245 + 12345) % 2147483648
    o = py
    c = py + ((seed >> 16) % 34) - 17
    hi = min(o, c) - ((seed >> 8) % 12)
    lo = max(o, c) + ((seed >> 4) % 12)
    candles.append((o, c, hi, lo))
    py = max(120, min(340, c))
# grid
for gy in range(110, 380, 54):
    d.line([(CX0 + 12, gy), (CX1 - 12, gy)], fill=(38, 48, 66, 170), width=1)
for gx in range(CX0 + 20, CX1 - 12, 62):
    d.line([(gx, 100), (gx, 382)], fill=(30, 38, 54, 150), width=1)
for i, (o, c, hi, lo) in enumerate(candles):
    x = CX0 + 20 + i * 8
    col = (34, 197, 94) if c <= o else (239, 68, 68)
    d.line([(x + 3, hi), (x + 3, lo)], fill=col + (230,), width=1)
    d.rectangle([x, min(o, c), x + 6, max(o, c) + 1], fill=col + (245,))
d.line([(CX0 + 20, candles[-1][1]), (CX1 - 20, candles[-1][1])], fill=(34, 211, 238, 120), width=1)
txt(CX0 + 20, 366, "MT4 CHART · LIVE", f(8), (90, 104, 128))

card((CX0, 398, CX1, 645), r=10)
txt(CX0 + 14, 410, "EQUITY CURVE", f(10), CYAN)
txt(CX0 + 118, 414, "CLOSED", f(8), MUT)
for i, lab in enumerate(["1D", "1W", "1M", "3M", "1Y", "ALL"]):
    chip(CX1 - 14 - (6 - i) * 50, 406, lab, CYAN if lab in ("1M", "ALL") else (90, 104, 128), w=46, sz=8)

pts = []
for i in range(0, 460, 6):
    seed = (seed * 1103515245 + 12345) % 2147483648
    pts.append((CX0 + 16 + i, 520 - int(i * 0.14) + ((seed >> 18) % 12) - 6))
for i in range(1, len(pts)):
    d.line([pts[i - 1], pts[i]], fill=(34, 211, 238), width=2)
poly = pts + [(pts[-1][0], 552), (pts[0][0], 552)]
d.polygon(poly, fill=(34, 211, 238, 26))
txt(CX1 - 20, 560, "PF 1.31 · WR 76.3%", f(9), MUT, anchor="ra")
for i, (lab, val, col) in enumerate([("NET GAIN", "+$1,948.83", GREEN), ("ROI", "+974.42%", GREEN),
                                     ("MAX DD", "22.03%", RED), ("WIN RATE", "76.3%", TXT)]):
    x = CX0 + 20 + i * 118
    txt(x, 596, lab, f(8), MUT)
    txt(x, 610, val, f(13), col)

# ------------------------------------------------- RIGHT: analyser + KPI
RX0, RX1 = 904, 1275
card((RX0, 56, RX1, 420), r=12, top=(24, 32, 50), bot=(17, 23, 37), border=(62, 40, 112))
tab = Image.open("assets/ui/pa_tab.png").convert("RGB").resize((176, 26), Image.LANCZOS)
img.paste(tab, (RX0 + 10, 58))
txt(RX0 + 24, 64, "ANALYSER", f(10), TXT)
txt(RX1 - 16, 64, "ALL TIME +$1,948.83", f(9), GREEN, anchor="ra")
cols = [("TIME", RX0 + 14), ("ASSET", RX0 + 110), ("TYPE", RX0 + 190), ("PROFIT", RX1 - 16)]
for lab, x in cols:
    txt(x, 92, lab, f(8), MUT, anchor="ra" if x == RX1 - 16 else "la")
d.line([(RX0 + 10, 106), (RX1 - 10, 106)], fill=(44, 63, 96), width=1)
rows = [("03:35:30", "XAUUSD", "Long", "+$12.00"), ("03:35:30", "XAUUSD", "Day", "+$2.00"),
        ("03:36:20", "XAUUSD", "Red", "-$3.40"), ("03:26:10", "XAUUSD", "Long", "+$1.20"),
        ("03:26:30", "XAUUSD", "Day", "+$1.50"), ("03:26:30", "XAUUSD", "Red", "-$3.80"),
        ("03:26:30", "XAUUSD", "Day", "+$1.45"), ("10:25:30", "XAUUSD", "Red", "-$0.75")]
for i, (t, a, ty, p) in enumerate(rows):
    y = 116 + i * 30
    if i % 2 == 0:
        d.rectangle([RX0 + 10, y - 6, RX1 - 10, y + 18], fill=(31, 41, 60, 120))
    txt(RX0 + 14, y, t, f(9, mono=True), MUT)
    txt(RX0 + 110, y, a, f(9, mono=True), TXT)
    col = GREEN if ty in ("Long", "Day") else RED
    txt(RX0 + 190, y, ty, f(9, mono=True), col)
    txt(RX1 - 16, y, p, f(9, mono=True), GREEN if p.startswith("+") else RED, anchor="ra")
d.line([(RX0 + 10, 362), (RX1 - 10, 362)], fill=(44, 63, 96), width=1)
txt(RX0 + 14, 372, "SHOWING 8 OF 62 TRADING DAYS", f(8), MUT)

kpi = [("Wins", "7", GREEN), ("Losses", "3", RED), ("Win Rate", "70%", GREEN),
       ("Profit Factor", "1.82", CYAN), ("Max Drawdown", "2%", AMBER), ("Trades", "62", TXT)]
for i, (lab, val, col) in enumerate(kpi):
    kx = RX0 + (i % 2) * 188
    ky = 432 + (i // 2) * 72
    card((kx, ky, kx + 176, ky + 62), r=10, top=(28, 38, 58), bot=(19, 26, 41))
    txt(kx + 14, ky + 10, lab, f(9), MUT)
    txt(kx + 14, ky + 26, val, f(17), col)

img.save("Z9_C_MOCK_1362x653.png")
print("saved Z9_C_MOCK_1362x653.png")
