#!/usr/bin/env python3
"""BUILD 5.48 proof — the square frame: top strip + left HUD + right analyser +
bottom equity card + live chart in the middle."""
import importlib.util
import sys

from PIL import Image, ImageDraw

spec = importlib.util.spec_from_file_location("prev", "tools/make_preview_v525.py")
P = importlib.util.module_from_spec(spec)
sys.modules["prev"] = P
spec.loader.exec_module(P)
M = P.M

CW = 1283
W, H = 1362, 653
TOP_X, TOP_Y, TOP_H, PA_Y = 406, 8, 78, 8

P.main(W, H, "frame_a.png", cw_used=CW)
P.main(W, H - (PA_Y - TOP_Y), "frame_b.png", cw_used=CW)

base = Image.open("build/frame_a.png").convert("RGB")
short = Image.open("build/frame_b.png").convert("RGB")

_, _, eq_x, eq_y, pa_x, pa_w, pa_h, rows, pitch, foot_y, eq_w = P.layout(W, H, cw_plot=CW)
col = short.crop((pa_x, 0, pa_x + pa_w, short.height))
ImageDraw.Draw(base).rectangle([pa_x, 0, pa_x + pa_w, H], fill=(19, 23, 34))   # wipe the old column
base.paste(col, (pa_x, PA_Y))

d = ImageDraw.Draw(base, "RGBA")
tw = pa_x - 12 - TOP_X

# ---- top strip
d.rectangle([TOP_X, TOP_Y, TOP_X + tw, TOP_Y + TOP_H], fill=(17, 27, 44), outline=(33, 51, 78))
d.rectangle([TOP_X, TOP_Y, TOP_X + tw, TOP_Y + 1], fill=M.CYAN)
d.text((TOP_X + 12, TOP_Y + 7), "Z9 DZ-Trader PRO", font=M.F(M.SANS_B, 9), fill=(233, 196, 106))
d.text((TOP_X + 12, TOP_Y + 23), "AMAZIGH GOLD ENGINE", font=M.F(M.SANS, 6), fill=M.MUTED)
cx = TOP_X + 186
d.text((cx, TOP_Y + 8), "2026.12.04", font=M.F(M.MONO_B, 8), fill=(255, 255, 255))
d.text((cx, TOP_Y + 19), "15:24:07", font=M.F(M.MONO_B, 11), fill=(233, 196, 106))
d.text((cx + 104, TOP_Y + 9), "LONDON/NY", font=M.F(M.SANS_B, 8), fill=M.TXT)
d.text((cx + 104, TOP_Y + 23), "SPREAD 42", font=M.F(M.MONO, 7), fill=M.MUTED)

# ---- row 2: ORDER EXECUTION pad (BUILD 5.56)
pad = ["PAUSE", "LVLS", "CLS BUY", "CLS SELL", "DEL PEND", "CLOSE ALL",
       "BE ALL", "TRAIL", "RESET", "SAVE", "REFRESH"]
pb_w, pb_h, pb_gap = 38, 22, 4
pb_y = TOP_Y + TOP_H - pb_h - 6
for i, cap in enumerate(pad):
    px = TOP_X + 8 + i * (pb_w + pb_gap)
    d.rounded_rectangle([px, pb_y, px + pb_w, pb_y + pb_h], radius=7, fill=(22, 32, 52), outline=(52, 70, 100))
    fw = d.textlength(cap, font=M.F(M.SANS_B, 6))
    d.text((px + (pb_w - fw) / 2, pb_y + 8), cap, font=M.F(M.SANS_B, 6), fill=M.TXT)

bx = TOP_X + tw - (5 * 24 + 4 * 4) - 8
for i, cap in enumerate(("-", "+", "<", ">", "|")):
    x = bx + i * 28
    col_fg = M.CYAN if cap == "|" else M.TXT
    d.rounded_rectangle([x, TOP_Y + 10, x + 24, TOP_Y + 30], radius=8, fill=(22, 32, 52), outline=(52, 70, 100))
    fw = d.textlength(cap, font=M.F(M.SANS_B, 9))
    d.text((x + (24 - fw) / 2, TOP_Y + 14), cap, font=M.F(M.SANS_B, 9), fill=col_fg)

base.save("build/v548_frame_1362x653.png")
print("saved build/v548_frame_1362x653.png | PA %dx%d at (%d,%d) | strip %dx%d"
      % (pa_w, short.height - 48, pa_x, PA_Y, tw, TOP_H))
