#!/usr/bin/env python3
"""
Gold X9 - Image skin asset generator (BUILD 5.22 skin pack).

Produces opaque PNGs that are pixel-aligned with the EA's panel geometry so
MQL4 can drop them in as OBJ_BITMAP_LABEL backgrounds and keep only the
changing numbers as text.

Everything is baked against the exact colours the EA draws on:
    chart background  #131722
    panel surface     #0D1524 -> #0A111C
    card surface      #111C2E
so no alpha channel is required (MT4 bitmap labels then render 1:1).

Output: assets/ui/*.png  +  build/ui_preview.png
"""
import os, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter

# ----------------------------------------------------------------- paths
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT  = os.path.join(ROOT, "assets", "ui")
BLD  = os.path.join(ROOT, "build")
os.makedirs(OUT, exist_ok=True)
os.makedirs(BLD, exist_ok=True)

FDIR = "/usr/share/fonts/truetype/dejavu"
def F(name, size):
    return ImageFont.truetype(os.path.join(FDIR, name), size)
SANS   = "DejaVuSans.ttf"
SANS_B = "DejaVuSans-Bold.ttf"
MONO   = "DejaVuSansMono.ttf"
MONO_B = "DejaVuSansMono-Bold.ttf"

# ----------------------------------------------------------------- palette
CHART_BG  = (19, 23, 34)      # #131722
SURF_TOP  = (14, 22, 38)      # panel gradient top
SURF_BOT  = (9, 14, 25)       # panel gradient bottom
CARD      = (26, 35, 54)      # #1A2336
CARD_HI   = (33, 44, 66)
BORDER    = (48, 68, 102)
BORDER_HI = (61, 96, 145)
TXT       = (232, 240, 252)
MUTED     = (140, 155, 180)
CYAN      = (34, 211, 238)
GREEN     = (34, 197, 94)
RED       = (239, 68, 68)
BLUE      = (59, 130, 246)
AMBER     = (245, 158, 11)
VIOLET    = (139, 92, 246)
GOLD      = (233, 196, 106)
GOLD_D    = (176, 137, 56)
WHITE     = (255, 255, 255)

# ----------------------------------------------------------------- helpers
def mask_rr(size, r):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], r, fill=255)
    return m

def vgrad(size, c0, c1):
    w, h = size
    col = Image.new("RGB", (1, max(2, h)))
    for y in range(max(2, h)):
        t = y / (max(2, h) - 1)
        col.putpixel((0, y), tuple(int(a + (b - a) * t) for a, b in zip(c0, c1)))
    return col.resize((w, h))

def rrect(canvas, box, r, top, bot, border=None, bw=1, gloss=True):
    """Filled rounded rectangle with vertical gradient, 1px bevel and gloss."""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    if w < 3 or h < 3:
        return
    g = vgrad((w, h), top, bot)
    canvas.paste(g, (x0, y0), mask_rr((w, h), r))
    d = ImageDraw.Draw(canvas, "RGBA")
    if gloss:
        # top inner highlight + bottom inner shadow = raised 3D look
        d.line([(x0 + r, y0 + 1), (x1 - r, y0 + 1)], fill=(255, 255, 255, 26))
        d.line([(x0 + r, y1 - 2), (x1 - r, y1 - 2)], fill=(0, 0, 0, 90))
    if border:
        d.rounded_rectangle([x0, y0, x1 - 1, y1 - 1], r, outline=border, width=bw)

def glow(canvas, box, r, color, strength=110, blur=7):
    x0, y0, x1, y1 = box
    lay = Image.new("L", canvas.size, 0)
    ImageDraw.Draw(lay).rounded_rectangle([x0, y0, x1 - 1, y1 - 1], r, outline=255, width=2)
    lay = lay.filter(ImageFilter.GaussianBlur(blur)).point(lambda v: min(255, int(v * strength / 255)))
    canvas.paste(Image.new("RGB", canvas.size, color), (0, 0), lay)

def dtext(d, xy, s, font, fill, tracking=0.0, anchor_top=True):
    """Text with optional letter tracking (premium UI look)."""
    x, y = xy
    for ch in s:
        d.text((x, y), ch, font=font, fill=fill)
        x += d.textlength(ch, font=font) + tracking
    return x

def text_w(s, font, tracking=0.0):
    tmp = ImageDraw.Draw(Image.new("RGB", (10, 10)))
    return sum(tmp.textlength(c, font=font) + tracking for c in s)

def hairlines(canvas, x0, x1, y, color):
    ImageDraw.Draw(canvas).line([(x0, y), (x1, y)], fill=color)

# ----------------------------------------------------------------- logo
def load_logo():
    src = os.path.join(OUT, "logo_option.png")
    if not os.path.exists(src):
        return {}, {}
    im = Image.open(src).convert("RGB")
    W, H = im.size
    # emblem = upper block, wordmark = lower block
    def bbox_region(y0, y1):
        crop = im.crop((0, y0, W, y1)).convert("L")
        px = crop.point(lambda v: 255 if v > 70 else 0)
        return px.getbbox()
    bb_em = bbox_region(int(H * 0.18), int(H * 0.66))
    bb_wm = bbox_region(int(H * 0.66), int(H * 0.85))
    out = {}
    for tag, bb in (("emblem", bb_em), ("wordmark", bb_wm)):
        if not bb:
            continue
        pad = 12
        x0, y0 = max(0, bb[0] - pad), max(0, bb[1] - pad + (int(H * 0.18) if tag == "emblem" else int(H * 0.66)))
        x1, y1 = min(W, bb[2] + pad), min(H, bb[3] + pad + (int(H * 0.18) if tag == "emblem" else int(H * 0.66)))
        crop = im.crop((x0, y0, x1, y1)).convert("RGB")
        lum = crop.convert("L")
        alpha = lum.point(lambda v: max(0, min(255, int((v - 26) * 3.6))))
        rgba = crop.convert("RGBA")
        rgba.putalpha(alpha)
        out[tag] = rgba
    return out, im

