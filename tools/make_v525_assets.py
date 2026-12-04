#!/usr/bin/env python3
"""
BUILD 5.25 - stretchable panel chrome.

Every panel now ends on ONE common bottom line, so the fixed-height cards of
5.24 cannot be used as a single bitmap any more.  The panels are split into
three slices that tile vertically:

    <panel>_top   -> header / content   (rounded top, straight bottom edge)
    <panel>_body  -> seamless 96 px tile (side borders + interior)
    <panel>_cap   -> rounded bottom     (18-20 px)

The EA stacks  top + N * body + cap  so any panel height looks identical to the
hand-made card, without ever scaling a bitmap (MT4 does not scale bitmaps).

Outputs (assets/ui/*.png, converted to .bmp by make_bmp.py):
    hud_top / hud_body / hud_cap
    pa_head / pa_body / pa_foot / pa_row
"""
import os
import sys
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_ui_assets as M

OUT = M.OUT
F, dtext = M.F, M.dtext
SANS_B, MONO, MONO_B = M.SANS_B, M.MONO, M.MONO_B

HUD_W, HUD_H = 402, 600
PA_W, PA_H = 566, 370
PA_FOOT_H = 190
PA_HEAD_H = 60


def clean_row(img, y0, y1, w, step=7):
    """Lowest row in [y0,y1) that is uniform across the card -> perfect tile source."""
    best = y0
    for y in range(y0, y1):
        if len(set(img.getpixel((x, y)) for x in range(12, w - 12, step))) == 1:
            best = y
    return best


def tile_from_row(img, y, h):
    row = img.crop((0, y, img.width, y + 1))
    strip = Image.new("RGB", (img.width, h))
    for i in range(h):
        strip.paste(row, (0, i))
    return strip


# --------------------------------------------------------------- main panel
def build_hud():
    hud = Image.open(os.path.join(OUT, "hud.png")).convert("RGB")
    top_h, tile_y = 586, 578          # just below the footer line / flat interior row
    hud.crop((0, 0, HUD_W, top_h)).save(os.path.join(OUT, "hud_top.png"))
    tile_from_row(hud, tile_y, 96).save(os.path.join(OUT, "hud_body.png"))
    hud.crop((0, HUD_H - 18, HUD_W, HUD_H)).save(os.path.join(OUT, "hud_cap.png"))
    halt = Image.open(os.path.join(OUT, "hud_halt.png")).convert("RGB")
    halt.crop((0, 0, HUD_W, top_h)).save(os.path.join(OUT, "hud_halt_top.png"))

    # big variant: 70 px strategy tiles, everything below shifted 60 px
    for src, dst in (("hud_big.png", "hud_top_big.png"), ("hud_halt_big.png", "hud_halt_top_big.png")):
        fp = os.path.join(OUT, src)
        if os.path.exists(fp):
            big = Image.open(fp).convert("RGB")
            big.crop((0, 0, HUD_W, 646)).save(os.path.join(OUT, dst))
    print("hud_top_big 402x646 | hud_halt_top_big 402x646")
    print("hud_top 402x%d | hud_body 402x96 | hud_cap 402x18  (tile row %d)" % (top_h, tile_y))


# ------------------------------------------------------------ profit analyser
def build_pa():
    pa = Image.open(os.path.join(OUT, "pa.png")).convert("RGB")
    py = 83                            # gap row between two baked cards = panel background
    head = pa.crop((0, 0, PA_W, PA_HEAD_H))
    # the "LAST n TRADING DAYS" line is live data -> wipe it, the EA prints it
    sample = head.getpixel((300, 30))
    ImageDraw.Draw(head).rectangle([28, 22, 300, 40], fill=sample)
    head.save(os.path.join(OUT, "pa_head.png"))
    tile_from_row(pa, py, 96).save(os.path.join(OUT, "pa_body.png"))

    # one row card: same gradient as the baked 5.24 rows, 546x22 rounded
    rw, rh = PA_W - 20, 22
    row = Image.new("RGB", (rw, rh), M.CARD)
    M.rrect(row, (0, 0, rw - 1, rh - 1), 7, (23, 34, 55), (18, 28, 45), border=(36, 44, 64), gloss=False)
    row.save(os.path.join(OUT, "pa_row.png"))

    # today's row: violet rim + a touch more light
    row_t = Image.new("RGB", (rw, rh), M.CARD)
    M.rrect(row_t, (0, 0, rw - 1, rh - 1), 7, (30, 30, 62), (20, 20, 44), border=(120, 96, 210), gloss=False)
    row_t.save(os.path.join(OUT, "pa_row_today.png"))

    build_pa_foot()
    print("pa_head 566x60 | pa_body 566x96 | pa_foot 566x%d | pa_row 546x22  (tile row %d)"
          % (PA_FOOT_H, py))


def build_pa_foot():
    W, H = PA_W, PA_FOOT_H
    body = Image.open(os.path.join(OUT, "pa_body.png")).convert("RGB")
    pa = Image.open(os.path.join(OUT, "pa.png")).convert("RGB")
    canvas = Image.new("RGB", (W, H))
    for y in range(0, H, body.height):
        canvas.paste(body, (0, y))
    cap = M.panel_shell(W, H, accent=M.VIOLET).crop((0, H - 20, W, H))
    canvas.paste(cap, (0, H - 20))                                 # matching rounded cap

    d = ImageDraw.Draw(canvas, "RGBA")
    # summary strip (EA writes the values into it)
    M.rrect(canvas, (10, 6, W - 10, 46), 10, (26, 24, 56), (19, 18, 42), border=(76, 58, 130))
    sum_w = W - 20
    q = sum_w // 5
    for i in range(1, 5):
        d.line([(10 + i * q, 12), (10 + i * q, 40)], fill=(66, 54, 110, 255))
    # period analytics card + baked title / column headers
    M.rrect(canvas, (10, 52, W - 10, 160), 10, M.CARD_HI, M.CARD, border=M.BORDER)
    d.rectangle([10, 52, W - 10, 54], fill=M.VIOLET)
    M.icon(canvas, (18, 56), 12, (167, 139, 250), "bars")
    dtext(d, (34, 58), "PERIOD ANALYTICS  (CLOSED EA TRADES)", F(SANS_B, 8), M.VIOLET, tracking=0.8)

    def right(x, txt, col):
        f = F(SANS_B, 8)
        dtext(d, (x - M.text_w(txt, f), 72), txt, f, col, tracking=0.6)

    dtext(d, (20, 72), "PERIOD", F(SANS_B, 8), M.MUTED, tracking=0.6)
    for frac, lab in ((0.36, "NET"), (0.48, "TRADES"), (0.60, "W/L"),
                      (0.70, "PF"), (0.82, "LONG/SHORT")):
        right(10 + int(sum_w * frac), lab, M.MUTED)
    right(10 + sum_w - 8, "MAX DD", M.MUTED)
    canvas.save(os.path.join(OUT, "pa_foot.png"))


if __name__ == "__main__":
    build_hud()
    build_pa()
