GOLD X9 - UI SKIN PACK (BUILD 5.22)
===================================

INSTALL
  1. Copy this whole folder to:   <terminal data>\MQL4\Images\GoldX9\
     (MetaTrader 4 -> File -> Open Data Folder -> MQL4 -> Images -> New folder "GoldX9")
  2. In the EA inputs set:  InpUseImageSkin = true
  3. Restart the EA (change timeframe or re-attach) so the bitmaps load.

FILES
  hud.png            402x600   left command panel background (header, cards,
                               section titles, KPI labels baked in)
  hud_halt.png       402x600   same, red border when the risk guard halts
  hud_min.png        402x34    minimized left panel
  hud_halt_min.png   402x34    minimized + halted (red)
  pa.png             566x370   Profit Analyser panel incl. period analytics block
  pa_short.png       566x250   Profit Analyser without the analytics block
  pa_min.png         566x34    minimized Profit Analyser
  eq.png             486x250   equity curve panel frame
  eq_min.png         486x34    minimized equity panel
  btn_<name>_n.png   normal button state
  btn_<name>_h.png   hover state  (brighter + white rim)
  btn_<name>_p.png   pressed state (darker + inset shadow)
  btn_reset_halt_*   110x20  (minimized HUD), btn_reset_halt_resume_* / 
                     btn_reset_halt_trade_again_*  179x22 (full HUD)
  pill_all|today|hwm_*.png      equity filter pills (42/44/48 px wide)

  Every image is OPAQUE and baked against the EA chart colour #131722 or the
  card colour #111C2E, so MT4 renders it 1:1 without alpha problems.

WHAT IS BAKED vs WHAT STAYS AS MQL4 TEXT
  baked  : logo, panel frames, rounded corners, bevels, glows, card frames,
           section titles, column headers, KPI labels, button captions
  MQL4   : every changing number and status (balance, equity, floating P/L,
           spreads, DD %, strategy state, daily rows, period analytics,
           countdown, time) - drawn as OBJ_LABEL on top of the bitmaps.

Regenerate everything with:  python3 tools/make_ui_assets.py