LOGO, LOGO_FULL = load_logo()

def paste_logo_h(canvas, box_h, xy, tag="emblem"):
    if tag not in LOGO:
        return 0
    src = LOGO[tag]
    w = int(src.width * box_h / src.height)
    img = src.resize((w, box_h), Image.LANCZOS)
    canvas.paste(img, xy, img)
    return w

# ----------------------------------------------------------------- panels

# ----------------------------------------------------------------- icons
def _grad_icon(size, color, shape):
    """Draw a crisp 4x supersampled icon, downsampled to `size`."""
    S = size * 4
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    hi = tuple(min(255, int(v * 1.35) + 20) for v in color)
    lo = tuple(int(v * 0.55) for v in color)
    m = int(S * 0.10)
    if shape == "shield":
        pts = [(S / 2, m), (S - m, m + S * 0.14), (S - m, S * 0.52),
               (S / 2, S - m), (m, S * 0.52), (m, m + S * 0.14)]
        d.polygon(pts, fill=lo + (255,), outline=hi + (255,))
        d.line([(S * 0.30, S * 0.50), (S * 0.45, S * 0.66), (S * 0.72, S * 0.34)],
               fill=(255, 255, 255, 235), width=int(S * 0.09), joint="curve")
    elif shape == "grid":
        g = S * 0.055
        cell = (S - 2 * m - 2 * g) / 3
        for r in range(3):
            for c in range(3):
                x0 = m + c * (cell + g); y0 = m + r * (cell + g)
                col = hi if (r + c) % 2 == 0 else lo
                d.rounded_rectangle([x0, y0, x0 + cell, y0 + cell], int(cell * 0.28),
                                    fill=col + (255,))
    elif shape == "bolt":
        pts = [(S * 0.58, m), (S * 0.24, S * 0.55), (S * 0.46, S * 0.55),
               (S * 0.38, S - m), (S * 0.78, S * 0.42), (S * 0.54, S * 0.42)]
        d.polygon(pts, fill=hi + (255,))
        d.poll = None
    elif shape == "donut":
        d.arc([m, m, S - m, S - m], start=-90, end=210, fill=hi + (255,), width=int(S * 0.16))
        d.arc([m, m, S - m, S - m], start=215, end=265, fill=lo + (255,), width=int(S * 0.16))
    elif shape == "curve":
        pts = [(m, S * 0.74), (S * 0.34, S * 0.58), (S * 0.52, S * 0.66),
               (S * 0.70, S * 0.36), (S - m, S * 0.26)]
        d.line(pts, fill=hi + (255,), width=int(S * 0.11), joint="curve")
        for px, py in pts[1:]:
            d.ellipse([px - S * 0.05, py - S * 0.05, px + S * 0.05, py + S * 0.05],
                      fill=(255, 255, 255, 230))
    elif shape == "bars":
        bw = (S - 2 * m) / 4.2
        for i, h in enumerate((0.40, 0.66, 0.50, 0.86)):
            x0 = m + i * (bw + bw * 0.35)
            y0 = S - m - (S - 2 * m) * h
            d.rounded_rectangle([x0, y0, x0 + bw, S - m], int(bw * 0.3),
                                fill=(hi if i % 2 else lo) + (255,))
    elif shape == "clock":
        d.ellipse([m, m, S - m, S - m], outline=hi + (255,), width=int(S * 0.11))
        d.line([(S / 2, S / 2), (S / 2, S * 0.28)], fill=hi + (255,), width=int(S * 0.09))
        d.line([(S / 2, S / 2), (S * 0.70, S * 0.58)], fill=hi + (255,), width=int(S * 0.09))
        d.ellipse([S * 0.44, S * 0.44, S * 0.56, S * 0.56], fill=hi + (255,))
    return im.resize((size, size), Image.LANCZOS)

def icon(canvas, xy, size, color, shape):
    ic = _grad_icon(size, color, shape)
    canvas.paste(ic, xy, ic)
    return xy[0] + size

def title_with_icon(canvas, x, y, title, color, shape, size=13):
    """Section title: icon + small vertical accent bar + tracked text."""
    d = ImageDraw.Draw(canvas, "RGBA")
    icon(canvas, (x, y - 1), size, color, shape)
    tx = x + size + 6
    d.rectangle([tx, y + 2, tx + 2, y + 10], fill=color + (220,))
    dtext(d, (tx + 7, y), title, F(SANS_B, 10), TXT, tracking=1.0)
    return tx + 7 + text_w(title, F(SANS_B, 10), 1.0)

def panel_shell(W, H, accent=CYAN, r=18):
    canvas = Image.new("RGB", (W, H), CHART_BG)
    glow(canvas, (6, 6, W - 6, H - 6), r, accent, strength=120, blur=9)
    rrect(canvas, (1, 1, W - 1, H - 1), r, SURF_TOP, SURF_BOT, border=accent, bw=2)
    rrect(canvas, (3, 3, W - 3, H - 3), r - 2, (12, 19, 33), (9, 14, 25), border=(28, 44, 68), bw=1, gloss=False)
    return canvas

def kpi_stack(canvas, x, y, w, h, color, shape):
    """concept C stacked card: raised plaque + glyph chip on the left edge"""
    rrect(canvas, (x, y, x + w, y + h), 12, CARD_HI, CARD, border=BORDER)
    d = ImageDraw.Draw(canvas, "RGBA")
    cx, cy = x + 20, y + h // 2
    d.ellipse([cx - 11, cy - 11, cx + 11, cy + 11], fill=(16, 22, 36, 255), outline=color + (170,), width=1)
    icon(canvas, (cx - 6, cy - 6), 12, color, shape)
    d.line([(x + 36, y + 6), (x + w - 10, y + 6)], fill=color + (36,))


