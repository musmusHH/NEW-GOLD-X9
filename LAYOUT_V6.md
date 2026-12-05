# V6 — "GOLD X9 PRO" two-row dashboard (supersedes concept C)

Reference image: `assets/ref/Z9_REF_1568x888.png` (file is 1672×941; all numbers below are in
that native 1672×941 space — divide by 1.224 for a 1366-wide chart, or use the ratios).

## 1. What changed vs 5.6x

| | 5.6x (concept C) | V6 (this reference) |
|---|---|---|
| Row 1 | HUD column full height (left) | **Left control panel** + **Profit Analyser** side by side |
| Row 2 | Equity bottom-centre + Analyser right full height | **Equity Curve** (left) + **Strategy Matrix** (right) |
| Strip | order buttons in the top strip | order buttons **inside** the left panel ("ORDER CONTROL") |
| Countdown | text near candle | small card top-right (`M15 COUNTDOWN`) |

Everything is a two-row grid: `row1 = 0.47 * H`, `row2 = 0.53 * H`, 14 px outer margin, 18 px gutter.

## 2. Palette (sampled + eye-matched from the reference)

| token | hex | use |
|---|---|---|
| PAGE_BG | `#050D16` | chart backdrop behind cards |
| CARD_BG | `#0A1421` | every panel body |
| CARD_BG_2 | `#0C1728` | matrix tiles |
| CARD_EDGE | `#16283D` | 1 px card border |
| CARD_EDGE_SOFT | `#101E2E` | tile border |
| GOLD | `#E8B84B` | logo, `GOLD X9`, key numbers |
| GOLD_DIM | `#A8842F` | rules, icon strokes |
| CYAN | `#35D0C0` | equity/balance values, chart line |
| TEAL_FILL | `#123A3A` @40 % | area under the equity line |
| PURPLE | `#8B5CF6` | `PROFIT ANALYSER` bullets, `STRATEGY MATRIX` glyph |
| GREEN | `#22C55E` | profit, BUY, up bias |
| RED | `#EF4444` | loss, SELL, down bias |
| TXT | `#E6EDF7` | primary text |
| MUTED | `#7C8CA4` | labels, table headers |
| WHITE | `#FFFFFF` | table body values that are neither profit nor loss |

## 3. Geometry (1672×941) → ratios

```
margin            14
gutter            18
row1              y 15 .. 438   (h 423)
row2              y 467 .. 928  (h 461)

LEFT PANEL        x 14   .. 519   (w 505)  y 15 .. 438
  header          0 .. 96     (logo 44 + GOLD X9 PRO LIVE + XAUUSD·M15·ATR)
  kpi rows        100 .. 185  BALANCE / EQUITY / FLOATING / TODAY (28 px each, icon 16)
  risk box        190 .. 400  two columns: RISK & PERFORMANCE (left) | values (right)
  order control   405 .. 438  BUY / SELL / CLOSE ALL / PAUSE / gear

PROFIT ANALYSER   x 538  .. 1658  (w 1120) y 15 .. 438
  title row       0 .. 46     purple glyph + PROFIT ANALYSER + UPDATED time
  three sub-cards inside: daily table (538..1024) | summary (1030..1306) | period (1312..1658)
  daily table: 7 columns  DATE TRADES WINS LOSSES NET P/L PIPS ROI, header 26, row 26, TOTAL row

COUNTDOWN CARD    x 1440 .. 1658  y 8 .. 60  (TOP-RIGHT, overlaps row1 corner)

EQUITY CURVE      x 14   .. 775   (w 761)  y 467 .. 928
  side stats col  x 26..240 (NET PROFIT, ROI, START BAL, CURRENT EQ, ABS DD, MAX DD, PF)
  plot            x 250..744, y 500..860   gold/cyan line + area + faint grid
  tf pills        y 890..918  M1 M5 M15 M30 H1 H4 D1 W1 MN + ALL (active = gold border)
  right mini box  y 876..928  TRADES / WIN RATE / AVG PIPS

STRATEGY MATRIX   x 787  .. 1658  (w 871)  y 467 .. 928
  title row       0..46  purple glyph + STRATEGY MATRIX + LIVE STATES
  3×3 tiles       tile w = (871-2*10-2*18)/3 ≈ 271, tile h = (461-46-2*10-2*18)/3 ≈ 110
  tile content    number badge, name (11 px bold), TREND value + BIAS arrow,
                  TRADES / P&L / WIN RATE micro-labels
```

## 4. Assets to regenerate (new set, `assets/bmp_v6/`)

1. `v6_logo.bmp` 44×44 — shield + X9 crown mark, gold, transparent-free (dark bg).
2. `v6_ico_balance|equity|floating|today.bmp` 16×16 — coins / trend / wave / calendar, gold stroke.
3. `v6_card_edge.bmp` — 1 px border tile (stretchable) for every panel.
4. `v6_title_pa.bmp`, `v6_title_mx.bmp` — glyph chips (four dots / grid) purple.
5. `v6_tile_hi.bmp` — 9-slice tile background (radius 6) for the matrix.
6. `v6_pill_on|off.bmp` — timeframe pill 46×24 (gold border vs soft border).
7. `v6_btn_buy|sell|close|pause|gear.bmp` — 96×30 buttons, gold/green/red/neutral.
8. `v6_bias_up|down|flat.bmp` 12×12 arrows.

All 24-bit BMP, no alpha, no PNG.

## 5. Build plan (one pack per step so each can be compile-checked)

| build | content |
|---|---|
| 6.00 | this spec + reference + new asset generator + mock at 1366×768 for approval |
| 6.01 | layout engine: two-row grid, all four cards placed, empty bodies |
| 6.02 | left panel: header, 4 KPI rows, risk box, order control |
| 6.03 | profit analyser: daily table + summary + period analytics |
| 6.04 | equity curve: side stats, plot, pills, mini box |
| 6.05 | strategy matrix: 3×3 tiles, badges, bias arrows |
| 6.06 | countdown card + strip cleanup + clipping pass at every listed resolution |

Nothing in 5.6x is removed until 6.01 lands, so the user always has a working EA.
