#!/usr/bin/env python3
"""
BUILD 5.25 - real-asset layout check.

Composes the *actual* skin bitmaps exactly the way the EA stacks them
(LayoutRecalc + RenderDashboard / RenderProfitAnalyserPanel / RenderEquityCurvePanel)
so the geometry can be verified without MetaTrader.
"""
import os
import sys
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_ui_assets as M

OUT = M.OUT
ROOT = M.ROOT
BUILD = os.path.join(ROOT, "build")

W, H = 1600, 900
PA_W = 566
EQ_W, EQ_H = 486, 250
HUD_TOP_H, HUD_CAP_H = 586, 18
HUD_TOP_H_BIG, HUD_BIG_MIN_H = 646, 770
PA_HEAD_H, PA_FOOT_H, PA_BODY_TILE = 60, 190, 96


def img(name):
    return Image.open(os.path.join(OUT, name)).convert("RGB")


def stack(canvas, x, y, top, body, cap, total_h, tile=96):
    canvas.paste(img(top), (x, y))
    by = y + img(top).height
    cap_y = y + total_h - img(cap).height
    while by < cap_y - 6:
        th = min(tile, cap_y - by)
        tile_img = img(body)
        canvas.paste(tile_img.crop((0, 0, tile_img.width, th)), (x, by))
        by += th
    canvas.paste(img(cap), (x, cap_y))