def kpi_card(canvas, x, y, w, h, color, label, r=12, shape="donut"):
    rrect(canvas, (x, y, x + w, y + h), r, CARD_HI, CARD, border=BORDER)
    d = ImageDraw.Draw(canvas, "RGBA")
    # glyph chip on the RIGHT so the left column stays free for the live value
    cx, cy = x + w - 20, y + 16
    d.ellipse([cx - 10, cy - 10, cx + 10, cy + 10], fill=(16, 22, 36, 255), outline=color + (170,), width=1)
    icon(canvas, (cx - 6, cy - 6), 12, color, shape)
    dtext(d, (x + 9, y + 6), label, F(SANS_B, 9), MUTED, tracking=0.9)
    d.rectangle([x + w - 3, y + 8, x + w - 2, y + h - 9], fill=color + (150,))
    d.line([(x + 9, y + h - 8), (x + w - 10, y + h - 8)], fill=color + (40,))

def card(canvas, x, y, w, h, r=12):
    rrect(canvas, (x, y, x + w, y + h), r, CARD_HI, CARD, border=BORDER)

def section_title(canvas, x, y, title, color=CYAN):
    d = ImageDraw.Draw(canvas, "RGBA")
    d.rectangle([x, y + 2, x + 3, y + 11], fill=color + (255,))
    dtext(d, (x + 9, y), title, F(SANS_B, 10), TXT, tracking=1.0)

# ---- HUD (left command panel) -------------------------------------------
HUD_W, HUD_H = 402, 600

def make_hud(halted=False, big=False):
    """big=True: strategy tiles are 70 px tall, everything below shifts 60 px."""
    W = HUD_W
    H = HUD_H + (90 if big else 0)
    dy = 90 if big else 0
    acc = RED if halted else CYAN
    c = panel_shell(W, H, accent=acc)

    # header band
    d = ImageDraw.Draw(c, "RGBA")
    band = Image.new("RGB", (W - 6, 40), (16, 25, 42))
    c.paste(band, (3, 3), mask_rr((W - 6, 40), 16).crop((0, 0, W - 6, 40)))
    d.line([(3, 43), (W - 3, 43)], fill=(30, 46, 72, 255))

    lw = paste_logo_h(c, 23, (13, 10))
    tx = 14 + (lw + 8 if lw else 0)
    dtext(d, (tx, 11), "GOLD X9", F(SANS_B, 15), GOLD, tracking=0.8)
    # PRO pill at a fixed slot so the LIVE status never collides with it
    rrect(c, (134, 12, 170, 29), 8, (37, 99, 235), (29, 78, 216), border=(96, 165, 250))
    dtext(d, (141, 15), "PRO", F(SANS_B, 8), WHITE, tracking=0.8)

    # clock container (vivid) - the live date/time text is drawn by the EA on top
    # BUILD 5.30: a little taller so the white date and the gold time both sit inside
    glow(c, (246, 5, 368, 35), 10, (34, 211, 238), 95, 4)
    rrect(c, (246, 5, 368, 35), 10, (23, 78, 116), (15, 47, 74), border=(56, 189, 248))
    icon(c, (250, 11), 15, (125, 231, 255), "clock")
    d.line([(268, 9), (268, 31)], fill=(56, 189, 248, 90))

    # BUILD 5.60 (concept C): three stacked cards, glyph chip on the left,
    # the EA prints ACCOUNT / EQUITY / FLOATING text inside them
    kpi_stack(c, 10, 46, 382, 54, GREEN, "donut")
    kpi_stack(c, 10, 106, 382, 58, BLUE, "curve")
    kpi_stack(c, 10, 170, 382, 50, VIOLET, "bars")

    # risk card (10,173 382x78)
    card(c, 10, 226, 382, 64)
    title_with_icon(c, 18, 231, "RISK LIMITS", (96, 165, 250), "shield", 13)

    # strategy card (10,258 382x198 / 382x258)
    card(c, 10, 256, 382, 300 + dy)
    title_with_icon(c, 18, 261, "STRATEGY MATRIX", (34, 211, 238), "grid", 13)

    # action card (10,463 382x126)

    # footer hairline
    hairlines(c, 18, W - 18, 604 + dy, (30, 46, 72))

    if big:
        name = "hud_halt_big.png" if halted else "hud_big.png"
    else:
        name = "hud_halt.png" if halted else "hud.png"
    c.save(os.path.join(OUT, name))
    return c

def make_hud_min(halted=False):
    W, H = HUD_W, 34
    acc = RED if halted else CYAN
    c = Image.new("RGB", (W, H), CHART_BG)
    glow(c, (2, 2, W - 2, H - 2), 12, acc, 110, 6)
    rrect(c, (1, 1, W - 1, H - 1), 12, SURF_TOP if not halted else (26, 14, 20),
          SURF_BOT if not halted else (18, 10, 15), border=acc, bw=2)
    lw = paste_logo_h(c, 17, (12, 9))
    d = ImageDraw.Draw(c, "RGBA")
    dtext(d, (16 + (lw + 7 if lw else 0), 10), "GOLD X9", F(SANS_B, 12), GOLD, tracking=0.8)
    c.save(os.path.join(OUT, "hud_halt_min.png" if halted else "hud_min.png"))
    return c

# ---- Profit Analyser panel ----------------------------------------------
PA_W, PA_SHORT, PA_FULL = 566, 250, 370
PA_COLS = [("DATE", 18, "l"), ("LOT", 136, "r"), ("TRADES", 194, "r"),
           ("$/TRADE", 266, "r"), ("PROFIT", 366, "r"), ("GAIN", 462, "r"), ("W/R", 552, "r")]

