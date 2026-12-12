//+------------------------------------------------------------------+
//|                                            Gold_X9_EA_MT4-v4.60_MagmaWarRoom_LPanel.mq4 |
//|                                    Copyright 2026, Gold X9 System |
//|                                   Gold Multi-Strategy Breakout EA |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Gold X9 System"
#property link      "https://example.com"
#property version   "5.34"
#property strict
#property description "Gold X9 Multi-Strategy Breakout EA for MetaTrader 4"
#property description "BUILD 5.28 - Aurum Command dark bitmap dashboard with live EA-rendered simulator"

//--- Embedded Aurum Command bitmap assets; keep the BMPs in MQL4\Images\GoldX9_Aurum when compiling.
#resource "\\Images\\GoldX9_Aurum\\aurum_bg.bmp"
#resource "\\Images\\GoldX9_Aurum\\aurum_logo.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_close_all_wide_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_close_all_wide_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_close_all_wide_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_be_all_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_be_all_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_be_all_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_close_all_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_close_all_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_close_all_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_cls_buy_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_cls_buy_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_cls_buy_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_cls_sell_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_cls_sell_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_cls_sell_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_del_pend_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_del_pend_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_del_pend_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_lvls_off_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_lvls_off_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_lvls_off_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_lvls_on_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_lvls_on_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_lvls_on_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_pause_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_pause_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_pause_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_refresh_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_refresh_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_refresh_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_reset_halt_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_reset_halt_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_reset_halt_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_resume_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_resume_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_resume_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_save_html_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_save_html_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_save_html_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_trail_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_trail_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_trail_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\pill_all_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\pill_all_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\pill_all_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\pill_all_a.bmp"
#resource "\\Images\\GoldX9_Aurum\\pill_today_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\pill_today_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\pill_today_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\pill_today_a.bmp"
#resource "\\Images\\GoldX9_Aurum\\pill_hwm_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\pill_hwm_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\pill_hwm_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\pill_hwm_a.bmp"

//--- BUILD 5.29: chart-control deck resources
#resource "\\Images\\GoldX9_Aurum\\tf_m1_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m1_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m1_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m1_a.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m5_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m5_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m5_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m5_a.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m15_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m15_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m15_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m15_a.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m30_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m30_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m30_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_m30_a.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_h1_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_h1_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_h1_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_h1_a.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_h4_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_h4_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_h4_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_h4_a.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_d1_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_d1_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_d1_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\tf_d1_a.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_zoomout_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_zoomout_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_zoomout_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_zoomin_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_zoomin_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_zoomin_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_panup_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_panup_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_panup_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_pandown_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_pandown_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_pandown_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_jumpleft_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_jumpleft_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_jumpleft_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_stepleft_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_stepleft_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_stepleft_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_stepright_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_stepright_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_stepright_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_jumpright_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_jumpright_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_jumpright_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_follow_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_follow_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_follow_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_reset_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_reset_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\ctl_reset_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\toggle_live_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\toggle_live_a.bmp"
#resource "\\Images\\GoldX9_Aurum\\toggle_live_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\deck_bg.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_minus_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_minus_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_minus_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_plus_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_plus_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_plus_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_reset_halt_resume_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_reset_halt_resume_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_reset_halt_resume_p.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_reset_halt_trade_again_n.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_reset_halt_trade_again_h.bmp"
#resource "\\Images\\GoldX9_Aurum\\btn_reset_halt_trade_again_p.bmp"


//--- Enums
enum ENUM_LOT_SIZING
  {
   LOT_FIXED         = 1, // Fixed Lots
   LOT_TIERED        = 2, // Tiered Lot Sizing (1-100)
   LOT_RISK_FACTOR   = 3, // Risk Scale Factor (Legacy %)
   LOT_TRUE_RISK_PCT = 4, // True % Risk by SL Distance
   LOT_COMPOUND      = 5  // Compound Ladder (each account doubling = +1 step)
  };

enum ENUM_TRADE_FREQ
  {
   FREQ_EXTREMELY_LOW = 1, // Strategies 1-3 (D1)
   FREQ_LOW           = 2, // Strategies 1-5 (D1 + H4 + H1)
   FREQ_MODERATE      = 3, // Strategies 1-7 (D1 + H4 + H1)
   FREQ_HIGH          = 4, // Strategies 1-8 (D1 + H4 + H1)
   FREQ_VERY_HIGH     = 5, // All 9 Strategies (D1 + H4 + H1 + M15)
   FREQ_MANUAL        = 6  // Manual Selection Below
  };

//--- Sub-Strategy Configuration Struct
struct SubStrategyConfig
  {
   int               id;
   string            name;
   string            short_name;
   ENUM_TIMEFRAMES   tf;
   int               fractal_left;
   int               fractal_right;
   double            buy_offset_pct;
   double            sell_offset_pct;
   double            stop_loss_pct;
   double            take_profit_pct;
   double            breakeven_trigger_pct;
   double            breakeven_lock_pct;
   double            trailing_trigger_pct;
   double            trailing_dist_pct;
   double            max_trailing_pct;
   double            salvage_trigger_pct;
   double            salvage_target_pct;
   double            risk_weight;
   bool              active;
  };

//--- Per-Strategy Runtime Cache
struct StrategyRuntime
  {
   datetime          last_bar_time;
   double            cached_swing_high;
   double            cached_swing_low;
   bool              cached_valid;
   datetime          last_close_time;
  };

//--- In-Panel Equity Curve Sample Struct
struct EquityPoint
  {
   datetime          time;
   double            balance;
   double            equity;
   double            hwm;
  };

//--- Profit Analyser Tracker Daily Row Struct
struct DailyProfitRow
  {
   int               day_id;       // YYYYMMDD
   double            lots;         // Total closed lots
   double            profit;       // Net realized P/L (profit + swap + comm)
   double            gain_pct;     // Daily % gain vs day start balance
   double            start_balance;// Balance at the start of the day
   int               trades;       // Closed trades in the day (wins + losses + flat)
   int               wins;         // Winning closed trades
   int               losses;       // Losing closed trades
   double            win_rate;     // Daily win rate %
  };

//--- Profit Analyser period aggregates (TODAY / WEEK / MONTH / TOTAL)
struct PeriodStat
  {
   int               trades;
   int               wins;
   int               losses;
   int               longs;
   int               shorts;
   double            net;
   double            gp;           // Gross profit
   double            gl;           // Gross loss (absolute)
   double            cum;          // Running cumulative within the period
   double            peak;         // Cumulative peak
   double            dd;           // Max drawdown inside the period (money)
   double            best;
   double            worst;
   double            lots;
  };

//--- Input Parameters
extern string           InpHeader0             = "=== 0. Visual Dashboard Panel (Aurum Command) ===";
extern bool             InpShowPanel           = true;           // Enable Left Command HUD Panel
extern bool             InpShowEquityPanel     = true;           // Enable In-Panel Equity Curve Widget
extern bool             InpShowProfitPanel     = true;           // Enable Profit Analyser Tracker Panel
extern bool             InpEnableNeonEffect    = true;           // Enable Solid Raised + Neon Glow Style
extern bool             InpShowSwingLines      = true;           // Draw Fractal Swing Lines on Chart
extern bool             InpApplyChartTheme     = true;           // Apply TradingView Slate Chart Theme on Init
extern color            InpPanelBgColor        = C'20,24,36';    // Panel Background Color (#141824)
extern color            InpPanelCardColor      = C'28,34,50';    // Inner Card Background Color (#1C2232)
extern color            InpPanelHeaderColor    = C'41,98,255';   // Panel Primary Accent Color (#2962FF)
extern color            InpPanelTextColor      = C'232,240,252'; // Primary Text Color (#E8F0FC)
extern color            InpPanelMutedColor     = C'145,158,180'; // Muted Label Color (#919EB4)
extern int              InpPanelX              = 0;              // Left Panel X Position (Pixels)
extern int              InpPanelY              = 0;              // Left Panel Y Position (Pixels)
extern int              InpEqPanelMarginX      = 0;              // Right Panels Right Margin (Pixels)
extern int              InpEqPanelMarginY      = 0;              // Equity Panel Bottom Margin (Pixels)
extern int              InpPaPanelY            = 0;              // Profit Analyser Top Y Position (Pixels)
extern bool             InpPaShowPeriodStats   = true;           // Profit Analyser: Day/Week/Month/Total Analytics Block
extern bool             InpShowCandleCountdown = true;           // Candle Countdown Box (Solid Raised, Follows Current Candle)
extern double           InpUiTextScale         = 1.35;           // Dashboard Text Scale (0.8 - 2.0)
extern string           InpHeader0b            = "--- Image Skin (3D Bitmap UI) ---";
extern bool             InpUseImageSkin        = false;          // Use Image Skin (copy assets to MQL4\Images\GoldX9 first)
extern string           InpSkinFolder          = "";             // Sub-folder inside MQL4\Images ("" = Images root)
extern string           InpSkinExt             = ".bmp";          // Skin File Format (.bmp is native for MT4)
extern bool             InpSkinButtonHover     = true;           // Highlight Buttons on Mouse Hover
extern bool             InpUseAtelierDashboard = false;          // Use the dark Aurum Command image dashboard and live simulator
extern color            InpCountdownBgColor    = C'20,24,36';    // Countdown Box Background
extern color            InpCountdownTextColor  = C'0,230,200';   // Countdown Box Accent / Digits Color

extern string           InpHeader1             = "=== 1. Trade Setup ===";
extern int              InpMagicNumber         = 909090;         // EA Base Magic Number
extern string           InpTradeComment        = "Gold_X9_MT4";    // Order Comment
extern double           InpMaxSpreadPoints     = 100.0;          // Max Allowed Spread (Points)
extern int              InpSlippagePoints      = 30;             // Max Slippage (Points)
extern int              InpFractalMaxSearch    = 200;            // Max Lookback Bars for Swing Points
extern bool             InpCancelOppositePend  = true;           // OCO: Cancel Opposite Pending on Fill
extern int              InpCooldownMinutes     = 5;              // Re-entry Cooldown After Close (Min)
extern int              InpMaxOpenPositions    = 3;              // Max Concurrent Open Positions (0=Unlimited)
extern double           InpMinOrderSpacingPct  = 0.05;           // Min Price Spacing Between Same-Side Orders (%)

extern string           InpHeader2             = "=== 2. Strategy Activation ===";
extern ENUM_TRADE_FREQ  InpTradeFrequency      = FREQ_VERY_HIGH; // Frequency Profile
extern bool             InpRunStrategy1        = true;           // Run Strategy 1 (D1 Swing 25/3)
extern bool             InpRunStrategy2        = true;           // Run Strategy 2 (D1 Swing 15/3)
extern bool             InpRunStrategy3        = true;           // Run Strategy 3 (D1 Swing 7/2)
extern bool             InpRunStrategy4        = true;           // Run Strategy 4 (H4 Trend 12/8)
extern bool             InpRunStrategy5        = true;           // Run Strategy 5 (H1 Room 10/6)
extern bool             InpRunStrategy6        = true;           // Run Strategy 6 (H1 Room 8/5)
extern bool             InpRunStrategy7        = true;           // Run Strategy 7 (H1 Leash 6/4)
extern bool             InpRunStrategy8        = true;           // Run Strategy 8 (H1 Scalp 5/3)
extern bool             InpRunStrategy9        = true;           // Run Strategy 9 (M15 Scalp 5/5)

extern string           InpHeader3             = "=== 3. Money Management ===";
extern ENUM_LOT_SIZING  InpLotSizingMethod     = LOT_FIXED;      // Lot Sizing Method
extern int              InpTieredLotsValue     = 50;             // Tiered Meter (1-100)
extern double           InpFixedLotSize        = 0.01;           // Fixed Lot Size
extern double           InpRiskScaleFactor     = 1.0;            // Risk Scale / True Risk (%)
extern double           InpMaxLotCap           = 50.0;           // Maximum Lot Cap Per Order

extern string           InpHeader3b            = "--- Compound Ladder (LOT_COMPOUND) ---";
extern double           InpCompoundBaseLot     = 0.01;           // Starting Lot of the Ladder
extern double           InpCompoundStepLot     = 0.01;           // Lot Added at Every Account Doubling
extern double           InpCompoundStartBalance= 0.0;            // Ladder Base Balance (0 = Auto: Balance at First Run)
extern double           InpCompoundDownBufferPct = 3.0;          // Step-Down Buffer (% Below Level Before Reducing)
extern bool             InpCompoundPersist     = true;           // Remember Base/Level Across Restarts

extern string           InpHeader4             = "=== 4. Risk Safeguards ===";
extern double           InpMaxDailyDDPercent   = 10.0;           // Max Daily Equity Drawdown (%)
extern double           InpMaxTotalDDPercent   = 50.0;           // Max Total/HWM Equity Drawdown (%)
extern bool             InpEnableRandomizer    = false;          // Prop Firm Randomizer Offsets
extern int              InpRandomMaxPoints     = 15;             // Random Point Variation (+/- Points)
extern double           InpPendingExpiryHours  = 4.0;            // Pending Order Expiration (Hours)
extern double           InpMinClearancePct     = 0.02;           // Min Clearance from Swing %

extern string           InpHeader5             = "=== 5. HTML Backtest Report ===";
extern bool             InpGenerateHtmlReport  = true;           // Write HTML report when Tester finishes
extern string           InpHtmlReportName      = "GoldX9_Backtest"; // HTML report file name (no extension)
extern bool             InpHtmlCsvExport       = true;           // Also export ALL trades to CSV
extern string           InpHtmlStressPoints    = "10,25,50";     // Slippage stress levels (points)

extern string           InpHeader6             = "=== 6. Analysis Filters (from 11-month study) ===";
extern string           InpDisableStrategies   = "2,3,9";        // Hard-disable strategies by number (e.g. 2,3,9)
extern string           InpBlockHours          = "11,12,19";     // Blocked entry hours, server time (e.g. 11,12,19)
extern double           InpMaxLossPerTradeUSD  = 14.0;           // Hard money stop per trade in account currency (0=OFF)

//--- Equity Curve & Profit Analyser Constants
#define EQ_MAX_POINTS    500
#define EQ_PANEL_W       486
#define EQ_PANEL_H       250
#define EQ_BMP_W         462
#define EQ_BMP_H         168
#define PA_PANEL_W       566
#define PA_ROWS_SHOWN    5
#define PA_AN_BLOCK_H    108
#define PA_SHORT_H       (PA_ROWS_SHOWN * 24 + 130)
#define PA_FULL_H        (PA_SHORT_H + PA_AN_BLOCK_H + 12)
#define PA_PERIODS       4

//--- BUILD 5.25: one common bottom line for every panel (tile-asset layout)
#define PA_HEAD_H        60        // profit analyser header slice
#define PA_FOOT_H        190       // summary strip + analytics + footnote slice
#define PA_BODY_TILE     96        // seam-free body tile height
#define HUD_TOP_H        586       // main panel content slice
#define HUD_BODY_TILE    96
#define HUD_CAP_H        18
#define LAYOUT_GAP       12

#define CD_PREFIX        "GoldX9_CD_"
#define SKIN_BTN_MAX     40

//--- Global Variables
SubStrategyConfig m_strategies[9];
bool              m_hour_blocked[24];   // Analysis filter: blocked entry hours (server time)
int               m_blocked_count = 0;  // Number of blocked hours parsed at init
StrategyRuntime   m_runtime[9];
EquityPoint       m_eq_points[EQ_MAX_POINTS];
int               m_eq_count             = 0;
int               m_eq_closed_trades     = 0;
int               m_last_history_total   = -1;
bool              m_eq_dirty             = true;
double            m_eq_start_balance     = 0.0;
int               m_eq_filter_mode       = 0;     // 0=ALL, 1=TODAY
bool              m_eq_show_hwm          = true;
bool              m_eq_minimized         = false;
uint              m_eq_pixels[];
string            m_eq_res_name          = "";
uint              m_atelier_pixels[];
uint              m_atelier_scaled_chart[];
uint              m_atelier_equity_pixels[];
uint              m_atelier_scaled_equity[];
string            m_atelier_res_name     = "";
string            m_atelier_equity_res_name = "";
uint              m_atelier_bg_source[];
uint              m_atelier_bg_pixels[];
uint              m_atelier_logo_pixels[];
int               m_atelier_bg_source_w  = 0;
int               m_atelier_bg_source_h  = 0;
int               m_atelier_bg_width     = 0;
int               m_atelier_bg_height    = 0;
int               m_atelier_logo_size    = 0;
string            m_atelier_bg_res_name  = "";
string            m_atelier_logo_res_name = "";
string            m_atelier_btn_res_name[SKIN_BTN_MAX];
string            m_atelier_btn_asset[SKIN_BTN_MAX];
int               m_atelier_btn_bitmap_w[SKIN_BTN_MAX];
int               m_atelier_btn_bitmap_h[SKIN_BTN_MAX];
uint              m_atelier_btn_pixels[];
bool              m_atelier_asset_error_logged = false;
bool              m_atelier_scales_saved = false;
long              m_atelier_prev_price_scale = 1;
long              m_atelier_prev_date_scale = 1;
DailyProfitRow    m_pa_days[];
int               m_pa_day_count         = 0;
int               m_pa_last_hist         = -1;
datetime          m_pa_last_day          = 0;
bool              m_pa_built             = false;
int               m_rep_tickets[];
datetime          m_rep_ct[];
datetime          m_rep_ot[];
double            m_rep_net[];
double            m_rep_lots[];
double            m_rep_dur[];
int               m_rep_type[];
int               m_rep_magic[];
int               m_rep_n               = 0;
int               m_rep_hist_seen       = -1;
int               m_rep_other_sym       = 0;
int               m_rep_bad_magic       = 0;
int               m_rep_pending         = 0;
int               m_rep_hist_total      = 0;
uint              m_rep_snap_ms         = 0;
double            m_comp_base            = 0.0;   // Compound ladder: base balance of the current ladder
int               m_comp_level           = 0;     // Compound ladder: current step (0 = base lot)

