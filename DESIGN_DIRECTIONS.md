# ⵓⵔⴻⵖ9 DZ-Trader PRO — DESIGN DIRECTIONS

Three complete creative directions for the **square frame** interface
(panels on all four sides, live MT4 chart in the middle).

Everything below respects the frozen geometry agreed for **1366 × 768**:
client area `1362 × 653`, MT4 plot width `1283`, shared bottom line `y = 653`,
HUD `402` wide, equity card `486 × 250`, analyser column `371` wide at `x = 904`.
No coordinate in this document asks the EA to move a panel it already places.

---

## 0. THE FRAME THAT ALL THREE CONCEPTS SHARE

The square frame is built **around** the four existing blocks: the HUD becomes
the left spine, the Equity Curve the bottom plinth, the Profit Analyser the right
spine, and one **new thin top strip** closes the square. The live chart keeps
the middle.

```
              x=0        402            900      1275     1362
        ┌──────────────┬──────────────────────────────┬────────┐
 y=8    │              │  TOP STRIP  1362? no: 494×46 │        │
        │              ├──────────────────────────────┤        │
        │   HUD 402    │                              │  PA    │
        │   full       │   LIVE MT4 CHART (window)    │  371   │
        │   height     │   494 × 349                  │        │
        │              │   + 5 control buttons        │        │
 y=403  │              ├──────────────────────────────┤        │
        │              │  EQUITY CURVE  486 × 250     │        │
 y=653  └──────────────┴──────────────────────────────┴────────┘
```

| Region | X | Y | W | H | Status |
|---|---|---|---|---|---|
| Left spine (HUD) | 0 | 8 | 402 | 645 | exists |
| **Top strip (new)** | 406 | 8 | 494 | **46** | new panel |
| Chart window | 406 | 54 | 494 | 349 | live chart |
| Bottom plinth (Equity) | 406 | 403 | 486 | 250 | exists |
| Right spine (Analyser) | 904 | 8 | 371 | 645 | exists |
| Gap column | 892…904 | 403…653 | 12 | 250 | filler / seam |

**Top strip content** (new, 494 × 46): brand sigil + `ⵓⵔⴻⵖ9` wordmark on the left,
date in white + time in gold in the centre (moved out of the HUD header), and on
the right `LIVE` dot, session tag (`LDN / NY / ASIA`) and the spread chip.
The HUD header then keeps only the `PRO` badge and the minimise control.

**Chart control bar** (inside the chart window, bottom-right, floating):
five 24 × 20 buttons with 4 px gaps = `128 × 20`, docked at `x 862…990`… clamped
to `x 852…980`, `y 372…392`, on a 60 % black plate:
`⤢` zoom out · `⤡` zoom in · `◀` back · `▶` forward · `⌖` centre.
They call `CHART_SCALE`, `ChartNavigate()`, `CHART_AUTOSCROLL` on the **real**
chart — no simulated candles, ever.

---

## 1. TIFINAGH GOLD — *heritage meets institution*

**Promise:** “The gold standard, written in our own alphabet.”

### Palette
| Token | Hex | Role |
|---|---|---|
| void | `#0B0D12` | chart + panel background |
| slab | `#12151C` | panel body |
| hairline | `#C8A24A` | 1 px frames, seams, dividers |
| gold | `#E9C46A` | wordmark, clock, key figures |
| deep gold | `#8A6A22` | gradient shadow side, inactive |
| parchment | `#EDE6D6` | primary text |
| muted | `#8C8578` | captions |
| profit | `#2FA66B` | positive numbers only |
| loss | `#C0453C` | negative numbers only |

### Treatment
- Panels are **flat stone slabs**: 1 px gold hairline, 0 px glow, radius 10.
- One Tifinagh glyph per panel corner as a **10 % opacity 14 px watermark**:
  `ⵓ` left, `ⵔ` top, `ⴻ` right, `ⵖ` bottom — the four “directions” of the frame.
- Header bands are 26 px, uppercase, letter-spaced +1.2 px, separated by a
  single gold hairline (no fills).
- Buttons: gold hairline outline, transparent fill; pressed = 12 % gold wash.
- No neon, no gradients except a 6 % vertical fall-off inside slabs.

