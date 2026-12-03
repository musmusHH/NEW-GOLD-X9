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


def main():
    bot = H - 2                                  # m_lay_bot = chart_h - margin
    left = 402 + 12
    eq_x, eq_y = left, bot - EQ_H
    pa_x = W - PA_W
    hud_h = bot
    pa_h = bot
    rows_area = pa_h - PA_HEAD_H - PA_FOOT_H
    rows = min(30, max(3, rows_area // 24))
    pitch = rows_area / float(rows)
    foot_y = pa_h - PA_FOOT_H

    canvas = Image.new("RGB", (W, H), M.CHART_BG)
    d = ImageDraw.Draw(canvas, "RGBA")

    # ---- main panel
    stack(canvas, 0, 0, "hud_top.png", "hud_body.png", "hud_cap.png", hud_h)
    # ---- equity panel (untouched 486x250)
    canvas.paste(img("eq.png"), (eq_x, eq_y))
    # ---- profit analyser
    stack(canvas, pa_x, 0, "pa_head.png", "pa_body.png", "pa_foot.png", pa_h - PA_FOOT_H)
    canvas.paste(img("pa_foot.png"), (pa_x, foot_y))

    for r in range(rows):
        ry = PA_HEAD_H + int(round(r * pitch))
        canvas.paste(img("pa_row_today.png" if r == 0 else "pa_row.png"), (pa_x + 10, ry))

    # ---- text the EA prints on top (approximation of the MQL4 fonts)
    f_s = M.F(M.SANS_B, 8)
    f_m = M.F(M.MONO, 9)
    f_mb = M.F(M.MONO_B, 9)

    d.text((270, 6), "2026.11.29", font=M.F(M.MONO, 7), fill=(150, 214, 240))
    d.text((270, 15), "14:32:08", font=M.F(M.MONO_B, 9), fill=(34, 211, 238))

    # account & session block
    y0 = 590
    d.line([(12, y0), (390, y0)], fill=(28, 44, 68))
    d.text((18, y0 + 14), "ACCOUNT & SESSION", font=f_s, fill=M.CYAN)
    ext = [("SERVER", "GoldX9-Live 01"), ("ACCOUNT", "9182736  |  1:500"),
           ("SESSION", "LONDON  07:00-12:00"), ("BROKER TIME", "2026.11.29  14:32:08"),
           ("SPREAD", "22 / 30 pts"), ("RISK MODE", "GUARDED  |  LOT 0.01 FIXED"),
           ("STATE", "RUNNING  |  2 POS")]
    ry = y0 + 36
    for lab, val in ext:
        if ry + 26 > hud_h - 34:
            break
        d.text((18, ry), lab, font=M.F(M.SANS_B, 7), fill=M.MUTED)
        vw = d.textlength(val, font=M.F(M.MONO_B, 8))
        d.text((384 - vw, ry), val, font=M.F(M.MONO_B, 8), fill=M.TXT)
        d.line([(18, ry + 17), (384, ry + 17)], fill=(24, 34, 52))
        ry += 26
    d.text((20, hud_h - 26), "GOLD X9  |  BUILD 5.25", font=M.F(M.MONO, 7), fill=(96, 110, 132))

    # PA subtitle + totals + footnote
    d.text((pa_x + 33, 24), "LAST %d TRADING DAYS  |  NEWEST FIRST" % rows, font=M.F(M.SANS, 8), fill=M.MUTED)
    tw = d.textlength("ALL TIME +$1,948.83 (+974.42%)", font=M.F(M.MONO_B, 8))
    d.text((pa_x + PA_W - 42 - tw, 11), "ALL TIME +$1,948.83 (+974.42%)", font=M.F(M.MONO_B, 8), fill=M.GREEN)
    sum_y = foot_y + 6
    q_w = (PA_W - 20) // 5
    for i, lab in enumerate(("%dD NET" % rows, "%dD TRADES" % rows, "%dD $/TRADE" % rows,
                             "%dD W/R" % rows, "%dD LOT" % rows)):
        d.text((pa_x + 20 + i * q_w, sum_y + 5), lab, font=M.F(M.SANS_B, 7), fill=M.MUTED)
        d.text((pa_x + 20 + i * q_w, sum_y + 19), ("+$48.20", "62", "+$0.78", "71% 44W", "1.36")[i],
               font=M.F(M.MONO_B, 9), fill=M.GREEN if i in (0, 2, 3) else M.TXT)
    d.text((pa_x + 20, foot_y + 167), "SHOWING %d OF 68 TRADING DAYS  |  CLOSED EA TRADES" % rows,
           font=M.F(M.SANS_B, 7), fill=(146, 160, 182))

    # ---- KPI values / telemetry / risk meters (runtime MQL4 text)
    fc = M.F(M.MONO_B, 10); fs = M.F(M.MONO, 8)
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
    cells = [("buy", "BUY", "+$1.24"), ("wait", "WAIT", "IDLE"), ("sell", "SELL", "-$0.00"),
             ("pend", "PENDING", "ARMED"), ("be", "BE", "TRL $0.86"), ("wait", "WAIT", "IDLE"),
             ("trail", "TRAIL", "TRL $1.42"), ("buy", "BUY", "+$0.64"), ("off", "OFF", "OFF")]
    tcol = {"buy": M.GREEN, "sell": M.RED, "be": M.CYAN, "trail": (163, 230, 53),
            "pend": M.AMBER, "wait": M.MUTED, "off": (100, 108, 124)}
    for i, (key, lab, val) in enumerate(cells):
        cx = 18 + (i % 3) * 124
        cy = 282 + (i // 3) * 56
        canvas.paste(img("cell_%s.png" % key), (cx, cy))
        d.text((cx + 8, cy + 5), "STRATEGY %d" % (i + 1), font=M.F(M.SANS_B, 7), fill=M.TXT)
        tw = d.textlength("M15", font=M.F(M.MONO, 6))
        d.text((cx + 110 - tw, cy + 6), "M15", font=M.F(M.MONO, 6), fill=M.MUTED)
        d.text((cx + 8, cy + 19), lab, font=M.F(M.SANS_B, 8), fill=tcol[key])
        d.text((cx + 58, cy + 20), val, font=M.F(M.MONO, 7), fill=tcol[key] if lab in ("TRAIL", "BE") else M.MUTED)

    rows_btn = [["PAUSE", "LVLS ON", "CLS BUY", "CLS SELL"],
                ["DEL PEND", "CLOSE ALL", "BE ALL", "TRAIL"]]
    for r, row in enumerate(rows_btn):
        for i, cap in enumerate(row):
            canvas.paste(img("btn_%s_n.png" % M.slug(cap)), (18 + i * 92, 486 + r * 27))
    canvas.paste(img("btn_reset_halt_resume_n.png"), (18, 540))
    canvas.paste(img("btn_save_html_n.png"), (202, 540))
    canvas.paste(img("btn_refresh_n.png"), (294, 540))
    canvas.paste(img("btn_minus_n.png"), (372, 8))
    canvas.paste(img("btn_minus_n.png"), (eq_x + EQ_W - 30, eq_y + 8))
    for i, (cap, off) in enumerate((("ALL", -178), ("TODAY", -132), ("HWM", -84))):
        canvas.paste(img("pill_%s_n.png" % M.slug(cap)), (eq_x + EQ_W - 10 + off, eq_y + 8))
    d.text((18, 569), "MAGIC: 909090  |  LOT 0.01  |  HIGH profile", font=M.F(M.MONO, 8), fill=M.MUTED)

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
        d.text((pa_x + 28, ry), data[r % len(data)], font=fm, fill=M.TXT)
        for cx, v, col in ((136, "%.2f" % lot, M.TXT), (194, str(tr), M.TXT),
                           (266, ("+$%.2f" if net > 0 else "-$%.2f") % abs(net / tr), M.GREEN if net > 0 else M.RED),
                           (366, ("+$%.2f" if net > 0 else "-$%.2f") % abs(net), M.GREEN if net > 0 else M.RED),
                           (462, ("%+.2f%%" % (net / 21.0)), M.GREEN if net > 0 else M.RED),
                           (552, "%d%%" % random.randint(44, 84), M.GREEN)):
            d.text((pa_x + cx - d.textlength(v, font=fm), ry), v, font=fm, fill=col)

    # ---- equity curve plot
    cx0, cy0, cw, ch = eq_x + 12, eq_y + 34, EQ_W - 24, 168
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
        xx = eq_x + 20 + i * ((EQ_W - 24) // 4)
        d.text((xx, eq_y + 213), lab, font=M.F(M.SANS_B, 7), fill=M.MUTED)
        d.text((xx, eq_y + 224), val, font=M.F(M.MONO_B, 9), fill=col)

    # countdown card riding the price line
    bx, by = 640, 420
    d.rectangle([bx + 3, by + 3, bx + 107, by + 33], fill=(8, 10, 16))
    d.rectangle([bx, by, bx + 104, by + 30], fill=(8, 22, 34), outline=(56, 189, 248))
    d.rectangle([bx, by, bx + 104, by + 2], fill=(56, 189, 248))
    d.rectangle([bx, by + 27, bx + 60, by + 30], fill=(56, 189, 248))
    d.text((bx + 7, by + 4), "M15", font=M.F(M.MONO_B, 7), fill=(150, 214, 240))
    d.text((bx + 7, by + 13), "07:42", font=M.F(M.MONO_B, 9), fill=(125, 231, 255))

    os.makedirs(BUILD, exist_ok=True)
    out = os.path.join(BUILD, "v525_real_assets.png")
    canvas.save(out)
    print("saved", out, canvas.size, "| rows", rows, "pitch %.2f" % pitch, "| foot_y", foot_y)


if __name__ == "__main__":
    main()
