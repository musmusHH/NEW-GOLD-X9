#!/usr/bin/env python3
"""V6 mock — 'GOLD X9 PRO' two-row dashboard, built to the user's reference.

Row 1: LEFT control panel | PROFIT ANALYSER (daily table + summary + period)
Row 2: EQUITY CURVE (stats + plot + pills) | STRATEGY MATRIX (3x3 tiles)
Rendered at the user's chart size so proportions are honest.
"""
import importlib.util, sys
from PIL import Image, ImageDraw

spec = importlib.util.spec_from_file_location("aui", "tools/make_ui_assets.py")
U = importlib.util.module_from_spec(spec); sys.modules["aui"] = U; spec.loader.exec_module(U)

W, H = 1362, 653

PAGE      = (5, 13, 22)
CARD      = (10, 20, 33)
CARD2     = (8, 16, 28)
TILE      = (12, 23, 40)
EDGE      = (22, 40, 61)
EDGE_S    = (16, 30, 46)
GOLD      = (232, 184, 75)
GOLD_D    = (168, 132, 47)
CYAN      = (53, 208, 192)
PURPLE    = (139, 92, 246)
GREEN     = (34, 197, 94)
RED       = (239, 68, 68)
TXT       = (230, 237, 247)
MUT       = (124, 140, 164)
WHITE     = (255, 255, 255)

img = Image.new("RGB", (W, H), PAGE)
d = ImageDraw.Draw(img, "RGBA")


def f(sz, bold=True):
    return U.F("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf", sz)


def t(x, y, s, fnt, fill, a="la"):
    d.text((x, y), s, font=fnt, fill=fill, anchor=a)


def card(box, r=8, top=CARD, bot=CARD2, border=EDGE):
    U.rrect(img, box, r, top, bot, border, 1, gloss=False)


# ------------------------------------------------------------------ geometry
M, G = 11, 14
ROW1 = (M, 12, W - M, 300)
ROW2 = (M, 314, W - M, H - 12)
LW = 413
LEFT = (M, 12, M + LW, 300)
PA   = (M + LW + G, 12, W - M, 300)
EQW  = 622
EQ   = (M, 314, M + EQW, H - 12)
MX   = (M + EQW + G, 314, W - M, H - 12)

card(LEFT); card(PA); card(EQ); card(MX)

# ------------------------------------------------------- LEFT: header + kpis
lx0, ly0, lx1, ly1 = LEFT
# logo shield
d.rounded_rectangle([lx0 + 12, ly0 + 12, lx0 + 48, ly0 + 50], 8, fill=(24, 34, 22), outline=GOLD)
d.text((lx0 + 30, ly0 + 31), "9", font=f(16), fill=GOLD, anchor="mm")
t(lx0 + 58, ly0 + 13, "GOLD", f(17), GOLD)
t(lx0 + 112, ly0 + 13, "X9", f(17), GOLD)
t(lx0 + 146, ly0 + 16, "PRO", f(8), (16, 12, 4))
d.rounded_rectangle([lx0 + 144, ly0 + 15, lx0 + 172, ly0 + 29], 4, fill=GOLD)
t(lx0 + 158, ly0 + 22, "PRO", f(8), (16, 12, 4), "mm")
t(lx0 + 180, ly0 + 16, "LIVE", f(8), GREEN)
# crown badge right
d.rounded_rectangle([lx1 - 52, ly0 + 11, lx1 - 12, ly0 + 51], 8, fill=(11, 20, 32), outline=GOLD_D)
t(lx1 - 32, ly0 + 31, "X9", f(12), GOLD, "mm")
t(lx0 + 12, ly0 + 62, "XAUUSD  ·  M15  ·  ATR Mode", f(8, False), MUT)
d.line([lx0 + 12, ly0 + 84, lx1 - 12, ly0 + 84], fill=EDGE_S, width=1)

rows = [("BALANCE", "$709.88", CYAN), ("EQUITY", "$713.48", CYAN),
        ("FLOATING", "+$3.60", GREEN), ("TODAY", "-$64.55", RED)]