### Asset impact
`hud_top/body/cap`, `cell_*`, `cell70_*`, `eq`, `eq_min`, `pill_*`, `btn_*`,
`tf_*`, `tfc_*`, `bar_*` all regenerated flat; **new**: `top_strip.bmp`
(494 × 46), `chartbtn_*` (24 × 20 × 5), `chartplate.bmp` (128 × 20).
Vector panels (analyser on this screen) inherit the palette automatically.

---

## 2. SAHARA TERMINAL — *matte black glass, amber light*

**Promise:** “A trading desk that looks like a cockpit at dawn in the desert.”

### Palette
| Token | Hex | Role |
|---|---|---|
| night | `#08090B` | background |
| glass | `#101317` | panel body |
| seam | `#F59E0B` @ 35 % | 2 px structural seams between panels |
| amber | `#F59E0B` | accents, active states, clock |
| sand | `#D9B26A` | secondary highlights |
| ivory | `#F2F4F7` | text |
| slate | `#7C8794` | captions |
| up | `#22C55E` | positive |
| down | `#EF4444` | negative |

### Treatment
- Four **monoliths** with 8 px radius and a 2 px amber seam where two panels
  meet — the frame reads as one machined object.
- Corner **camera brackets** (14 px, 2 px amber) around the chart window: it
  looks through a viewfinder.
- Panel headers: amber 3 px left tab + uppercase 9 px, no underline.
- Buttons: dark glass, amber text, hover = amber 18 % wash, pressed = inset 1 px.
- The chart window gets a 1 px inner `#000` shadow line to look recessed.

### Asset impact
Same file set as concept 1 plus **`bracket_tl/tr/bl/br.bmp`** (16 × 16 × 4) and
`seam_v.bmp` / `seam_h.bmp` (2 px). Tiles get a 3 px amber state tab instead of
the current dot+wash.

---

## 3. AURUM GRID — *engineering blueprint*

**Promise:** “Nine strategies, one coordinate system.”

### Palette
| Token | Hex | Role |
|---|---|---|
| base | `#0E1118` | background |
| grid | `#FFFFFF` @ 4 % | 8 px graph paper over panel bodies |
| frame | `#E9C46A` | structural 1 px |
| cyan | `#22D3EE` | data / info (kept from today) |
| green | `#22C55E` | positive |
| red | `#EF4444` | negative |
| amber | `#F59E0B` | pending / clock |
| violet | `#8B5CF6` | analyser identity (kept) |
| text | `#E8F0FC` | primary |

### Treatment
- Panels: **graph-paper bodies** (4 % white 8 px grid), gold 1 px outer frame,
  cyan 1 px inner keyline — technical drawing feel.
- Section captions prefixed with a Tifinagh glyph and a 1 px tick:
  `ⵖ RISK LIMITS`, `ⵔ STRATEGY MATRIX`, `ⵓ ORDER EXECUTION`.
- Tiles show a small **coordinate label** (`D1-03`) top-right instead of a dot.
- Chart window framed by a 1 px cyan keyline; the five controls sit in a pill
  with cyan glyphs.
- Keeps every colour the EA already prints → least risk, easiest QA.

### Asset impact
Same file set; adds `grid_tile.bmp` (8 × 8, seamless) tiles into
`hud_body`, `pa_body`, `eq`.

---

## 4. WHAT NEVER CHANGES (all three)

| Frozen | Note |
|---|---|
| every coordinate & size in the geometry table | § 0 |
| 119 asset names + exact pixel sizes | see `GOLD_X9_AI_UI_PROMPT.md` |
| n / h / p button states, 8 tile states | state count is code |
| text zones stay quiet | 8 px mono runs over the art |
| the EA source (`Gold_X9_EA_*.mq4`) | no layout function is touched unless a new region is added (top strip, chart controls) |

**The only additions any concept needs in code:**
1. a top strip renderer (5 text objects + 1 bitmap),
2. a chart-control renderer (5 buttons + click handlers calling `ChartNavigate`
   / `CHART_SCALE` / `CHART_AUTOSCROLL`),
3. the new bitmaps listed per concept.

Everything else is art.

---

## 5. LOGO

Delivered as `brand/uregh9_logo_lockup.png` — two-line lockup:
`ⵓⵔⴻⵖ9` set in Tifinagh above `DZ-TRADER PRO` in letter-spaced small caps,
with the gold sigil above the wordmark. The Tifinagh line is typeset with a real
Tifinagh-capable face (DejaVu), not generated, so the glyphs are always correct.