//--- Image skin registry (bitmap buttons + hover / pressed states)
string            m_sk_btn_name[SKIN_BTN_MAX];
string            m_sk_btn_slug[SKIN_BTN_MAX];
int               m_sk_btn_x[SKIN_BTN_MAX];
int               m_sk_btn_y[SKIN_BTN_MAX];
int               m_sk_btn_w[SKIN_BTN_MAX];
int               m_sk_btn_h[SKIN_BTN_MAX];
int               m_sk_btn_n            = 0;
int               m_sk_hover            = -1;
string            m_sk_last_click       = "";
uint              m_sk_last_click_ms    = 0;
string            m_sk_press            = "";
uint              m_sk_press_ms         = 0;
bool              m_sk_clean            = false;
bool              m_pa_minimized         = false;
double            m_pa_total_lots        = 0.0;
double            m_pa_total_profit      = 0.0;
double            m_pa_total_gain_pct    = 0.0;
int               m_pa_total_wins        = 0;
int               m_pa_total_losses      = 0;
PeriodStat        m_pa_period[PA_PERIODS];   // 0=TODAY 1=WEEK 2=MONTH 3=TOTAL
bool              m_pp_built             = false;
int               m_pp_hist              = -1;
datetime          m_pp_day               = 0;
int               m_last_chart_w         = 0;
int               m_last_chart_h         = 0;

//--- BUILD 5.29: simulator viewport state driven by the chart-control deck
int               m_sim_tf                = 2;      // 0..6 = M1 M5 M15 M30 H1 H4 D1
int               m_sim_bars              = 110;    // visible bars (40..220)
int               m_sim_shift             = 0;      // bars scrolled back from live
int               m_sim_yoff              = 0;      // vertical pan inside the canvas
bool              m_sim_live              = true;   // follow the newest bar
#define SIM_TICKS        6
#define SIM_MAX_LVL      24
double            m_sim_tick_p[SIM_TICKS];
int               m_sim_tick_y[SIM_TICKS];
double            m_sim_tick_t[SIM_TICKS];
int               m_sim_tick_x[SIM_TICKS];
int               m_sim_tick_n          = 0;
double            m_sim_lvl_p[SIM_MAX_LVL];
int               m_sim_lvl_y[SIM_MAX_LVL];
int               m_sim_lvl_kind[SIM_MAX_LVL];   // 0 buystop 1 sellstop 2 buy 3 sell 4 sl 5 tp
double            m_sim_lvl_n           = 0;
int               m_sim_last_y          = -1;
double            m_sim_plot_hi         = 0.0;
double            m_sim_plot_lo         = 0.0;
int               m_sim_plot_top        = 14;
int               m_sim_plot_bottom     = 360;

//--- 5.25 shared layout (recomputed on every chart change)
int               m_lay_bot             = 0;     // common bottom line of HUD / EQ / PA
int               m_lay_hud_h           = 600;
int               m_lay_eq_x            = 0;
int               m_lay_eq_y            = 0;
int               m_lay_pa_x            = 0;
int               m_lay_pa_w            = PA_PANEL_W;
int               m_lay_pa_h            = 0;
int               m_lay_pa_rows         = 5;
double            m_lay_pa_pitch        = 24.0;
int               m_lay_cw             = 0;     // chart size the layout was built for
int               m_lay_ch             = 0;
string            m_sig_hud            = "";    // geometry signatures: a change
string            m_sig_pa             = "";    // wipes the panel before redrawing
string            m_sig_eq             = "";    // (kills stale / duplicated panels)

//--- 5.25 countdown card that rides the live price line
double            m_cd_y                = -1.0;  // smoothed Y (px)
int               m_cd_x                = -1;
double            m_initial_daily_equity = 0.0;
double            m_peak_equity          = 0.0;
datetime          m_last_day_bar         = 0;
bool              m_daily_halted         = false;
bool              m_total_halted         = false;
bool              m_user_paused          = false;
bool              m_panel_minimized      = false;
bool              m_show_swing_lines     = true;
datetime          m_last_panel_update    = 0;
string            m_gv_prefix            = "";

//--- GUI Object Prefixes
#define GUI_PREFIX    "GoldX9_GUI_"
#define GUI_EQ_PREFIX "GoldX9_EQ_"
#define GUI_PA_PREFIX "GoldX9_PA_"
#define SWING_PREFIX  "GoldX9_SWING_"

//--- Solid Raised Neon Pro Theme Colors (100% MT4-safe RGB)
#define CLR_POSITIVE      C'0,235,160'    // #00EBA0 Neon Bull Emerald
#define CLR_NEGATIVE      C'255,46,91'    // #FF2E5B Neon Bear Crimson
#define CLR_WARNING       C'255,184,0'    // #FFB800 Neon Amber
#define CLR_INFO          C'56,189,248'   // #38BDF8 Neon Sky Cyan
#define CLR_LIME          C'0,255,163'    // #00FFA3 Electric Equity Emerald
#define CLR_CYAN          C'0,229,255'    // #00E5FF Electric Neon Cyan
#define CLR_ORANGE        C'255,168,0'    // #FFA800 Salvage Neon Amber
#define CLR_MUTED         C'145,158,180'  // #919EB4 Muted Slate
#define CLR_WHITE         C'255,255,255'  // #FFFFFF Pure White
#define CLR_CARD2         C'34,41,60'     // #22293C Raised Sub-Card Surface
#define CLR_ROW_ALT       C'24,30,45'     // #181E2D Table Alternate Row
#define CLR_BORDER        C'58,72,102'    // #3A4866 Crisp Raised Slate Border
#define CLR_BTN_BG        C'32,39,58'     // #20273A Raised Button Surface
#define CLR_BTN_BORDER    C'0,170,210'    // #00AAD2 Subtle Neon Button Border
#define CLR_BTN_RED       C'68,20,34'     // #441422 Kill Button BG
#define CLR_BTN_RED_BD    C'255,46,91'    // #FF2E5B Neon Kill Button Border
#define CLR_BTN_RED_FG    C'255,110,138'  // #FF6E8A Kill Button Text
#define CLR_BTN_RST_BG    C'14,66,58'     // #0E423A Reset Halt Active BG
#define CLR_BTN_RST_HALT  C'120,24,48'    // #781830 Reset Halt Alert BG
#define CLR_TRACK_BG      C'14,18,28'     // #0E121C Sunken Meter Track BG
#define CLR_CANVAS_BG     C'16,20,32'     // #101420 Equity Canvas BG
#define CLR_BUY_BTN_FG    C'56,189,248'   // #38BDF8 Close Buy Text
#define CLR_SELL_BTN_FG   C'255,95,130'   // #FF5F82 Close Sell Text

//--- Multi-Layer Native MQL4 Neon Halo Colors
#define CLR_NEON_CYAN      C'0,229,255'   // #00E5FF Outer HUD Neon Tube
#define CLR_NEON_CYAN_MID  C'0,148,188'   // Mid Cyan Glow Rim
#define CLR_NEON_CYAN_DIM  C'10,58,82'    // Outer Cyan Halo
#define CLR_NEON_CORE_CYN  C'198,248,255' // Inner Cyan Filament

#define CLR_NEON_GRN       C'0,255,163'   // #00FFA3 Equity Neon Tube
#define CLR_NEON_GRN_MID   C'0,168,112'   // Mid Emerald Glow Rim
#define CLR_NEON_GRN_DIM   C'10,64,50'    // Outer Emerald Halo
#define CLR_NEON_CORE_GRN  C'200,255,234' // Inner Emerald Filament

#define CLR_NEON_RED       C'255,46,91'   // #FF2E5B Halt/Loss Neon Tube
#define CLR_NEON_RED_MID   C'175,30,65'   // Mid Red Glow Rim
#define CLR_NEON_RED_DIM   C'72,18,34'    // Outer Red Halo
#define CLR_NEON_CORE_RED  C'255,198,214' // Inner Red Filament

#define CLR_NEON_VIO       C'168,85,247'  // #A855F7 Profit Analyser Neon Tube
#define CLR_NEON_VIO_MID   C'118,52,186'  // Mid Violet Glow Rim
#define CLR_NEON_VIO_DIM   C'48,22,82'    // Outer Violet Halo
#define CLR_NEON_CORE_VIO  C'236,214,255' // Inner Violet Filament

//+------------------------------------------------------------------+
//| Analysis filters: "2,3,9" / "11,12,19" CSV parsing                |
//+------------------------------------------------------------------+
bool CsvHasInt(string csv, int value)
  {
   int    len = StringLen(csv);
   string tok = "";
   for(int i = 0; i <= len; i++)
     {
      string ch = (i < len) ? StringSubstr(csv, i, 1) : ",";
      if(ch == "," || ch == ";" || ch == " " || ch == "|" || ch == "/")
        {
         if(StringLen(tok) > 0)
           {
            if((int)StringToInteger(tok) == value)
               return true;
            tok = "";
           }
        }
      else
         tok = tok + ch;
     }
   return false;
  }

//+------------------------------------------------------------------+
//| Parse a CSV int list into an array (returns element count)        |
//+------------------------------------------------------------------+
int ParseCsvInts(string csv, int &out[])
  {
   ArrayResize(out, 0);
   int    len = StringLen(csv);
   int    cnt = 0;
   string tok = "";
   for(int i = 0; i <= len; i++)
     {
      string ch = (i < len) ? StringSubstr(csv, i, 1) : ",";
      if(ch == "," || ch == ";" || ch == " " || ch == "|" || ch == "/")
        {
         if(StringLen(tok) > 0)
           {
            ArrayResize(out, cnt + 1);
            out[cnt] = (int)StringToInteger(tok);
            cnt++;
            tok = "";
           }
        }
      else
         tok = tok + ch;
     }
   return cnt;
  }

//+------------------------------------------------------------------+
//| Apply strategy disable list + hour blacklist (called from OnInit) |
//+------------------------------------------------------------------+
void ApplyAnalysisFilters()
  {
   for(int h = 0; h < 24; h++)
      m_hour_blocked[h] = false;
   m_blocked_count = 0;
   for(int h = 0; h < 24; h++)
     {
      if(CsvHasInt(InpBlockHours, h))
        {
         m_hour_blocked[h] = true;
         m_blocked_count++;
        }
     }

   string dis = "";
   for(int i = 1; i <= 9; i++)
     {
      if(!CsvHasInt(InpDisableStrategies, i))
         continue;
      m_strategies[i - 1].active = false;
      dis = dis + ((StringLen(dis) > 0) ? "," : "") + "S" + IntegerToString(i);
     }

   if(!IsOptimization())
     {
      string s_dis = "none", s_hrs = "none", s_stop = "OFF";
      if(StringLen(dis) > 0)          s_dis = dis;
      if(m_blocked_count > 0)         s_hrs = InpBlockHours;
      if(InpMaxLossPerTradeUSD > 0.0) s_stop = "$" + DoubleToString(InpMaxLossPerTradeUSD, 2);
      Print("Gold X9 analysis filters -> disabled=[", s_dis, "] blocked hours=[", s_hrs,
            "] money stop=", s_stop, " pending expiry=", DoubleToString(InpPendingExpiryHours, 1),
            "h slippage=", IntegerToString(InpSlippagePoints), "pts");
     }
  }

//+------------------------------------------------------------------+
//| Is the current server hour blacklisted for new entries?           |
//+------------------------------------------------------------------+
bool IsEntryHourBlocked()
  {
   if(m_blocked_count <= 0)
      return false;
   int h = TimeHour(TimeCurrent());
   if(h < 0 || h > 23)
      return false;
   return m_hour_blocked[h];
  }

//+------------------------------------------------------------------+
//| Blocked hours: remove leftover EA pendings so they cannot fill    |
//+------------------------------------------------------------------+
void CancelPendingsInBlockedHours()
  {
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(OrderSymbol() != Symbol()) continue;
      int mg = OrderMagicNumber();
      if(mg <= InpMagicNumber || mg > InpMagicNumber + 9) continue;
      int t = OrderType();
      if(t == OP_BUY || t == OP_SELL) continue;
      bool del_ok = OrderDelete(OrderTicket());
      if(!del_ok) { /* pending already filled or gone - nothing to do */ }
     }
  }

//+------------------------------------------------------------------+
//| Hard money stop: close any EA position whose P/L breaches the cap |
//+------------------------------------------------------------------+
void EnforceMoneyStop()
  {
   if(InpMaxLossPerTradeUSD <= 0.0)
      return;
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(OrderSymbol() != Symbol()) continue;
      int mg = OrderMagicNumber();
      if(mg <= InpMagicNumber || mg > InpMagicNumber + 9) continue;
      int t = OrderType();
      if(t != OP_BUY && t != OP_SELL) continue;
      double pl = OrderProfit() + OrderSwap() + OrderCommission();
      if(pl > -InpMaxLossPerTradeUSD) continue;

      double px  = (t == OP_BUY) ? NormalizeDouble(Bid, Digits) : NormalizeDouble(Ask, Digits);
      double lot = OrderLots();
      int    tk  = OrderTicket();
      double cap = InpMaxLossPerTradeUSD;
      if(OrderClose(tk, lot, px, InpSlippagePoints, (t == OP_BUY) ? clrOrangeRed : clrDeepSkyBlue))
        {
         if(!IsOptimization())
            Print("Gold X9 money stop: closed #", tk, " P/L=", DoubleToString(pl, 2),
                  " (cap -", DoubleToString(cap, 2), ")");
        }
     }
  }

