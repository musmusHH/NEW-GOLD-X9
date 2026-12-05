#!/usr/bin/env python3
"""V6 mock — 'GOLD X9 PRO' two-row dashboard, built to the user's reference.

Row 1: LEFT control panel | PROFIT ANALYSER (daily table + summary + period)
Row 2: EQUITY CURVE (stats + plot + pills) | STRATEGY MATRIX (3x3 tiles)
Rendered at the user's chart size so proportions are honest.
"""
import importlib.util, sys
from PIL import Image, ImageDraw, ImageChops, ImageFilter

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
# ORIGINAL X9 GOLD logo asset + original name
lg = Image.open("assets/ui/logo_option.png").convert("RGB").crop((330, 170, 1290, 1035)).resize((40, 36), Image.LANCZOS)
img.paste(lg, (lx0 + 12, ly0 + 12))
t(lx0 + 56, ly0 + 13, "GOLD", f(16), GOLD)
t(lx0 + 106, ly0 + 13, "X9", f(16), GOLD)
d.rounded_rectangle([lx0 + 134, ly0 + 15, lx0 + 162, ly0 + 29], 4, fill=GOLD)
t(lx0 + 148, ly0 + 22, "PRO", f(8), (16, 12, 4), "mm")
t(lx0 + 170, ly0 + 16, "LIVE", f(8), GREEN)
d.rounded_rectangle([lx1 - 52, ly0 + 11, lx1 - 12, ly0 + 51], 8, fill=(11, 20, 32), outline=GOLD_D)
t(lx1 - 32, ly0 + 31, "X9", f(12), GOLD, "mm")
t(lx0 + 12, ly0 + 62, "XAUUSD  ·  M15  ·  MAGIC 909090  ·  9 STRATS", f(7, False), MUT)
d.line([lx0 + 12, ly0 + 84, lx1 - 12, ly0 + 84], fill=EDGE_S, width=1)

rows = [("BALANCE", "$2,148.83", CYAN), ("EQUITY", "$2,152.40", CYAN),
        ("FLOATING", "+$3.57", GREEN), ("TODAY", "+$129.96", GREEN)]
ry = ly0 + 90
for i, (lab, val, col) in enumerate(rows):
    cy = ry + i * 22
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

# risk box WITH PROGRESS BARS
rb = (lx0 + 12, ly0 + 186, lx1 - 12, ly0 + 234)
card(rb, 6, (9, 17, 28), (7, 14, 24), EDGE_S)
t(rb[0] + 10, rb[1] + 5, "RISK LIMITS", f(7), MUT)
t(rb[2] - 8, rb[1] + 5, "PF 1.31  ·  1,875 TRADES", f(6, False), MUT, "ra")
def bar(bx, by, bw, pct, col):
    d.rounded_rectangle([bx, by, bx + bw, by + 5], 3, fill=(18, 28, 42))
    fill_w = max(3, int(bw * min(1.0, pct)))
    d.rounded_rectangle([bx, by, bx + fill_w, by + 5], 3, fill=col)
for i, (lab, cur, lim, pct, col) in enumerate([
        ("DAILY DD", "1.24%", "10.00%", 0.124, GREEN),
        ("HWM DD",   "3.10%", "50.00%", 0.062, CYAN)]):
    yy = rb[1] + 17 + i * 20
    t(rb[0] + 10, yy, lab, f(6, False), MUT)
    t(rb[0] + 86, yy, cur + " / " + lim, f(7), col)
    t(rb[2] - 8, yy, "REM " + ("$1,340" if i == 0 else "$3,560"), f(6, False), MUT, "ra")
    bar(rb[0] + 10, yy + 10, rb[2] - rb[0] - 20, pct, col)