def make_pa(analytics=True):
    W = PA_W
    H = PA_FULL if analytics else PA_SHORT
    c = panel_shell(W, H, accent=VIOLET)
    d = ImageDraw.Draw(c, "RGBA")

    # header
    band = Image.new("RGB", (W - 6, 40), (18, 22, 44))
    c.paste(band, (3, 3), mask_rr((W - 6, 40), 16))
    d.line([(3, 43), (W - 3, 43)], fill=(48, 36, 82, 255))
    icon(c, (12, 8), 15, (167, 139, 250), "donut")
    dtext(d, (33, 9), "PROFIT ANALYSER", F(SANS_B, 13), WHITE, tracking=1.2)
    dtext(d, (14, 26), "LAST 5 TRADING DAYS  |  NEWEST FIRST", F(SANS, 8), MUTED, tracking=0.7)

    # column header strip (10,38 546x18)
    rrect(c, (10, 38, 556, 56), 8, (28, 33, 58), (22, 27, 48), border=(58, 46, 96))
    for label, x, al in PA_COLS:
        f = F(SANS_B, 8)
        tw = text_w(label, f, 0.7)
        dtext(d, (10 + x - tw if al == "r" else 10 + x, 42), label, f, (167, 139, 250), tracking=0.7)

    # 5 row frames + 5-day summary + analytics
    for i in range(5):
        y = 60 + i * 24
        rrect(c, (10, y, 556, y + 22), 7, CARD_HI if i % 2 == 0 else (21, 27, 43),
              CARD if i % 2 == 0 else (18, 23, 38), border=(36, 42, 66), gloss=False)
    # summary strip (10,186 546x40)
    rrect(c, (10, 186, 556, 226), 10, (26, 24, 56), (19, 18, 42), border=(76, 58, 130))
    q = 546 // 5
    for i in range(1, 5):
        d.line([(10 + i * q, 192), (10 + i * q, 220)], fill=(66, 54, 110, 255))

    if analytics:
        # analytics block (10,232 546x108)
        rrect(c, (10, 232, 556, 340), 10, CARD_HI, CARD, border=BORDER)
        d.rectangle([10, 232, 556, 234], fill=VIOLET)
        icon(c, (18, 236), 12, (167, 139, 250), "bars")
        dtext(d, (34, 238), "PERIOD ANALYTICS  (CLOSED EA TRADES)", F(SANS_B, 8), VIOLET, tracking=0.8)
        cols = [("NET", 0.36), ("TRADES", 0.48), ("W/L", 0.60), ("PF", 0.70),
                ("LONG/SHORT", 0.82), ("MAX DD", 1.0)]
        for label, frac in cols:
            xx = 10 + (546 - 8 if frac == 1.0 else int(546 * frac))
            f = F(SANS_B, 8)
            dtext(d, (xx - text_w(label, f), 252), label, f, MUTED, tracking=0.6)
        for i in range(4):
            y = 266 + i * 17
            rrect(c, (14, y, 552, y + 16), 6, (20, 26, 42), (18, 24, 39), gloss=False)
        dtext(d, (20, 344), "5D GAIN +0.00%   |   W/L 0/0   |   0 TRADING DAYS", F(SANS, 7), MUTED, tracking=0.4)

    name = "pa.png" if analytics else "pa_short.png"
    c.save(os.path.join(OUT, name))
    return c

def make_pa_min():
    W, H = PA_W, 34
    c = Image.new("RGB", (W, H), CHART_BG)
    glow(c, (2, 2, W - 2, H - 2), 12, VIOLET, 110, 6)
    rrect(c, (1, 1, W - 1, H - 1), 12, (18, 20, 40), (12, 14, 28), border=VIOLET, bw=2)
    ImageDraw.Draw(c, "RGBA").rectangle([1, 1, W - 2, 4], fill=VIOLET)
    c.save(os.path.join(OUT, "pa_min.png"))
    return c

# ---- Equity panel --------------------------------------------------------
EQ_W, EQ_H = 486, 250

def make_eq():
    W, H = EQ_W, EQ_H
    c = panel_shell(W, H, accent=GREEN)
    d = ImageDraw.Draw(c, "RGBA")
    band = Image.new("RGB", (W - 6, 42), (14, 28, 30))
    c.paste(band, (3, 3), mask_rr((W - 6, 42), 16))
    d.line([(3, 44), (W - 3, 44)], fill=(30, 74, 62, 255))
    icon(c, (11, 11), 14, (52, 211, 153), "curve")
    dtext(d, (30, 12), "EQUITY CURVE", F(SANS_B, 12), WHITE, tracking=1.1)
    dtext(d, (146, 17), "CLOSED TRADES", F(SANS, 8), (120, 200, 170), tracking=0.7)
    # chart well exactly where EQ canvas (462x168) is placed: ex+12, ey+34
    rrect(c, (10, 30, W - 10, 204), 10, (20, 24, 36), (16, 20, 30), border=(28, 58, 50), gloss=False)
    # stats row
    rrect(c, (10, 210, W - 10, 240), 10, (18, 28, 44), (14, 22, 36), border=BORDER)
    c.save(os.path.join(OUT, "eq.png"))
    return c

def make_eq_min():
    W, H = EQ_W, 34
    c = Image.new("RGB", (W, H), CHART_BG)
    glow(c, (2, 2, W - 2, H - 2), 12, GREEN, 110, 6)
    rrect(c, (1, 1, W - 1, H - 1), 12, (13, 30, 28), (10, 22, 21), border=GREEN, bw=2)
    ImageDraw.Draw(c, "RGBA").rectangle([1, 1, W - 2, 4], fill=(163, 230, 53))
    c.save(os.path.join(OUT, "eq_min.png"))
    return c

