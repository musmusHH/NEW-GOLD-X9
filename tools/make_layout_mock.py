#!/usr/bin/env python3
"""
Layout mockup for BUILD 5.25 (approval picture, not an asset).

Shows:
  * fixed anchors:  HUD left / PA right column / EQ bottom strip
  * PA extended to the bottom with 10 trading days
  * EQ moved to the bottom, starting right of the HUD
  * strategy tiles with FULL names + TRAIL amount in $
  * clock card with date + time
  * countdown card attached to the live price line
Also renders the same layout at a small chart (tester window open) to prove
that the panels keep their place.
"""
import os, sys, random
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_ui_assets as M   # reuse palette + helpers

OUT = os.path.join(M.ROOT, "build")
os.makedirs(OUT, exist_ok=True)

CHART_BG = M.CHART_BG
TXT, MUTED = M.TXT, M.MUTED
GREEN, RED, BLUE, AMBER, VIOLET, CYAN, GOLD = M.GREEN, M.RED, M.BLUE, M.AMBER, M.VIOLET, M.CYAN, M.GOLD
CARD, CARD_HI, BORDER = M.CARD, M.CARD_HI, M.BORDER
F, dtext = M.F, M.dtext
SANS, SANS_B, MONO, MONO_B = M.SANS, M.SANS_B, M.MONO, M.MONO_B