ry = ly0 + 90
for i, (lab, val, col) in enumerate(rows):
    cy = ry + i * 24
    gc = GOLD if i < 2 else col
    if i == 0:   # coins
        for k, off in enumerate((0, 5)):
            d.ellipse([lx0 + 14, cy + 4 + off, lx0 + 26, cy + 12 + off], outline=gc, width=1)
    elif i == 1:  # trend
        d.line([(lx0 + 14, cy + 14), (lx0 + 20, cy + 7), (lx0 + 24, cy + 10), (lx0 + 30, cy + 3)], fill=gc, width=2)
    elif i == 2:  # wave
        d.arc([lx0 + 13, cy + 4, lx0 + 31, cy + 16], 200, 340, fill=gc, width=2)
    else:         # calendar
        d.rectangle([lx0 + 13, cy + 5, lx0 + 31, cy + 17], outline=gc, width=1)
        d.line([(lx0 + 13, cy + 9), (lx0 + 31, cy + 9)], fill=gc, width=1)
    t(lx0 + 44, cy + 5, lab, f(9), MUT)
    t(lx1 - 16, cy + 2, val, f(13), col, "ra")

# risk box
rb = (lx0 + 12, ly0 + 196, lx1 - 12, ly0 + 252)
card(rb, 6, (9, 17, 28), (7, 14, 24), EDGE_S)
t(rb[0] + 10, rb[1] + 7, "RISK & PERFORMANCE", f(9), MUT)
risk = [("RISK MODE", "ATR %"), ("RISK PER TRADE", "1.00%"), ("MAX DRAWDOWN", "8.00%"),
        ("DAILY LOSS LIMIT", "5.00%"), ("PF", "1.41"), ("TRADES", "167")]