# ---- buttons -------------------------------------------------------------
BTN_H = 22
def make_button(caption, color, state, w, h=BTN_H, r=10, dark=CHART_BG):
    """state: n normal, h hover, p pressed"""
    if state == "h":
        top = tuple(min(255, int(v * 1.30 + 34)) for v in color)
        bot = tuple(min(255, int(v * 1.12 + 12)) for v in color)
    elif state == "p":
        top = tuple(int(v * 0.55) for v in color)
        bot = tuple(int(v * 0.40) for v in color)
    else:
        top = tuple(min(255, int(v * 1.05 + 8)) for v in color)
        bot = tuple(int(v * 0.78) for v in color)

    c = Image.new("RGB", (w, h), dark)
    rrect(c, (0, 0, w, h), r, top, bot, border=tuple(min(255, int(v * 1.35 + 20)) for v in color), bw=1,
          gloss=(state != "p"))
    d = ImageDraw.Draw(c, "RGBA")
    if state == "p":
        d.line([(3, 1), (w - 3, 1)], fill=(0, 0, 0, 120))
        d.rounded_rectangle([1, 1, w - 2, h - 2], r - 1, outline=(0, 0, 0, 60), width=1)
    elif state == "h":
        d.rounded_rectangle([1, 1, w - 2, h - 2], r - 1, outline=(255, 255, 255, 90), width=1)
    f = F(SANS_B, 8)
    tw = text_w(caption, f, 0.7)
    ty = (h - 11) // 2 + (1 if state == "p" else 0)
    dtext(d, ((w - tw) / 2, ty), caption, f, WHITE, tracking=0.7)
    return c

def slug(s):
    return s.lower().replace(" ", "_").replace("/", "").replace("-", "_")

BUTTONS = [
    ("PAUSE", AMBER), ("RESUME", GREEN), ("LVLS ON", BLUE), ("LVLS OFF", MUTED),
    ("CLS BUY", CYAN), ("CLS SELL", RED), ("DEL PEND", AMBER), ("CLOSE ALL", RED),
    ("BE ALL", BLUE), ("TRAIL", GREEN), ("SAVE HTML", AMBER), ("REFRESH", BLUE),
]
WIDE_BUTTONS = [("RESET HALT / RESUME", VIOLET, "reset_halt_resume"),
                ("RESET HALT  \u25cf  TRADE AGAIN", RED, "reset_halt_trade_again")]
PILLS = [("ALL", GREEN), ("TODAY", CYAN), ("HWM", BLUE), ("ALL_TIME", VIOLET)]

def build_buttons():
    made = []
    for cap, col in BUTTONS:
        for st in "nhp":
            img = make_button(cap, col, st, 87)
            p = os.path.join(OUT, f"btn_{slug(cap)}_{st}.png")
            img.save(p); made.append(p)
    # minimized HUD reset button (110x20)
    for st in "nhp":
        img = make_button("RESET HALT", VIOLET, st, 110, h=20, r=9)
        p = os.path.join(OUT, f"btn_reset_halt_{st}.png")
        img.save(p); made.append(p)
    for cap, col, nm in WIDE_BUTTONS:
        for st in "nhp":
            img = make_button(cap, col, st, 179, h=BTN_H, r=10)
            p = os.path.join(OUT, f"btn_{nm}_{st}.png")
            img.save(p); made.append(p)
    for cap, col, pw_ in (("ALL", GREEN, 42), ("TODAY", CYAN, 44), ("HWM", BLUE, 48)):
        for st in "nhp":
            img = make_button(cap, col, st, pw_, h=18, r=7)
            p = os.path.join(OUT, f"pill_{slug(cap)}_{st}.png")
            img.save(p); made.append(p)
    # tiny square min/max buttons
    for cap, w, tag in (("-", 22, "minus"), ("+", 22, "plus")):
        for st in "nhp":
            img = make_button(cap, (60, 72, 96), st, w, h=20, r=6)
            p = os.path.join(OUT, f"btn_{tag}_{st}.png")
            img.save(p); made.append(p)
    return made


# ---- strategy tiles (118x50) : 8 state variants --------------------------
CELL_STATES = {
    "buy":   ((34, 197, 94),  (16, 42, 40),  (12, 30, 29),  (40, 132, 118)),
    "trail": ((163, 230, 53), (16, 44, 42),  (12, 32, 31),  (46, 140, 128)),
    "be":    ((34, 211, 238), (16, 40, 52),  (11, 29, 39),  (32, 140, 170)),
    "sell":  ((239, 68, 68),  (48, 22, 33),  (34, 15, 24),  (158, 58, 76)),
    "salv":  ((245, 158, 11), (48, 22, 33),  (34, 15, 24),  (158, 58, 76)),
    "pend":  ((245, 158, 11), (46, 36, 22),  (32, 25, 15),  (152, 112, 38)),
    "wait":  ((120, 133, 158), (24, 34, 50), (17, 25, 38),  (48, 64, 92)),
    "off":   ((58, 66, 84),   (16, 22, 34),  (11, 16, 25),  (36, 42, 58)),
}

def make_cell(key, top, bg0, bg1, border, w=118, h=50, r=11):
    c = Image.new("RGB", (w, h), CARD)
    # soft outer ring so the tile sits on the card
    rrect(c, (0, 0, w, h), r, bg0, bg1, border=border, bw=1)
    d = ImageDraw.Draw(c, "RGBA")
    # top accent bar (clipped to the rounded shape)
    bar = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(bar).rectangle([0, 0, w - 1, 3], fill=top + (255,))
    c.paste(bar, (0, 0), bar.split()[3].point(lambda v: 255 if v else 0))
    mask = mask_rr((w, h), r).point(lambda v: 255 if v else 0)
    grad = Image.new("RGB", (w, h), CHART_BG)
    grad.paste(c, (0, 0))
    c.paste(grad, (0, 0), mask)
    d = ImageDraw.Draw(c, "RGBA")
    d.line([(r, 4), (w - r, 4)], fill=(255, 255, 255, 22))
    d.line([(r, h - 2), (w - r, h - 2)], fill=(0, 0, 0, 110))
    # faint inner glow under the accent
    gl = Image.new("L", (w, h), 0)
    ImageDraw.Draw(gl).rectangle([2, 3, w - 3, 12], fill=70)
    gl = gl.filter(ImageFilter.GaussianBlur(5))
    c.paste(Image.new("RGB", (w, h), top), (0, 0), gl.point(lambda v: int(v * 0.55)))
    # redraw border on top
    d.rounded_rectangle([0, 0, w - 1, h - 1], r, outline=border, width=1)
    return c

