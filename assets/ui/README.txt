GOLD X9 - UI SKIN PACK (BUILD 5.23)
===================================

IMPORTANT: MetaTrader 4 loads only **BMP** bitmaps for OBJ_BITMAP_LABEL.
PNG files show up as EMPTY boxes - that is why this pack ships .bmp files.
The ready-to-install .bmp files are in  assets/bmp/  (and inside the ZIP pack).

INSTALL
  1. Copy every file from assets/bmp/ into:  <terminal data>\MQL4\Images\
     (MetaTrader 4 -> File -> Open Data Folder -> MQL4 -> Images)
     No sub-folder is needed - the EA looks in the Images root by default.
  2. EA inputs:
        InpUseImageSkin    = true
        InpSkinFolder      = ""        (empty = Images root)
        InpSkinExt         = ".bmp"
        InpSkinButtonHover = true
  3. Re-attach the EA / change timeframe so the bitmaps load.

FILES (75 bitmaps)
  hud.bmp / hud_halt.bmp            402x600  left command panel
  hud_min.bmp / hud_halt_min.bmp    402x34   minimized
  pa.bmp 566x370 / pa_short.bmp 566x250 / pa_min.bmp 566x34   Profit Analyser
  eq.bmp 486x250 / eq_min.bmp 486x34                          equity panel
  btn_<name>_n|h|p.bmp              normal / hover / pressed button states
  btn_reset_halt*.bmp               reset-halt buttons (110x20 and 179x22)
  pill_all|today|hwm_*.bmp          42/44/48 x 18 filter pills

  assets/ui/*.png  = same artwork as PNG (design sources / previews only).
  Regenerate everything:  python3 tools/make_ui_assets.py  then re-run the
  PNG->BMP conversion (see tools/make_bmp.py).