for i, (k, v) in enumerate(risk):
    cx = rb[0] + 10 + (i % 2) * 196
    cyy = rb[1] + 22 + (i // 2) * 15
    t(cx, cyy, k, f(7, False), MUT)
    t(cx + 182, cyy, v, f(8), TXT, "ra")

# order control
oc_y = ly1 - 42
d.line([lx0 + 12, oc_y - 3, lx1 - 12, oc_y - 3], fill=EDGE_S, width=1)
t(lx0 + 12, oc_y + 1, "ORDER CONTROL", f(6, False), MUT)
btns = [("BUY", GOLD), ("SELL", GOLD), ("CLOSE ALL", GOLD_D), ("PAUSE", GOLD_D), ("SET", GOLD_D)]
bw = (lx1 - lx0 - 24 - 4 * 6) // 5
for i, (lab, bc) in enumerate(btns):
    bx = lx0 + 12 + i * (bw + 6)
    U.rrect(img, (bx, oc_y + 12, bx + bw, oc_y + 36), 5, (16, 26, 40), (11, 19, 30), bc, 1, gloss=False)
    t(bx + bw // 2, oc_y + 24, lab, f(8), bc, "mm")

# ------------------------------------------------------------------ analyser
px0, py0, px1, py1 = PA
for k, (dx, dy) in enumerate(((0, 0), (5, 0), (0, 5), (5, 5))):
    d.rounded_rectangle([px0 + 12 + dx, py0 + 16 + dy, px0 + 18 + dx, py0 + 22 + dy], 1, fill=PURPLE)
t(px0 + 26, py0 + 12, "PROFIT ANALYSER", f(11), TXT)
t(px1 - 14, py0 + 14, "UPDATED: 12:02:00", f(8), MUT, "ra")

# daily table card
tb = (px0 + 10, py0 + 34, px0 + 372, py1 - 10)
card(tb, 6, (9, 17, 28), (7, 14, 24), EDGE_S)
t(tb[0] + 10, tb[1] + 7, "DAILY PERFORMANCE  (SERVER TIME)", f(8), MUT)
cols = ["DATE", "TRADES", "WINS", "LOSSES", "NET P/L", "PIPS", "ROI"]
cw = [58, 46, 40, 50, 66, 48, 54]
cx = tb[0] + 10
for i, c in enumerate(cols):
    t(cx, tb[1] + 26, c, f(7, False), MUT)
    cx += cw[i]
d.line([tb[0] + 8, tb[1] + 39, tb[2] - 8, tb[1] + 39], fill=EDGE_S, width=1)
data = [("2025.05.13", "18", "11", "7", "-$64.55", "-64.5", "-0.90%", RED),
        ("2025.05.12", "21", "13", "8", "+$93.74", "93.7", "+1.35%", GREEN),
        ("2025.05.09", "19", "11", "8", "+$81.22", "81.2", "+1.17%", GREEN),
        ("2025.05.08", "17", "10", "7", "+$55.31", "55.3", "+0.80%", GREEN),
        ("2025.05.07", "16", "9", "7", "+$47.68", "47.7", "+0.69%", GREEN),
        ("2025.05.06", "22", "13", "9", "+$102.14", "102.1", "+1.49%", GREEN),
        ("2025.05.05", "20", "12", "8", "+$76.38", "76.4", "+1.11%", GREEN)]
for i, r in enumerate(data):
    yyy = tb[1] + 45 + i * 18
    cx = tb[0] + 10
    for j, v in enumerate(r[:7]):
        col = WHITE if j < 4 else (r[7] if j >= 4 else WHITE)
        t(cx, yyy, v, f(7, j == 0), col)
        cx += cw[j]
d.line([tb[0] + 8, tb[1] + 176, tb[2] - 8, tb[1] + 176], fill=EDGE_S, width=1)
tot = ["TOTAL", "133", "79", "54", "+$392.47", "392.4", "+5.71%"]
cx = tb[0] + 10
for j, v in enumerate(tot):
    t(cx, tb[1] + 182, v, f(8), GREEN if j >= 4 else TXT)
    cx += cw[j]

# summary card
sb = (tb[2] + 10, py0 + 34, tb[2] + 296, py1 - 10)
card(sb, 6, (9, 17, 28), (7, 14, 24), EDGE_S)
t(sb[0] + 10, sb[1] + 7, "SUMMARY", f(8), MUT)
sm = [("NET PROFIT", "+$392.47", GREEN), ("GROSS PROFIT", "+$712.36", GREEN),
      ("GROSS LOSS", "-$319.89", RED), ("PROFIT FACTOR", "1.41", TXT),
      ("EXPECTANCY", "+$2.35", GREEN), ("WIN RATE", "58.24%", TXT),
      ("AVG WIN / LOSS", "+$8.96 / -$5.15", None), ("MAX WIN STREAK", "7", TXT),
      ("MAX LOSS STREAK", "5", RED), ("START BALANCE", "$631.41", TXT),
      ("CURRENT BALANCE", "$709.88", TXT)]
for i, (k, v, c) in enumerate(sm):
    yyy = sb[1] + 26 + i * 17
    t(sb[0] + 10, yyy, k, f(7, False), MUT)
    if c is None:
        t(sb[2] - 8, yyy, "+$8.96", f(7), GREEN, "ra")
        t(sb[2] - 8, yyy, "          / -$5.15", f(7), RED, "ra")
    else:
        t(sb[2] - 8, yyy, v, f(7), c, "ra")

# period card
pb = (sb[2] + 10, py0 + 34, px1 - 10, py1 - 10)
card(pb, 6, (9, 17, 28), (7, 14, 24), EDGE_S)
t(pb[0] + 10, pb[1] + 7, "PERIOD ANALYTICS  (ALL TIME)", f(8), MUT)
pa_ = [("TOTAL TRADES", "167", TXT), ("TOTAL PIPS", "1,248.7", TXT), ("AVERAGE PIPS", "7.47", TXT),
       ("BEST TRADE", "+$41.88", GREEN), ("WORST TRADE", "-$22.14", RED),
       ("MAX DRAWDOWN", "-$128.73", RED), ("DRAWDOWN %", "5.42%", RED),
       ("START BALANCE", "$631.41", TXT), ("CURRENT BALANCE", "$709.88", TXT)]
for i, (k, v, c) in enumerate(pa_):
    yyy = pb[1] + 26 + i * 20
    t(pb[0] + 10, yyy, k, f(7, False), MUT)
    t(pb[2] - 8, yyy, v, f(8), c, "ra")

# countdown card (top-right, above analyser)
cdb = (px1 - 118, py0 - 4, px1, py0 + 30)
U.rrect(img, cdb, 5, (12, 30, 46), (8, 20, 32), CYAN, 1, gloss=False)
t(cdb[0] + 8, cdb[1] + 4, "M15 COUNTDOWN", f(6, False), MUT)
t(cdb[0] + 8, cdb[1] + 13, "12:02", f(12), CYAN)

# -------------------------------------------------------------- equity curve
ex0, ey0, ex1, ey1 = EQ
t(ex0 + 12, ey0 + 8, "EQUITY CURVE", f(10), CYAN)
t(ex1 - 12, ey0 + 10, "ALL TIME", f(8), CYAN, "ra")
d.line([ex0 + 12, ey0 + 27, ex1 - 12, ey0 + 27], fill=EDGE_S, width=1)
st = [("NET PROFIT", "+$392.47", GREEN), ("ROI (TOTAL)", "+12.41%", GREEN),
      ("START BALANCE", "$631.41", TXT), ("CURRENT EQUITY", "$713.48", TXT),
      ("ABSOLUTE DD", "-$128.73", RED), ("MAX DD", "5.42%", RED), ("PROFIT FACTOR", "1.41", TXT)]
for i, (k, v, c) in enumerate(st):
    yyy = ey0 + 38 + i * 20
    t(ex0 + 12, yyy, k, f(7, False), MUT)
    t(ex0 + 132, yyy, v, f(8), c, "ra")
# plot
plot = (ex0 + 146, ey0 + 34, ex1 - 12, ey1 - 78)
d.rectangle(plot, fill=(7, 14, 23), outline=EDGE_S)
for gy in range(plot[1] + 12, plot[3], 26):
    d.line([(plot[0] + 4, gy), (plot[2] - 4, gy)], fill=(18, 32, 46), width=1)
seed, pts, py = 7, [], 0
n = 78
for i in range(n):
    seed = (seed * 1103515245 + 12345) % 2147483648
    py = max(-1, min(1, py + ((seed >> 16) % 5 - 2) * 0.55))
    x = plot[0] + 8 + i * (plot[2] - plot[0] - 16) / (n - 1)
    y = (plot[1] + plot[3]) / 2 - py * (plot[3] - plot[1]) * 0.22 - i * 0.30
    pts.append((x, y))
for i in range(1, len(pts)):
    d.line([pts[i - 1], pts[i]], fill=CYAN, width=2)
d.polygon(pts + [(pts[-1][0], plot[3] - 2), (pts[0][0], plot[3] - 2)], fill=(18, 74, 70, 90))
d.ellipse([pts[-1][0] - 3, pts[-1][1] - 3, pts[-1][0] + 3, pts[-1][1] + 3], fill=CYAN)
# pills + mini box
pil_y = ey1 - 46
labels = ["M1", "M5", "M15", "M30", "H1", "H4", "D1", "W1", "MN", "ALL"]
pxx = ex0 + 12
for lab in labels:
    w = 34 if lab != "ALL" else 38
    on = (lab == "ALL")
    U.rrect(img, (pxx, pil_y, pxx + w, pil_y + 22), 4, (12, 22, 34), (8, 16, 26),
            GOLD if on else EDGE, 1, gloss=False)
    t(pxx + w // 2, pil_y + 11, lab, f(8), GOLD if on else MUT, "mm")
    pxx += w + 4
mb = (px1 - 178, ey1 - 50, px1 - 12, ey1 - 10)
card(mb, 6, (9, 17, 28), (7, 14, 24), EDGE_S)
for i, (k, v) in enumerate([("TRADES", "167"), ("WIN RATE", "58.24%"), ("AVERAGE PIPS", "7.47")]):
    t(mb[0] + 10, mb[1] + 6 + i * 12, k, f(6, False), MUT)
    t(mb[2] - 8, mb[1] + 5 + i * 12, v, f(7), TXT, "ra")

# ----------------------------------------------------------- strategy matrix
mx0, my0, mx1, my1 = MX
for k in range(4):
    bx = mx0 + 14 + (k % 2) * 6
    by = my0 + 10 + (k // 2) * 6
    d.rounded_rectangle([bx, by, bx + 4, by + 4], 1, fill=PURPLE)
t(mx0 + 28, my0 + 8, "STRATEGY MATRIX", f(10), TXT)
t(mx1 - 12, my0 + 10, "LIVE STATES", f(8), CYAN, "ra")
d.line([mx0 + 12, my0 + 27, mx1 - 12, my0 + 27], fill=EDGE_S, width=1)

names = [("1", "TREND STRONG UP", "STRONG UP", "up", "26", "+$156.32", "65.38%"),
         ("2", "TREND WEAK UP", "WEAK UP", "up", "18", "+$45.87", "61.11%"),
         ("3", "RANGE", "RANGE", "flat", "23", "+$12.34", "52.17%"),
         ("4", "PULLBACK UP", "PULLBACK", "up", "15", "+$18.29", "60.00%"),
         ("5", "NEUTRAL", "NEUTRAL", "flat", "9", "-$2.31", "44.44%"),
         ("6", "PULLBACK DOWN", "PULLBACK", "down", "13", "-$15.26", "46.15%"),
         ("7", "TREND STRONG DOWN", "STRONG DOWN", "down", "19", "-$66.41", "42.11%"),
         ("8", "TREND WEAK DOWN", "WEAK DOWN", "down", "17", "-$42.18", "41.18%"),
         ("9", "HIGH VOLATILITY", "VOLATILE", "flat", "27", "+$21.41", "55.56%")]
tw = (mx1 - mx0 - 24 - 2 * 10) // 3
th = (my1 - my0 - 40 - 2 * 10) // 3
for i, (num, name, trend, bias, tr, pnl, wr) in enumerate(names):
    bx = mx0 + 12 + (i % 3) * (tw + 10)
    by = my0 + 34 + (i // 3) * (th + 10)
    card((bx, by, bx + tw, by + th), 6, TILE, (9, 18, 32), EDGE_S)
    U.rrect(img, (bx + 9, by + 9, bx + 27, by + 27), 4, (18, 30, 48), (12, 22, 36), EDGE, 1, gloss=False)
    t(bx + 18, by + 18, num, f(9), MUT, "mm")
    t(bx + 34, by + 10, name, f(9), TXT)
    t(bx + 10, by + 34, "TREND", f(7, False), MUT)
    tcol = GREEN if bias == "up" else RED if bias == "down" else GOLD
    t(bx + 56, by + 33, trend, f(8), tcol)
    t(bx + tw - 58, by + 34, "BIAS", f(7, False), MUT)
    ax = bx + tw - 20
    ay = by + 38
    if bias == "up":
        d.line([(ax - 5, ay + 3), (ax, ay - 3), (ax + 5, ay + 3)], fill=GREEN, width=2)
    elif bias == "down":
        d.line([(ax - 5, ay - 3), (ax, ay + 3), (ax + 5, ay - 3)], fill=RED, width=2)
    else:
        d.line([(ax - 5, ay), (ax + 5, ay)], fill=GOLD, width=2)
    for j, (k, v, c) in enumerate([("TRADES", tr, TXT), ("P/L", pnl, GREEN if pnl[0] == "+" else RED),
                                  ("WIN RATE", wr, TXT)]):
        cx = bx + 10 + j * (tw - 20) // 3
        t(cx, by + th - 28, k, f(6, False), MUT)
        t(cx, by + th - 17, v, f(8), c)

img.save("Z9_V6_MOCK_1362x653.png")
print("saved Z9_V6_MOCK_1362x653.png", img.size)