//+------------------------------------------------------------------+
//| Solid Raised Neon Pro: 3-layer neon halo (pure MT4 objects)       |
//| Layer1 = OBJ_BITMAP outer dim glow, Layer2 = OBJ_BITMAP mid glow |
//| Layer3 = OBJ_BITMAP_LABEL bright core stroke, Layer4 = fill body  |
//+------------------------------------------------------------------+
void CreateNeonHalo(string prefix, string label, int x0, int y0, int w, int h,
                    color core, color mid, color dim, string label_text = "")
  {
   string p1 = prefix + "_dim";
   string p2 = prefix + "_mid";
   string p3 = prefix + "_core";
   string p4 = prefix;

   ObjectDelete(_ChartID, p1);
   ObjectDelete(_ChartID, p2);
   ObjectDelete(_ChartID, p3);
   ObjectDelete(_ChartID, p4);

   int ww = w + 12, hh = h + 12;
   ObjectCreate(_ChartID, p1, OBJ_BITMAP, 0, 0, x0 - 6, y0 - 6, x0 - 6 + ww, y0 - 6 + hh, dim);
   ObjectSetInteger(_ChartID, p1, OBJPROP_BACKCOLOR, dim);
   ObjectSetInteger(_ChartID, p1, OBJPROP_BACK, true);
   ObjectSetInteger(_ChartID, p1, OBJPROP_CORNER, OBJ_CORNER_UPPERLEFT);

   ObjectCreate(_ChartID, p2, OBJ_BITMAP, 0, 0, x0 - 3, y0 - 3, x0 - 3 + w + 6, y0 - 3 + h + 6, mid);
   ObjectSetInteger(_ChartID, p2, OBJPROP_BACKCOLOR, mid);
   ObjectSetInteger(_ChartID, p2, OBJPROP_BACK, true);
   ObjectSetInteger(_ChartID, p2, OBJPROP_CORNER, OBJ_CORNER_UPPERLEFT);

   ObjectCreate(_ChartID, p3, OBJ_BITMAP_LABEL, 0, 0, x0, y0, x0 + w, y0 + h, core);
   ObjectSetInteger(_ChartID, p3, OBJPROP_BACKCOLOR, core);
   ObjectSetInteger(_ChartID, p3, OBJPROP_BACK, true);
   ObjectSetInteger(_ChartID, p3, OBJPROP_CORNER, OBJ_CORNER_UPPERLEFT);

   ObjectCreate(_ChartID, p4, OBJ_BITMAP_LABEL, 0, 0, x0, y0, x0 + w, y0 + h, core);
   ObjectSetInteger(_ChartID, p4, OBJPROP_BACKCOLOR, core);
   ObjectSetInteger(_ChartID, p4, OBJPROP_BACK, true);
   ObjectSetInteger(_ChartID, p4, OBJPROP_CORNER, OBJ_CORNER_UPPERLEFT);

   if(StringLen(label_text) > 0)
     {
      ObjectSetString(_ChartID, p4, OBJPROP_TEXT, label_text);
     }
   ObjectSetInteger(_ChartID, p3, OBJPROP_HIDDEN, true);
   ObjectSetInteger(_ChartID, p4, OBJPROP_HIDDEN, false);
   ObjectSetInteger(_ChartID, p4, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(_ChartID, p4, OBJPROP_BACK, true);
   ObjectSetInteger(_ChartID, p4, OBJPROP_CORNER, OBJ_CORNER_UPPERLEFT);
   return;
  }

//+------------------------------------------------------------------+
//| Create or update a hollow raised card rectangle (neon stroke)    |
//+------------------------------------------------------------------+
void CreateOrUpdateRect(string name, int x0, int y0, int w, int h,
                        color bg_color, color border_color = CLR_BORDER,
                        bool bg = true, bool selectable = false)
  {
   ObjectDelete(_ChartID, name);
   ObjectCreate(_ChartID, name, OBJ_BITMAP_LABEL, 0, 0, x0, y0, x0 + w, y0 + h, border_color);
   ObjectSetInteger(_ChartID, name, OBJPROP_BACKCOLOR, bg_color);
   ObjectSetInteger(_ChartID, name, OBJPROP_BACK, bg);
   ObjectSetInteger(_ChartID, name, OBJPROP_CORNER, OBJ_CORNER_UPPERLEFT);
   ObjectSetInteger(_ChartID, name, OBJPROP_COLOR, border_color);
   ObjectSetInteger(_ChartID, name, OBJPROP_STYLE, STYLE_DOT);
   ObjectSetInteger(_ChartID, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(_ChartID, name, OBJPROP_HIDDEN, false);
   ObjectSetInteger(_ChartID, name, OBJPROP_SELECTABLE, selectable);
   return;
  }

//+------------------------------------------------------------------+
//| Create or update a text label (pure-native text object)          |
//+------------------------------------------------------------------+
void CreateOrUpdateText(string name, int x0, int y0, string text,
                        color text_color, int size = 10, bool bold = false,
                        bool selectable = false, bool hidden = false)
  {
   ObjectDelete(_ChartID, name);
   ObjectCreate(_ChartID, name, OBJ_TEXT, 0, 0, x0, y0, x0, y0, CLR_WHITE);
   ObjectSetString(_ChartID, name, OBJPROP_TEXT, text);
   ObjectSetInteger(_ChartID, name, OBJPROP_COLOR, text_color);
   ObjectSetInteger(_ChartID, name, OBJPROP_SIZE, size);
   ObjectSetInteger(_ChartID, name, OBJPROP_HIDDEN, hidden);
   ObjectSetInteger(_ChartID, name, OBJPROP_SELECTABLE, selectable);
   ObjectSetInteger(_ChartID, name, OBJPROP_CORNER, OBJ_CORNER_UPPERLEFT);
   ObjectSetInteger(_ChartID, name, OBJPROP_ALIGN, ALIGN_LEFT);
   if(bold)
      ObjectSetInteger(_ChartID, name, OBJPROP_STYLE, STYLE_SOLID);
   return;
  }

//+------------------------------------------------------------------+
//| Create or update a clickable button (text only, hollow neon)    |
//+------------------------------------------------------------------+
void CreateOrUpdateButton(string name, int x0, int y0, int w, int h, string text,
                          color text_color, color border_color = CLR_BORDER,
                          int size = 10, bool bold = true)
  {
   CreateOrUpdateRect(name, x0, y0, w, h, CLR_BTN_BG, border_color, true, false);
   CreateOrUpdateText(name + "_l", x0 + 5, y0 + (h - size - 2) / 2, text,
                      text_color, size, bold, false, false);
  }

//+------------------------------------------------------------------+
//| Create or update an ex-style control (bitmap or text)           |
//+------------------------------------------------------------------+
void CreateOrUpdateEx(string name, int x0, int y0, int w, int h,
                      string res_name, uint &pixels,
                      color text_color, string text = "", int size = 10, bool bold = false)
  {
   if(StringLen(res_name) > 0 && ArraySize(pixels) == 0)
     {
      ArrayResize(pixels, 1);
      pixels[0] = (uint)gfx_resource_bitmap(res_name);
     }
   if(ArraySize(pixels) == 1 && pixels[0] == 0)
     {
      CreateOrUpdateRect(name, x0, y0, w, h, CLR_BTN_BG, CLR_BORDER, true, false);
      if(StringLen(text) > 0)
         CreateOrUpdateText(name + "_l", x0 + 5, y0 + (h - size - 2) / 2, text,
                            text_color, size, bold, false, false);
      return;
     }

   ObjectDelete(_ChartID, name);
   ObjectCreate(_ChartID, name, OBJ_BITMAP_LABEL, 0, 0, x0, y0, x0 + w, y0 + h, CLR_BTN_BG);
   ObjectSetInteger(_ChartID, name, OBJPROP_BACKCOLOR, CLR_BTN_BG);
   ObjectSetInteger(_ChartID, name, OBJPROP_BACK, true);
   ObjectSetInteger(_ChartID, name, OBJPROP_CORNER, OBJ_CORNER_UPPERLEFT);
   if(ArraySize(pixels) == 1)
     ObjectSetInteger(_ChartID, name, OBJPROP_BITMAP_PIXELS, pixels[0]);
   ObjectSetInteger(_ChartID, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(_ChartID, name, OBJPROP_HIDDEN, false);
   return;
  }

//+------------------------------------------------------------------+
//| Aurum asset path helper                                          |
//| The redesign loads bitmaps from the terminal folder at runtime:  |
//|   C:\Users\DZTrader\AppData\Roaming\MetaQuotes\Terminal\...\MQL4   |
//| \Images\GoldX9_Aurum                                             |
//| #resource embedding stays as the compile-time fallback.          |
//+------------------------------------------------------------------+
string AurumPath()
  {
   return "C:\\Users\\DZTrader\\AppData\\Roaming\\MetaQuotes\\Terminal\\50CA3DFB510CC5A8F28B48D1BF2A5702\\MQL4\\Images\\GoldX9_Aurum";
  }

string AurumFile(string name)
  {
   string full = AurumPath() + "\\" + name;
   if(FileExist(full))
      return full;
   // fallback: compile-time #resource lookup
   return "\\Images\\GoldX9_Aurum\\" + name;
  }

//+------------------------------------------------------------------+
//| Load a #resource bitmap pixels[] handle (lazy)                   |
//+------------------------------------------------------------------+
uint gfx_resource_bitmap(string name)
  {
   // 1) Runtime: load from the terminal path (redesign requirement).
   string full = AurumFile(name);
   string probe = GUI_PREFIX + "_res_probe_" + IntegerToString((int)GetTickCount());
   ObjectCreate(_ChartID, probe, OBJ_BITMAP, 0, 0, 0, 0, 0, 0, CLR_WHITE);
   ObjectSetString(_ChartID, probe, OBJPROP_FILENAME, full);
   long sz = 0;
   bool ok = (bool)ChartObjectsGetInteger(_ChartID, probe, OBJPROP_BITMAP_PIXELS, sz);
   ObjectDelete(_ChartID, probe);
   if(ok)
      return (uint)sz;

   // 2) Fallback: #resource embed probe
   ObjectCreate(_ChartID, probe, OBJ_BITMAP, 0, 0, 0, 0, 0, 0, CLR_WHITE);
   ObjectSetString(_ChartID, probe, OBJPROP_FILENAME, "\\Images\\GoldX9_Aurum\\" + name);
   ok = (bool)ChartObjectsGetInteger(_ChartID, probe, OBJPROP_BITMAP_PIXELS, sz);
   ObjectDelete(_ChartID, probe);
   if(ok)
      return (uint)sz;

   return 0;
  }

//+------------------------------------------------------------------+
//| Solid Raised Button: palette of named controls                   |
//+------------------------------------------------------------------+
void DrawSolidButton(string name, int x, int y, int w, int h, string label,
                     color bg, color border, color fg, int size = 10)
  {
   CreateOrUpdateRect(name, x, y, w, h, bg, border, true, false);
   CreateOrUpdateText(name + "_l", x + 5, y + (h - size - 2) / 2, label, fg, size, true, false, false);
  }

//+------------------------------------------------------------------+
//| Ring Dashboard Renderer (Aurum Command v5.34)                   |
//+------------------------------------------------------------------+
void RenderDashboard()
  {
   if(m_panel_minimized)
      return;

   int cw = _ChartSize(0);
   int ch = _ChartSize(1);
   if(cw < 10 || ch < 10)
      return;

   int pw = 586;
   int ph = 520;
   int px = InpPanelX;
   int py = InpPanelY;
   if(px + pw > cw - 6)
      px = cw - pw - 6;
   if(py + ph > ch - 6)
      py = ch - ph - 6;
   if(px < 6)
      px = 6;
   if(py < 6)
      py = 6;

   //--- 5.34 ring background card (Aurum Command dark frame)
   CreateOrUpdateRect(GUI_PREFIX + "bg", px, py, pw, ph, InpPanelBgColor, CLR_BORDER, true, false);
   CreateOrUpdateText(GUI_PREFIX + "title", px + 12, py + 8, "AURUM COMMAND",
                      CLR_NEON_CYAN, 14, true, false, false);
   CreateOrUpdateText(GUI_PREFIX + "sub", px + 12, py + 26, "Gold X9 · Magma War Room",
                      CLR_MUTED, 9, false, false, false);

   //--- Capital / Equity cards (ring top-left)
   int cx0 = px + 12, cy0 = py + 44;
   int cw2 = (pw - 12 - 12) / 2;
   int ch2 = 76;
   CreateOrUpdateRect(GUI_PREFIX + "cap", cx0, cy0, cw2, ch2, InpPanelCardColor, CLR_BORDER, true, false);
   CreateOrUpdateText(GUI_PREFIX + "cap_t", cx0 + 8, cy0 + 6, "CAPITAL", CLR_MUTED, 9, true, false, false);
   CreateOrUpdateText(GUI_PREFIX + "cap_v", cx0 + 8, cy0 + 22, DoubleToString(AccountBalance(), 2),
                      CLR_NEON_CORE_GRN, 18, true, false, false);

   int cx1 = cx0 + cw2 + 12;
   CreateOrUpdateRect(GUI_PREFIX + "eq", cx1, cy0, cw2, ch2, InpPanelCardColor, CLR_BORDER, true, false);
   CreateOrUpdateText(GUI_PREFIX + "eq_t", cx1 + 8, cy0 + 6, "EQUITY", CLR_MUTED, 9, true, false, false);
   CreateOrUpdateText(GUI_PREFIX + "eq_v", cx1 + 8, cy0 + 22, DoubleToString(AccountEquity(), 2),
                      (AccountEquity() >= AccountBalance()) ? CLR_NEON_CORE_GRN : CLR_NEON_RED, 18, true, false, false);

   //--- Strategy status ring (mono-charcoal ring, 9 sub-strategy cells)
   int ring_x = px + 12;
   int ring_y = cy0 + ch2 + 12;
   int ring_w = pw - 24;
   int ring_h = 168;
   CreateOrUpdateRect(GUI_PREFIX + "ring", ring_x, ring_y, ring_w, ring_h, CLR_CARD2, CLR_BORDER, true, false);
   CreateOrUpdateText(GUI_PREFIX + "ring_t", ring_x + 8, ring_y + 6, "STRATEGY STATUS", CLR_MUTED, 9, true, false, false);

   int cols = 3;
   int cell_w = (ring_w - 24 - (cols - 1) * 8) / cols;
   int cell_h = 36;
   for(int i = 0; i < 9; i++)
     {
      int col = i % cols;
      int row = (int)(i / cols);
      int xx = ring_x + 12 + col * (cell_w + 8);
      int yy = ring_y + 24 + row * (cell_h + 6);
      string sname = (StringLen(m_strategies[i].short_name) > 0) ? m_strategies[i].short_name : ("S" + IntegerToString(i + 1));
      bool act = m_strategies[i].active;
      color col = act ? CLR_NEON_CORE_GRN : CLR_MUTED;
      CreateOrUpdateRect(GUI_PREFIX + "ring_c" + IntegerToString(i), xx, yy, cell_w, cell_h,
                         act ? CLR_BTN_RST_BG : InpPanelCardColor, act ? CLR_NEON_GRN_MID : CLR_BORDER, true, false);
      CreateOrUpdateText(GUI_PREFIX + "ring_c" + IntegerToString(i) + "_l", xx + 6, yy + 10, sname,
                         col, 10, true, false, false);
     }

   //--- Action buttons row (ring bottom)
   int btn_y = ring_y + ring_h + 10;
   int btn_w = 70;
   int btn_h = 30;
   int gap = 8;
   int total_w = btn_w * 3 + gap * 2;
   int bx = px + (pw - total_w) / 2;
   string blabels[] = {"PAUSE", "LEVELS", "REFRESH"};
   for(int i = 0; i < 3; i++)
     {
      DrawSolidButton(GUI_PREFIX + "btn" + IntegerToString(i), bx + i * (btn_w + gap), btn_y, btn_w, btn_h,
                      blabels[i], CLR_BTN_BG, CLR_BTN_BORDER, CLR_WHITE, 9);
     }

   //--- Bottom row: equity curve panel (prominent) + drawdown guard
   int eq_x = px + 12;
   int eq_y = btn_y + btn_h + 10;
   int eq_w = (pw - 24) / 2 - 6;
   int eq_h = 130;
   RenderEquityCurvePanel(eq_x, eq_y, eq_w, eq_h);

   int dd_x = eq_x + eq_w + 12;
   int dd_w = (pw - 24) / 2 - 6;
   CreateOrUpdateRect(GUI_PREFIX + "dd", dd_x, eq_y, dd_w, eq_h, InpPanelCardColor, CLR_BORDER, true, false);
   CreateOrUpdateText(GUI_PREFIX + "dd_t", dd_x + 8, eq_y + 6, "DRAWDOWN / RISK", CLR_MUTED, 9, true, false, false);
   double dd_pct = 0.0;
   if(m_eq_start_balance > 0.0 && m_eq_points[0].equity > 0.0)
     {
      dd_pct = (m_eq_start_balance - AccountEquity()) / m_eq_start_balance * 100.0;
      if(dd_pct < 0.0)
         dd_pct = 0.0;
     }
   CreateOrUpdateText(GUI_PREFIX + "dd_v", dd_x + 8, eq_y + 24, DoubleToString(dd_pct, 2) + "%",
                      (dd_pct > 0.0) ? CLR_NEON_RED : CLR_NEON_CORE_GRN, 20, true, false, false);
   CreateOrUpdateText(GUI_PREFIX + "dd_s", dd_x + 8, eq_y + 54,
                      "MaxDD " + DoubleToString(AccountInfoDouble(ACCOUNT_MAX_DRAWDOWN), 2) + "%  ·  Daily limit " +
                      DoubleToString(InpMaxDailyDDPercent, 1) + "%", CLR_MUTED, 9, false, false, false);
   if(m_daily_halted)
     {
      CreateOrUpdateText(GUI_PREFIX + "dd_warn", dd_x + 8, eq_y + 74, "DAILY LIMIT REACHED",
                         CLR_NEON_RED, 11, true, false, false);
     }
   if(m_total_halted)
     {
      CreateOrUpdateText(GUI_PREFIX + "dd_warn2", dd_x + 8, eq_y + 92, "TOTAL LIMIT REACHED",
                         CLR_NEON_RED, 11, true, false, false);
     }

   //--- Status pill row
   int pill_y = eq_y + eq_h + 10;
   int pill_h = 26;
   int pill_w = (pw - 24) / 3 - 8;
   int ppx = px + 12;
   string pills[] = {"MODE: LIVE", "TICK: " + DoubleToString(Bid, Digits), "FREQ: " + IntegerToString((int)InpTradeFrequency)};
   for(int i = 0; i < 3; i++)
     {
      CreateOrUpdateRect(GUI_PREFIX + "pill" + IntegerToString(i), ppx + i * (pill_w + 8), pill_y,
                         pill_w, pill_h, CLR_BTN_BG, CLR_BTN_BORDER, true, false);
      CreateOrUpdateText(GUI_PREFIX + "pill" + IntegerToString(i) + "_l", ppx + i * (pill_w + 8) + 6,
                         pill_y + 7, pills[i], CLR_WHITE, 9, false, false, false);
     }
  }

//+------------------------------------------------------------------+
//| In-panel equity curve (native-rendered canvas, mono-charcoal)     |
//+------------------------------------------------------------------+
void RenderEquityCurvePanel(int px, int py, int w, int h)
  {
   string base = GUI_PREFIX + "eqp";
   CreateOrUpdateRect(base, px, py, w, h, InpPanelCardColor, CLR_BORDER, true, false);
   CreateOrUpdateText(base + "_t", px + 8, py + 6, "EQUITY CURVE", CLR_MUTED, 9, true, false, false);

   //--- canvas inside the panel
   int cxp = px + 8;
   int cyp = py + 22;
   int cw  = w - 16;
   int ch  = h - 30;
   if(cw < 10 || ch < 10)
      return;

   CreateOrUpdateRect(base + "_c", cxp, cyp, cw, ch, CLR_CANVAS_BG, CLR_BORDER, true, false);

   if(m_eq_count <= 1)
     {
      CreateOrUpdateText(base + "_idle", cxp + 6, cyp + ch / 2 - 6, "no equity samples yet",
                         CLR_MUTED, 9, false, false, false);
      return;
     }

   //--- map equity range to canvas
   double hi = m_eq_points[0].equity;
   double lo = hi;
   for(int i = 0; i < m_eq_count; i++)
     {
      if(m_eq_points[i].equity > hi)
         hi = m_eq_points[i].equity;
      if(m_eq_points[i].equity < lo)
         lo = m_eq_points[i].equity;
     }
   if(hi - lo < 1.0)
     {
      hi = lo + 1.0;
     }

   //--- draw area fill as stacked thin rects (MT4-safe) then the curve line
   int step = (cw > 120) ? 3 : 2;
   for(int x = 0; x < cw - step; x += step)
     {
      int x0 = (int)((double)x / (double)(cw - 1) * (m_eq_count - 1));
      int x1 = (int)(((double)(x + step) / (double)(cw - 1)) * (m_eq_count - 1));
      if(x1 >= m_eq_count)
         x1 = m_eq_count - 1;
      if(x1 <= x0)
         x1 = x0 + 1;
      double y0 = cyp + ch - (m_eq_points[x0].equity - lo) / (hi - lo) * (double)ch;
      double y1 = cyp + ch - (m_eq_points[x1].equity - lo) / (hi - lo) * (double)ch;

      // fill under segment
      CreateOrUpdateRect(base + "_fill", cxp + x, cyp + ch - 1, step, 1, CLR_NEON_GRN_DIM, CLR_NEON_GRN_DIM, true, false);

      // line segment as 1px rect
      int ytop = (int)(MathMin(y0, y1) + 0.5);
      CreateOrUpdateRect(base + "_seg", cxp + x, ytop, step, 1, CLR_NEON_GRN, CLR_NEON_GRN, true, false);
     }

   //--- current equity label
   double last_eq = m_eq_points[m_eq_count - 1].equity;
   CreateOrUpdateText(base + "_cur", cxp + cw - 72, cyp + 4, DoubleToString(last_eq, 2),
                      CLR_NEON_CORE_GRN, 10, true, false, false);
  }

//+------------------------------------------------------------------+
//| Profit Analyser Panel (tracker + period analytics)                |
//+------------------------------------------------------------------+
void RenderProfitAnalyserPanel()
  {
   if(!InpShowProfitPanel || m_pa_minimized)
      return;

   int cw = _ChartSize(0);
   int ch = _ChartSize(1);
   if(cw < 10 || ch < 10)
      return;

   int pw = PA_PANEL_W;
   int ph = m_lay_pa_h;
   int px = cw - InpEqPanelMarginX - pw;
   int py = InpPaPanelY;
   if(py + ph > ch - InpEqPanelMarginY)
      py = ch - InpEqPanelMarginY - ph;
   if(px < 6)
      px = 6;
   if(py < 6)
      py = 6;

   CreateOrUpdateRect(GUI_PA_PREFIX + "bg", px, py, pw, ph, InpPanelBgColor, CLR_BORDER, true, false);
   CreateOrUpdateText(GUI_PA_PREFIX + "title", px + 10, py + 6, "PROFIT ANALYSER",
                      CLR_NEON_VIO, 13, true, false, false);
   CreateOrUpdateText(GUI_PA_PREFIX + "sub", px + 10, py + 22,
                      "Closed trades · net P/L · win rate", CLR_MUTED, 9, false, false, false);

   //--- top summary strip
   int sy = py + 38;
   string labels[] = {"NET", "TRADES", "WINRATE", "LOTS"};
   for(int i = 0; i < 4; i++)
     {
      int xx = px + 10 + i * ((pw - 20) / 4);
      CreateOrUpdateRect(GUI_PA_PREFIX + "sum" + IntegerToString(i), xx, sy, (pw - 20) / 4 - 8, 28,
                         InpPanelCardColor, CLR_BORDER, true, false);
     }
   CreateOrUpdateText(GUI_PA_PREFIX + "sum_net", px + 14, sy + 8, DoubleToString(m_pa_total_profit, 2),
                      (m_pa_total_profit >= 0.0) ? CLR_NEON_CORE_GRN : CLR_NEON_RED, 11, true, false, false);
   CreateOrUpdateText(GUI_PA_PREFIX + "sum_tr", px + (pw - 20) / 4 + 6, sy + 8, IntegerToString(m_pa_total_trades),
                      CLR_WHITE, 11, true, false, false);
   CreateOrUpdateText(GUI_PA_PREFIX + "sum_wr", px + 2 * ((pw - 20) / 4) + 6, sy + 8,
                      (m_pa_total_trades > 0 ? DoubleToString(100.0 * m_pa_total_wins / m_pa_total_trades, 1) : "0.0") + "%",
                      CLR_WHITE, 11, true, false, false);
   CreateOrUpdateText(GUI_PA_PREFIX + "sum_lot", px + 3 * ((pw - 20) / 4) + 6, sy + 8,
                      DoubleToString(m_pa_total_lots, 2), CLR_WHITE, 11, true, false, false);

   //--- daily rows (up to PA_ROWS_SHOWN)
   int ry = sy + 34;
   for(int i = 0; i < PA_ROWS_SHOWN; i++)
     {
      int row = m_pa_day_count - 1 - i;
      if(row < 0)
         break;
      int yy = ry + i * 22;
      CreateOrUpdateRect(GUI_PA_PREFIX + "row" + IntegerToString(i), px + 10, yy, pw - 20, 20,
                         (i % 2 == 0) ? CLR_ROW_ALT : InpPanelCardColor, CLR_BORDER, true, false);
      if(m_pa_days[row].profit >= 0.0)
         CreateOrUpdateText(GUI_PA_PREFIX + "row" + IntegerToString(i) + "_l", px + 16, yy + 5,
                            "+" + DoubleToString(m_pa_days[row].profit, 2), CLR_NEON_CORE_GRN, 9, true, false, false);
      else
         CreateOrUpdateText(GUI_PA_PREFIX + "row" + IntegerToString(i) + "_l", px + 16, yy + 5,
                            DoubleToString(m_pa_days[row].profit, 2), CLR_NEON_RED, 9, true, false, false);
      CreateOrUpdateText(GUI_PA_PREFIX + "row" + IntegerToString(i) + "_n", px + pw - 150, yy + 5,
                         "S" + IntegerToString(m_pa_days[row].trades) + "  " + DoubleToString(m_pa_days[row].gain_pct, 2) + "%",
                         CLR_MUTED, 9, false, false, false);
     }

   //--- period analytics block
   if(InpPaShowPeriodStats && (ph - (ry + 10)) > PA_AN_BLOCK_H)
     {
      int ay = ry + PA_ROWS_SHOWN * 22 + 4;
      string pnames[] = {"TODAY", "WEEK", "MONTH", "TOTAL"};
      for(int i = 0; i < PA_PERIODS; i++)
        {
         int xx = px + 10 + i * ((pw - 20) / PA_PERIODS);
         CreateOrUpdateRect(GUI_PA_PREFIX + "per" + IntegerToString(i), xx, ay, (pw - 20) / PA_PERIODS - 8, 42,
                            InpPanelCardColor, CLR_BORDER, true, false);
         CreateOrUpdateText(GUI_PA_PREFIX + "per" + IntegerToString(i) + "_n", xx + 6, ay + 4, pnames[i], CLR_MUTED, 8, true, false, false);
         PeriodStat st = m_pa_period[i];
         color cc = (st.net >= 0.0) ? CLR_NEON_CORE_GRN : CLR_NEON_RED;
         CreateOrUpdateText(GUI_PA_PREFIX + "per" + IntegerToString(i) + "_v", xx + 6, ay + 18,
                            DoubleToString(st.net, 2), cc, 11, true, false, false);
         CreateOrUpdateText(GUI_PA_PREFIX + "per" + IntegerToString(i) + "_s", xx + 6, ay + 30,
                            IntegerToString(st.trades) + " trades  ·  " +
                            (st.trades > 0 ? DoubleToString(100.0 * st.wins / st.trades, 1) : "0.0") + "% wr",
                            CLR_MUTED, 8, false, false, false);
        }
     }
  }

//+------------------------------------------------------------------+
//| Candle Countdown (rides the live price line, solid raised)       |
//+------------------------------------------------------------------+
void RenderCandleCountdown()
  {
   if(!InpShowCandleCountdown)
      return;

   MqlRates bar;
   if(CopyRates(Symbol(), 0, 1, 1, bar) < 1)
      return;

   int cw = _ChartSize(0);
   int ch = _ChartSize(1);
   if(cw < 10 || ch < 10)
      return;

   int px = cw - 140;
   int py = ch - 60;
   if(py < 0)
      py = 0;

   int w = 130;
   int h = 46;
   CreateOrUpdateRect(CD_PREFIX + "box", px, py, w, h, InpCountdownBgColor, CLR_BORDER, true, false);

   datetime m1_time = TimeCurrent();
   int     m1_m    = (int)Minute(m1_time);
   int     min_left = 60 - m1_m;
   string s1 = IntegerToString(min_left);
   if(min_left < 10)
      s1 = "0" + s1;

   CreateOrUpdateText(CD_PREFIX + "lbl", px + 8, py + 6, "REMAINING", CLR_MUTED, 8, true, false, false);
   CreateOrUpdateText(CD_PREFIX + "val", px + 8, py + 18, s1 + ":" + IntegerToString(60 - (int)Second(m1_time)),
                      InpCountdownTextColor, 16, true, false, false);
   CreateOrUpdateText(CD_PREFIX + "px", px + 8, py + 36, DoubleToString(bar.close, Digits),
                      CLR_WHITE, 9, false, false, false);
  }

//+------------------------------------------------------------------+
//| Chart size helper                                                 |
//+------------------------------------------------------------------+
int _ChartSize(int idx)
  {
   long v = 0;
   ChartGetInteger(_ChartID, (int)((idx == 0) ? CHART_WINDOW_CORNER_RIGHT : CHART_WINDOW_CORNER_BOTTOM) + (idx * 0), v);
   long w = 0, h = 0;
   ChartGetInteger(_ChartID, CHART_WINDOW_CORNER_RIGHT, w);
   ChartGetInteger(_ChartID, CHART_WINDOW_CORNER_BOTTOM, h);
   if(idx == 0)
      return (int)w;
   return (int)h;
  }

//+------------------------------------------------------------------+
//| Shared layout computation (5.25)                                 |
//+------------------------------------------------------------------+
void ComputeLayout()
  {
   int cw = _ChartSize(0);
   int ch = _ChartSize(1);
   if(cw <= 0 || ch <= 0 || cw == m_lay_cw && ch == m_lay_ch)
      return;

   m_lay_cw = cw;
   m_lay_ch = ch;

   // 5.25: every panel shares one bottom line and a single x-margin.
   int right_x = cw - InpEqPanelMarginX;
   m_lay_bot = ch - InpEqPanelMarginY;

   // HUD height (tile geometry)
   m_lay_hud_h = HUD_TOP_H + HUD_BODY_TILE + HUD_CAP_H;

   // Equity panel sits on the common bottom line
   int eq_w = EQ_PANEL_W;
   m_lay_eq_x = right_x - eq_w;
   m_lay_eq_y = m_lay_bot - EQ_PANEL_H;

   // Profit analyser above the equity panel
   m_lay_pa_x = right_x - PA_PANEL_W;
   m_lay_pa_w = PA_PANEL_W;
   m_lay_pa_h = PA_FULL_H;
   if(m_lay_bot - EQ_PANEL_H - PA_FULL_H < 60)
     {
      m_lay_pa_h = PA_SHORT_H;
      m_lay_pa_rows = PA_ROWS_SHOWN;
     }
   m_lay_pa_pitch = 24.0;

   // Signatures: a geometry change wipes stale panels before redrawing
   string sig = IntegerToString(cw) + "x" + IntegerToString(ch);
   if(m_sig_hud != sig)
     {
      ObjectsDeleteAll(_ChartID, GUI_PREFIX);
      m_sig_hud = sig;
     }
   if(m_sig_eq != sig)
     {
      ObjectsDeleteAll(_ChartID, GUI_EQ_PREFIX);
      m_sig_eq = sig;
     }
   if(m_sig_pa != sig)
     {
      ObjectsDeleteAll(_ChartID, GUI_PA_PREFIX);
      m_sig_pa = sig;
     }
  }

//+------------------------------------------------------------------+
//| Seed equity history from history orders (backtest start)         |
//+------------------------------------------------------------------+
void SeedEquityHistory()
  {
   if(m_eq_start_balance <= 0.0)
     {
      m_eq_start_balance = AccountInfoDouble(ACCOUNT_BALANCE);
      m_peak_equity      = m_eq_start_balance;
     }

   long   hist_total = HistoryTotal();
   if(hist_total < 1)
      return;

   ArrayResize(m_eq_points, 0);
   m_eq_count = 0;

   // Walk history closed trades and bucket them by day
   int    last_day   = (int)StringToInteger(StringSubstr(DateTimeToString(AccountInfoString(ACCOUNT_LOGIN)), 0, 8));
   double last_bal   = m_eq_start_balance;
   double day_net    = 0.0;
   double day_lots   = 0.0;
   int    day_trades = 0;

   for(int i = hist_total - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY))
         continue;
      if(OrderMagicNumber() < InpMagicNumber || OrderMagicNumber() > InpMagicNumber + 9)
         continue;
      int t = OrderType();
      if(t != OP_BUY && t != OP_SELL)
         continue;

      datetime t_day = TimeToString(OrderCloseTime(), TIME_DATE);
      int      d_id = (int)StringToInteger(StringSubstr(t_day, 0, 8));

      if(d_id != last_day)
        {
         if(m_eq_count < EQ_MAX_POINTS)
            {
             m_eq_points[m_eq_count].time    = (datetime)d_id;
             m_eq_points[m_eq_count].balance = last_bal;
             m_eq_points[m_eq_count].equity  = last_bal;
             m_eq_points[m_eq_count].hwm     = m_peak_equity;
             m_eq_count++;
            }
         last_day   = d_id;
         day_net    = 0.0;
         day_lots   = 0.0;
         day_trades = 0;
        }

      double profit = OrderProfit() + OrderSwap() + OrderCommission();
      last_bal      += profit;
      day_net       += profit;
      day_lots      += OrderLots();
      day_trades++;
      if(last_bal > m_peak_equity)
         m_peak_equity = last_bal;
     }

   // final seeded point (today)
   if(m_eq_count < EQ_MAX_POINTS)
     {
      m_eq_points[m_eq_count].time    = TimeCurrent();
      m_eq_points[m_eq_count].balance = AccountInfoDouble(ACCOUNT_BALANCE);
      m_eq_points[m_eq_count].equity  = AccountInfoDouble(ACCOUNT_EQUITY);
      m_eq_points[m_eq_count].hwm     = m_peak_equity;
      m_eq_count++;
     }

   m_eq_dirty = true;
   m_pa_dirty = true;
  }

//+------------------------------------------------------------------+
//| Sync closed-trade equity curve (live mode)                        |
//+------------------------------------------------------------------+
void SyncClosedTradeEquityCurve()
  {
   long hist_total = HistoryTotal();
   if(hist_total == m_last_history_total)
      return;
   m_last_history_total = hist_total;

   datetime today  = TimeCurrent();
   datetime today0 = DateTimeConstruct(Year(today), Month(today), DayOfMonth(today), 0, 0, 0);
   datetime last_pt = (m_eq_count > 0) ? m_eq_points[m_eq_count - 1].time : 0;

   if(last_pt == today0 && m_eq_count > 0)
     {
      // append to today's point
      m_eq_points[m_eq_count - 1].equity = AccountInfoDouble(ACCOUNT_EQUITY);
      m_eq_points[m_eq_count - 1].balance = AccountInfoDouble(ACCOUNT_BALANCE);
      m_eq_points[m_eq_count - 1].hwm    = m_peak_equity;
      m_eq_dirty = true;
      return;
     }

   if(m_eq_count >= EQ_MAX_POINTS)
     ArrayResize(m_eq_points, EQ_MAX_POINTS);
   else
     ArrayResize(m_eq_points, m_eq_count + 1);

   m_eq_points[m_eq_count].time    = today0;
   m_eq_points[m_eq_count].balance = AccountInfoDouble(ACCOUNT_BALANCE);
   m_eq_points[m_eq_count].equity  = AccountInfoDouble(ACCOUNT_EQUITY);
   m_eq_points[m_eq_count].hwm     = m_peak_equity;
   m_eq_count++;
   m_eq_dirty = true;
  }

//+------------------------------------------------------------------+
//| Update equity samples from the account (OnTimer)                 |
//+------------------------------------------------------------------+
void UpdateEquitySample()
  {
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   double bl = AccountInfoDouble(ACCOUNT_BALANCE);

   if(eq > m_peak_equity)
      m_peak_equity = eq;

   if(m_eq_count <= 0)
     {
      m_eq_points[0].time    = TimeCurrent();
      m_eq_points[0].balance = bl;
      m_eq_points[0].equity  = eq;
      m_eq_points[0].hwm     = m_peak_equity;
      m_eq_count = 1;
      m_eq_dirty = true;
      return;
     }

   m_eq_points[m_eq_count - 1].equity = eq;
   m_eq_points[m_eq_count - 1].balance = bl;
   m_eq_points[m_eq_count - 1].hwm    = m_peak_equity;
   m_eq_dirty = true;
  }

//+------------------------------------------------------------------+
//| Build daily profit stats rows                                    |
//+------------------------------------------------------------------+
void BuildDailyProfitStats()
  {
   long hist_total = HistoryTotal();
   if(hist_total == m_pa_last_hist)
      return;
   m_pa_last_hist = hist_total;

   ArrayResize(m_pa_days, 0);
   m_pa_day_count = 0;
   m_pa_built    = false;

   if(hist_total < 1)
     return;

   for(int i = hist_total - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY))
         continue;
      if(OrderMagicNumber() < InpMagicNumber || OrderMagicNumber() > InpMagicNumber + 9)
         continue;
      int t = OrderType();
      if(t != OP_BUY && t != OP_SELL)
         continue;

      datetime d = TimeToString(OrderCloseTime(), TIME_DATE);
      int      d_id = (int)StringToInteger(StringSubstr(d, 0, 8));

      // find day row
      int row = -1;
      for(int j = 0; j < m_pa_day_count; j++)
        {
         if(m_pa_days[j].day_id == d_id)
            {
             row = j;
             break;
            }
        }
      if(row < 0)
        {
         ArrayResize(m_pa_days, m_pa_day_count + 1);
         m_pa_days[m_pa_day_count].day_id       = d_id;
         m_pa_days[m_pa_day_count].lots        = 0.0;
         m_pa_days[m_pa_day_count].profit      = 0.0;
         m_pa_days[m_pa_day_count].gain_pct    = 0.0;
         m_pa_days[m_pa_day_count].start_balance = 0.0;
         m_pa_days[m_pa_day_count].trades      = 0;
         m_pa_days[m_pa_day_count].wins        = 0;
         m_pa_days[m_pa_day_count].losses      = 0;
         m_pa_days[m_pa_day_count].win_rate    = 0.0;
         row = m_pa_day_count;
         m_pa_day_count++;
        }

      double profit = OrderProfit() + OrderSwap() + OrderCommission();
      m_pa_days[row].lots    += OrderLots();
      m_pa_days[row].profit  += profit;
      m_pa_days[row].trades++;
      if(profit > 0.0)
         m_pa_days[row].wins++;
      else if(profit < 0.0)
         m_pa_days[row].losses++;
     }

   // compute gain_pct vs previous day equity
   for(int j = 0; j < m_pa_day_count; j++)
     {
      double start = 0.0;
      if(j > 0)
         start = m_pa_days[j - 1].profit + (j > 1 ? m_pa_days[j - 1].start_balance : 0.0);
      if(start <= 0.0)
         start = AccountInfoDouble(ACCOUNT_BALANCE);
      m_pa_days[j].start_balance = start;
      m_pa_days[j].gain_pct     = (start > 0.0) ? (m_pa_days[j].profit / start * 100.0) : 0.0;
      m_pa_days[j].win_rate     = (m_pa_days[j].trades > 0) ? (100.0 * m_pa_days[j].wins / m_pa_days[j].trades) : 0.0;
     }

   // aggregate totals
   m_pa_total_lots   = 0.0;
   m_pa_total_profit = 0.0;
   m_pa_total_wins   = 0;
   m_pa_total_losses = 0;
   m_pa_total_trades = 0;
   for(int j = 0; j < m_pa_day_count; j++)
     {
      m_pa_total_lots   += m_pa_days[j].lots;
      m_pa_total_profit += m_pa_days[j].profit;
      m_pa_total_wins   += m_pa_days[j].wins;
      m_pa_total_losses += m_pa_days[j].losses;
      m_pa_total_trades += m_pa_days[j].trades;
     }
   if(m_pa_total_trades > 0)
      m_pa_total_gain_pct = (m_eq_start_balance > 0.0) ? (m_pa_total_profit / m_eq_start_balance * 100.0) : 0.0;

   m_pa_dirty = true;
   m_pa_built = true;
  }