# order control — ORIGINAL EA functions, BUY/SELL removed (no manual trading)
oc_y = ly1 - 50
d.line([lx0 + 12, oc_y - 2, lx1 - 12, oc_y - 2], fill=EDGE_S, width=1)
t(lx0 + 12, oc_y + 2, "ORDER CONTROL", f(6, False), MUT)
t(lx1 - 12, oc_y + 2, "11 ORIGINAL ACTIONS", f(6, False), MUT, "ra")
OPS = [("PAUSE", GOLD), ("LVLS", GOLD), ("CLS BUY", GREEN), ("CLS SELL", RED),
       ("DEL PEND", GOLD_D), ("CLS ALL", GOLD_D), ("RE ALL", GOLD_D), ("TRAIL", CYAN),
       ("RESET", GOLD_D), ("SAVE", GOLD_D), ("RFRSH", GOLD_D)]
bw = (lx1 - lx0 - 24 - 5 * 5) // 6
for i, (lab, bc) in enumerate(OPS):
    row, col = (0, i) if i < 6 else (1, i - 6)
    bx = lx0 + 12 + col * (bw + 5)
    by = oc_y + 12 + row * 22
    U.rrect(img, (bx, by, bx + bw, by + 19), 4, (16, 26, 40), (11, 19, 30), bc, 1, gloss=False)
    t(bx + bw // 2, by + 10, lab, f(6), bc, "mm")

# ------------------------------------------------------------------ analyser
px0, py0, px1, py1 = PA
for k, (dx, dy) in enumerate(((0, 0), (5, 0), (0, 5), (5, 5))):
    d.rounded_rectangle([px0 + 12 + dx, py0 + 16 + dy, px0 + 18 + dx, py0 + 22 + dy], 1, fill=PURPLE)
t(px0 + 26, py0 + 12, "PROFIT ANALYSER", f(11), TXT)
t(px1 - 14, py0 + 14, "UPDATED: 12:02:00", f(8), MUT, "ra")

# daily table card
tb = (px0 + 10, py0 + 34, px0 + 372, py1 - 10)
card(tb, 6, (9, 17, 28), (7, 14, 24), EDGE_S)
t(tb[0] + 10, tb[1] + 7, "PER-STRATEGY PERFORMANCE  (BACKTEST 1,875 TRADES)", f(8), MUT)
cols = ["STRATEGY", "TRADES", "WINS", "LOSSES", "NET P/L", "PIPS", "ROI"]
cw = [80, 42, 38, 46, 62, 44, 46]
cx = tb[0] + 10
for i, c in enumerate(cols):
    t(cx, tb[1] + 26, c, f(7, False), MUT)
    cx += cw[i]
d.line([tb[0] + 8, tb[1] + 39, tb[2] - 8, tb[1] + 39], fill=EDGE_S, width=1)
data = [("S1 D1 HEAVY", "412", "318", "94", "+$612.40", "612", "+29.1%", GREEN),
        ("S2 D1 MID", "268", "205", "63", "+$341.18", "341", "+16.2%", GREEN),
        ("S3 D1 FAST", "231", "172", "59", "+$208.66", "209", "+9.9%", GREEN),
        ("S4 H4 BREAKOUT", "304", "241", "63", "+$402.77", "403", "+19.2%", GREEN),
        ("S5 H1 WIDE", "189", "139", "50", "+$164.32", "164", "+7.8%", GREEN),
        ("S6 H1 MID", "176", "131", "45", "+$121.05", "121", "+5.8%", GREEN),
        ("S7 H1 TIGHT", "122", "88", "34", "+$58.71", "59", "+2.8%", GREEN),
        ("S8 H1 SCALP", "98", "71", "27", "+$24.18", "24", "+1.2%", GREEN),
        ("S9 M15 BASE", "75", "57", "18", "+$15.56", "16", "+0.7%", GREEN)]
for i, r in enumerate(data):
    yyy = tb[1] + 44 + i * 15
    cx = tb[0] + 10
    for j, v in enumerate(r[:7]):
        col = WHITE if j < 4 else (r[7] if j >= 4 else WHITE)
        t(cx, yyy, v, f(7, j == 0), col)
        cx += cw[j]
d.line([tb[0] + 8, tb[1] + 182, tb[2] - 8, tb[1] + 182], fill=EDGE_S, width=1)
tot = ["TOTAL", "1,875", "1,431", "444", "+$1,948.83", "1,948", "+97.4%"]
cx = tb[0] + 10
for j, v in enumerate(tot):
    t(cx, tb[1] + 186, v, f(8), GREEN if j >= 4 else TXT)
    cx += cw[j]

# summary card
sb = (tb[2] + 10, py0 + 34, tb[2] + 296, py1 - 10)
card(sb, 6, (9, 17, 28), (7, 14, 24), EDGE_S)
t(sb[0] + 10, sb[1] + 7, "SUMMARY", f(8), MUT)
sm = [("NET PROFIT", "+$1,948.83", GREEN), ("GROSS PROFIT", "+$8,239.44", GREEN),
      ("GROSS LOSS", "-$6,290.61", RED), ("PROFIT FACTOR", "1.31", TXT),
      ("EXPECTANCY", "+$1.04", GREEN), ("WIN RATE", "76.32%", TXT),
      ("AVG WIN / LOSS", "+$5.76 / -$14.17", None), ("MAX WIN STREAK", "31", TXT),
      ("MAX LOSS STREAK", "6", RED), ("MAX DD", "-$202.93", RED),
      ("AVG TRADE", "+$1.04", GREEN)]
for i, (k, v, c) in enumerate(sm):
    yyy = sb[1] + 26 + i * 17
    t(sb[0] + 10, yyy, k, f(7, False), MUT)
    if c is None:
        t(sb[2] - 8, yyy, "+$5.76 / -$14.17", f(7), GREEN, "ra")
    else:
        t(sb[2] - 8, yyy, v, f(7), c, "ra")

# third card = the ORIGINAL PROFIT ANALYSER (per-day rows)
pb = (sb[2] + 10, py0 + 34, px1 - 10, py1 - 10)
card(pb, 6, (9, 17, 28), (7, 14, 24), EDGE_S)
t(pb[0] + 10, pb[1] + 6, "PROFIT ANALYSER", f(8), MUT)
t(pb[2] - 8, pb[1] + 6, "ALL TIME +$80.49", f(7), GREEN, "ra")
dcols = ["DATE", "LOT", "TRADES", "PROFIT", "GAIN", "W/R"]
dcw   = [42, 32, 46, 62, 52, 32]
cx = pb[0] + 10
for i, c in enumerate(dcols):
    t(cx, pb[1] + 20, c, f(6, False), MUT)
    cx += dcw[i]
d.line([pb[0] + 8, pb[1] + 31, pb[2] - 8, pb[1] + 31], fill=EDGE_S, width=1)
days = [("12.04", "0.04", "4", "-$62.44", "-8.06%", "75%", RED),
        ("12.03", "0.08", "8", "+$33.55", "+4.53%", "75%", GREEN),
        ("12.02", "0.06", "6", "-$14.02", "-1.86%", "67%", RED),
        ("12.01", "0.07", "7", "+$34.42", "+4.78%", "100%", GREEN),
        ("11.30", "0.10", "10", "-$23.22", "-3.12%", "80%", RED),
        ("11.29", "0.01", "1", "+$10.15", "+1.38%", "100%", GREEN),
        ("11.27", "0.03", "3", "+$52.52", "+7.71%", "100%", GREEN),
        ("11.26", "0.19", "10", "+$60.35", "+9.72%", "80%", GREEN),
        ("11.25", "0.04", "4", "-$8.61", "-1.37%", "50%", RED),
        ("11.20", "0.10", "1", "-$2.21", "-0.35%", "0%", RED)]
for i, r in enumerate(days):
    yy = pb[1] + 36 + i * 13
    cx = pb[0] + 10
    for j, v in enumerate(r[:6]):
        col = r[6] if j >= 3 else (WHITE if j != 3 else TXT)
        t(cx, yy, v, f(6, j == 0), col)
        cx += dcw[j]
d.line([pb[0] + 8, pb[1] + 170, pb[2] - 8, pb[1] + 170], fill=EDGE_S, width=1)
tot_r = ["TOTAL", "0.72", "54", "+$80.49", "+12.75%", "78%"]
cx = pb[0] + 10
for j, v in enumerate(tot_r):
    t(cx, pb[1] + 174, v, f(7), GREEN if j >= 3 else TXT)
    cx += dcw[j]
# footer facts
for i, (k, v) in enumerate([("10D NET", "+$80.49"), ("10D W/R", "78%"), ("WINS", "42"), ("LOSSES", "12")]):
    bx = pb[0] + 10 + i * ((pb[2] - pb[0] - 20) // 4)
    t(bx, pb[1] + 188, k, f(5, False), MUT)
    t(bx, pb[1] + 196, v, f(7), GREEN if i < 2 else (GREEN if i == 2 else RED))
d.line([pb[0] + 8, pb[1] + 208, pb[2] - 8, pb[1] + 208], fill=EDGE_S, width=1)
t(pb[0] + 10, pb[1] + 212, "SD GAIN +12.75%   ·   W/L 42/12", f(6, False), MUT)
t(pb[2] - 8, pb[1] + 212, "SHOWING 10 OF 10 DAYS", f(6, False), CYAN, "ra")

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
st = [("NET GAIN", "+$1,948.83", GREEN), ("ROI (TOTAL)", "+974.42%", GREEN),
      ("START BALANCE", "$200.00", TXT), ("CURRENT EQUITY", "$2,152.40", TXT),
      ("ABSOLUTE DD", "-$202.93", RED), ("MAX DD %", "10.13%", RED), ("PROFIT FACTOR", "1.31", TXT)]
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
for i, (k, v) in enumerate([("TRADES", "1,875"), ("WIN RATE", "76.32%"), ("AVG PIPS", "6.66")]):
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

# ORIGINAL tile content: state chip + side + TF, two live orders, trailing lock
T = [("1", "D1 HEAVY",  "D1",  "BUY",  "4620.17", "4525.80", "4538.05", "4621.33", "4527.55", "4540.05", "+58"),
     ("2", "D1 MID",    "D1",  "PEND", "4617.42", "4524.90", "4541.10", "4618.66", "4526.21", "4543.00", "+41"),
     ("3", "D1 FAST",   "D1",  "SELL", "4612.60", "4621.44", "4598.30", "4613.72", "4622.10", "4599.85", "+33"),
     ("4", "H4 BREAK",  "H4",  "TRAIL","4619.05", "4528.11", "4540.90", "4620.44", "4529.02", "4542.15", "+27"),
     ("5", "H1 WIDE",   "H1",  "WAIT", "—", "—", "—", "—", "—", "—", "—"),
     ("6", "H1 MID",    "H1",  "BE",   "4616.88", "4524.00", "4539.40", "4618.12", "4525.30", "4540.75", "+19"),
     ("7", "H1 TIGHT",  "H1",  "OFF",  "—", "—", "—", "—", "—", "—", "—"),
     ("8", "H1 SCALP",  "H1",  "PEND", "4611.20", "4620.05", "4597.40", "4612.88", "4621.70", "4598.60", "+12"),
     ("9", "M15 BASE",  "M15", "WAIT", "—", "—", "—", "—", "—", "—", "—")]

tw = (mx1 - mx0 - 24 - 2 * 10) // 3
th = (my1 - my0 - 40 - 2 * 10) // 3
CHIP = {"BUY": (GREEN, (8, 26, 16)), "SELL": (RED, (28, 10, 12)), "PEND": (GOLD, (28, 22, 6)),
        "TRAIL": (CYAN, (6, 28, 28)), "WAIT": (MUT, (16, 20, 28)), "BE": (CYAN, (6, 26, 30)),
        "OFF": (MUT, (14, 16, 22))}
for i, (num, name, tf, st, o1, s1, p1, o2, s2, p2, lock) in enumerate(T):
    bx = mx0 + 12 + (i % 3) * (tw + 10)
    by = my0 + 34 + (i // 3) * (th + 10)
    card((bx, by, bx + tw, by + th), 6, TILE, (9, 18, 32), EDGE_S)
    # row 1: badge + name + timeframe chip
    U.rrect(img, (bx + 8, by + 7, bx + 24, by + 23), 4, (18, 30, 48), (12, 22, 36), EDGE, 1, gloss=False)
    t(bx + 16, by + 15, num, f(8), MUT, "mm")
    t(bx + 30, by + 9, name, f(8), TXT)
    U.rrect(img, (bx + tw - 32, by + 7, bx + tw - 8, by + 22), 3, (16, 24, 38), (11, 18, 30), EDGE_S, 1, gloss=False)
    t(bx + tw - 20, by + 14, tf, f(6), MUT, "mm")
    # row 2: state chip + pair tag
    fg, bgc = CHIP[st]
    U.rrect(img, (bx + 8, by + 27, bx + 52, by + 41), 3, bgc, tuple(int(c * 0.85) for c in bgc), fg, 1, gloss=False)
    t(bx + 30, by + 34, st, f(7), fg, "mm")
    t(bx + 60, by + 30, "BUY+SELL", f(6, False), MUT)
    if lock != "—":
        t(bx + tw - 8, by + 30, "LOCK " + lock, f(6), CYAN, "ra")
    # rows 3-4: the two live orders
    for j, (o, sl, tp) in enumerate(((o1, s1, p1), (o2, s2, p2))):
        yy = by + 45 + j * 13
        t(bx + 8, yy, "#" + str(j + 1), f(6, False), MUT)
        t(bx + 24, yy, o, f(7), TXT)
        t(bx + 82, yy, "SL " + sl, f(6, False), RED if sl != "—" else MUT)
        t(bx + tw - 8, yy, "TP " + tp, f(6, False), GREEN if tp != "—" else MUT, "ra")
    # row 5: trailing state
    ty = by + th - 16
    d.line([(bx + 8, ty - 4), (bx + tw - 8, ty - 4)], fill=EDGE_S, width=1)
    if lock != "—":
        t(bx + 8, ty + 1, "TSL", f(6), CYAN)
        t(bx + 30, ty + 1, "trail active", f(6, False), MUT)
        t(bx + 108, ty + 1, "LOCK +" + lock.strip("+") + " pts", f(6), CYAN)
    else:
        t(bx + 8, ty + 1, "no position open", f(6, False), MUT)

# ------------------------------------------- NEON GLOW ON THE CARD EDGES ONLY
edge = Image.new("RGB", (W, H), (0, 0, 0))
ed = ImageDraw.Draw(edge)


def oline(box, col, r=8):
    ed.rounded_rectangle(box, r, outline=col, width=1)


oline(LEFT, (168, 132, 47), 10)      # gold panel edge
oline(PA,   (124, 82, 214), 10)      # violet analyser edge
oline(EQ,   (34, 150, 138), 10)      # cyan equity edge
oline(MX,   (124, 82, 214), 10)      # violet matrix edge
for i in range(len(T)):
    bx = mx0 + 12 + (i % 3) * (tw + 10)
    by = my0 + 34 + (i // 3) * (th + 10)
    oline((bx, by, bx + tw, by + th), (46, 132, 178), 6)
    oline((mx0 + 10, my0 + 34, mx1 - 10, my1 - 10), (18, 40, 62), 8)

glow = edge.filter(ImageFilter.GaussianBlur(1.4))
glow = ImageChops.add(glow, edge.filter(ImageFilter.GaussianBlur(3.2)))
out = ImageChops.add(img, glow, scale=2.2)
out.save("Z9_V6_MOCK_1362x653.png")