# ------------------------------------------------------------------ chart
def draw_chart(bg, x0, y0, x1, y1, seed=11):
    d = ImageDraw.Draw(bg)
    random.seed(seed)
    n = max(20, (x1 - x0) // 12)
    price = (y0 + y1) / 2 + 60
    step = (x1 - x0) / n
    last = None
    for i in range(n):
        o = price
        c = o + random.uniform(-26, 27)
        hi = max(o, c) + random.uniform(4, 15)
        lo = min(o, c) - random.uniform(4, 15)
        px = x0 + i * step + step / 2
        col = (8, 153, 129) if c > o else (242, 54, 69)
        d.line([(px, y1 - hi), (px, y1 - lo)], fill=col, width=1)
        d.rectangle([px - 3, y1 - max(o, c), px + 3, y1 - min(o, c)], fill=col)
        price = max(y0 + 30, min(y1 - 30, c))
        last = (int(px), int(y1 - price))
    return last


# ------------------------------------------------------------------ HUD
def draw_hud(bg, x, y, cells):
    hud = Image.open(os.path.join(M.OUT, "hud.png")).convert("RGB")
    bg.paste(hud, (x, y))
    d = ImageDraw.Draw(bg, "RGBA")
    monoB = F(MONO_B, 13); mono = F(MONO, 10); small = F(MONO, 9)

    # clock card: date + time inside the cyan container (232..366)
    d.text((272, 9),  "2026.11.29", font=F(MONO, 7), fill=(150, 214, 240))
    d.text((272, 18), "14:32:08", font=F(MONO_B, 10), fill=(125, 231, 255))

    d.text((176, 11), "LIVE", font=F(SANS_B, 10), fill=GREEN)

    # KPI values
    for (vx, vy), v in (((x + 19, y + 53), "$2,148.83"), ((x + 214, y + 53), "$2,152.40"),
                        ((x + 19, y + 107), "+$3.57"), ((x + 214, y + 107), "+$29.96")):
        d.text((vx, vy), v, font=monoB, fill=TXT)
    d.text((x + 19, y + 70), "MGN $0.00 | FREE $2,152.40", font=small, fill=MUTED)
    d.text((x + 214, y + 70), "HWM PEAK $2,151.02", font=small, fill=MUTED)
    d.text((x + 19, y + 124), "+0.17% | 2/3 POS", font=small, fill=MUTED)
    d.text((x + 214, y + 124), "14W / 5L (74%)", font=small, fill=MUTED)
    d.text((x + 30, y + 148), "SPREAD 22/30", font=small, fill=MUTED)
    d.text((x + 134, y + 148), "|  OCO:ON  |  CD:5m  |  EXP:4h", font=small, fill=MUTED)

    # 3D progress bars
    for i, (lab, rem, fcol, frac) in enumerate((
            ("DAILY DD   1.24% / 10.00%", "$188.40", "green", 0.124),
            ("HWM DD     3.10% / 50.00%", "$1,940.20", "blue", 0.062))):
        yy = y + 200 + i * 27
        d.text((x + 18, yy), lab, font=mono, fill=TXT)
        tw = d.textlength("REM " + rem, font=mono)
        d.text((x + 364 - tw, yy), "REM " + rem, font=mono, fill=GREEN if i == 0 else BLUE)
        bg.paste(Image.open(os.path.join(M.OUT, "bar_track.png")), (x + 18, yy + 14))
        fw = int(362 * frac)
        fi = Image.open(os.path.join(M.OUT, f"bar_fill_{fcol}.png")).crop((0, 0, max(3, fw + 2), 5))
        bg.paste(fi, (x + 20, yy + 16))

    # 9 strategy tiles: FULL name + trail $
    for i, (state, pl, trail) in enumerate(cells):
        cx = x + 18 + (i % 3) * 124
        cy = y + 282 + (i // 3) * 56
        bg.paste(Image.open(os.path.join(M.OUT, f"cell_{state}.png")), (cx, cy))
        d.text((cx + 8, cy + 5), f"STRATEGY {i+1}", font=F(SANS_B, 8), fill=TXT)
        tfw = d.textlength("M15", font=F(MONO, 7))
        d.text((cx + 110 - tfw, cy + 6), "M15", font=F(MONO, 7), fill=MUTED)
        col = {"buy": GREEN, "sell": RED, "be": CYAN, "trail": (163, 230, 53),
               "pend": AMBER, "wait": MUTED, "off": (100, 108, 124), "salv": AMBER}[state]
        label = {"buy": "BUY", "sell": "SELL", "be": "BE", "trail": "TRAIL",
                 "pend": "PENDING", "wait": "WAIT", "off": "OFF", "salv": "SALVAGE"}[state]
        d.text((cx + 8, cy + 19), label, font=F(SANS_B, 9), fill=col)
        if trail:
            d.text((cx + 62, cy + 20), trail, font=F(MONO_B, 8), fill=(163, 230, 53))
        else:
            d.text((cx + 62, cy + 20), pl, font=F(MONO, 8), fill=MUTED)

    # action card + buttons
    row1 = [("PAUSE", "h"), ("LVLS ON", "n"), ("CLS BUY", "n"), ("CLS SELL", "p")]
    row2 = [("DEL PEND", "n"), ("CLOSE ALL", "h"), ("BE ALL", "n"), ("TRAIL", "n")]
    for r, row in enumerate((row1, row2)):
        for i, (cap, st) in enumerate(row):
            bg.paste(Image.open(os.path.join(M.OUT, f"btn_{M.slug(cap)}_{st}.png")),
                     (x + 18 + i * 92, y + 486 + r * 27))
    bg.paste(Image.open(os.path.join(M.OUT, "btn_reset_halt_resume_n.png")), (x + 18, y + 540))
    bg.paste(Image.open(os.path.join(M.OUT, "btn_save_html_n.png")), (x + 202, y + 540))
    bg.paste(Image.open(os.path.join(M.OUT, "btn_refresh_n.png")), (x + 294, y + 540))
    bg.paste(Image.open(os.path.join(M.OUT, "btn_minus_n.png")), (x + 372, y + 8))
    d.text((x + 18, y + 569), "MAGIC: 909090  |  LOT 0.01  |  HIGH profile", font=small, fill=MUTED)
    tw = d.textlength("RISK GUARD ARMED", font=F(MONO_B, 9))
    d.text((x + 364 - tw, y + 569), "RISK GUARD ARMED", font=F(MONO_B, 9), fill=GREEN)


# ------------------------------------------------------------------ PA (tall)
PA_W = 566
def draw_pa(bg, x, y, rows=10, h=None):
    h = h or (272 + rows * 24)
    c = M.panel_shell(PA_W, h, accent=VIOLET)
    d = ImageDraw.Draw(c, "RGBA")
    band = Image.new("RGB", (PA_W - 6, 40), (18, 22, 44))
    c.paste(band, (3, 3), M.mask_rr((PA_W - 6, 40), 16))
    d.line([(3, 43), (PA_W - 3, 43)], fill=(48, 36, 82, 255))
    M.icon(c, (12, 8), 15, (167, 139, 250), "donut")
    dtext(d, (33, 9), "PROFIT ANALYSER", F(SANS_B, 13), M.WHITE, tracking=1.2)
    dtext(d, (33, 26), f"LAST {rows} TRADING DAYS  |  NEWEST FIRST", F(SANS, 8), MUTED, tracking=0.6)

    # column header
    M.rrect(c, (10, 38, PA_W - 10, 56), 8, (28, 33, 58), (22, 27, 48), border=(58, 46, 96))
    cols = [("DATE", 18, "l"), ("LOT", 136, "r"), ("TRADES", 194, "r"), ("$/TRADE", 266, "r"),
            ("PROFIT", 366, "r"), ("GAIN", 462, "r"), ("W/R", 552, "r")]
    for label, cx, al in cols:
        f = F(SANS_B, 8); tw = M.text_w(label, f, 0.7)
        dtext(d, (10 + cx - tw if al == "r" else 10 + cx, 42), label, f, (167, 139, 250), tracking=0.7)

    for i in range(rows):
        ry = 60 + i * 24
        M.rrect(c, (10, ry, PA_W - 10, ry + 22), 7, CARD_HI if i % 2 == 0 else (21, 27, 43),
                CARD if i % 2 == 0 else (18, 23, 38), border=(36, 42, 66), gloss=False)

    sum_y = 60 + rows * 24 + 6
    M.rrect(c, (10, sum_y, PA_W - 10, sum_y + 40), 10, (26, 24, 56), (19, 18, 42), border=(76, 58, 130))
    q = (PA_W - 20) // 5
    for i in range(1, 5):
        d.line([(10 + i * q, sum_y + 6), (10 + i * q, sum_y + 34)], fill=(66, 54, 110, 255))
    an_y = sum_y + 46
    M.rrect(c, (10, an_y, PA_W - 10, an_y + 108), 10, CARD_HI, CARD, border=BORDER)
    d.rectangle([10, an_y, PA_W - 10, an_y + 2], fill=VIOLET)
    M.icon(c, (18, an_y + 4), 12, (167, 139, 250), "bars")
    dtext(d, (34, an_y + 6), "PERIOD ANALYTICS  (CLOSED EA TRADES)", F(SANS_B, 8), VIOLET, tracking=0.8)
    for label, frac in (("NET", 0.36), ("TRADES", 0.48), ("W/L", 0.60), ("PF", 0.70),
                        ("LONG/SHORT", 0.82), ("MAX DD", 1.0)):
        xx = 10 + ((PA_W - 20) - 8 if frac == 1.0 else int((PA_W - 20) * frac))
        f = F(SANS_B, 8)
        dtext(d, (xx - M.text_w(label, f), an_y + 20), label, f, MUTED, tracking=0.6)
    for i in range(4):
        yy = an_y + 34 + i * 17
        M.rrect(c, (14, yy, PA_W - 14, yy + 16), 6, (20, 26, 42), (18, 24, 39), gloss=False)

    bg.paste(c, (x, y))
    d = ImageDraw.Draw(bg, "RGBA")

    # values
    tw = d.textlength("ALL TIME +$1,948.83 (+974.42%)", font=F(MONO_B, 10))
    d.text((x + PA_W - 42 - tw, 12), "ALL TIME +$1,948.83 (+974.42%)", font=F(MONO_B, 10), fill=GREEN)
    mono = F(MONO, 10); monoB = F(MONO_B, 10)
    data = [("2026.11.27", "0.31", "14", "+$2.14", "+$29.96", "+1.42%", "79%"),
            ("2026.11.26", "0.29", "11", "-$1.62", "-$17.85", "-0.85%", "55%"),
            ("2026.11.25", "0.27", "16", "+$3.90", "+$62.40", "+3.02%", "81%"),
            ("2026.11.24", "0.25", "9", "+$0.61", "+$5.49", "+0.27%", "67%"),
            ("2026.11.21", "0.24", "12", "-$2.63", "-$31.56", "-1.52%", "50%"),
            ("2026.11.20", "0.24", "8", "+$1.05", "+$8.40", "+0.39%", "62%"),
            ("2026.11.19", "0.23", "15", "+$2.44", "+$36.60", "+1.74%", "73%"),
            ("2026.11.18", "0.23", "10", "-$0.90", "-$9.00", "-0.42%", "60%"),
            ("2026.11.17", "0.22", "13", "+$1.83", "+$23.79", "+1.13%", "69%"),
            ("2026.11.14", "0.22", "7", "+$0.42", "+$2.94", "+0.14%", "57%")]
    if rows > len(data):                         # keep filling the taller panel
        random.seed(21)
        y0, m0, d0 = 2026, 11, 13
        import datetime
        day = datetime.date(y0, m0, d0)
        lot = 0.22
        while len(data) < rows:
            day -= datetime.timedelta(days=1)
            if day.weekday() >= 5:
                continue
            tr = random.randint(5, 17)
            per = round(random.uniform(-2.6, 3.9), 2)
            net = round(per * tr, 2)
            gain = round(net / 2100.0 * 100.0, 2)
            lot = max(0.10, round(lot - 0.005, 3))
            sign = "+" if net >= 0 else "-"
            data.append((day.strftime("%Y.%m.%d"), f"{lot:.2f}", str(tr),
                         f"{sign}${abs(per):.2f}", f"{sign}${abs(net):.2f}",
                         f"{sign}{abs(gain):.2f}%", f"{random.randint(44, 84)}%"))
    for i, r in enumerate(data[:rows]):
        yy = y + 63 + i * 24
        d.text((x + 28, yy), r[0], font=mono, fill=TXT)
        for cx, v, col in ((136, r[1], TXT), (194, r[2], TXT),
                           (266, r[3], GREEN if r[3][0] == "+" else RED),
                           (366, r[4], GREEN if r[4][0] == "+" else RED),
                           (462, r[5], GREEN if r[5][0] == "+" else RED),
                           (552, r[6], GREEN)):
            d.text((x + cx - d.textlength(v, font=mono), yy), v, font=mono, fill=col)
    dh = str(rows)
    strip = [(dh + "D NET", "+$48.20", GREEN), (dh + "D TRADES", "62", TXT),
             (dh + "D $/TRADE", "+$0.78", GREEN), (dh + "D W/R", "71% 44W", GREEN),
             (dh + "D LOT", "1.36", TXT)]
    for i, (lab, val, col) in enumerate(strip):
        xx = x + 20 + i * q
        d.text((xx, sum_y + y + 5), lab, font=F(SANS_B, 8), fill=MUTED)
        d.text((xx, sum_y + y + 17), val, font=F(MONO_B, 11), fill=col)
    periods = [("TODAY", "+$29.96", "14", "11/3", "1.85", "8/6", "-$12.40"),
               ("THIS WEEK", "+$62.10", "38", "28/10", "1.52", "21/17", "-$41.20"),
               ("THIS MONTH", "+$118.44", "96", "71/25", "1.38", "54/42", "-$88.65"),
               ("TOTAL", "+$1,948.83", "1875", "1431/444", "1.31", "1043/832", "-$202.93")]
    for i, p in enumerate(periods):
        yy = an_y + y + 36 + i * 17
        d.text((x + 20, yy), p[0], font=F(SANS_B, 9), fill=TXT if i < 3 else M.WHITE)
        for cx, v, col in zip((196, 262, 327, 382, 447, 538), p[1:],
                              (GREEN, TXT, GREEN, GREEN, TXT, RED)):
            d.text((x + cx - d.textlength(v, font=F(MONO, 9)), yy), v, font=F(MONO, 9), fill=col)
    d.text((x + 20, an_y + y + 112), f"SHOWING {rows} OF 68 TRADING DAYS  |  CLOSED EA TRADES",
           font=F(SANS_B, 8), fill=(146, 160, 182))


# ------------------------------------------------------------------ EQ (bottom strip)
def draw_eq(bg, x, y, w, h=250):
    c = M.panel_shell(w, h, accent=GREEN)
    d = ImageDraw.Draw(c, "RGBA")
    band = Image.new("RGB", (w - 6, 42), (14, 28, 30))
    c.paste(band, (3, 3), M.mask_rr((w - 6, 42), 16))
    d.line([(3, 44), (w - 3, 44)], fill=(30, 74, 62, 255))
    M.icon(c, (11, 11), 14, (52, 211, 153), "curve")
    dtext(d, (30, 12), "EQUITY CURVE", F(SANS_B, 12), M.WHITE, tracking=1.1)
    dtext(d, (146, 17), "CLOSED TRADES", F(SANS, 8), (120, 200, 170), tracking=0.7)
    for i, lab in enumerate(("ALL", "TODAY", "HWM")):
        pass
    M.rrect(c, (10, 30, w - 10, 204), 10, (20, 24, 36), (16, 20, 30), border=(28, 58, 50), gloss=False)
    M.rrect(c, (10, 210, w - 10, 240), 10, (18, 28, 44), (14, 22, 36), border=M.BORDER)
    bg.paste(c, (x, y))

    # curve
    cx, cy, cw, ch = x + 12, y + 34, w - 24, 168
    dd = ImageDraw.Draw(bg, "RGBA")
    bg.paste(Image.new("RGB", (cw, ch), (20, 24, 36)), (cx, cy))
    dd.rectangle([cx, cy, cx + cw - 1, cy + ch - 1], outline=(54, 60, 78))
    for g in range(5):
        yy = cy + 24 + int(g * (ch - 44) / 4)
        for xx in range(cx + 8, cx + cw - 58, 6):
            dd.line([(xx, yy), (xx + 3, yy)], fill=(35, 41, 58))
    random.seed(3); pts = []; v = 0.42
    for i in range(120):
        v += random.uniform(-0.022, 0.030); v = min(0.92, max(0.12, v))
        pts.append((cx + 8 + int(i * (cw - 66) / 119), cy + ch - 20 - int(v * (ch - 44))))
    dd.line(pts, fill=(38, 166, 154), width=2, joint="curve")
    dd.text((cx + 22, cy + 4), "CLOSED EQ", font=F(MONO_B, 9), fill=(163, 230, 53))
    dd.text((cx + 110, cy + 4), "HWM", font=F(MONO, 9), fill=(247, 166, 0))
    tw = dd.textlength("+974.42% | PF 1.31", font=F(MONO_B, 9))
    dd.text((cx + cw - 8 - tw, cy + 4), "+974.42% | PF 1.31", font=F(MONO_B, 9), fill=GREEN)
    cols = [("NET GAIN", "+$1,948.83", GREEN), ("ROI", "+974.42%", GREEN),
            ("MAX DD", "22.03%", RED), ("WIN RATE", "76.3%", CYAN)]
    colw = (w - 24) // 4
    for i, (lab, val, col) in enumerate(cols):
        xx = x + 20 + i * colw
        dd.text((xx, y + 213), lab, font=F(SANS_B, 7), fill=MUTED)
        dd.text((xx, y + 224), val, font=F(MONO_B, 9), fill=col)
        if i:
            dd.line([(x + 12 + i * colw, y + 215), (x + 12 + i * colw, y + 235)], fill=BORDER)
    for i, (lab, off, wd) in enumerate((("ALL", -178, 42), ("TODAY", -132, 44), ("HWM", -84, 48))):
        bg.paste(Image.open(os.path.join(M.OUT, f"pill_{M.slug(lab)}_n.png")), (x + w - 10 + off + 10 - 168 + 168, y + 8))
    bg.paste(Image.open(os.path.join(M.OUT, "btn_minus_n.png")), (x + w - 30, y + 8))


# ------------------------------------------------------------------ countdown
def draw_countdown(bg, price_xy, price_y, x_right, eq_box=None):
    d = ImageDraw.Draw(bg, "RGBA")
    # current price line
    d.line([(x_right[0], price_y), (x_right[1], price_y)], fill=(56, 189, 248, 150), width=1)
    bw, bh = 96, 32
    bx = max(price_xy[0] + 10, x_right[0] + 8)
    bx = min(bx, x_right[1] - bw - 6)
    by = max(30, min(price_y - bh // 2, bg.height - bh - 40))
    if eq_box and bx < eq_box[2] + 8 and by + bh > eq_box[1] - 8:
        by = max(30, eq_box[1] - bh - 8)          # never sit on top of the EQ panel
    M.rrect(bg, (bx, by, bx + bw, by + bh), 9, (14, 34, 50), (8, 20, 30), border=(56, 189, 248), bw=2)
    d.rectangle([bx, by, bx + bw, by + 2], fill=(56, 189, 248))
    d.text((bx + 7, by + 4), "M15", font=F(MONO_B, 8), fill=(150, 214, 240))
    d.text((bx + 7, by + 15), "07:42", font=F(MONO_B, 12), fill=(125, 231, 255))
    # progress
    d.rectangle([bx + 3, by + bh - 5, bx + bw - 3, by + bh - 3], fill=(20, 40, 56))
    d.rectangle([bx + 3, by + bh - 5, bx + 3 + int((bw - 6) * 0.48), by + bh - 3], fill=(56, 189, 248))
    # connector
    d.line([(price_xy[0], price_y), (bx, price_y)], fill=(56, 189, 248, 200), width=1)


# ------------------------------------------------------------------ compose
def compose(W, H, path, label, small=False):
    bg = Image.new("RGB", (W, H), CHART_BG)
    hud_w, hud_h = 402, 600          # MAIN PANEL - fixed size, never touched
    eq_w, eq_h = 486, 250            # EQUITY PANEL - fixed size, never touched
    pa_w = PA_W
    left = hud_w + 12
    pa_x = W - pa_w

    # EQ: bottom-left, right after the main panel, original 486x250 size
    eq_x, eq_y = left, H - eq_h
    # PA: right column. Full height whenever it clears the EQ panel,
    # otherwise it stops 10px above the EQ panel -> no overlap, ever.
    pa_h = H - 10 if (pa_x - (eq_x + eq_w)) >= 12 else eq_y - 10
    rows = max(3, min(22, int((pa_h - 272) // 24)))
    pa_h = 272 + rows * 24

    last = draw_chart(bg, left, 0, pa_x - 10, H, seed=5 if small else 11)
    price_y = int(last[1]) if last else H // 2
    last = (int(last[0]), price_y) if last else (left + 40, price_y)

    cells = [("buy", "+$1.24", None), ("wait", "", None), ("sell", "-$0.00", None),
             ("pend", "", None), ("be", "+$0.86", "TRL $0.86"), ("wait", "", None),
             ("trail", "+$1.42", "TRL $1.42"), ("buy", "+$0.64", None), ("off", "", None)]

    draw_hud(bg, 0, 0, cells)
    draw_eq(bg, eq_x, eq_y, eq_w, eq_h)
    draw_pa(bg, pa_x, 0, rows=rows, h=pa_h)
    draw_countdown(bg, (last[0], 0), price_y, (left, pa_x - 10),
                   eq_box=(eq_x, eq_y, eq_x + eq_w, H))

    d = ImageDraw.Draw(bg, "RGBA")
    d.rectangle([0, H - 1, W, H - 1], fill=(40, 46, 60))
    bg.save(os.path.join(OUT, path))
    print("saved", path, f"{W}x{H}", "-", label, f"| PA {pa_w}x{pa_h} rows={rows}")


if __name__ == "__main__":
    compose(1600, 900, "layout_v525_full.png", "normal chart")
    compose(1360, 820, "layout_v525_small.png", "tester open / chart narrowed")