def build_cells():
    made = []
    for key, (top, bg0, bg1, bd) in CELL_STATES.items():
        img = make_cell(key, top, bg0, bg1, bd)
        p = os.path.join(OUT, f"cell_{key}.bmp".replace(".bmp", ".png"))
        img.save(p); made.append(p)
        # taller twins: 60 px (compact panel) and 80 px (big panel) - both carry
        # two orders per tile in the BUILD 5.54 layout
        for hh in (60, 70, 80, 96, 110):
            img2 = make_cell(key, top, bg0, bg1, bd, h=hh)
            p2 = os.path.join(OUT, f"cell{hh}_{key}.png")
            img2.save(p2); made.append(p2)
    return made

# ---- 3D progress bars ----------------------------------------------------
def build_bars():
    made = []
    W, H = 366, 9
    c = Image.new("RGB", (W, H), CARD)
    rrect(c, (0, 0, W, H), 4, (13, 19, 30), (17, 24, 37), border=(38, 54, 80), bw=1, gloss=False)
    d = ImageDraw.Draw(c, "RGBA")
    d.line([(3, 1), (W - 4, 1)], fill=(0, 0, 0, 150))     # inset top shadow
    d.line([(3, H - 2), (W - 4, H - 2)], fill=(255, 255, 255, 16))
    d.rounded_rectangle([1, 1, W - 2, H - 2], 3, outline=(0, 0, 0, 60), width=1)
    c.save(os.path.join(OUT, "bar_track.png")); made.append("bar_track")

    for name, col in (("green", (34, 197, 94)), ("blue", (59, 130, 246)),
                      ("amber", (245, 158, 11)), ("red", (239, 68, 68))):
        fw, fh = 362, 5
        f = Image.new("RGB", (fw, fh), CARD)
        hi = tuple(min(255, int(v * 1.45) + 22) for v in col)
        lo = tuple(int(v * 0.78) for v in col)
        rrect(f, (0, 0, fw, fh), 2, hi, lo, border=None, gloss=False)
        dd = ImageDraw.Draw(f, "RGBA")
        dd.line([(2, 0), (fw - 3, 0)], fill=(255, 255, 255, 120))
        f.save(os.path.join(OUT, f"bar_fill_{name}.png")); made.append(f"bar_fill_{name}")
    return made