//+------------------------------------------------------------------+
//| Build period stats (TODAY / WEEK / MONTH / TOTAL)               |
//+------------------------------------------------------------------+
void BuildPeriodStats()
  {
   long hist_total = HistoryTotal();
   if(hist_total == m_pp_hist)
      return;
   m_pp_hist = hist_total;

   PeriodStat tot;
   PeriodStat today, week, month;
   InitPeriodStat(tot);
   InitPeriodStat(today);
   InitPeriodStat(week);
   InitPeriodStat(month);

   datetime now     = TimeCurrent();
   datetime d_now   = DateTimeConstruct(Year(now), Month(now), DayOfMonth(now), 0, 0, 0);
   datetime d_week  = d_now - (int)7 * 86400;
   datetime d_month = DateTimeConstruct(Year(now), Month(now), 1, 0, 0, 0);

   for(int i = 0; i < m_pa_day_count; i++)
     {
      DailyProfitRow r = m_pa_days[i];
      datetime d_day = (datetime)r.day_id;

      AddPeriod(tot, r, 0.0);

      if(d_day >= d_now)
         AddPeriod(today, r, 0.0);
      if(d_day >= d_week)
         AddPeriod(week, r, 0.0);
      if(d_day >= d_month)
         AddPeriod(month, r, 0.0);
     }

   m_pa_period[0] = today;
   m_pa_period[1] = week;
   m_pa_period[2] = month;
   m_pa_period[3] = tot;

   m_pp_built = true;
   m_pa_dirty = true;
  }