def layout(w, h, price="3421.55", reserve=False, cw_plot=None):
    """Mirror of LayoutRecalc() in the EA."""
    bot = h - 2
    left = 402 + 4
    eq_x, eq_y = left, bot - EQ_H
    eq_right = eq_x + EQ_W
    # BUILD 5.31: the price scale stays visible, panels stop before it
    scale_w = max(46, min(96, len(price) * 7 + 22))
    # BUILD 5.40: the panels are drawn under the price scale, up to the chart border
    cw = cw_plot if cw_plot else (w - 51)
    pw = PA_W
    px = cw - pw
    pa_h = bot
    narrow = cw - 8 - eq_right - 12
    eq_w = EQ_W
    if narrow < 350 and (cw - 8 - eq_x - 12 - 415) >= 400:   # BUILD 5.43 narrow equity skin
        eq_w = 415
        eq_right = eq_x + eq_w
        narrow = cw - 8 - eq_right - 12
    if narrow >= PA_W:                     # tier A: full 566 column
        pw = PA_W
        px = cw - 8 - pw
    elif narrow >= 290:                    # tier B: narrow column, same bottom line
        pw = narrow
        px = cw - 8 - pw
    else:                                  # tier C: stack above the EQ card, full width
        px = eq_x
        pw = max(300, min(900, cw - 8 - px))
        pa_h = eq_y - 10
    if pw < 280:                           # BUILD 5.33: the analyser never vanishes
        px = eq_x
        pw = max(300, min(900, cw - 8 - px))
        pa_h = eq_y - 10
    rows_area = pa_h - PA_HEAD_H - PA_FOOT_H
    rows = min(30, max(3, rows_area // 24))
    pitch = rows_area / float(rows)
    return bot, left, eq_x, eq_y, px, pw, pa_h, rows, pitch, pa_h - PA_FOOT_H, eq_w


def main(w=1600, h=900, name="v526_1600x900.png", cw_used=None):
    global W, H
    W, H = w, h
    bot, left, eq_x, eq_y, pa_x, pa_w, pa_h, rows, pitch, foot_y, eq_w = layout(W, H, cw_plot=cw_used)
    hud_h = bot
    skin_pa = (pa_w == PA_W)

    big   = (hud_h >= HUD_BIG_MIN_H)          # 70 px tiles only on a tall panel
    cell_h = 80 if big else 60

    canvas = Image.new("RGB", (W, H), M.CHART_BG)
    d = ImageDraw.Draw(canvas, "RGBA")

    # ---- main panel
    stack(canvas, 0, 0, "hud_top_big.png" if big else "hud_top.png", "hud_body.png", "hud_cap.png", hud_h)
    # ---- equity panel (untouched 486x250)
    canvas.paste(img("eq_n.png" if eq_w == 415 else "eq.png"), (eq_x, eq_y))
    # ---- profit analyser (slices when full width, vector card when narrowed)
    if skin_pa:
        canvas.paste(img("pa_head.png"), (pa_x, 0))
        by = PA_HEAD_H
        body = img("pa_body.png")
        while by < foot_y - 6:
            th = min(PA_BODY_TILE, foot_y - by)
            canvas.paste(body.crop((0, 0, body.width, th)), (pa_x, by))
            by += th
        canvas.paste(img("pa_foot.png"), (pa_x, foot_y))
    else:
        canvas.paste(M.panel_shell(pa_w, pa_h, accent=M.VIOLET), (pa_x, 0))
        dd = ImageDraw.Draw(canvas, "RGBA")
        dd.rectangle([pa_x + 3, 3, pa_x + pa_w - 3, 44], fill=(18, 22, 44))
        canvas.paste(img("pa_tab.png"), (pa_x + 10, 4))
        dd.text((pa_x + 24, 8), "PROFIT ANALYSER", font=M.F(M.SANS_B, 11), fill=M.WHITE)
        dd.rectangle([pa_x + 10, 38, pa_x + pa_w - 10, 56], fill=(28, 33, 58), outline=(58, 46, 96))
        dd.rectangle([pa_x + 10, foot_y + 6, pa_x + pa_w - 10, foot_y + 46], fill=(26, 24, 56), outline=(76, 58, 130))
        dd.rectangle([pa_x + 10, foot_y + 52, pa_x + pa_w - 10, foot_y + 160], fill=M.CARD_HI, outline=M.BORDER)
        dd.rectangle([pa_x + 10, foot_y + 52, pa_x + pa_w - 10, foot_y + 54], fill=M.VIOLET)

    cw2 = pa_w - 20
    pa_narrow = pa_w < 350
    if pa_narrow:
        colfrac = (0.44000, 0.73000, 0.99000)
    else:
        colfrac = (0.23077, 0.33700, 0.46886, 0.65201, 0.82784, 0.99267)
    cols = [pa_x + 10 + int(round(cw2 * f)) for f in colfrac]
    dd = ImageDraw.Draw(canvas, "RGBA")
    for r in range(rows):
        ry = PA_HEAD_H + int(round(r * pitch))
        if skin_pa:
            canvas.paste(img("pa_row_today.png" if r == 0 else "pa_row.png"), (pa_x + 10, ry))
        else:
            dd.rectangle([pa_x + 10, ry, pa_x + pa_w - 10, ry + 22],
                         fill=(30, 30, 62) if r == 0 else ((23, 30, 48) if r % 2 == 0 else (20, 26, 41)),
                         outline=(120, 96, 210) if r == 0 else (36, 44, 64))
        if r == 0:
            dd.rectangle([pa_x + 10, ry, pa_x + 12, ry + 22], fill=M.VIOLET)

    # ---- text the EA prints on top (approximation of the MQL4 fonts)
    f_s = M.F(M.SANS_B, 8)
    f_m = M.F(M.MONO, 9)
    f_mb = M.F(M.MONO_B, 9)

    d.text((272, 7), "2026.11.29", font=M.F(M.MONO_B, 8), fill=(255, 255, 255))
    d.text((272, 17), "14:32:08", font=M.F(M.MONO_B, 10), fill=(233, 196, 106))

    # account & session block
    y0 = 650 if big else 590
    ext = [("SERVER", "GoldX9-Live 01"), ("ACCOUNT", "9182736  |  1:500"),
           ("SESSION", "LONDON  07:00-12:00"), ("BROKER TIME", "2026.11.29  14:32:08"),
           ("SPREAD", "22 / 30 pts"), ("DAILY DD", "1.24% / 10.00%"),
           ("HWM DD", "3.10% / 50.00%"), ("WIN RATE", "76.3%  (1431/444)"),
           ("PROFIT FACTOR", "1.31"), ("RISK MODE", "GUARDED  |  LOT 0.01 FIXED"),
           ("STATE", "RUNNING  |  2 POS")]
    ext_bottom = hud_h - HUD_CAP_H - 8
    ext_top = y0 + 0
    ext_avail = ext_bottom - ext_top
    if ext_avail >= 34:
        d.line([(12, y0), (390, y0)], fill=(28, 44, 68))
        title_h = 22 if ext_avail >= 92 else 0
        area = ext_avail - title_h
        n = max(1, min(11, area // 24))
        pitch_e = max(20, min(40, area // n))
        order = list(range(11)) if n >= 11 else [5, 6, 10, 7, 8, 0, 1, 2, 3, 9, 4]
        if title_h:
            d.text((18, ext_top + 8), "ACCOUNT & SESSION", font=M.F(M.SANS_B, 8), fill=M.CYAN)
        ry = ext_top + title_h + 4
        for i in range(n):
            lab, val = ext[order[i]]
            d.text((18, ry), lab, font=M.F(M.SANS_B, 7), fill=M.MUTED)
            vw = d.textlength(val, font=M.F(M.MONO_B, 8))
            d.text((384 - vw, ry), val, font=M.F(M.MONO_B, 8), fill=M.TXT)
            d.line([(18, ry + 17), (384, ry + 17)], fill=(24, 34, 52))
            ry += pitch_e
    d.text((20, hud_h - 22), "Z9 DZ-Trader PRO  |  BUILD 5.53", font=M.F(M.MONO, 7), fill=(96, 110, 132))

    # PA subtitle + totals + footnote
    if not pa_narrow:
        d.text((pa_x + 33, 24), "LAST %d TRADING DAYS  |  NEWEST FIRST" % rows, font=M.F(M.SANS, 8), fill=M.MUTED)
    _tot = "+$1,948.83" if pa_narrow else "ALL TIME +$1,948.83 (+974.42%)"
    tw = d.textlength(_tot, font=M.F(M.MONO_B, 8))
    d.text((pa_x + pa_w - (40 if pa_narrow else 42) - tw, 11), _tot, font=M.F(M.MONO_B, 8), fill=M.GREEN)
    sum_y = foot_y + 6
    sum_w = pa_w - 20
    q_w = sum_w // 5
    for i, lab in enumerate(("%dD NET" % rows, "%dD TRADES" % rows, "%dD $/TRADE" % rows,
                             "%dD W/R" % rows, "%dD LOT" % rows)):
        d.text((pa_x + 20 + i * q_w, sum_y + 5), lab, font=M.F(M.SANS_B, 7), fill=M.MUTED)
        d.text((pa_x + 20 + i * q_w, sum_y + 19), ("+$48.20", "62", "+$0.78", "71% 44W", "1.36")[i],
               font=M.F(M.MONO_B, 9), fill=M.GREEN if i in (0, 2, 3) else M.TXT)

    if not skin_pa:
        # vector header / column labels, exactly like the non-skin branch of the EA
        colnames = ("DATE", "TRADES", "PROFIT", "W/R") if pa_narrow else \
                   ("DATE", "LOT", "TRADES", "$/TRADE", "PROFIT", "GAIN", "W/R")
        d.text((pa_x + 18, 42), colnames[0], font=M.F(M.SANS_B, 7), fill=M.VIOLET)
        for nm, cxx in zip(colnames[1:], cols):
            d.text((cxx - d.textlength(nm, font=M.F(M.SANS_B, 7)), 42), nm, font=M.F(M.SANS_B, 7), fill=M.VIOLET)
        d.text((pa_x + 20, foot_y + 58), "PERIOD ANALYTICS  (CLOSED EA TRADES)", font=M.F(M.SANS_B, 7), fill=M.VIOLET)
        d.text((pa_x + 20, foot_y + 72), "PERIOD", font=M.F(M.SANS_B, 7), fill=M.MUTED)
        ls_nm = "L/S" if sum_w < 470 else "LONG/SHORT"
        for frac, nm in ((0.36, "NET"), (0.48, "TRADES"), (0.60, "W/L"), (0.70, "PF"), (0.82, ls_nm)):
            x = pa_x + 10 + int(sum_w * frac)
            d.text((x - d.textlength(nm, font=M.F(M.SANS_B, 7)), foot_y + 72), nm, font=M.F(M.SANS_B, 7), fill=M.MUTED)
        d.text((pa_x + 10 + sum_w - 8 - d.textlength("MAX DD", font=M.F(M.SANS_B, 7)), foot_y + 72),
               "MAX DD", font=M.F(M.SANS_B, 7), fill=M.MUTED)
        for i, (nm, net, tr, wl, pf, ls, dd2) in enumerate((
                ("TODAY", "+$33.55", "8", "6/2", "1.76", "8/0", "-$37.40"),
                ("THIS WEEK", "+$30.73", "31", "25/6", "1.27", "23/8", "-$63.29"),
                ("THIS MONTH", "+$55.95", "21", "17/4", "1.82", "13/8", "-$58.35"),
                ("TOTAL", "+$142.93", "50", "39/11", "2.12", "39/11", "-$63.29"))):
            yy = foot_y + 72 + 16 + i * 17
            d.text((pa_x + 20, yy), nm, font=M.F(M.MONO_B, 9), fill=M.TXT if nm != "TOTAL" else M.WHITE)
            netc = M.GREEN if net.startswith("+") else M.RED
            for frac, v2, col in ((0.36, net, netc), (0.48, tr, M.TXT),
                                  (0.60, wl, M.TXT), (0.70, pf, M.TXT), (0.82, ls, (240, 200, 200))):
                x = pa_x + 10 + int(sum_w * frac) - d.textlength(v2, font=M.F(M.MONO_B, 9))
                d.text((x, yy), v2, font=M.F(M.MONO_B, 9), fill=col)
            x = pa_x + 10 + sum_w - 8 - d.textlength(dd2, font=M.F(M.MONO_B, 9))
            d.text((x, yy), dd2, font=M.F(M.MONO_B, 9), fill=M.RED)
    if skin_pa:
        # the static table chrome lives in pa_foot.bmp, the EA still prints the values
        for i, (nm, net, tr, wl, pf, ls, dd2) in enumerate((
                ("TODAY", "+$33.55", "8", "6/2", "1.76", "8/0", "-$37.40"),
                ("THIS WEEK", "+$30.73", "31", "25/6", "1.27", "23/8", "-$63.29"),
                ("THIS MONTH", "+$55.95", "21", "17/4", "1.82", "13/8", "-$58.35"),
                ("TOTAL", "+$142.93", "50", "39/11", "2.12", "39/11", "-$63.29"))):
            yy = foot_y + 72 + 16 + i * 17
            d.text((pa_x + 20, yy), nm, font=M.F(M.MONO_B, 9), fill=M.TXT if nm != "TOTAL" else M.WHITE)
            netc = M.GREEN if net.startswith("+") else M.RED
            for frac, v2, col in ((0.36, net, netc), (0.48, tr, M.TXT),
                                  (0.60, wl, M.TXT), (0.70, pf, M.TXT), (0.82, ls, (240, 200, 200))):
                x = pa_x + 10 + int(sum_w * frac) - d.textlength(v2, font=M.F(M.MONO_B, 9))
                d.text((x, yy), v2, font=M.F(M.MONO_B, 9), fill=col)
            x = pa_x + 10 + sum_w - 8 - d.textlength(dd2, font=M.F(M.MONO_B, 9))
            d.text((x, yy), dd2, font=M.F(M.MONO_B, 9), fill=M.RED)
    # BUILD 5.51 (concept C): KPI card grid painted over the retired table
    kx0, ky0 = pa_x + 10, foot_y + 50
    kw2 = (sum_w - 8) // 2
    dd.rectangle([kx0 - 4, foot_y + 44, kx0 + sum_w + 4, ky0 + 110], fill=M.CARD)
    for k, (lab, val, col) in enumerate((("WINS", "7", M.GREEN), ("LOSSES", "3", M.RED),
                                         ("WIN RATE", "70.0%", M.GREEN), ("MAX DD", "-$63.29", M.RED),
                                         ("NET", "+$142.93", M.GREEN), ("TRADES", "50", M.TXT))):
        bx2 = kx0 + (k % 2) * (kw2 + 8)
        by2 = ky0 + (k // 2) * 36
        M.rrect(canvas, (bx2, by2, bx2 + kw2, by2 + 30), 6, (34, 41, 60), (26, 33, 50), M.BORDER, 1)
        dd.rectangle([bx2, by2, bx2 + kw2, by2 + 1], fill=col)
        dd.text((bx2 + 8, by2 + 5), lab, font=M.F(M.SANS_B, 7), fill=M.MUTED)
        dd.text((bx2 + 8, by2 + 14), val, font=M.F(M.SANS_B, 11), fill=col)
    d.text((pa_x + 20, foot_y + 167), "SHOWING %d OF 68 TRADING DAYS  |  CLOSED EA TRADES" % rows,
           font=M.F(M.SANS_B, 7), fill=(146, 160, 182))

    # ---- KPI values / telemetry / risk meters (runtime MQL4 text)
    fc = M.F(M.MONO_B, 13); fs = M.F(M.MONO, 8)
    for (vx, vy), v in (((19, 53), "$2,148.83"), ((214, 53), "$2,152.40"),
                        ((19, 107), "+$3.57"), ((214, 107), "+$29.96")):
        d.text((vx, vy), v, font=fc, fill=M.TXT)
    d.text((19, 70), "MGN $0.00 | FREE $2,152.40", font=fs, fill=M.MUTED)
    d.text((214, 70), "HWM PEAK $2,151.02", font=fs, fill=M.MUTED)
    d.text((19, 124), "+0.17% | 2/3 POS", font=fs, fill=M.MUTED)
    d.text((214, 124), "14W / 5L (74%)", font=fs, fill=M.MUTED)
    d.text((30, 148), "SPREAD 22/30", font=fs, fill=M.MUTED)
    d.text((134, 148), "|  OCO:ON  |  CD:5m  |  EXP:4h", font=fs, fill=M.MUTED)
    for i, (lab, rem, fcol, frac) in enumerate((("DAILY DD   1.24% / 10.00%", "$188.40", "green", 0.124),
                                                ("HWM DD     3.10% / 50.00%", "$1,940.20", "blue", 0.062))):
        yy = 200 + i * 27
        d.text((18, yy), lab, font=M.F(M.MONO, 9), fill=M.TXT)
        tw = d.textlength("REM " + rem, font=M.F(M.MONO, 9))
        d.text((364 - tw, yy), "REM " + rem, font=M.F(M.MONO, 9), fill=M.GREEN if i == 0 else M.BLUE)
        canvas.paste(img("bar_track.png"), (18, yy + 14))
        fw = int(362 * frac)
        canvas.paste(img("bar_fill_%s.png" % fcol).crop((0, 0, max(3, fw + 2), 5)), (20, yy + 16))

    # ---- strategy tiles + action buttons (bitmaps the EA places on top)
    # BUILD 5.30: STRATEGY n + tf chip, state, pair tag, one block per order
    tiles = [
        ("buy",  "BUY",   "+$1.24",  "1h",  [("BUY", "3421.55", "3415.20", "3438.10", 0),
                                             ("SELL", "3438.00", "3444.10", "3420.00", 0)]),
        ("trail","TRAIL", "",        "15m", [("BUY", "3419.80", "3424.10", "3440.00", 1)]),
        ("sell", "SELL",  "-$0.42",  "1h",  [("SELL", "3436.20", "3442.00", "3420.00", 0)]),
        ("pend", "PEND",  "BUY+BUY", "4h",  [("BUY", "3412.00", "3404.00", "3430.00", 0),
                                             ("BUY", "3408.00", "3400.00", "3426.00", 0)]),
        ("be",   "BE",    "+$0.06",  "d1",  [("BUY", "3420.10", "3420.10", "3440.00", 0)]),
        ("wait", "WAIT",  "",        "15m", []),
        ("pend", "PEND",  "SELL+SELL","4h", [("SELL", "3441.00", "3449.00", "3421.00", 0),
                                             ("SELL", "3445.00", "3453.00", "3425.00", 0)]),
        ("buy",  "BUY",   "+$0.64",  "1h",  [("BUY", "3422.40", "3416.00", "3439.00", 0)]),
        ("off",  "OFF",   "",        "15m", []),
    ]
    tcol = {"buy": M.GREEN, "sell": M.RED, "be": M.CYAN, "trail": (163, 230, 53),
            "pend": M.AMBER, "wait": M.MUTED, "off": (100, 108, 124)}
    f_t1 = M.F(M.SANS_B, 7)
    f_t2 = M.F(M.MONO, 6)
    f_t3 = M.F(M.SANS_B, 5)
    f_t5 = M.F(M.MONO, 5)
    for i, (key, lab, val, tf, orders) in enumerate(tiles):
        cx = 18 + (i % 3) * 124
        cy = 263 + (i // 3) * (cell_h + 6)
        canvas.paste(img(("cell80_%s.png" if big else "cell60_%s.png") % key), (cx, cy))
        tw_idx = d.textlength("S%d" % (i + 1), font=f_t5)
        d.text((cx + 112 - tw_idx, cy + cell_h - 12), "S%d" % (i + 1), font=f_t5, fill=M.MUTED)
        if M.os.path.exists(M.os.path.join(M.OUT, "tf_%s.png" % tf)):
            if big:
                canvas.paste(img("tf_%s.png" % tf), (cx + 118 - 43, cy + 1))
            else:
                canvas.paste(img("tfc_%s.png" % tf), (cx + 118 - 38, cy + 2))
        sy = 18 if big else 16
        d.text((cx + 22, cy + sy - 3), lab, font=M.F(M.SANS_B, 8), fill=tcol[key])
        if val:
            vc = M.GREEN if val.startswith("+") else (M.RED if val.startswith("-") else tcol[key])
            tw = d.textlength(val, font=f_t2)
            d.text((cx + 112 - tw, cy + sy - 2), val, font=f_t2, fill=vc)
        if True:
            oy = cy + (28 if big else 24)
            for (side, entry, sl, tp, trail) in orders[:2]:
                is_buy = side == "BUY"
                sc = M.GREEN if is_buy else M.RED
                d.rectangle([cx + 7, oy, cx + 28, oy + 9], fill=(14, 44, 34) if is_buy else (52, 22, 28), outline=sc)
                d.text((cx + 10, oy + 1), side, font=f_t3, fill=sc)
                d.text((cx + 32, oy - 1), entry, font=f_t2, fill=M.TXT)
                sl_txt = ("TSL " if trail else "SL  ") + sl
                d.text((cx + 13, oy + 10), sl_txt, font=f_t5,
                       fill=(163, 230, 53) if trail else M.MUTED)
                d.text((cx + 13 + d.textlength(sl_txt, font=f_t5) + 7, oy + 10), "TP " + tp,
                       font=f_t5, fill=M.MUTED)
                oy += 17
            if len(orders) == 1 and orders[0][4]:
                d.text((cx + 7, cy + 46), "LOCK +224.0 pts", font=f_t5, fill=(163, 230, 53))
        else:
            if orders:
                side, entry, sl, tp, trail = orders[0]
                sc = M.GREEN if side == "BUY" else M.RED
                d.rectangle([cx + 7, cy + 26, cx + 28, cy + 35], fill=(14, 44, 34) if side == "BUY" else (52, 22, 28), outline=sc)
                d.text((cx + 10, cy + 27), side, font=f_t3, fill=sc)
                d.text((cx + 32, cy + 25), entry, font=f_t2, fill=M.TXT)
                sl_txt = ("TSL " if trail else "SL ") + sl
                d.text((cx + 13, cy + 36), sl_txt, font=f_t5, fill=(163, 230, 53) if trail else M.MUTED)
                d.text((cx + 13 + d.textlength(sl_txt, font=f_t5) + 7, cy + 36), "TP " + tp, font=f_t5, fill=M.MUTED)

    rows_btn = [["PAUSE", "LVLS ON", "CLS BUY", "CLS SELL"],
                ["DEL PEND", "CLOSE ALL", "BE ALL", "TRAIL"]]
    for r, row in enumerate(rows_btn):
        for i, cap in enumerate(row):
            canvas.paste(img("btn_%s_n.png" % M.slug(cap)), (18 + i * 92, (546 if big else 497) + r * 27))
    canvas.paste(img("btn_reset_halt_resume_n.png"), (18, (600 if big else 551)))
    canvas.paste(img("btn_save_html_n.png"), (202, (600 if big else 551)))
    canvas.paste(img("btn_refresh_n.png"), (294, (600 if big else 551)))
    canvas.paste(img("btn_minus_n.png"), (372, 8))
    canvas.paste(img("btn_minus_n.png"), (eq_x + eq_w - 30, eq_y + 8))
    for i, (cap, off) in enumerate((("ALL", -178), ("TODAY", -132), ("HWM", -84))):
        canvas.paste(img("pill_%s_n.png" % M.slug(cap)), (eq_x + eq_w - 10 + off, eq_y + 8))
    d.text((18, (629 if big else 580)), "MAGIC: 909090  |  LOT 0.01  |  HIGH profile", font=M.F(M.MONO, 8), fill=M.MUTED)

    # ---- PA row values (sample day data)
    data = ["2026.11.27", "2026.11.26", "2026.11.25", "2026.11.24", "2026.11.21", "2026.11.20",
            "2026.11.19", "2026.11.18", "2026.11.17", "2026.11.14", "2026.11.12", "2026.11.11",
            "2026.11.10", "2026.11.09", "2026.11.06", "2026.11.05", "2026.11.04", "2026.11.03",
            "2026.11.02", "2026.10.30", "2026.10.29", "2026.10.28", "2026.10.27", "2026.10.26",
            "2026.10.23", "2026.10.22", "2026.10.21"]
    import random
    random.seed(11)
    fm = M.F(M.MONO, 9)
    for r in range(rows):
        ry = 60 + int(round(r * pitch)) + 6
        if r >= 12:
            d.text((pa_x + 28, ry), "-", font=fm, fill=(52, 60, 78))
            continue
        lot = 0.31 - r * 0.008
        tr = random.randint(7, 17)
        net = round(random.uniform(-2.6, 3.9) * tr, 2)
        dtext = data[r % len(data)]
        if pa_w < 470:
            dtext = dtext[5:]                      # narrow column: MM.DD only
        d.text((pa_x + 28, ry), dtext, font=fm, fill=M.TXT)
        allv = [("%.2f" % lot, M.TXT), (str(tr), M.TXT),
                (("+$%.2f" if net > 0 else "-$%.2f") % abs(net / tr), M.GREEN if net > 0 else M.RED),
                (("+$%.2f" if net > 0 else "-$%.2f") % abs(net), M.GREEN if net > 0 else M.RED),
                ("%+.2f%%" % (net / 21.0), M.GREEN if net > 0 else M.RED),
                ("%d%%" % random.randint(44, 84), M.GREEN)]
        vals = [allv[1], allv[3], allv[5]] if pa_narrow else allv
        for cx, (v, col) in zip(cols, vals):
            d.text((cx - d.textlength(v, font=fm), ry), v, font=fm, fill=col)

    # ---- a few candles so the countdown label has a live candle to follow
    import random as _r
    _r.seed(7)
    _px = 430
    _p = 470
    _last_x = _px
    _stop = W - pa_w - 210
    for _i in range(200):
        _o = _p
        _c = _p + _r.randint(-11, 11)
        _h = min(_o, _c) - _r.randint(2, 9)
        _l = max(_o, _c) + _r.randint(2, 9)
        _x = _px + _i * 9
        if _x > _stop:
            break
        _col = (34, 197, 94) if _c < _o else (239, 68, 68)
        d.line([(_x, _h), (_x, _l)], fill=_col)
        d.rectangle([_x - 2, min(_o, _c), _x + 2, max(_o, _c)], fill=_col)
        _p = _c
        _last_x = _x
    d.line([(430, 470), (W - pa_w - 8, 470)], fill=(233, 196, 106), width=1)
    # the price scale itself sits behind the analyser column, so no scale tag here

    # ---- equity curve plot
    cx0, cy0, cw, ch = eq_x + 12, eq_y + 34, eq_w - 24, 168
    d.rectangle([cx0, cy0, cx0 + cw - 1, cy0 + ch - 1], fill=(20, 24, 36), outline=(54, 60, 78))
    for g in range(5):
        yy = cy0 + 24 + int(g * (ch - 44) / 4)
        for xx in range(cx0 + 8, cx0 + cw - 58, 6):
            d.line([(xx, yy), (xx + 3, yy)], fill=(35, 41, 58))
    random.seed(3); pts = []; v = 0.42
    for i in range(120):
        v += random.uniform(-0.022, 0.030); v = min(0.92, max(0.12, v))
        pts.append((cx0 + 8 + int(i * (cw - 66) / 119), cy0 + ch - 20 - int(v * (ch - 44))))
    d.line(pts, fill=(38, 166, 154), width=2, joint="curve")
    d.text((cx0 + 22, cy0 + 4), "CLOSED EQ", font=M.F(M.MONO_B, 8), fill=(163, 230, 53))
    d.text((cx0 + 110, cy0 + 4), "HWM", font=M.F(M.MONO, 8), fill=(247, 166, 0))
    tw = d.textlength("+974.42% | PF 1.31", font=M.F(M.MONO_B, 8))
    d.text((cx0 + cw - 8 - tw, cy0 + 4), "+974.42% | PF 1.31", font=M.F(M.MONO_B, 8), fill=M.GREEN)
    for i, (lab, val, col) in enumerate((("NET GAIN", "+$1,948.83", M.GREEN), ("ROI", "+974.42%", M.GREEN),
                                         ("MAX DD", "22.03%", M.RED), ("WIN RATE", "76.3%", M.CYAN))):
        xx = eq_x + 20 + i * ((eq_w - 24) // 4)
        d.text((xx, eq_y + 213), lab, font=M.F(M.SANS_B, 7), fill=M.MUTED)
        d.text((xx, eq_y + 224), val, font=M.F(M.MONO_B, 9), fill=col)

    # countdown - BUILD 5.30: text only, 10 px right of the live candle, clamped
    # to the free strip exactly like RenderCandleCountdown()
    cd_txt = "M15  10:01"
    f_cd = M.F(M.SANS_B, 11)
    cd_bw = 112
    tier_c = pa_x <= eq_x + 4
    cd_left = (eq_x + eq_w + 10) if tier_c else (402 + 14)
    cd_right = (W - 10) if tier_c else (pa_x - 10)
    if cd_right < cd_left + cd_bw + 8:
        cd_right = W - 10
    cbx = min(_last_x + 10, cd_right - cd_bw)
    if cbx < cd_left:
        cbx = cd_left
    d.text((cbx + 1, 462), cd_txt, font=f_cd, fill=(6, 10, 18))
    d.text((cbx, 461), cd_txt, font=f_cd, fill=(34, 211, 238))

    # ---- the terminal's own price scale strip (right of the chart width MT4 reports)
    if cw_used and cw_used < W:
        d.rectangle([cw_used, 0, W - 1, H - 1], fill=(19, 23, 34))
        d.line([(cw_used, 0), (cw_used, H)], fill=(42, 50, 68))
        _p = 3842.810
        _yy = 10
        while _yy < H - 14:
            _txt = "%.3f" % _p
            d.text((cw_used + 5, _yy), _txt, font=M.F(M.MONO, 8), fill=(139, 149, 168))
            _p -= 13.7
            _yy += 35
        d.rectangle([cw_used, 300, W - 1, 316], fill=(233, 196, 106))
        d.text((cw_used + 5, 302), "3761.050", font=M.F(M.MONO_B, 8), fill=(20, 24, 34))

    os.makedirs(BUILD, exist_ok=True)
    out = os.path.join(BUILD, name)
    canvas.save(out)
    print("saved", out, canvas.size, "| PA %dx%d rows %d pitch %.2f | skin_pa %s"
          % (pa_w, pa_h, rows, pitch, skin_pa))


if __name__ == "__main__":
    main(1231, 776, "v537_1231x776.png")      # real chart area of a 1280x800 window
    main(1362, 624, "v543_1362x624.png", cw_used=1283)
    main(1362, 653, "v543_1362x653.png", cw_used=1283)
    main(1280, 610, "v538_1280x610.png", cw_used=1229)      # real chart area of a 1366x768 laptop
    main(1920, 1080, "v537_1920x1080.png", cw_used=1851)    # 1080p
    main(1366, 768, "v538_1366x768.png", cw_used=1315)