# ----------------------------------------------------------------- preview
def draw_sample_hud_values(c):
    d = ImageDraw.Draw(c, "RGBA")
    monoB = F(MONO_B, 13); mono = F(MONO, 10); small = F(MONO, 9)
    vals = [((19, 53), "$2,148.83"), ((214, 53), "$2,152.40"),
            ((19, 107), "+$3.57"), ((214, 107), "+$29.96")]
    for (x, y), v in vals:
        d.text((x, y), v, font=monoB, fill=TXT)
    d.text((19, 70), "MGN $0.00 | FREE $2,152.40", font=small, fill=MUTED)
    d.text((214, 70), "HWM PEAK $2,151.02", font=small, fill=MUTED)
    d.text((19, 124), "+0.17% | 2/3 POS", font=small, fill=MUTED)
    d.text((214, 124), "14W / 5L (74%)", font=small, fill=MUTED)
    d.text((30, 148), "SPREAD 22/30", font=small, fill=MUTED)
    d.text((134, 148), "|  OCO:ON  |  CD:5m  |  EXP:4h", font=small, fill=MUTED)
    # risk meters
    for i, (lab, rem, col) in enumerate((("DAILY DD   1.24% / 10.00%", "$188.40", GREEN),
                                              ("HWM DD     3.10% / 50.00%", "$1,940.20", BLUE))):
        y = 200 + i * 27
        d.text((18, y), lab, font=mono, fill=TXT)
        tw = d.textlength("REM " + rem, font=mono)
        d.text((382 - tw - 18, y), "REM " + rem, font=mono, fill=col)
        c.paste(Image.open(os.path.join(OUT, "bar_track.png")), (18, y + 14))
        fw = int(362 * (0.124 if i == 0 else 0.062))
        fill_name = "bar_fill_green" if i == 0 else "bar_fill_blue"
        fi = Image.open(os.path.join(OUT, fill_name + ".png")).crop((0, 0, max(3, fw + 2), 5))
        c.paste(fi, (20, y + 16))
    d.text((168, 263), "9/9 ACTIVE", font=F(SANS_B, 8), fill=CYAN)
    # strategy grid 3x3 (18,282 cell 118x50 gap 6)
    for i in range(9):
        cx = 18 + (i % 3) * (118 + 6)
        cy = 282 + (i // 3) * (50 + 6)
        st = ["BUY", "WAIT", "SELL", "PEND", "BE", "WAIT", "TRAIL", "BUY", "OFF"][i]
        key = {"BUY": "buy", "SELL": "sell", "PEND": "pend", "BE": "be",
               "TRAIL": "trail", "WAIT": "wait", "OFF": "off"}[st]
        col = {"BUY": GREEN, "SELL": RED, "PEND": AMBER, "BE": CYAN,
               "TRAIL": (163, 230, 53), "WAIT": MUTED, "OFF": (90, 96, 112)}[st]
        c.paste(Image.open(os.path.join(OUT, f"cell_{key}.png")), (cx, cy))
        d.text((cx + 7, cy + 7), f"S{i+1} M15", font=F(MONO_B, 9), fill=TXT)
        d.text((cx + 7, cy + 21), st, font=F(SANS_B, 9), fill=col)
        d.text((cx + 7, cy + 36), ("+$1.24" if st in ("BUY", "BE", "TRAIL") else
                                   ("-$0.00" if st == "SELL" else "IDLE")), font=F(MONO, 8), fill=MUTED)
    # footer
    d.text((18, 569), "MAGIC: 909090  |  LOT 0.01  |  HIGH profile", font=small, fill=MUTED)
    tw = d.textlength("RISK GUARD ARMED", font=F(MONO_B, 9))
    d.text((382 - tw - 18, 569), "RISK GUARD ARMED", font=F(MONO_B, 9), fill=GREEN)
    d.text((176, 11), "LIVE", font=F(SANS_B, 10), fill=GREEN)
    tw = d.textlength("14:32:08", font=F(MONO_B, 11))
    d.text((354 - tw, 10), "14:32:08", font=F(MONO_B, 11), fill=(125, 231, 255))
    d.text((300, 13), "14:32:08", font=F(MONO, 9), fill=MUTED)

def draw_sample_pa_values(c, analytics=True):
    d = ImageDraw.Draw(c, "RGBA")
    monoB = F(MONO_B, 10); mono = F(MONO, 10); tiny = F(MONO, 8)
    tw = d.textlength("ALL TIME +$1,948.83 (+974.42%)", font=F(MONO_B, 10))
    d.text((556 - 42 - tw, 12), "ALL TIME +$1,948.83 (+974.42%)", font=F(MONO_B, 10), fill=GREEN)
    rows = [("2026.11.27", "0.31", "14", "+$2.14", "+$29.96", "+1.42%", "79%"),
            ("2026.11.26", "0.29", "11", "-$1.62", "-$17.85", "-0.85%", "55%"),
            ("2026.11.25", "0.27", "16", "+$3.90", "+$62.40", "+3.02%", "81%"),
            ("2026.11.24", "0.25", "9", "+$0.61", "+$5.49", "+0.27%", "67%"),
            ("2026.11.21", "0.24", "12", "-$2.63", "-$31.56", "-1.52%", "50%")]
    for i, r in enumerate(rows):
        y = 63 + i * 24
        d.text((28, y), r[0], font=mono, fill=TXT)
        for x, v, col in ((136, r[1], TXT), (194, r[2], TXT), (266, r[3], GREEN if r[3][0] == "+" else RED),
                          (366, r[4], GREEN if r[4][0] == "+" else RED), (462, r[5], GREEN if r[5][0] == "+" else RED),
                          (552, r[6], GREEN)):
            d.text((x - d.textlength(v, font=mono), y), v, font=mono, fill=col)
    strip = [("5D NET", "+$48.20", GREEN), ("5D TRADES", "62", TXT), ("5D $/TRADE", "+$0.78", GREEN),
             ("5D W/R", "71% 44W", GREEN), ("5D LOT", "1.36", TXT)]
    for i, (lab, val, col) in enumerate(strip):
        x = 20 + i * 109
        d.text((x, 191), lab, font=F(SANS_B, 8), fill=MUTED)
        d.text((x, 203), val, font=F(MONO_B, 11), fill=col)
    if analytics:
        periods = [("TODAY", "+$29.96", "14", "11/3", "1.85", "8/6", "-$12.40"),
                   ("THIS WEEK", "+$62.10", "38", "28/10", "1.52", "21/17", "-$41.20"),
                   ("THIS MONTH", "+$118.44", "96", "71/25", "1.38", "54/42", "-$88.65"),
                   ("TOTAL", "+$1,948.83", "1875", "1431/444", "1.31", "1043/832", "-$202.93")]
        for i, p in enumerate(periods):
            y = 268 + i * 17
            d.text((20, y), p[0], font=F(SANS_B, 9), fill=TXT if i < 3 else WHITE)
            xs = [196, 262, 327, 382, 447, 538]
            for x, v, col in zip(xs, p[1:], (GREEN, TXT, GREEN, GREEN, TXT, RED)):
                d.text((x - d.textlength(v, font=F(MONO, 9)), y), v, font=F(MONO, 9), fill=col)

def draw_sample_eq(bg, ex, ey):
    """Mock closed-trade curve + stats inside the equity canvas (12,34 / 462x168)."""
    d = ImageDraw.Draw(bg, "RGBA")
    cx, cy, cw, ch = ex + 12, ey + 34, 462, 168
    # inner canvas
    bg.paste(Image.new("RGB", (cw, ch), (20, 24, 36)), (cx, cy))
    d.rectangle([cx, cy, cx + cw - 1, cy + ch - 1], outline=(54, 60, 78))
    for g in range(5):
        y = cy + 24 + int(g * (ch - 44) / 4)
        for x in range(cx + 8, cx + cw - 58, 6):
            d.line([(x, y), (x + 3, y)], fill=(35, 41, 58))
    import random
    random.seed(3)
    pts = []
    v = 0.42
    for i in range(120):
        v += random.uniform(-0.022, 0.030)
        v = min(0.92, max(0.10, v))
        pts.append((cx + 8 + int(i * (cw - 66) / 119), cy + ch - 20 - int(v * (ch - 44))))
    d.line(pts, fill=(38, 166, 154), width=2, joint="curve")
    d.text((cx + 22, cy + 4), "CLOSED EQ", font=F(MONO_B, 9), fill=(163, 230, 53))
    d.text((cx + 110, cy + 4), "HWM", font=F(MONO, 9), fill=(247, 166, 0))
    tw = d.textlength("+974.42% | PF 1.31", font=F(MONO_B, 9))
    d.text((cx + cw - 8 - tw, cy + 4), "+974.42% | PF 1.31", font=F(MONO_B, 9), fill=(34, 197, 94))
    # stats card (EA: ex+12, ey+210, 462x30 - 4 columns)
    cols = [("NET GAIN", "+$1,948.83", GREEN), ("ROI", "+974.42%", GREEN),
            ("MAX DD", "22.03%", RED), ("WIN RATE", "76.3%", CYAN)]
    for i, (lab, val, col) in enumerate(cols):
        x = ex + 20 + i * 115
        d.text((x, ey + 213), lab, font=F(SANS_B, 7), fill=MUTED)
        d.text((x, ey + 224), val, font=F(MONO_B, 9), fill=col)
        if i:
            d.line([(ex + 12 + i * 115, ey + 215), (ex + 12 + i * 115, ey + 235)], fill=BORDER)

# ----------------------------------------------------------------- main
def main():
    make_hud(False); make_hud(True); make_hud_min(False); make_hud_min(True)
    make_hud(False, True); make_hud(True, True)
    make_pa(True); make_pa(False); make_pa_min()
    make_eq(); make_eq_min()
    made = build_buttons() + build_cells() + build_bars()

    # -------- preview: real-size panels on a mock chart
    W, H = 1360, 780
    bg = Image.new("RGB", (W, H), CHART_BG)
    d = ImageDraw.Draw(bg)
    # fake candles
    import random
    random.seed(7)
    px, price = 470, 300.0
    for i in range(78):
        o = price
        c_ = o + random.uniform(-26, 28)
        hi = max(o, c_) + random.uniform(3, 16)
        lo = min(o, c_) - random.uniform(3, 16)
        col = (8, 153, 129) if c_ > o else (242, 54, 69)
        d.line([(px, 700 - hi), (px, 700 - lo)], fill=col, width=1)
        d.rectangle([px - 3, 700 - max(o, c_), px + 3, 700 - min(o, c_)], fill=col)
        px += 11
        price = c_

    hud = Image.open(os.path.join(OUT, "hud.png"))
    hud_dyn = hud.copy(); draw_sample_hud_values(hud_dyn)
    bg.paste(hud_dyn, (0, 0))

    pa = Image.open(os.path.join(OUT, "pa.png"))
    pa_dyn = pa.copy(); draw_sample_pa_values(pa_dyn)
    bg.paste(pa_dyn, (W - PA_W, 0))

    eq = Image.open(os.path.join(OUT, "eq.png"))
    ex, ey = W - EQ_W, H - EQ_H
    bg.paste(eq, (ex, ey))
    draw_sample_eq(bg, ex, ey)

    # buttons inside the action card
    def btn(cap, state):
        return Image.open(os.path.join(OUT, f"btn_{slug(cap)}_{state}.png"))
    row1 = [("PAUSE", "h"), ("LVLS ON", "n"), ("CLS BUY", "n"), ("CLS SELL", "p")]
    row2 = [("DEL PEND", "n"), ("CLOSE ALL", "h"), ("BE ALL", "n"), ("TRAIL", "n")]
    for r, row in enumerate((row1, row2)):
        for i, (cap, st) in enumerate(row):
            bg.paste(btn(cap, st), (18 + i * 92, 486 + r * 27))
    bg.paste(Image.open(os.path.join(OUT, "btn_reset_halt_resume_n.png")), (18, 540))
    bg.paste(btn("SAVE HTML", "n"), (202, 540))
    bg.paste(btn("REFRESH", "n"), (294, 540))
    # minimize buttons
    bg.paste(Image.open(os.path.join(OUT, "btn_minus_n.png")), (372, 8))
    bg.paste(Image.open(os.path.join(OUT, "btn_minus_n.png")), (W - 30, 8))
    bg.paste(Image.open(os.path.join(OUT, "btn_plus_n.png")), (W - 30, H - 27))
    for cap, x_off, wd, st in (("ALL", -178, 42, "h"), ("TODAY", -132, 44, "n"), ("HWM", -84, 48, "n")):
        bg.paste(Image.open(os.path.join(OUT, f"pill_{slug(cap)}_{st}.png")), (W + x_off, H - EQ_H + 8))

    bg.save(os.path.join(BLD, "ui_preview.png"))

    # -------- button state sheet (normal / hover / pressed)
    caps = [("PAUSE", AMBER), ("RESUME", GREEN), ("LVLS ON", BLUE), ("CLS BUY", CYAN),
            ("CLS SELL", RED), ("DEL PEND", AMBER), ("CLOSE ALL", RED), ("BE ALL", BLUE),
            ("TRAIL", GREEN), ("SAVE HTML", AMBER), ("REFRESH", BLUE), ("RESET HALT / RESUME", VIOLET)]
    CW, CH = 300, 96
    sheet = Image.new("RGB", (3 * CW + 40, len(caps) * CH + 30), CHART_BG)
    ds = ImageDraw.Draw(sheet)
    for i, (cap, col) in enumerate(caps):
        y = 20 + i * CH
        ds.text((14, y + 30), cap, font=F(SANS_B, 10), fill=MUTED)
        for j, st in enumerate("nhp"):
            nm = "reset_halt_resume" if cap.startswith("RESET HALT /") else (
                 "reset_halt_trade_again" if cap.startswith("RESET HALT ") else slug(cap))
            img = Image.open(os.path.join(OUT, f"btn_{nm}_{st}.png"))
            sheet.paste(img, (120 + j * (CW - 100), y + 34))
    sheet.save(os.path.join(BLD, "ui_buttons_sheet.png"))
    print("hud/pa/eq panels +", len(made), "button states written to assets/ui")
    print("preview ->", os.path.join(BLD, "ui_preview.png"))

if __name__ == "__main__":
    main()