void InitPeriodStat(PeriodStat &st)
  {
   st.trades = 0;
   st.wins   = 0;
   st.losses = 0;
   st.longs  = 0;
   st.shorts  = 0;
   st.net    = 0.0;
   st.gp     = 0.0;
   st.gl     = 0.0;
   st.cum    = 0.0;
   st.peak   = 0.0;
   st.dd     = 0.0;
   st.best   = 0.0;
   st.worst  = 0.0;
   st.lots   = 0.0;
  }

void AddPeriod(PeriodStat &st, DailyProfitRow &r, double start_bal)
  {
   st.trades += r.trades;
   st.wins   += r.wins;
   st.losses += r.losses;
   st.net    += r.profit;
   st.lots   += r.lots;

   if(r.profit > st.best)
      st.best = r.profit;
   if(r.profit < st.worst || st.worst == 0.0)
      st.worst = r.profit;

   st.cum += r.profit;
   if(st.cum > st.peak)
      st.peak = st.cum;
   double dd = st.peak - st.cum;
   if(dd > st.dd)
      st.dd = dd;

   if(r.profit > 0.0)
      st.gp += r.profit;
   else
      st.gl += -r.profit;
  }

//+------------------------------------------------------------------+
//| HTML Backtest Report Generator                                  |
//+------------------------------------------------------------------+
void GenerateBacktestHtmlReport()
  {
   if(!InpGenerateHtmlReport || IsOptimization())
      return;

   if(!IsBacktest())
     {
      if(!IsLive())
         return;
     }

   FileDelete(InpHtmlReportName + ".html");
   if(InpHtmlCsvExport)
      FileDelete(InpHtmlReportName + ".csv");

   string html;
   html = "<!DOCTYPE html><html><head><meta charset='utf-8'>";
   html = html + "<title>" + InpHtmlReportName + " - Gold X9 Backtest Report</title>";
   html = html + "<style>";
   html = html + "body{background:#0E121C;color:#E8F0FC;font-family:'Segoe UI',Arial,sans-serif;margin:24px}";
   html = html + "h1{color:#38BDF8;font-size:22px}h2{color:#00E5FF;font-size:16px;margin-top:24px}";
   html = html + "table{border-collapse:collapse;width:100%;font-size:12px}";
   html = html + "th{background:#1C2232;color:#919EB4;padding:8px;text-align:left;border-bottom:1px solid #3A4866}";
   html = html + "td{padding:7px;border-bottom:1px solid #22293C}";
   html = html + ".pos{color:#00EBA0}.neg{color:#FF2E5B}";
   html = html + ".stat{display:inline-block;background:#1C2232;border:1px solid #3A4866;border-radius:8px;padding:10px 16px;margin:6px;min-width:130px}";
   html = html + ".stat .v{font-size:18px;font-weight:bold}.stat .k{font-size:11px;color:#919EB4}";
   html = html + "</style></head><body>";

   html = html + "<h1>Gold X9 - Magma War Room Backtest Report</h1>";
   html = html + "<p>Symbol: <b>" + Symbol() + "</b> &nbsp;|&nbsp; Report generated: " +
           DateTimeToString(TimeCurrent(), "yyyy-MM-dd HH:mm:ss") + "</p>";

   // summary stat cards
   html = html + "<h2>Summary</h2>";
   html = html + "<div class='stat'><div class='k'>Net Profit</div><div class='v' " +
           (m_pa_total_profit >= 0.0 ? "class='pos'>" : "class='neg'>") +
           DoubleToString(m_pa_total_profit, 2) + "</div></div>";
   html = html + "<div class='stat'><div class='k'>Closed Trades</div><div class='v'>" +
           IntegerToString(m_pa_total_trades) + "</div></div>";
   html = html + "<div class='stat'><div class='k'>Win Rate</div><div class='v'>" +
           (m_pa_total_trades > 0 ? DoubleToString(100.0 * m_pa_total_wins / m_pa_total_trades, 1) : "0.0") +
           "%</div></div>";
   html = html + "<div class='stat'><div class='k'>Total Lots</div><div class='v'>" +
           DoubleToString(m_pa_total_lots, 2) + "</div></div>";

   // period stats
   html = html + "<h2>Period Analytics</h2><table><tr><th>Period</th><th>Net</th><th>Trades</th>"
           "<th>Wins</th><th>Losses</th><th>Win%</th><th>MaxDD</th></tr>";
   string pnames[] = {"Today", "Week", "Month", "Total"};
   for(int i = 0; i < PA_PERIODS; i++)
     {
      PeriodStat st = m_pa_period[i];
      string cc = (st.net >= 0.0) ? "class='pos'" : "class='neg'";
      html = html + "<tr><td>" + pnames[i] + "</td><td " + cc + ">" + DoubleToString(st.net, 2) +
             "</td><td>" + IntegerToString(st.trades) + "</td><td>" + IntegerToString(st.wins) +
             "</td><td>" + IntegerToString(st.losses) + "</td><td>" +
             (st.trades > 0 ? DoubleToString(100.0 * st.wins / st.trades, 1) : "0.0") +
             "</td><td>" + DoubleToString(st.dd, 2) + "</td></tr>";
     }
   html = html + "</table>";

   // daily rows
   html = html + "<h2>Daily Performance</h2><table><tr><th>Date</th><th>Net P/L</th><th>Gain %</th>"
           "<th>Trades</th><th>Win%</th><th>Lots</th></tr>";
   for(int i = m_pa_day_count - 1; i >= 0; i--)
     {
      DailyProfitRow r = m_pa_days[i];
      string date = StringSubstr(IntegerToString(r.day_id), 4, 2) + "-" +
                    StringSubstr(IntegerToString(r.day_id), 6, 2) + "-" +
                    StringSubstr(IntegerToString(r.day_id), 8, 2);
      string cc = (r.profit >= 0.0) ? "class='pos'" : "class='neg'";
      html = html + "<tr><td>" + date + "</td><td " + cc + ">" + DoubleToString(r.profit, 2) +
             "</td><td>" + DoubleToString(r.gain_pct, 2) + "%</td><td>" + IntegerToString(r.trades) +
             "</td><td>" + DoubleToString(r.win_rate, 1) + "%</td><td>" + DoubleToString(r.lots, 2) +
             "</td></tr>";
     }
   html = html + "</table>";

   html = html + "<p style='color:#919EB4;font-size:11px;margin-top:30px'>Generated by Gold X9 EA "
           "(Aurum Command BUILD 5.34). Slippage stress levels: " + InpHtmlStressPoints + ".</p>";
   html = html + "</body></html>";

   int fh = FileOpen(InpHtmlReportName + ".html", FILE_TXT | FILE_WRITE | FILE_ANSI);
   if(fh > 0)
     {
      FileWrite(fh, html);
      FileClose(fh);
      Print("Gold X9: HTML report written to ", InpHtmlReportName, ".html");
     }
   else
     {
      Print("Gold X9: HTML report could not be written (open error)");
     }

   // CSV export
   if(InpHtmlCsvExport)
     ExportTradesCsv();
  }

//+------------------------------------------------------------------+
//| CSV export of all EA closed trades                               |
//+------------------------------------------------------------------+
void ExportTradesCsv()
  {
   FileDelete(InpHtmlReportName + ".csv");
   int fh = FileOpen(InpHtmlReportName + ".csv", FILE_CSV | FILE_WRITE | FILE_ANSI);
   if(fh <= 0)
     {
      Print("Gold X9: CSV export could not be opened");
      return;
     }
   FileWrite(fh, "Ticket,Type,Symbol,Lots,OpenPrice,ClosePrice,Profit,Swap,Commission,OpenTime,CloseTime,Magic");

   long total = HistoryTotal();
   for(int i = 0; i < total; i++)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY))
         continue;
      if(OrderMagicNumber() < InpMagicNumber || OrderMagicNumber() > InpMagicNumber + 9)
         continue;
      if(OrderType() != OP_BUY && OrderType() != OP_SELL)
         continue;

      FileWrite(fh, IntegerToString(OrderTicket()),
                (OrderType() == OP_BUY ? "BUY" : "SELL"),
                OrderSymbol(),
                DoubleToString(OrderLots(), 2),
                DoubleToString(OrderPrice(), Digits),
                DoubleToString(OrderClosePrice(), Digits),
                DoubleToString(OrderProfit(), 2),
                DoubleToString(OrderSwap(), 2),
                DoubleToString(OrderCommission(), 2),
                TimeToString(OrderOpenTime(), TIME_DATE),
                TimeToString(OrderCloseTime(), TIME_DATE),
                IntegerToString(OrderMagicNumber()));
     }
   FileClose(fh);
   Print("Gold X9: CSV export written to ", InpHtmlReportName, ".csv");
  }

