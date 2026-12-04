#!/usr/bin/env python3
"""
GOLD X9 - STRATEGY MATRIX redesign, approval mockup (rev2).

  OPTION A - rich tile 118 x 62 : chip + state/lots/P&L + entry/TP + SL (+ trail lock)
  OPTION B - compact tile 118 x 50 (today's size) + LIVE ORDERS strip under the grid

All text is English (text baked into images must be English).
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

CHIPS = {k: Image.open(os.path.join(OUT, "tf_%s.png" % k)).convert("RGBA")
         for k in ("d1", "4h", "1h", "15m")}


def tile(canvas, x, y, s, t, option="A"):
    def P(v):
        return int(round(v * s))
    st = STATE[t["state"]]
    big = option == "A"
    tw, th = 118, (62 if big else 50)

    M.rrect(canvas, (x, y, x + P(tw), y + P(th)), P(9), M.CARD_HI, st["bg"],
            border=st["bd"], bw=max(1, P(1)))
    d = ImageDraw.Draw(canvas, "RGBA")
    d.rounded_rectangle([x, y, x + P(tw), y + P(2.5)], P(2), fill=st["ac"] + (235,))
    d.text((x + P(7), y + P(5)), t["name"], font=F(SANS_B, P(7)), fill=TXT)

    chip = CHIPS[t["tf"]].resize((P(38), P(15)), Image.LANCZOS)
    canvas.paste(chip, (x + P(tw) - P(6) - P(38), y + P(3)), chip)

    # --- state row: dot + state (left) .... lots + P/L (right)
    d.ellipse([x + P(7), y + P(20), x + P(11), y + P(24)], fill=st["ac"] + (255,))
    d.text((x + P(13), y + P(17)), st["txt"], font=F(SANS_B, P(7.5)), fill=st["ac"])

    pl_f = F(MONO_B, P(7.5))
    plw = d.textlength(t["pl"], font=pl_f)
    d.text((x + P(tw) - P(6) - plw, y + P(17)), t["pl"], font=pl_f, fill=t["plc"])
    if t.get("lots"):
        lw = d.textlength(t["lots"], font=F(MONO, P(6.5)))
        d.text((x + P(tw) - P(8) - plw - lw, y + P(19)), t["lots"], font=F(MONO, P(6.5)), fill=MUTED)

    if big:
        # --- entry / take profit
        d.text((x + P(7),  y + P(30)), "E",  font=F(MONO, P(6.5)), fill=MUTED)
        d.text((x + P(14), y + P(29)), t["entry"], font=F(MONO_B, P(7)), fill=TXT)
        d.text((x + P(62), y + P(30)), "TP", font=F(MONO, P(6.5)), fill=MUTED)
        d.text((x + P(74), y + P(29)), t["tp"], font=F(MONO_B, P(7)), fill=TXT if t["tp"] != "--" else MUTED)
        # --- stop loss (+ trail marker)
        d.text((x + P(7),  y + P(42)), "SL", font=F(MONO, P(6.5)), fill=MUTED)
        d.text((x + P(20), y + P(41)), t["sl"], font=F(MONO_B, P(7)), fill=t["slc"])
        if t.get("arrow"):
            d.polygon([(x + P(58), y + P(45)), (x + P(63), y + P(42)), (x + P(58), y + P(39))],
                      fill=LIME + (255,))
            d.text((x + P(66), y + P(43)), t.get("lock", ""), font=F(MONO_B, P(6)), fill=LIME)
        elif t.get("lock"):
            d.text((x + P(7), y + P(50)), t["lock"], font=F(MONO_B, P(6)), fill=MUTED)
        if t.get("badge"):
            sw2 = d.textlength(st["txt"], font=F(SANS_B, P(7.5)))
            d.text((x + P(13) + sw2 + P(4), y + P(19)), t["badge"],
                   font=F(SANS_B, P(6.5)), fill=st["ac"])
    else:
        d.text((x + P(7),  y + P(33)), "E",  font=F(MONO, P(6.5)), fill=MUTED)
        d.text((x + P(14), y + P(32)), t["entry"], font=F(MONO_B, P(7)), fill=TXT)


def band(canvas, y, h, accent):
    d = ImageDraw.Draw(canvas, "RGBA")
    d.rectangle([0, y, canvas.width, y + h], fill=(15, 20, 32, 255))
    d.rectangle([0, y, 4, y + h], fill=accent + (255,))


def legend(canvas, x, y, items):
    """items = [(colour, label), ...] laid out horizontally."""
    d = ImageDraw.Draw(canvas, "RGBA")
    cx = x
    f = F(SANS, 12)
    for col, label in items:
        d.ellipse([cx, y + 5, cx + 8, y + 13], fill=col + (255,))
        d.text((cx + 14, y), label, font=f, fill=MUTED)
        cx += 14 + d.textlength(label, font=f) + 26


def main():
    W, H = 1560, 1285
    S = 3
    canvas = Image.new("RGB", (W, H), CHART_BG)
    d = ImageDraw.Draw(canvas, "RGBA")
    for gx in range(0, W, 40):
        d.line([(gx, 0), (gx, H)], fill=(255, 255, 255, 5))
    for gy in range(0, H, 40):
        d.line([(0, gy), (W, gy)], fill=(255, 255, 255, 5))

    # ------------------------------------------------ header
    d.rectangle([0, 0, W, 74], fill=(11, 16, 26, 255))
    d.rectangle([0, 72, W, 74], fill=CYAN + (120,))
    d.text((36, 16), "GOLD X9", font=F(SANS_B, 26), fill=WHITE)
    d.text((172, 22), "STRATEGY MATRIX REDESIGN", font=F(SANS_B, 18), fill=CYAN)
    d.text((36, 46), "BUILD 5.29 preview  -  timeframe chips  +  entry / SL / TP per order  +  live trailing stop",
           font=F(SANS, 13), fill=MUTED)
    tw = d.textlength("APPROVAL MOCKUP", font=F(SANS_B, 12))
    d.text((W - 36 - tw, 40), "APPROVAL MOCKUP", font=F(SANS_B, 12), fill=AMBER)

    # ------------------------------------------------ 1 chips
    band(canvas, 92, 152, VIOLET)
    d.text((36, 108), "1   TIMEFRAME CHIPS", font=F(SANS_B, 15), fill=WHITE)
    d.text((330, 110), "one bitmap per timeframe  -  38 x 15 px real size, shown at 4x and 1x",
           font=F(SANS, 12), fill=MUTED)
    labels = {"d1": "DAILY", "4h": "4 HOURS", "1h": "1 HOUR", "15m": "15 MINUTES"}
    x = 44
    for k in ("d1", "4h", "1h", "15m"):
        big = CHIPS[k].resize((152, 60), Image.LANCZOS)
        canvas.paste(big, (x, 140), big)
        canvas.paste(CHIPS[k], (x, 210), CHIPS[k])
        d.text((x + 48, 212), labels[k], font=F(SANS_B, 11), fill=MUTED)
        x += 176

    # ------------------------------------------------ 2 option A
    band(canvas, 262, 500, CYAN)
    d.text((36, 278), "2   OPTION A   -   RICH TILE (118 x 62)", font=F(SANS_B, 15), fill=WHITE)
    d.text((470, 280), "chip + state + lots + live P/L above, entry / TP / SL below", font=F(SANS, 12), fill=MUTED)

    tilesA = [
        dict(name="STRATEGY 1", tf="d1",  state="BUY",  lots="0.01", pl="+$1.24", plc=GREEN,
             entry="3712.45", sl="3698.20", slc=TXT, tp="3741.90", lock=""),
        dict(name="STRATEGY 3", tf="1h",  state="PEND", lots="0.01", pl="--",      plc=MUTED,
             entry="3710.00", sl="3698.20", slc=TXT, tp="3741.90", badge="+1"),
        dict(name="STRATEGY 7", tf="4h",  state="TRAIL", lots="0.01", pl="+$1.62", plc=GREEN,
             entry="3688.10", sl="3718.40", slc=LIME, tp="3741.90", arrow=True, lock="LOCK +$0.42"),
        dict(name="STRATEGY 9", tf="15m", state="OFF",  lots="",     pl="--",      plc=MUTED,
             entry="--", sl="--", slc=MUTED, tp="--", lock="DISABLED"),
    ]
    tw1, gap = 118 * S, 30
    for i, t in enumerate(tilesA):
        tile(canvas, 44 + i * (tw1 + gap), 314, S, t, "A")

    legend(canvas, 44, 516, [(CYAN, "timeframe chip"), (GREEN, "state dot"), (TXT, "E = entry"),
                             (AMBER, "TP = target"), (RED, "SL = stop")])
    legend(canvas, 44, 538, [(LIME, "green arrow + LOCK = the stop has ratcheted up and $X is locked in"),
                             (MUTED, "+1 = this strategy has a second order (nearest one is shown)")])

    d.text((44, 578), "REAL SIZE (1x)", font=F(SANS_B, 10), fill=WHITE)
    for i, t in enumerate(tilesA):
        tile(canvas, 150 + i * 130, 572, 1, t, "A")

    d.text((44, 654), "WHY THE TRAIL WAS INVISIBLE BEFORE:", font=F(SANS_B, 12), fill=WHITE)
    d.text((44, 674), "the tile only printed a fixed 'TRL $' number, so when price ran up and pulled back the tile looked frozen.",
           font=F(SANS, 12), fill=MUTED)
    d.text((44, 694), "Now the SL cell itself repaints (green + arrow + LOCK $) every time the stop moves, and it never moves down,",
           font=F(SANS, 12), fill=MUTED)
    d.text((44, 714), "so you always see the real protected level - even in a retracement.",
           font=F(SANS, 12), fill=MUTED)

    # ------------------------------------------------ 3 option B
    band(canvas, 776, 350, AMBER)
    d.text((36, 792), "3   OPTION B   -   COMPACT TILE (118 x 50, today's size)  +  LIVE ORDERS STRIP",
           font=F(SANS_B, 15), fill=WHITE)
    d.text((760, 794), "one row per order, under the grid", font=F(SANS, 12), fill=MUTED)

    tilesB = [
        dict(name="STRATEGY 1", tf="d1", state="BUY",  lots="0.01", pl="+$1.24", plc=GREEN, entry="3712.45"),
        dict(name="STRATEGY 3", tf="1h", state="PEND", lots="0.01", pl="--",     plc=MUTED, entry="3710.00"),
        dict(name="STRATEGY 7", tf="4h", state="TRAIL",lots="0.01", pl="+$1.62", plc=GREEN, entry="3688.10"),
    ]
    for i, t in enumerate(tilesB):
        tile(canvas, 44 + i * (tw1 + gap), 832, S, t, "B")

    sx, sy, sw, sh = 44, 998, tw1 * 3 + gap * 2, 112
    M.rrect(canvas, (sx, sy, sx + sw, sy + sh), 10, CARD_HI, CARD, border=BORDER, bw=1)
    d.rectangle([sx, sy, sx + 4, sy + sh], fill=CYAN + (255,))
    d.text((sx + 16, sy + 12), "LIVE ORDERS", font=F(SANS_B, 13), fill=WHITE)
    d.text((sx + 150, sy + 14), "every open + pending order of the nine strategies", font=F(SANS, 11), fill=MUTED)

    cols = (("ID", 20), ("STRAT", 74), ("TYPE", 140), ("ENTRY", 230), ("SL", 330), ("TP", 430), ("P/L", 530))
    for lab, off in cols:
        d.text((sx + off, sy + 36), lab, font=F(SANS_B, 9), fill=MUTED)
    rows = [
        ("#1", "S1", "BUY",  "3712.45", "3698.20", "3741.90", "+$1.24", GREEN),
        ("#2", "S1", "SELL", "3741.90", "3755.60", "3712.45", "+$0.18", GREEN),
        ("#3", "S3", "PEND", "3710.00", "3698.20", "3741.90", "--",     AMBER),
        ("#4", "S7", "TRAIL","3688.10", "3718.40", "3741.90", "+$1.62", LIME),
    ]
    for r, (oid, st, typ, en, sl, tp, pl, col) in enumerate(rows):
        ry = sy + 54 + r * 13
        for (lab, off), v in zip(cols, (oid, st, typ, en, sl, tp, pl)):
            f = F(MONO_B, 9) if lab in ("ENTRY", "SL", "TP", "P/L") else F(SANS_B, 9)
            c = col if lab in ("TYPE", "P/L") else (TXT if lab in ("ENTRY", "SL", "TP") else MUTED)
            d.text((sx + off, ry), v, font=f, fill=c)

    # ------------------------------------------------ footer
    band(canvas, 1146, 115, GREEN)
    d.text((36, 1158), "SIZE IMPACT", font=F(SANS_B, 13), fill=WHITE)
    d.text((140, 1158), "OPTION A: matrix grows 36 px (3 rows x 12) - the account block at the bottom loses 2 rows on a 1080p panel, nothing on a short one.",
           font=F(SANS, 12), fill=MUTED)
    d.text((140, 1178), "OPTION B: grid untouched, 104 px strip under the grid (it collapses when there is no live order).",
           font=F(SANS, 12), fill=MUTED)
    d.text((140, 1198), "Both need 4 new BMP chips and no change to any existing bitmap.",
           font=F(SANS, 12), fill=MUTED)

    p = os.path.join(BLD, "v529_tiles_mock.png")
    canvas.save(p)
    print("saved", p, canvas.size)


if __name__ == "__main__":
    main()