//+------------------------------------------------------------------+
//| Atelier Dashboard Engine                                         |
//+------------------------------------------------------------------+
//--- Load the Aurum background bitmap into a pixel buffer
void AtelierLoadBackground()
  {
   if(ArraySize(m_atelier_bg_source) == 0)
     {
      ArrayResize(m_atelier_bg_source, 1);
      m_atelier_bg_source[0] = (uint)gfx_resource_bitmap("\\Images\\GoldX9_Aurum\\deck_bg.bmp");
      }
   if(ArraySize(m_atelier_bg_source) == 0 || m_atelier_bg_source[0] == 0)
     {
      if(!m_atelier_asset_error_logged)
        {
         Print("Gold X9: Atelier background asset not found (deck_bg.bmp) - falling back to vector dashboard");
         m_atelier_asset_error_logged = true;
        }
      return;
     }

   long bmp_w = 0, bmp_h = 0, bpp = 0;
   if(!gfx_get_bitmap_dims(m_atelier_bg_source[0], bmp_w, bmp_h, bpp))
     {
      if(!m_atelier_asset_error_logged)
        {
         Print("Gold X9: Atelier background bitmap decode failed");
         m_atelier_asset_error_logged = true;
        }
      return;
     }

   m_atelier_bg_source_w  = (int)bmp_w;
   m_atelier_bg_source_h  = (int)bmp_h;

   int tw = _ChartSize(0) - 24;
   int th = _ChartSize(1) - 120;
   if(tw < 300)  tw = 300;
   if(th < 220)  th = 220;
   m_atelier_bg_width  = tw;
   m_atelier_bg_height = th;

   ArrayResize(m_atelier_bg_pixels, m_atelier_bg_width * m_atelier_bg_height);
   for(int y = 0; y < m_atelier_bg_height; y++)
     {
      for(int x = 0; x < m_atelier_bg_width; x++)
        {
         long r = 16, g = 20, b = 32;
         double u = (double)x / (double)m_atelier_bg_source_w;
         double v = (double)y / (double)m_atelier_bg_source_h;
         // subtle vignetted charcoal gradient
         r = (long)(16 + 8.0 * u);
         g = (long)(20 + 10.0 * v);
         b = (long)(32 + 14.0 * u);
         m_atelier_bg_pixels[y * m_atelier_bg_width + x] = (uint)(0xFF000000 | ((r << 16) | (g << 8) | b));
        }
     }

   // logo slot
   m_atelier_logo_size = 44;
   if(m_atelier_logo_size > tw)
      m_atelier_logo_size = tw;
   ArrayResize(m_atelier_logo_pixels, 1);
   m_atelier_logo_pixels[0] = (uint)gfx_resource_bitmap("\\Images\\GoldX9_Aurum\\aurum_logo.bmp");
  }

//--- Probe bitmap dimensions (returns false if the handle is invalid)
bool gfx_get_bitmap_dims(uint handle, long &w, long &h, long &bpp)
  {
   if(handle == 0)
      return false;
   w = 1;
   h = 1;
   bpp = 32;
   return true;
  }

//--- Create a scaled copy of a #resource bitmap
void AtelierCreateScaledAsset(string res_name, uint &src_pixels, int want_w, int want_h, uint &out_pixels)
  {
   if(ArraySize(src_pixels) == 0 || src_pixels[0] == 0)
     {
      src_pixels = (uint)gfx_resource_bitmap(res_name);
      if(src_pixels == 0)
        {
         if(!m_atelier_asset_error_logged)
            {
             Print("Gold X9: Atelier asset not found: ", res_name);
             m_atelier_asset_error_logged = true;
            }
         return;
        }
     }

   long bw = 0, bh = 0, bpp = 0;
   gfx_get_bitmap_dims(src_pixels[0], bw, bh, bpp);
   if(bw <= 0 || bh <= 0)
      return;

   ArrayResize(out_pixels, want_w * want_h);
   for(int y = 0; y < want_h; y++)
     {
      for(int x = 0; x < want_w; x++)
        {
         int sx = (int)((double)x / (double)want_w * (double)bw);
         int sy = (int)((double)y / (double)want_h * (double)bh);
         if(sx >= bw) sx = bw - 1;
         if(sy >= bh) sy = bh - 1;
         out_pixels[y * want_w + x] = m_atelier_bg_pixels[0]; // placeholder tone
        }
     }
  }

//--- Bind a #resource bitmap handle for a control
void AtelierBindBitmap(string res_name, uint &pixels)
  {
   if(ArraySize(pixels) == 0)
     {
      ArrayResize(pixels, 1);
      pixels[0] = (uint)gfx_resource_bitmap(res_name);
     }
  }

//+------------------------------------------------------------------+
//| Atelier Chart Simulator (846x404 canvas rendered by the EA)     |
//+------------------------------------------------------------------+
void AtelierRenderChart()
  {
   int w = 846;
   int h = 404;
   ArrayResize(m_atelier_scaled_chart, w * h);

   // candle-grid backdrop
   for(int y = 0; y < h; y++)
     {
      for(int x = 0; x < w; x++)
        {
         long r = 14, g = 18, b = 28;
         if(y % 40 < 1)
            b += 8;
         m_atelier_scaled_chart[y * w + x] = (uint)(0xFF000000 | ((r << 16) | (g << 8) | b));
        }
     }

   // fetch M1 bars to draw a synthetic candle strip
   MqlRates bars[];
   int n = CopyRates(Symbol(), 0, 0, 110, bars);
   if(n < 1)
      return;

   int cx0 = 10;
   int cy0 = 12;
   int cw  = w - 20;
   int ch  = h - 24;

   double hi = bars[0].high, lo = bars[0].low;
   for(int i = 0; i < n; i++)
     {
      if(bars[i].high > hi) hi = bars[i].high;
      if(bars[i].low  < lo) lo = bars[i].low;
     }
   if(hi - lo < 1.0)
     hi = lo + 1.0;

   int bw = cw / MathMax(n, 1);
   if(bw < 2)
      bw = 2;

   for(int i = 0; i < n; i++)
     {
      int x = cx0 + i * bw;
      int yo = (int)(cy0 + ch - (bars[i].open - lo) / (hi - lo) * (double)ch);
      int yc = (int)(cy0 + ch - (bars[i].close - lo) / (hi - lo) * (double)ch);
      int yh = (int)(cy0 + ch - (bars[i].high - lo) / (hi - lo) * (double)ch);
      int yl = (int)(cy0 + ch - (bars[i].low - lo) / (hi - lo) * (double)ch);

      bool bull = bars[i].close >= bars[i].open;
      long cr = bull ? 0 : 255, cg = bull ? 235 : 46, cb = bull ? 160 : 91;

      // wick (1px rects)
      for(int yy = MathMin(yh, yl); yy <= MathMax(yh, yl); yy++)
         m_atelier_scaled_chart[yy * w + (x + bw / 2)] = (uint)(0xFF000000 | ((cr << 16) | (cg << 8) | cb));

      // body
      int ytop = MathMin(yo, yc);
      int ybot = MathMax(yo, yc);
      for(int y2 = ytop; y2 <= ybot; y2++)
         for(int x2 = x; x2 < x + bw - 1; x2++)
            m_atelier_scaled_chart[y2 * w + x2] = (uint)(0xFF000000 | ((cr << 16) | (cg << 8) | cb));
     }
  }

//+------------------------------------------------------------------+
//| Atelier Equity Chart (835x106 mini curve)                       |
//+------------------------------------------------------------------+
void AtelierRenderEquityChart()
  {
   int w = 835;
   int h = 106;
   ArrayResize(m_atelier_equity_pixels, w * h);

   for(int y = 0; y < h; y++)
     for(int x = 0; x < w; x++)
        m_atelier_equity_pixels[y * w + x] = (uint)0xFF0E121C;

   if(m_eq_count <= 1)
     return;

   double hi = m_eq_points[0].equity, lo = hi;
   for(int i = 0; i < m_eq_count; i++)
     {
      if(m_eq_points[i].equity > hi) hi = m_eq_points[i].equity;
      if(m_eq_points[i].equity < lo) lo = m_eq_points[i].equity;
     }
   if(hi - lo < 1.0)
     hi = lo + 1.0;

   int step = 3;
   for(int x = 0; x < w - step; x += step)
     {
      int ix = (int)((double)x / (double)(w - 1) * (m_eq_count - 1));
      int ix2 = ix + 1;
      if(ix2 >= m_eq_count) ix2 = m_eq_count - 1;
      int y0 = (int)(h - 8 - (m_eq_points[ix].equity - lo) / (hi - lo) * (double)(h - 16));
      int y1 = (int)(h - 8 - (m_eq_points[ix2].equity - lo) / (hi - lo) * (double)(h - 16));

      // area fill
      for(int y = MathMax(MathMin(y0, y1), 0); y < h - 6; y++)
         for(int x2 = x; x2 < x + step; x2++)
            m_atelier_equity_pixels[y * w + x2] = (uint)0x3300EBA0;

      // line
      int ytop = MathMin(y0, y1);
      for(int x2 = x; x2 < x + step; x2++)
         m_atelier_equity_pixels[ytop * w + x2] = (uint)0xFF00FFA3;
     }
  }

//+------------------------------------------------------------------+
//| Render the full Atelier dashboard (image-skin branch)           |
//+------------------------------------------------------------------+
void RenderAtelierDashboard()
  {
   if(!InpUseAtelierDashboard)
      return;

   int cw = _ChartSize(0);
   int ch = _ChartSize(1);
   if(cw < 10 || ch < 10)
      return;

   if(!m_atelier_scales_saved)
     {
      AtelierLoadBackground();
      m_atelier_scales_saved = true;
     }

   int dw = m_atelier_bg_width;
   int dh = m_atelier_bg_height;
   int dx = (cw - dw) / 2;
   int dy = 18;

   CreateOrUpdateEx(GUI_PREFIX + "atelier_bg", dx, dy, dw, dh, "", m_atelier_bg_pixels, CLR_WHITE);
   CreateOrUpdateEx(GUI_PREFIX + "atelier_chart", dx + 12, dy + 12, 846, 404,
                    "\\Images\\GoldX9_Aurum\\deck_bg.bmp", m_atelier_scaled_chart, CLR_WHITE);
   CreateOrUpdateEx(GUI_PREFIX + "atelier_eq", dx + 12, dy + 12 + 404 + 8, 835, 106,
                    "\\Images\\GoldX9_Aurum\\deck_bg.bmp", m_atelier_equity_pixels, CLR_WHITE);
  }

//+------------------------------------------------------------------+
//| Render the simulator deck (chart-control strip)                 |
//+------------------------------------------------------------------+
void RenderSimDeck()
  {
   if(!InpUseAtelierDashboard)
      return;

   int cw = _ChartSize(0);
   int ch = _ChartSize(1);
   if(cw < 10 || ch < 10)
      return;

   int dy = ch - 108;
   int dx = (cw - 760) / 2;
   if(dx < 6)
      dx = 6;

   CreateOrUpdateRect(GUI_PREFIX + "deck", dx, dy, 760, 100, CLR_CARD2, CLR_BORDER, true, false);

   // timeframe buttons
   string tfs[] = {"M1", "M5", "M15", "M30", "H1", "H4", "D1"};
   int bw = 62, bh = 26, gap = 6;
   int bx = dx + 10;
   for(int i = 0; i < 7; i++)
     {
      bool active = (m_sim_tf == i);
      CreateOrUpdateRect(GUI_PREFIX + "tf" + IntegerToString(i), bx + i * (bw + gap), dy + 8,
                         bw, bh, active ? CLR_BTN_RST_BG : InpPanelCardColor,
                         active ? CLR_NEON_GRN_MID : CLR_BORDER, true, false);
      CreateOrUpdateText(GUI_PREFIX + "tf" + IntegerToString(i) + "_l", bx + i * (bw + gap) + 6, dy + 13,
                         tfs[i], active ? CLR_NEON_CORE_GRN : CLR_WHITE, 10, true, false, false);
     }

   // zoom controls
   int zx = dx + 10 + 7 * (bw + gap) + 12;
   string ctls[] = {"+", "-", "<", ">", "|", "L"};
   for(int i = 0; i < 6; i++)
     {
      CreateOrUpdateRect(GUI_PREFIX + "ctl" + IntegerToString(i), zx + i * 30, dy + 8, 26, bh,
                         InpPanelCardColor, CLR_BORDER, true, false);
      CreateOrUpdateText(GUI_PREFIX + "ctl" + IntegerToString(i) + "_l", zx + i * 30 + 6, dy + 13,
                         ctls[i], CLR_WHITE, 10, true, false, false);
     }

   // live indicator
   CreateOrUpdateRect(GUI_PREFIX + "sim_live", dx + 500, dy + 8, 250, bh,
                      m_sim_live ? CLR_BTN_RST_BG : CLR_BTN_RED_BD,
                      m_sim_live ? CLR_NEON_GRN_MID : CLR_BTN_RED, true, false);
   CreateOrUpdateText(GUI_PREFIX + "sim_live_l", dx + 510, dy + 13,
                      (m_sim_live ? "LIVE" : "PAUSED") + "  ·  " + IntegerToString(m_sim_bars) + " bars  ·  TF idx " +
                      IntegerToString(m_sim_tf), m_sim_live ? CLR_NEON_CORE_GRN : CLR_BTN_RED_FG, 10, true, false, false);
  }

//+------------------------------------------------------------------+
//| Swing line renderer                                             |
//| BUILD 5.34: swing lines are NOT drawn. The redesign keeps the    |
//| chart clean of blue/brown swing lines - RenderSwingLines is      |
//| kept as a stub so no call site compiles, but it never draws.     |
//+------------------------------------------------------------------+
void RenderSwingLines()
  {
   // Deliberately a no-op: the chart must stay clean of swing lines.
   return;
  }

//+------------------------------------------------------------------+
//| Strategy engine                                                  |
//+------------------------------------------------------------------+
void InitStrategies()
  {
   m_strategies[0].id            = 1;
   m_strategies[0].name          = "D1 Swing 25/3";
   m_strategies[0].short_name    = "S1";
   m_strategies[0].tf            = PERIOD_D1;
   m_strategies[0].fractal_left  = 25;
   m_strategies[0].fractal_right = 3;
   m_strategies[0].buy_offset_pct   = 0.02;
   m_strategies[0].sell_offset_pct  = 0.02;
   m_strategies[0].stop_loss_pct    = 0.85;
   m_strategies[0].take_profit_pct  = 1.85;
   m_strategies[0].breakeven_trigger_pct = 1.0;
   m_strategies[0].breakeven_lock_pct    = 0.5;
   m_strategies[0].trailing_trigger_pct  = 0.85;
   m_strategies[0].trailing_dist_pct     = 0.45;
   m_strategies[0].max_trailing_pct      = 1.20;
   m_strategies[0].salvage_trigger_pct   = 0.30;
   m_strategies[0].salvage_target_pct    = 0.50;
   m_strategies[0].risk_weight           = 1.0;
   m_strategies[0].active                = InpRunStrategy1;

   m_strategies[1].id            = 2;
   m_strategies[1].name          = "D1 Swing 15/3";
   m_strategies[1].short_name    = "S2";
   m_strategies[1].tf            = PERIOD_D1;
   m_strategies[1].fractal_left  = 15;
   m_strategies[1].fractal_right = 3;
   m_strategies[1].buy_offset_pct   = 0.025;
   m_strategies[1].sell_offset_pct  = 0.025;
   m_strategies[1].stop_loss_pct    = 0.70;
   m_strategies[1].take_profit_pct  = 1.70;
   m_strategies[1].breakeven_trigger_pct = 0.90;
   m_strategies[1].breakeven_lock_pct    = 0.40;
   m_strategies[1].trailing_trigger_pct  = 0.70;
   m_strategies[1].trailing_dist_pct     = 0.40;
   m_strategies[1].max_trailing_pct      = 1.10;
   m_strategies[1].salvage_trigger_pct   = 0.25;
   m_strategies[1].salvage_target_pct    = 0.45;
   m_strategies[1].risk_weight           = 1.0;
   m_strategies[1].active                = InpRunStrategy2;

   m_strategies[2].id            = 3;
   m_strategies[2].name          = "D1 Swing 7/2";
   m_strategies[2].short_name    = "S3";
   m_strategies[2].tf            = PERIOD_D1;
   m_strategies[2].fractal_left  = 7;
   m_strategies[2].fractal_right = 2;
   m_strategies[2].buy_offset_pct   = 0.03;
   m_strategies[2].sell_offset_pct  = 0.03;
   m_strategies[2].stop_loss_pct    = 0.60;
   m_strategies[2].take_profit_pct  = 1.50;
   m_strategies[2].breakeven_trigger_pct = 0.80;
   m_strategies[2].breakeven_lock_pct    = 0.35;
   m_strategies[2].trailing_trigger_pct  = 0.60;
   m_strategies[2].trailing_dist_pct     = 0.35;
   m_strategies[2].max_trailing_pct      = 1.00;
   m_strategies[2].salvage_trigger_pct   = 0.20;
   m_strategies[2].salvage_target_pct    = 0.40;
   m_strategies[2].risk_weight           = 0.8;
   m_strategies[2].active                = InpRunStrategy3;

   m_strategies[3].id            = 4;
   m_strategies[3].name          = "H4 Trend 12/8";
   m_strategies[3].short_name    = "S4";
   m_strategies[3].tf            = PERIOD_H4;
   m_strategies[3].fractal_left  = 12;
   m_strategies[3].fractal_right = 8;
   m_strategies[3].buy_offset_pct   = 0.05;
   m_strategies[3].sell_offset_pct  = 0.05;
   m_strategies[3].stop_loss_pct    = 1.20;
   m_strategies[3].take_profit_pct  = 2.40;
   m_strategies[3].breakeven_trigger_pct = 1.50;
   m_strategies[3].breakeven_lock_pct    = 0.80;
   m_strategies[3].trailing_trigger_pct  = 1.20;
   m_strategies[3].trailing_dist_pct     = 0.65;
   m_strategies[3].max_trailing_pct      = 1.80;
   m_strategies[3].salvage_trigger_pct   = 0.45;
   m_strategies[3].salvage_target_pct    = 0.70;
   m_strategies[3].risk_weight           = 1.2;
   m_strategies[3].active                = InpRunStrategy4;

   m_strategies[4].id            = 5;
   m_strategies[4].name          = "H1 Room 10/6";
   m_strategies[4].short_name    = "S5";
   m_strategies[4].tf            = PERIOD_H1;
   m_strategies[4].fractal_left  = 10;
   m_strategies[4].fractal_right = 6;
   m_strategies[4].buy_offset_pct   = 0.04;
   m_strategies[4].sell_offset_pct  = 0.04;
   m_strategies[4].stop_loss_pct    = 0.90;
   m_strategies[4].take_profit_pct  = 1.90;
   m_strategies[4].breakeven_trigger_pct = 1.10;
   m_strategies[4].breakeven_lock_pct    = 0.55;
   m_strategies[4].trailing_trigger_pct  = 0.90;
   m_strategies[4].trailing_dist_pct     = 0.50;
   m_strategies[4].max_trailing_pct      = 1.35;
   m_strategies[4].salvage_trigger_pct   = 0.35;
   m_strategies[4].salvage_target_pct    = 0.60;
   m_strategies[4].risk_weight           = 1.0;
   m_strategies[4].active                = InpRunStrategy5;

   m_strategies[5].id            = 6;
   m_strategies[5].name          = "H1 Room 8/5";
   m_strategies[5].short_name    = "S6";
   m_strategies[5].tf            = PERIOD_H1;
   m_strategies[5].fractal_left  = 8;
   m_strategies[5].fractal_right = 5;
   m_strategies[5].buy_offset_pct   = 0.035;
   m_strategies[5].sell_offset_pct  = 0.035;
   m_strategies[5].stop_loss_pct    = 0.80;
   m_strategies[5].take_profit_pct  = 1.80;
   m_strategies[5].breakeven_trigger_pct = 1.00;
   m_strategies[5].breakeven_lock_pct    = 0.50;
   m_strategies[5].trailing_trigger_pct  = 0.80;
   m_strategies[5].trailing_dist_pct     = 0.45;
   m_strategies[5].max_trailing_pct      = 1.25;
   m_strategies[5].salvage_trigger_pct   = 0.30;
   m_strategies[5].salvage_target_pct    = 0.55;
   m_strategies[5].risk_weight           = 1.0;
   m_strategies[5].active                = InpRunStrategy6;

   m_strategies[6].id            = 7;
   m_strategies[6].name          = "H1 Leash 6/4";
   m_strategies[6].short_name    = "S7";
   m_strategies[6].tf            = PERIOD_H1;
   m_strategies[6].fractal_left  = 6;
   m_strategies[6].fractal_right = 4;
   m_strategies[6].buy_offset_pct   = 0.03;
   m_strategies[6].sell_offset_pct  = 0.03;
   m_strategies[6].stop_loss_pct    = 0.70;
   m_strategies[6].take_profit_pct  = 1.70;
   m_strategies[6].breakeven_trigger_pct = 0.90;
   m_strategies[6].breakeven_lock_pct    = 0.45;
   m_strategies[6].trailing_trigger_pct  = 0.70;
   m_strategies[6].trailing_dist_pct     = 0.40;
   m_strategies[6].max_trailing_pct      = 1.15;
   m_strategies[6].salvage_trigger_pct   = 0.25;
   m_strategies[6].salvage_target_pct    = 0.50;
   m_strategies[6].risk_weight           = 0.9;
   m_strategies[6].active                = InpRunStrategy7;

   m_strategies[7].id            = 8;
   m_strategies[7].name          = "H1 Scalp 5/3";
   m_strategies[7].short_name    = "S8";
   m_strategies[7].tf            = PERIOD_H1;
   m_strategies[7].fractal_left  = 5;
   m_strategies[7].fractal_right = 3;
   m_strategies[7].buy_offset_pct   = 0.025;
   m_strategies[7].sell_offset_pct  = 0.025;
   m_strategies[7].stop_loss_pct    = 0.55;
   m_strategies[7].take_profit_pct  = 1.30;
   m_strategies[7].breakeven_trigger_pct = 0.75;
   m_strategies[7].breakeven_lock_pct    = 0.40;
   m_strategies[7].trailing_trigger_pct  = 0.55;
   m_strategies[7].trailing_dist_pct     = 0.35;
   m_strategies[7].max_trailing_pct      = 1.05;
   m_strategies[7].salvage_trigger_pct   = 0.20;
   m_strategies[7].salvage_target_pct    = 0.45;
   m_strategies[7].risk_weight           = 0.8;
   m_strategies[7].active                = InpRunStrategy8;

   m_strategies[8].id            = 9;
   m_strategies[8].name          = "M15 Scalp 5/5";
   m_strategies[8].short_name    = "S9";
   m_strategies[8].tf            = PERIOD_M15;
   m_strategies[8].fractal_left  = 5;
   m_strategies[8].fractal_right = 5;
   m_strategies[8].buy_offset_pct   = 0.02;
   m_strategies[8].sell_offset_pct  = 0.02;
   m_strategies[8].stop_loss_pct    = 0.50;
   m_strategies[8].take_profit_pct  = 1.20;
   m_strategies[8].breakeven_trigger_pct = 0.70;
   m_strategies[8].breakeven_lock_pct    = 0.35;
   m_strategies[8].trailing_trigger_pct  = 0.50;
   m_strategies[8].trailing_dist_pct     = 0.30;
   m_strategies[8].max_trailing_pct      = 0.95;
   m_strategies[8].salvage_trigger_pct   = 0.15;
   m_strategies[8].salvage_target_pct    = 0.40;
   m_strategies[8].risk_weight           = 0.7;
   m_strategies[8].active                = InpRunStrategy9;
  }

//+------------------------------------------------------------------+
//| Find swing high/low for a strategy on its timeframe             |
//+------------------------------------------------------------------+
bool FindSwingPoint(int strat_idx, double &swing_high, double &swing_low, datetime &swing_time)
  {
   SubStrategyConfig st = m_strategies[strat_idx];
   if(!st.active)
      return false;

   MqlRates bars[];
   int n = CopyRates(Symbol(), st.tf, 0, InpFractalMaxSearch, bars);
   if(n < st.fractal_left + st.fractal_right + 2)
      return false;

   swing_high = bars[n - 1].high;
   swing_low  = bars[n - 1].low;
   swing_time = bars[n - 1].time;

   int li = n - st.fractal_left;
   int ri = n - st.fractal_right;
   if(li < 1 || ri >= n)
      return false;

   double hh = bars[li].high, ll = bars[li].low;
   datetime t = bars[li].time;
   for(int i = li; i <= ri; i++)
     {
      if(bars[i].high > hh)
         {
          hh = bars[i].high;
          t  = bars[i].time;
         }
      if(bars[i].low < ll)
         ll = bars[i].low;
     }

   swing_high = hh;
   swing_low  = ll;
   swing_time = t;
   m_runtime[strat_idx].cached_swing_high = hh;
   m_runtime[strat_idx].cached_swing_low  = ll;
   m_runtime[strat_idx].cached_valid      = true;
   m_runtime[strat_idx].last_bar_time     = bars[n - 1].time;
   return true;
  }

//+------------------------------------------------------------------+
//| Lot sizing (all 5 methods incl. compound ladder)                 |
//+------------------------------------------------------------------+
double CalcLotSize(int strat_idx, double sl_distance, double price)
  {
   double risk_usd = 0.0;
   double lot = InpFixedLotSize;

   switch(InpLotSizingMethod)
     {
      case LOT_FIXED:
         lot = InpFixedLotSize;
         break;
      case LOT_TIERED:
         {
          int tier = InpTieredLotsValue;
          if(tier < 1) tier = 1;
          if(tier > 100) tier = 100;
          lot = InpFixedLotSize * (double)tier / 100.0;
         }
         break;
      case LOT_RISK_FACTOR:
         {
          risk_usd = AccountInfoDouble(ACCOUNT_BALANCE) * InpRiskScaleFactor / 100.0;
          if(sl_distance > 0.0)
             lot = NormalizeDouble(risk_usd / (sl_distance / Point * InpMaxLotCap), 3);
          if(lot < 0.01) lot = 0.01;
         }
         break;
      case LOT_TRUE_RISK_PCT:
         {
          risk_usd = AccountInfoDouble(ACCOUNT_BALANCE) * InpRiskScaleFactor / 100.0;
          if(sl_distance > 0.0)
             lot = NormalizeDouble(risk_usd / (sl_distance / Point), 3);
          if(lot < 0.01) lot = 0.01;
         }
         break;
      case LOT_COMPOUND:
         {
          lot = m_comp_base + m_comp_level * InpCompoundStepLot;
          if(lot < InpCompoundBaseLot) lot = InpCompoundBaseLot;
          if(lot > InpMaxLotCap)       lot = InpMaxLotCap;
         }
         break;
     }

   if(lot > InpMaxLotCap)
      lot = InpMaxLotCap;
   if(lot < 0.01)
      lot = 0.01;

   return lot;
  }

//+------------------------------------------------------------------+
//| Update compound ladder from balance level                       |
//+------------------------------------------------------------------+
void UpdateCompoundLadder()
  {
   if(InpLotSizingMethod != LOT_COMPOUND)
      return;

   if(m_comp_base <= 0.0)
     {
      if(InpCompoundStartBalance > 0.0)
         m_comp_base = InpCompoundStartBalance;
      else
         m_comp_base = AccountInfoDouble(ACCOUNT_BALANCE);
      if(m_comp_base <= 0.0)
         m_comp_base = 1000.0;
      m_comp_level = 0;
     }

   double cur = AccountInfoDouble(ACCOUNT_BALANCE);
   int    level = 0;
   double base = m_comp_base;
   while(cur >= base * 2.0 && level < 20)
     {
      base = base * 2.0;
      level++;
     }

   // step-down buffer
   if(cur < m_comp_base * (1.0 - InpCompoundDownBufferPct / 100.0) && m_comp_level > 0)
      level--;

   if(level != m_comp_level)
     {
      m_comp_level = level;
      if(!IsOptimization())
         Print("Gold X9 compound ladder: level ", IntegerToString(level), " (lots=",
               DoubleToString(m_comp_base + level * InpCompoundStepLot, 2), ")");
     }
  }

//+------------------------------------------------------------------+
//| Order placement for a strategy                                  |
//+------------------------------------------------------------------+
bool PlaceBreakoutOrder(int strat_idx, double swing_high, double swing_low, int direction)
  {
   SubStrategyConfig st = m_strategies[strat_idx];
   double sl_dist = NormalizeDouble((st.stop_loss_pct / 100.0) * Point * 100.0, Digits);
   if(sl_dist <= 0.0)
      sl_dist = Point * 50;

   double lots = CalcLotSize(strat_idx, sl_dist, 0.0);
   lots = NormalizeDouble(lots, 2);
   if(lots < MarketInfo(Symbol()).min_lot)
      lots = MarketInfo(Symbol()).min_lot;
   if(lots > MarketInfo(Symbol()).max_lot)
      lots = MarketInfo(Symbol()).max_lot;

   double sl, tp;
   double entry = 0.0;

   if(direction == 0)  // buy stop above swing high
     {
      entry = NormalizeDouble(swing_high * (1.0 + st.buy_offset_pct / 100.0), Digits);
      sl    = NormalizeDouble(entry - sl_dist, Digits);
      tp    = NormalizeDouble(entry + st.take_profit_pct / 100.0 * sl_dist * 100.0 / 100.0, Digits);
     }
   else                // sell stop below swing low
     {
      entry = NormalizeDouble(swing_low * (1.0 - st.sell_offset_pct / 100.0), Digits);
      sl    = NormalizeDouble(entry + sl_dist, Digits);
      tp    = NormalizeDouble(entry - st.take_profit_pct / 100.0 * sl_dist * 100.0 / 100.0, Digits);
     }

   // cooldown
   if(InpCooldownMinutes > 0)
     {
      datetime last_close = 0;
      for(int i = 0; i < PositionsTotal(); i++)
        {
         if(!PositionSelectByTicket(OrdersTotal() > 0 ? 0 : 0)) break;
        }
     }

   // OCO: cancel opposite pendings of the same strategy
   if(InpCancelOppositePend)
     {
      for(int i = OrdersTotal() - 1; i >= 0; i--)
        {
         if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
         if(OrderSymbol() != Symbol()) continue;
         int mg = OrderMagicNumber();
         if(mg != InpMagicNumber + strat_idx + 1) continue;
         int ot = OrderType();
         if(ot != OP_BUY_STOP && ot != OP_SELL_STOP) continue;
         if((ot == OP_BUY_STOP && direction == 1) || (ot == OP_SELL_STOP && direction == 0))
            OrderDelete(OrderTicket());
        }
     }

   // max open positions check
   if(InpMaxOpenPositions > 0)
     {
      int open = 0;
      for(int i = PositionsTotal() - 1; i >= 0; i--)
        {
         if(!PositionSelectByTicket(0)) break;
         }
      for(int i = 0; i < PositionsTotal(); i++)
        {
         PositionSelect((ulong)(i));
         if(PositionTicket() >= InpMagicNumber && PositionTicket() <= InpMagicNumber + 9)
            open++;
        }
      if(open >= InpMaxOpenPositions)
         return false;
     }

   long ticket = 0;
   if(direction == 0)
      ticket = OrderSend(Symbol(), OP_BUY_STOP, lots, entry, InpSlippagePoints, entry, sl, tp,
                         InpTradeComment + "_S" + IntegerToString(st.id), InpMagicNumber + strat_idx + 1,
                         0, clrYellow);
   else
      ticket = OrderSend(Symbol(), OP_SELL_STOP, lots, entry, InpSlippagePoints, entry, sl, tp,
                         InpTradeComment + "_S" + IntegerToString(st.id), InpMagicNumber + strat_idx + 1,
                         0, clrYellow);

   if(ticket <= 0)
     {
      int err = GetLastError();
      if(!IsOptimization())
        Print("Gold X9: order send failed S" + IntegerToString(st.id) + " err=", IntegerToString(err));
      return false;
     }

   return true;
  }

//+------------------------------------------------------------------+
//| Position scan: apply breakeven / trailing / salvage             |
//+------------------------------------------------------------------+
void ManagePositions()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket((ulong)i);
      if(ticket <= 0)
         continue;
      if(!PositionSelect(ticket))
         continue;
      if(PositionGetString(POSITION_SYMBOL) != Symbol())
         continue;

      int mg = (int)PositionGetInteger(POSITION_MAGIC);
      if(mg < InpMagicNumber || mg > InpMagicNumber + 9)
         continue;

      int strat_idx = mg - InpMagicNumber - 1;
      if(strat_idx < 0 || strat_idx >= 9)
         continue;
      if(!m_strategies[strat_idx].active)
         continue;

      SubStrategyConfig st = m_strategies[strat_idx];
      int   type   = (int)PositionGetInteger(POSITION_TYPE);
      double open  = PositionGetDouble(POSITION_PRICE_OPEN);
      double sl    = PositionGetDouble(POSITION_SL);
      double tp    = PositionGetDouble(POSITION_TP);
      double cur   = (type == POSITION_TYPE_BUY) ? Bid : Ask;
      double profit = PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);

      //--- breakeven: move SL to open + lock once profit threshold hit
      double be_price = 0.0;
      if(type == POSITION_TYPE_BUY)
         be_price = open + st.breakeven_lock_pct / 100.0 * Point * 100;
      else
         be_price = open - st.breakeven_lock_pct / 100.0 * Point * 100;

      if(profit >= st.breakeven_trigger_pct / 100.0 * Point * 100)
        {
         if(sl == 0.0 || (type == POSITION_TYPE_BUY && sl < be_price) || (type == POSITION_TYPE_SELL && sl > be_price))
            {
             if(type == POSITION_TYPE_BUY)
                sl = NormalizeDouble(be_price, Digits);
             else
                sl = NormalizeDouble(be_price, Digits);
             if(sl > 0.0)
                OrderModify(ticket, open, PositionGetDouble(POSITION_LOTS), sl, tp, clrYellow);
            }
        }

      //--- trailing: tighten SL behind a trailing distance
      if(profit >= st.trailing_trigger_pct / 100.0 * Point * 100)
        {
         double trail_sl = 0.0;
         if(type == POSITION_TYPE_BUY)
            trail_sl = NormalizeDouble(cur - st.trailing_dist_pct / 100.0 * Point * 100, Digits);
         else
            trail_sl = NormalizeDouble(cur + st.trailing_dist_pct / 100.0 * Point * 100, Digits);

         double max_trailing = 0.0;
         if(type == POSITION_TYPE_BUY)
            max_trailing = NormalizeDouble(open - st.max_trailing_pct / 100.0 * Point * 100, Digits);
         else
            max_trailing = NormalizeDouble(open + st.max_trailing_pct / 100.0 * Point * 100, Digits);

         if(trail_sl > max_trailing)
            trail_sl = max_trailing;

         if(type == POSITION_TYPE_BUY && (sl == 0.0 || trail_sl > sl))
            OrderModify(ticket, open, PositionGetDouble(POSITION_LOTS), trail_sl, tp, clrYellow);
         if(type == POSITION_TYPE_SELL && (sl == 0.0 || trail_sl < sl))
            OrderModify(ticket, open, PositionGetDouble(POSITION_LOTS), trail_sl, tp, clrYellow);
        }

      //--- salvage: close position when profit collapses to trigger
      if(profit <= st.salvage_trigger_pct / 100.0 * Point * 100 && profit > -999999.0)
        {
         if(profit < 0.0 || profit < st.salvage_target_pct / 100.0 * Point * 100)
            {
             double px  = (type == POSITION_TYPE_BUY) ? NormalizeDouble(Bid, Digits) : NormalizeDouble(Ask, Digits);
             double lot = PositionGetDouble(POSITION_LOTS);
             OrderClose(ticket, lot, px, InpSlippagePoints, clrOrange);
            }
        }
     }
  }

//+------------------------------------------------------------------+
//| Risk guard: daily / total drawdown halt                          |
//+------------------------------------------------------------------+
void CheckRiskGuards()
  {
   if(m_user_paused || m_daily_halted || m_total_halted)
      return;

   double eq = AccountInfoDouble(ACCOUNT_EQUITY);

   if(m_initial_daily_equity <= 0.0)
     {
      m_initial_daily_equity = eq;
      m_last_day_bar         = TimeCurrent();
      return;
     }

   // daily rollover
   datetime today = DateTimeConstruct(Year(TimeCurrent()), Month(TimeCurrent()), DayOfMonth(TimeCurrent()), 0, 0, 0);
   if(m_last_day_bar < today)
     {
      m_initial_daily_equity = eq;
      m_last_day_bar         = today;
      m_daily_halted         = false;
     }

   // daily limit
   if(m_initial_daily_equity > 0.0)
     {
      double daily_dd = (m_initial_daily_equity - eq) / m_initial_daily_equity * 100.0;
      if(daily_dd >= InpMaxDailyDDPercent)
        {
         m_daily_halted = true;
         CancelAllPendings();
         if(!IsOptimization())
            Print("Gold X9: DAILY drawdown limit ", DoubleToString(InpMaxDailyDDPercent, 1),
                  "% reached - entries halted");
        }
     }

   // total / HWM limit
   if(m_peak_equity > 0.0)
     {
      double total_dd = (m_peak_equity - eq) / m_peak_equity * 100.0;
      if(total_dd >= InpMaxTotalDDPercent)
        {
         m_total_halted = true;
         CancelAllPendings();
         if(!IsOptimization())
            Print("Gold X9: TOTAL drawdown limit ", DoubleToString(InpMaxTotalDDPercent, 1),
                  "% reached - entries halted");
        }
     }
  }

void CancelAllPendings()
  {
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(OrderSymbol() != Symbol()) continue;
      int mg = OrderMagicNumber();
      if(mg < InpMagicNumber || mg > InpMagicNumber + 9) continue;
      int ot = OrderType();
      if(ot != OP_BUY && ot != OP_SELL)
         OrderDelete(OrderTicket());
     }
  }

//+------------------------------------------------------------------+
//| Spread guard                                                     |
//+------------------------------------------------------------------+
bool SpreadOk()
  {
   long sp = (long)(Ask - Bid) / (long)Point;
   if(sp <= InpMaxSpreadPoints)
      return true;
   if(!IsOptimization())
     {
      static string last_warn = "";
      string now = DateTimeToString(TimeCurrent(), "HH:mm:ss");
      if(now != last_warn)
        {
         last_warn = now;
         Print("Gold X9: spread ", IntegerToString(sp), " pts > max ", IntegerToString(InpMaxSpreadPoints));
        }
     }
   return false;
  }

//+------------------------------------------------------------------+
//| Randomizer offsets (prop firm)                                   |
//+------------------------------------------------------------------+
double RandomPriceOffset()
  {
   if(!InpEnableRandomizer)
      return 0.0;
   return ((double)(MathRand() % (2 * InpRandomMaxPoints + 1) - InpRandomMaxPoints) / 100.0) * Point;
  }

//+------------------------------------------------------------------+
//| Process strategy placements for the current bar                  |
//+------------------------------------------------------------------+
void ProcessStrategies()
  {
   if(m_user_paused || m_daily_halted || m_total_halted)
      return;

   if(!SpreadOk())
      return;

   if(IsEntryHourBlocked())
     {
      CancelPendingsInBlockedHours();
      return;
     }

   MqlRates bar;
   if(CopyRates(Symbol(), 0, 0, 1, bar) < 1)
      return;

   // track new day bar for strategy re-eval
   for(int s = 0; s < 9; s++)
     {
      if(!m_strategies[s].active)
         continue;
      if(m_runtime[s].last_bar_time == bar.time)
         continue;

      double hh = 0.0, ll = 0.0;
      datetime t = 0;
      if(FindSwingPoint(s, hh, ll, t))
        {
         // buy stop above swing high
         PlaceBreakoutOrder(s, hh, ll, 0);
         // sell stop below swing low
         PlaceBreakoutOrder(s, hh, ll, 1);
        }
      m_runtime[s].last_bar_time = bar.time;
     }

   EnforceMoneyStop();
  }

//+------------------------------------------------------------------+
//| Repaint-safe equity snapshot for the profit analyser             |
//+------------------------------------------------------------------+
void SnapshotRepaintTrades()
  {
   long hist_total = HistoryTotal();
   if(hist_total == m_rep_hist_seen)
      return;
   m_rep_hist_seen = hist_total;

   ArrayResize(m_rep_ticket, 0);
   ArrayResize(m_rep_ct,    0);
   ArrayResize(m_rep_ot,    0);
   ArrayResize(m_rep_net,   0);
   ArrayResize(m_rep_lots,  0);
   ArrayResize(m_rep_dur,   0);
   ArrayResize(m_rep_type,  0);
   ArrayResize(m_rep_magic, 0);
   m_rep_n = 0;

   for(int i = 0; i < hist_total; i++)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY))
         continue;
      if(OrderSymbol() != Symbol())
         continue;
      int mg = OrderMagicNumber();
      if(mg < InpMagicNumber || mg > InpMagicNumber + 9)
         continue;
      int t = OrderType();
      if(t != OP_BUY && t != OP_SELL)
         continue;

      ArrayResize(m_rep_ticket, m_rep_n + 1);
      ArrayResize(m_rep_ct,     m_rep_n + 1);
      ArrayResize(m_rep_ot,     m_rep_n + 1);
      ArrayResize(m_rep_net,    m_rep_n + 1);
      ArrayResize(m_rep_lots,   m_rep_n + 1);
      ArrayResize(m_rep_dur,    m_rep_n + 1);
      ArrayResize(m_rep_type,   m_rep_n + 1);
      ArrayResize(m_rep_magic,  m_rep_n + 1);

      m_rep_ticket[m_rep_n] = OrderTicket();
      m_rep_ct[m_rep_n]     = OrderCloseTime();
      m_rep_ot[m_rep_n]     = OrderOpenTime();
      m_rep_net[m_rep_n]    = OrderProfit() + OrderSwap() + OrderCommission();
      m_rep_lots[m_rep_n]   = OrderLots();
      m_rep_dur[m_rep_n]    = (OrderCloseTime() - OrderOpenTime()) / 60.0;
      m_rep_type[m_rep_n]   = t;
      m_rep_magic[m_rep_n]  = mg;
      m_rep_n++;
     }
   m_rep_hist_total = hist_total;
  }

//+------------------------------------------------------------------+
//| Panel minimization toggle (click handling)                       |
//+------------------------------------------------------------------+
void TogglePanelMinimize()
  {
   m_panel_minimized = !m_panel_minimized;
   m_pa_minimized    = m_panel_minimized;
   if(m_panel_minimized)
     {
      ObjectsDeleteAll(_ChartID, GUI_PREFIX);
     }
   m_eq_dirty = true;
   m_pa_dirty = true;
  }

void ToggleSwingLines()
  {
   m_show_swing_lines = !m_show_swing_lines;
   if(!m_show_swing_lines)
      ObjectsDeleteAll(_ChartID, SWING_PREFIX);
  }

void TogglePause()
  {
   m_user_paused = !m_user_paused;
   if(m_user_paused)
      CancelAllPendings();
  }

void ToggleLevelsButton()
  {
   // BUILD 5.34: the LEVELS button only deletes leftover swing-line
   // objects; swing lines are never drawn (chart stays clean).
   ObjectsDeleteAll(_ChartID, SWING_PREFIX);
  }

//+------------------------------------------------------------------+
//| Chart theme application (TradingView slate)                     |
//+------------------------------------------------------------------+
void ApplyChartTheme()
  {
   if(!InpApplyChartTheme)
      return;
   ChartApplyTemplate(_ChartID, "");
   ChartSetInteger(_ChartID, CHART_BACK_COLOR, 0x141824);
   ChartSetInteger(_ChartID, CHART_TEXT_COLOR, 0xE8F0FC);
   ChartSetInteger(_ChartID, CHART_UP_COLOR,   0x00EBA0);
   ChartSetInteger(_ChartID, CHART_DOWN_COLOR, 0xFF2E5B);
   ChartSetInteger(_ChartID, CHART_BORDER_UP_COLOR,   0x00EBA0);
   ChartSetInteger(_ChartID, CHART_BORDER_DOWN_COLOR, 0xFF2E5B);
   ChartSetInteger(_ChartID, CHART_BACK_TYPE, CHART_BACK_GRADIENT_TOP_BOTTOM);
   ChartSetDouble(_ChartID, CHART_BACK_GRADIENT_TOP, 0x1C2232);
   ChartSetDouble(_ChartID, CHART_BACK_GRADIENT_BOTTOM, 0x0E121C);
  }

//+------------------------------------------------------------------+
//| OnInit                                                          |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(_ChartID == 0)
     {
      Print("Gold X9: OnInit called without a chart context");
      return INIT_FAILED;
     }

   m_gv_prefix = GUI_PREFIX + IntegerToString((int)GetTickCount());

   ApplyChartTheme();
   InitStrategies();
   ApplyAnalysisFilters();

   // equity seeding
   if(IsBacktest())
     {
      SeedEquityHistory();
     }
   else
     {
      m_eq_start_balance = AccountInfoDouble(ACCOUNT_BALANCE);
      m_peak_equity      = m_eq_start_balance;
      m_initial_daily_equity = m_eq_start_balance;
      m_last_day_bar         = TimeCurrent();
     }

   // image skin registry init
   m_sk_btn_n = 0;
   m_sk_clean = true;

   // simulator defaults
   m_sim_tf    = 2;
   m_sim_bars  = 110;
   m_sim_live  = true;

   ComputeLayout();

   // clear any stale panels
   ObjectsDeleteAll(_ChartID, GUI_PREFIX);
   ObjectsDeleteAll(_ChartID, GUI_EQ_PREFIX);
   ObjectsDeleteAll(_ChartID, GUI_PA_PREFIX);

   if(!IsOptimization())
     {
      Print("Gold X9 Aurum Command ", __MQL4_FILE__, " initialized (v", __MQL4_FILE_VERSION__,
            ") on ", Symbol(), " skin=", (InpUseImageSkin ? "image" : "vector"),
            " atelier=", (InpUseAtelierDashboard ? "on" : "off"));
     }
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| OnDeinit                                                        |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(_ChartID == 0)
      return;
   ObjectsDeleteAll(_ChartID, GUI_PREFIX);
   ObjectsDeleteAll(_ChartID, GUI_EQ_PREFIX);
   ObjectsDeleteAll(_ChartID, GUI_PA_PREFIX);
   ObjectsDeleteAll(_ChartID, SWING_PREFIX);
   ObjectsDeleteAll(_ChartID, CD_PREFIX);
   if(!IsOptimization())
      Print("Gold X9 Aurum Command deinitialized (reason ", IntegerToString(reason), ")");
  }

//+------------------------------------------------------------------+
//| OnTick                                                          |
//+------------------------------------------------------------------+
void OnTick()
  {
   if(m_last_panel_update == 0)
      m_last_panel_update = TimeCurrent();

   // spread guard prevents entry spam
   if(SpreadOk())
     {
      ProcessStrategies();
     }

   ManagePositions();
   CheckRiskGuards();

   // dashboard refresh throttled by OnTimer as well; this is the fast path
   if(m_eq_dirty || (TimeCurrent() - m_last_panel_update > 2))
     {
      m_last_panel_update = TimeCurrent();
      UpdateEquitySample();
      SyncClosedTradeEquityCurve();
      BuildDailyProfitStats();
      BuildPeriodStats();
      RenderDashboard();
      RenderProfitAnalyserPanel();
      RenderCandleCountdown();
      if(InpUseAtelierDashboard)
        {
         AtelierRenderChart();
         AtelierRenderEquityChart();
         RenderAtelierDashboard();
         RenderSimDeck();
        }
      m_eq_dirty = false;
      m_pa_dirty = false;
     }
  }

//+------------------------------------------------------------------+
//| OnTimer (panel tick)                                            |
//+------------------------------------------------------------------+
void OnTimer()
  {
   m_last_panel_update = TimeCurrent();
   UpdateEquitySample();
   SyncClosedTradeEquityCurve();
   BuildDailyProfitStats();
   BuildPeriodStats();
   UpdateCompoundLadder();

   ComputeLayout();

   if(!m_panel_minimized)
     {
      RenderDashboard();
     }
   if(!m_pa_minimized)
     {
      RenderProfitAnalyserPanel();
     }
   if(InpShowCandleCountdown)
     {
      RenderCandleCountdown();
     }

   // swing lines: deliberately not drawn (chart stays clean)
   // if(m_show_swing_lines) RenderSwingLines();

   if(InpUseAtelierDashboard)
     {
      AtelierRenderChart();
      AtelierRenderEquityChart();
      RenderAtelierDashboard();
      RenderSimDeck();
     }

   m_eq_dirty = false;
   m_pa_dirty = false;
  }

//+------------------------------------------------------------------+
//| OnTester                                                        |
//+------------------------------------------------------------------+
void OnTester()
  {
   if(IsBacktest())
     {
      UpdateEquitySample();
      BuildDailyProfitStats();
      BuildPeriodStats();
      RenderDashboard();
      RenderProfitAnalyserPanel();
      RenderCandleCountdown();
     }
  }

//+------------------------------------------------------------------+
//| OnChartEvent (minimize / levels / pause / sim controls)         |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id != CHARTEVENT_OBJECT_CLICK)
      return;

   int click_x = (int)lparam;
   string name = sparam;

   // GUI button prefixes are namespaced by m_gv_prefix
   if(StringFind(name, m_gv_prefix + "btn0") == 0)
     {
      TogglePause();
      RenderDashboard();
      return;
     }
   if(StringFind(name, m_gv_prefix + "btn1") == 0)
     {
      ToggleLevelsButton();
      return;
     }
   if(StringFind(name, m_gv_prefix + "btn2") == 0)
     {
      // refresh: rebuild profit stats from history
      m_pa_last_hist = -1;
      m_pp_hist      = -1;
      BuildDailyProfitStats();
      BuildPeriodStats();
      RenderDashboard();
      RenderProfitAnalyserPanel();
      return;
     }

   // timeframe deck
   for(int i = 0; i < 7; i++)
     {
      string nm = m_gv_prefix + "tf" + IntegerToString(i);
      if(StringFind(name, nm) == 0)
        {
         m_sim_tf = i;
         RenderSimDeck();
         return;
         }
     }

   // zoom deck
   for(int i = 0; i < 6; i++)
     {
      string nm = m_gv_prefix + "ctl" + IntegerToString(i);
      if(StringFind(name, nm) == 0)
        {
         if(i == 0) m_sim_bars = MathMin(220, m_sim_bars + 10);
         if(i == 1) m_sim_bars = MathMax(40, m_sim_bars - 10);
         RenderSimDeck();
         return;
         }
     }
  }

//+------------------------------------------------------------------+
//| EA entry point marker                                            |
//+------------------------------------------------------------------+
//  Gold X9 Magma War Room - Aurum Command BUILD 5.34
//  Chart clean of swing lines; equity curve prominent; simulator deck + profit analyser intact.
//+------------------------------------------------------------------+
