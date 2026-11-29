//+------------------------------------------------------------------+
//|                                            Gold_X9_EA_MT4-v4.60_MagmaWarRoom_LPanel.mq4 |
//|                                    Copyright 2026, Gold X9 System |
//|                                   Gold Multi-Strategy Breakout EA |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Gold X9 System"
#property link      "https://example.com"
#property version   "5.00"
#property strict
#property description "Gold X9 Multi-Strategy Breakout EA for MetaTrader 4"
#property description "v5.00: TradingView Slate Pro Split HUD, native in-panel OBJ_BITMAP_LABEL Equity Curve (zero chart lines), pro trading theme."

//--- Enums
enum ENUM_LOT_SIZING
  {
   LOT_FIXED         = 1, // Fixed Lots
   LOT_TIERED        = 2, // Tiered Lot Sizing (1-100)
   LOT_RISK_FACTOR   = 3, // Risk Scale Factor (Legacy %)
   LOT_TRUE_RISK_PCT = 4  // True % Risk by SL Distance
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

//--- Input Parameters
extern string           InpHeader0             = "=== 0. Visual Dashboard Panel (TradingView Slate Pro) ===";
extern bool             InpShowPanel           = true;           // Enable Left Command HUD Panel
extern bool             InpShowEquityPanel     = true;           // Enable In-Panel Equity Curve Widget
extern bool             InpShowSwingLines      = true;           // Draw Fractal Swing Lines on Chart
extern bool             InpApplyChartTheme     = true;           // Apply TradingView Slate Chart Theme on Init
extern color            InpPanelBgColor        = C'26,30,41';    // Panel Background Color (#1A1E29)
extern color            InpPanelCardColor      = C'34,39,54';    // Inner Card Background Color (#222736)
extern color            InpPanelHeaderColor    = C'41,98,255';   // Panel Primary Accent Color (#2962FF)
extern color            InpPanelTextColor      = C'226,232,240'; // Primary Text Color (#E2E8F0)
extern color            InpPanelMutedColor     = C'139,149,168'; // Muted Label Color (#8B95A8)
extern int              InpPanelX              = 16;             // Left Panel X Position (Pixels)
extern int              InpPanelY              = 26;             // Left Panel Y Position (Pixels)
extern int              InpEqPanelMarginX      = 18;             // Equity Panel Right Margin (Pixels)
extern int              InpEqPanelMarginY      = 18;             // Equity Panel Bottom Margin (Pixels)
extern int              InpEqSampleSeconds     = 15;             // Live Equity Curve Sample Interval (Sec)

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
extern bool             InpRunStrategy8        = true;           // Run Strategy 8 (H1 Leash 5/3)
extern bool             InpRunStrategy9        = true;           // Run Strategy 9 (M15 Scalp 5/5)

extern string           InpHeader3             = "=== 3. Money Management ===";
extern ENUM_LOT_SIZING  InpLotSizingMethod     = LOT_TIERED;     // Lot Sizing Method
extern int              InpTieredLotsValue     = 50;             // Tiered Meter (1-100)
extern double           InpFixedLotSize        = 0.10;           // Fixed Lot Size
extern double           InpRiskScaleFactor     = 1.0;            // Risk Scale / True Risk (%)
extern double           InpMaxLotCap           = 50.0;           // Maximum Lot Cap Per Order

extern string           InpHeader4             = "=== 4. Risk Safeguards ===";
extern double           InpMaxDailyDDPercent   = 2.5;            // Max Daily Equity Drawdown (%)
extern double           InpMaxTotalDDPercent   = 8.0;            // Max Total/HWM Equity Drawdown (%)
extern bool             InpEnableRandomizer    = false;          // Prop Firm Randomizer Offsets
extern int              InpRandomMaxPoints     = 15;             // Random Point Variation (+/- Points)
extern double           InpPendingExpiryHours  = 15.0;           // Pending Order Expiration (Hours)
extern double           InpMinClearancePct     = 0.02;           // Min Clearance from Swing %

//--- Equity Curve Bitmap Constants
#define EQ_MAX_POINTS  240
#define EQ_PANEL_W     486
#define EQ_PANEL_H     250
#define EQ_BMP_W       462
#define EQ_BMP_H       168

//--- Global Variables
SubStrategyConfig m_strategies[9];
StrategyRuntime   m_runtime[9];
EquityPoint       m_eq_points[EQ_MAX_POINTS];
int               m_eq_count             = 0;
double            m_eq_start_balance     = 0.0;
int               m_eq_filter_mode       = 0;     // 0=ALL, 1=TODAY
bool              m_eq_show_hwm          = true;
bool              m_eq_minimized         = false;
datetime          m_last_eq_sample       = 0;
uint              m_eq_pixels[];
string            m_eq_res_name          = "";
int               m_last_chart_w         = 0;
int               m_last_chart_h         = 0;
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
#define SWING_PREFIX  "GoldX9_SWING_"

//--- TradingView Slate Pro Theme Colors (100% MT4-safe flat RGB)
#define CLR_POSITIVE    C'8,153,129'    // #089981 Bull Teal-Green
#define CLR_NEGATIVE    C'242,54,69'    // #F23645 Bear Crimson-Red
#define CLR_WARNING     C'247,166,0'    // #F7A600 Institutional Amber
#define CLR_INFO        C'96,165,250'   // #60A5FA Slate Header Blue
#define CLR_LIME        C'38,166,154'   // #26A69A Equity Teal
#define CLR_CYAN        C'0,188,212'    // #00BCD4 Info Cyan
#define CLR_ORANGE      C'247,166,0'    // #F7A600 Salvage Amber
#define CLR_MUTED       C'139,149,168'  // #8B95A8 Muted Slate
#define CLR_WHITE       C'255,255,255'  // #FFFFFF Pure White
#define CLR_CARD2       C'42,48,66'     // #2A3042 Sub-Card Surface
#define CLR_BORDER      C'54,60,78'     // #363C4E Subtle Slate Border
#define CLR_BTN_BG      C'38,44,61'     // #262C3D Button Surface
#define CLR_BTN_BORDER  C'59,66,86'     // #3B4256 Button Border
#define CLR_BTN_RED     C'68,27,36'     // #441B24 Kill Button BG
#define CLR_BTN_RED_BD  C'155,44,59'    // #9B2C3B Kill Button Border
#define CLR_BTN_RED_FG  C'255,107,125'  // #FF6B7D Kill Button Text
#define CLR_TRACK_BG    C'19,23,34'     // #131722 Meter Track BG
#define CLR_CANVAS_BG   C'20,24,36'     // #141824 Equity Canvas BG
#define CLR_BUY_BTN_FG  C'96,165,250'   // #60A5FA Close Buy Text
#define CLR_SELL_BTN_FG C'251,113,133'  // #FB7185 Close Sell Text

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   MathSrand((uint)(GetTickCount() + AccountNumber() + InpMagicNumber));

   if(InpApplyChartTheme)
      ApplySlateChartTheme();

   m_gv_prefix        = StringFormat("GX9_%d_%s_%d_", AccountNumber(), Symbol(), InpMagicNumber);
   m_eq_res_name      = "::GoldX9_Eq_" + IntegerToString(ChartID()) + "_" + IntegerToString(InpMagicNumber);
   m_show_swing_lines = InpShowSwingLines;

   //--- Clean any stale GUI or legacy chart-space EQ trend lines from previous versions
   ObjectsDeleteAll(0, GUI_PREFIX);
   ObjectsDeleteAll(0, GUI_EQ_PREFIX);

   ArrayResize(m_eq_pixels, EQ_BMP_W * EQ_BMP_H);
   EqClearCanvas(EqMakeARGB(255, 20, 24, 36));

   LoadOrInitEquityState();
   InitSubStrategies();
   ResetRuntimeCache();
   SeedEquityHistory();

   m_last_chart_w = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
   m_last_chart_h = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);

   bool can_render = (!IsTesting() || IsVisualMode());
   if(can_render)
     {
      if(InpShowPanel)
         RenderDashboard();
      if(InpShowEquityPanel)
         RenderEquityCurvePanel();
      ChartRedraw(0);
     }

   Print("Gold X9 EA MT4 v5.00 (TradingView Slate Pro + In-Panel Equity Curve) Initialized Successfully.");
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, GUI_PREFIX);
   ObjectsDeleteAll(0, GUI_EQ_PREFIX);
   ObjectsDeleteAll(0, SWING_PREFIX);
   if(StringLen(m_eq_res_name) > 0)
      ResourceFree(m_eq_res_name);
   ChartRedraw(0);
   Print("Gold X9 EA MT4 Deinitialized (Reason: ", reason, ").");
  }

//+------------------------------------------------------------------+
//| Apply TradingView Slate Pro MT4 Chart Theme                      |
//+------------------------------------------------------------------+
void ApplySlateChartTheme()
  {
   ChartSetInteger(0, CHART_MODE, CHART_CANDLES);
   ChartSetInteger(0, CHART_SHOW_GRID, false);
   ChartSetInteger(0, CHART_AUTOSCROLL, true);
   ChartSetInteger(0, CHART_SHIFT, true);
   ChartSetInteger(0, CHART_FOREGROUND, false);

   color bg   = C'19,23,34';    // #131722 Deep TradingView Slate
   color fg   = C'139,149,168'; // #8B95A8 Crisp Scale Labels
   color grid = C'30,36,51';    // #1E2433 Subtle Grid
   color bull = C'8,153,129';   // #089981 Institutional Bull Teal
   color bear = C'242,54,69';   // #F23645 Institutional Bear Red

   ChartSetInteger(0, CHART_COLOR_BACKGROUND, bg);
   ChartSetInteger(0, CHART_COLOR_FOREGROUND, fg);
   ChartSetInteger(0, CHART_COLOR_GRID, grid);
   ChartSetInteger(0, CHART_COLOR_CHART_UP, bull);
   ChartSetInteger(0, CHART_COLOR_CHART_DOWN, bear);
   ChartSetInteger(0, CHART_COLOR_CANDLE_BULL, bull);
   ChartSetInteger(0, CHART_COLOR_CANDLE_BEAR, bear);
   ChartSetInteger(0, CHART_COLOR_CHART_LINE, fg);
   ChartSetInteger(0, CHART_COLOR_VOLUME, C'54,60,78');
   ChartSetInteger(0, CHART_COLOR_BID, bull);
   ChartSetInteger(0, CHART_COLOR_ASK, bear);
  }

//+------------------------------------------------------------------+
//| Chart Event Handler (Interactive HUD Buttons & Chart Resize)     |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   //--- Reposition Bottom-Right Equity Panel cleanly on chart resize
   if(id == CHARTEVENT_CHART_CHANGE)
     {
      int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
      int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
      if(cw > 0 && ch > 0 && (cw != m_last_chart_w || ch != m_last_chart_h))
        {
         m_last_chart_w = cw;
         m_last_chart_h = ch;
         if(InpShowEquityPanel)
           {
            RenderEquityCurvePanel();
            ChartRedraw(0);
           }
        }
      return;
     }

   if(id != CHARTEVENT_OBJECT_CLICK)
      return;

   //--- Left Command HUD Buttons
   if(sparam == GUI_PREFIX + "BtnMin")
     {
      m_panel_minimized = !m_panel_minimized;
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ObjectsDeleteAll(0, GUI_PREFIX);
      RenderDashboard();
      ChartRedraw(0);
     }
   else if(sparam == GUI_PREFIX + "BtnPause")
     {
      m_user_paused = !m_user_paused;
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      RenderDashboard();
      ChartRedraw(0);
      Print(m_user_paused ? "Gold X9: Trading PAUSED by user." : "Gold X9: Trading RESUMED by user.");
     }
   else if(sparam == GUI_PREFIX + "BtnLevels")
     {
      m_show_swing_lines = !m_show_swing_lines;
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      if(!m_show_swing_lines)
         ObjectsDeleteAll(0, SWING_PREFIX);
      else
         RenderSwingLines();
      RenderDashboard();
      ChartRedraw(0);
     }
   else if(sparam == GUI_PREFIX + "BtnCloseAll")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      CloseAllPositionsAndOrders();
      RecordLiveEquitySample(true);
      RenderDashboard();
      if(InpShowEquityPanel) RenderEquityCurvePanel();
      ChartRedraw(0);
      Print("Gold X9: Emergency CLOSE ALL triggered from Dashboard.");
     }
   else if(sparam == GUI_PREFIX + "BtnCloseBuys")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ClosePositionsByType(OP_BUY);
      RecordLiveEquitySample(true);
      RenderDashboard();
      if(InpShowEquityPanel) RenderEquityCurvePanel();
      ChartRedraw(0);
     }
   else if(sparam == GUI_PREFIX + "BtnCloseSells")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ClosePositionsByType(OP_SELL);
      RecordLiveEquitySample(true);
      RenderDashboard();
      if(InpShowEquityPanel) RenderEquityCurvePanel();
      ChartRedraw(0);
     }
   else if(sparam == GUI_PREFIX + "BtnDelPend")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      DeleteAllPendingOrders();
      RenderDashboard();
      ChartRedraw(0);
     }
   else if(sparam == GUI_PREFIX + "BtnBEAll")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ApplyBreakevenAll();
      RenderDashboard();
      ChartRedraw(0);
     }
   else if(sparam == GUI_PREFIX + "BtnTrailAll")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ApplyTrailingAll();
      RenderDashboard();
      ChartRedraw(0);
     }
   else if(sparam == GUI_PREFIX + "BtnRefresh")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ObjectsDeleteAll(0, GUI_PREFIX);
      ObjectsDeleteAll(0, GUI_EQ_PREFIX);
      SeedEquityHistory();
      if(InpShowPanel) RenderDashboard();
      if(InpShowEquityPanel) RenderEquityCurvePanel();
      ChartRedraw(0);
     }
   //--- Bottom-Right Equity Curve Widget Buttons
   else if(sparam == GUI_EQ_PREFIX + "BtnAll")
     {
      m_eq_filter_mode = 0;
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      RenderEquityCurvePanel();
      ChartRedraw(0);
     }
   else if(sparam == GUI_EQ_PREFIX + "BtnToday")
     {
      m_eq_filter_mode = 1;
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      RenderEquityCurvePanel();
      ChartRedraw(0);
     }
   else if(sparam == GUI_EQ_PREFIX + "BtnHWM")
     {
      m_eq_show_hwm = !m_eq_show_hwm;
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      RenderEquityCurvePanel();
      ChartRedraw(0);
     }
   else if(sparam == GUI_EQ_PREFIX + "BtnEqMin")
     {
      m_eq_minimized = !m_eq_minimized;
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ObjectsDeleteAll(0, GUI_EQ_PREFIX);
      RenderEquityCurvePanel();
      ChartRedraw(0);
     }
  }

//+------------------------------------------------------------------+
//| Load or Initialize Persistent Equity & HWM State                 |
//+------------------------------------------------------------------+
void LoadOrInitEquityState()
  {
   datetime today_bar = iTime(Symbol(), PERIOD_D1, 0);
   double eq = AccountEquity();

   if(IsTesting() || IsOptimization())
     {
      m_last_day_bar = today_bar;
      m_initial_daily_equity = eq;
      m_peak_equity = MathMax(AccountBalance(), eq);
      return;
     }

   string gv_day    = m_gv_prefix + "DAY";
   string gv_day_eq = m_gv_prefix + "DAY_EQ";
   string gv_peak   = m_gv_prefix + "PEAK_EQ";

   if(GlobalVariableCheck(gv_day) && GlobalVariableCheck(gv_day_eq) && (datetime)GlobalVariableGet(gv_day) == today_bar)
     {
      m_last_day_bar = today_bar;
      m_initial_daily_equity = GlobalVariableGet(gv_day_eq);
     }
   else
     {
      m_last_day_bar = today_bar;
      m_initial_daily_equity = eq;
      GlobalVariableSet(gv_day, (double)today_bar);
      GlobalVariableSet(gv_day_eq, eq);
     }

   if(GlobalVariableCheck(gv_peak))
      m_peak_equity = MathMax(GlobalVariableGet(gv_peak), eq);
   else
      m_peak_equity = MathMax(AccountBalance(), eq);

   GlobalVariableSet(gv_peak, m_peak_equity);
  }

//+------------------------------------------------------------------+
//| Reset Runtime Cache                                              |
//+------------------------------------------------------------------+
void ResetRuntimeCache()
  {
   for(int i = 0; i < 9; i++)
     {
      m_runtime[i].last_bar_time = 0;
      m_runtime[i].cached_swing_high = 0.0;
      m_runtime[i].cached_swing_low  = 0.0;
      m_runtime[i].cached_valid      = false;
      m_runtime[i].last_close_time   = 0;
     }
  }

//+------------------------------------------------------------------+
//| Initialize Sub-Strategy Presets                                  |
//+------------------------------------------------------------------+
void InitSubStrategies()
  {
   // Strategy 1 (D1 Heavy Swing)
   m_strategies[0].id = 1; m_strategies[0].name = "D1 Heavy Swing"; m_strategies[0].short_name = "S1 D1"; m_strategies[0].tf = PERIOD_D1;
   m_strategies[0].fractal_left = 25; m_strategies[0].fractal_right = 3;
   m_strategies[0].buy_offset_pct = -0.15; m_strategies[0].sell_offset_pct = 0.15;
   m_strategies[0].stop_loss_pct = 3.5; m_strategies[0].take_profit_pct = 1.2;
   m_strategies[0].breakeven_trigger_pct = 0.3; m_strategies[0].breakeven_lock_pct = 0.05;
   m_strategies[0].trailing_trigger_pct = 0.5; m_strategies[0].trailing_dist_pct = 0.4;
   m_strategies[0].max_trailing_pct = 2.0; m_strategies[0].salvage_trigger_pct = 1.5;
   m_strategies[0].salvage_target_pct = -0.20; m_strategies[0].risk_weight = 0.15;

   // Strategy 2 (D1 Mid Swing)
   m_strategies[1].id = 2; m_strategies[1].name = "D1 Mid Swing"; m_strategies[1].short_name = "S2 D1"; m_strategies[1].tf = PERIOD_D1;
   m_strategies[1].fractal_left = 15; m_strategies[1].fractal_right = 3;
   m_strategies[1].buy_offset_pct = -0.12; m_strategies[1].sell_offset_pct = 0.12;
   m_strategies[1].stop_loss_pct = 3.0; m_strategies[1].take_profit_pct = 1.0;
   m_strategies[1].breakeven_trigger_pct = 0.25; m_strategies[1].breakeven_lock_pct = 0.04;
   m_strategies[1].trailing_trigger_pct = 0.4; m_strategies[1].trailing_dist_pct = 0.35;
   m_strategies[1].max_trailing_pct = 1.8; m_strategies[1].salvage_trigger_pct = 1.2;
   m_strategies[1].salvage_target_pct = -0.18; m_strategies[1].risk_weight = 0.13;

   // Strategy 3 (D1 Fast Swing)
   m_strategies[2].id = 3; m_strategies[2].name = "D1 Fast Swing"; m_strategies[2].short_name = "S3 D1"; m_strategies[2].tf = PERIOD_D1;
   m_strategies[2].fractal_left = 7; m_strategies[2].fractal_right = 2;
   m_strategies[2].buy_offset_pct = -0.10; m_strategies[2].sell_offset_pct = 0.10;
   m_strategies[2].stop_loss_pct = 2.5; m_strategies[2].take_profit_pct = 0.85;
   m_strategies[2].breakeven_trigger_pct = 0.2; m_strategies[2].breakeven_lock_pct = 0.03;
   m_strategies[2].trailing_trigger_pct = 0.35; m_strategies[2].trailing_dist_pct = 0.3;
   m_strategies[2].max_trailing_pct = 1.5; m_strategies[2].salvage_trigger_pct = 1.0;
   m_strategies[2].salvage_target_pct = -0.15; m_strategies[2].risk_weight = 0.12;

   // Strategy 4 (H4 Trend Breakout)
   m_strategies[3].id = 4; m_strategies[3].name = "H4 Trend Breakout"; m_strategies[3].short_name = "S4 H4"; m_strategies[3].tf = PERIOD_H4;
   m_strategies[3].fractal_left = 12; m_strategies[3].fractal_right = 8;
   m_strategies[3].buy_offset_pct = -0.09; m_strategies[3].sell_offset_pct = 0.09;
   m_strategies[3].stop_loss_pct = 2.2; m_strategies[3].take_profit_pct = 0.8;
   m_strategies[3].breakeven_trigger_pct = 0.15; m_strategies[3].breakeven_lock_pct = 0.03;
   m_strategies[3].trailing_trigger_pct = 0.3; m_strategies[3].trailing_dist_pct = 0.25;
   m_strategies[3].max_trailing_pct = 1.2; m_strategies[3].salvage_trigger_pct = 1.0;
   m_strategies[3].salvage_target_pct = -0.15; m_strategies[3].risk_weight = 0.12;

   // Strategy 5 (H1 Room Wide)
   m_strategies[4].id = 5; m_strategies[4].name = "H1 Room Wide"; m_strategies[4].short_name = "S5 H1"; m_strategies[4].tf = PERIOD_H1;
   m_strategies[4].fractal_left = 10; m_strategies[4].fractal_right = 6;
   m_strategies[4].buy_offset_pct = -0.08; m_strategies[4].sell_offset_pct = 0.08;
   m_strategies[4].stop_loss_pct = 2.0; m_strategies[4].take_profit_pct = 0.75;
   m_strategies[4].breakeven_trigger_pct = 0.12; m_strategies[4].breakeven_lock_pct = 0.025;
   m_strategies[4].trailing_trigger_pct = 0.25; m_strategies[4].trailing_dist_pct = 0.2;
   m_strategies[4].max_trailing_pct = 1.0; m_strategies[4].salvage_trigger_pct = 1.0;
   m_strategies[4].salvage_target_pct = -0.15; m_strategies[4].risk_weight = 0.11;

   // Strategy 6 (H1 Room Mid)
   m_strategies[5].id = 6; m_strategies[5].name = "H1 Room Mid"; m_strategies[5].short_name = "S6 H1"; m_strategies[5].tf = PERIOD_H1;
   m_strategies[5].fractal_left = 8; m_strategies[5].fractal_right = 5;
   m_strategies[5].buy_offset_pct = -0.08; m_strategies[5].sell_offset_pct = 0.08;
   m_strategies[5].stop_loss_pct = 2.0; m_strategies[5].take_profit_pct = 0.7;
   m_strategies[5].breakeven_trigger_pct = 0.1; m_strategies[5].breakeven_lock_pct = 0.025;
   m_strategies[5].trailing_trigger_pct = 0.2; m_strategies[5].trailing_dist_pct = 0.2;
   m_strategies[5].max_trailing_pct = 1.0; m_strategies[5].salvage_trigger_pct = 1.0;
   m_strategies[5].salvage_target_pct = -0.15; m_strategies[5].risk_weight = 0.10;

   // Strategy 7 (H1 Tight Leash)
   m_strategies[6].id = 7; m_strategies[6].name = "H1 Tight Leash"; m_strategies[6].short_name = "S7 H1"; m_strategies[6].tf = PERIOD_H1;
   m_strategies[6].fractal_left = 6; m_strategies[6].fractal_right = 4;
   m_strategies[6].buy_offset_pct = -0.07; m_strategies[6].sell_offset_pct = 0.07;
   m_strategies[6].stop_loss_pct = 1.8; m_strategies[6].take_profit_pct = 0.65;
   m_strategies[6].breakeven_trigger_pct = 0.1; m_strategies[6].breakeven_lock_pct = 0.02;
   m_strategies[6].trailing_trigger_pct = 0.18; m_strategies[6].trailing_dist_pct = 0.18;
   m_strategies[6].max_trailing_pct = 0.9; m_strategies[6].salvage_trigger_pct = 0.9;
   m_strategies[6].salvage_target_pct = -0.12; m_strategies[6].risk_weight = 0.09;

   // Strategy 8 (H1 Scalp Leash)
   m_strategies[7].id = 8; m_strategies[7].name = "H1 Scalp Leash"; m_strategies[7].short_name = "S8 H1"; m_strategies[7].tf = PERIOD_H1;
   m_strategies[7].fractal_left = 5; m_strategies[7].fractal_right = 3;
   m_strategies[7].buy_offset_pct = -0.06; m_strategies[7].sell_offset_pct = 0.06;
   m_strategies[7].stop_loss_pct = 1.5; m_strategies[7].take_profit_pct = 0.6;
   m_strategies[7].breakeven_trigger_pct = 0.08; m_strategies[7].breakeven_lock_pct = 0.02;
   m_strategies[7].trailing_trigger_pct = 0.15; m_strategies[7].trailing_dist_pct = 0.15;
   m_strategies[7].max_trailing_pct = 0.8; m_strategies[7].salvage_trigger_pct = 0.8;
   m_strategies[7].salvage_target_pct = -0.10; m_strategies[7].risk_weight = 0.08;

   // Strategy 9 (M15 Benchmark Base)
   m_strategies[8].id = 9; m_strategies[8].name = "M15 Base Benchmark"; m_strategies[8].short_name = "S9 M15"; m_strategies[8].tf = PERIOD_M15;
   m_strategies[8].fractal_left = 5; m_strategies[8].fractal_right = 5;
   m_strategies[8].buy_offset_pct = -0.08; m_strategies[8].sell_offset_pct = 0.08;
   m_strategies[8].stop_loss_pct = 2.0; m_strategies[8].take_profit_pct = 0.7;
   m_strategies[8].breakeven_trigger_pct = 0.1; m_strategies[8].breakeven_lock_pct = 0.025;
   m_strategies[8].trailing_trigger_pct = 0.2; m_strategies[8].trailing_dist_pct = 0.2;
   m_strategies[8].max_trailing_pct = 1.0; m_strategies[8].salvage_trigger_pct = 1.0;
   m_strategies[8].salvage_target_pct = -0.15; m_strategies[8].risk_weight = 0.10;

   // Profile Activation
   for(int i = 0; i < 9; i++)
     {
      if(InpTradeFrequency == FREQ_EXTREMELY_LOW)      m_strategies[i].active = (i < 3);
      else if(InpTradeFrequency == FREQ_LOW)           m_strategies[i].active = (i < 5);
      else if(InpTradeFrequency == FREQ_MODERATE)      m_strategies[i].active = (i < 7);
      else if(InpTradeFrequency == FREQ_HIGH)          m_strategies[i].active = (i < 8);
      else if(InpTradeFrequency == FREQ_VERY_HIGH)     m_strategies[i].active = true;
      else
        {
         if(i == 0) m_strategies[i].active = InpRunStrategy1;
         if(i == 1) m_strategies[i].active = InpRunStrategy2;
         if(i == 2) m_strategies[i].active = InpRunStrategy3;
         if(i == 3) m_strategies[i].active = InpRunStrategy4;
         if(i == 4) m_strategies[i].active = InpRunStrategy5;
         if(i == 5) m_strategies[i].active = InpRunStrategy6;
         if(i == 6) m_strategies[i].active = InpRunStrategy7;
         if(i == 7) m_strategies[i].active = InpRunStrategy8;
         if(i == 8) m_strategies[i].active = InpRunStrategy9;
        }
     }
  }

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   datetime today_bar = iTime(Symbol(), PERIOD_D1, 0);
   if(today_bar != m_last_day_bar && today_bar > 0)
     {
      m_initial_daily_equity = AccountEquity();
      m_last_day_bar = today_bar;
      m_daily_halted = false;
      if(!IsTesting() && !IsOptimization())
        {
         GlobalVariableSet(m_gv_prefix + "DAY", (double)today_bar);
         GlobalVariableSet(m_gv_prefix + "DAY_EQ", m_initial_daily_equity);
        }
     }

   double eq = AccountEquity();
   if(eq > m_peak_equity)
     {
      m_peak_equity = eq;
      if(!IsTesting() && !IsOptimization())
         GlobalVariableSet(m_gv_prefix + "PEAK_EQ", m_peak_equity);
     }

   bool can_render = (!IsTesting() || IsVisualMode());
   RecordLiveEquitySample(false);

   if(CheckDrawdownBreach())
     {
      if(can_render && (TimeCurrent() - m_last_panel_update >= 1))
        {
         if(InpShowPanel) RenderDashboard();
         if(InpShowEquityPanel) RenderEquityCurvePanel();
         ChartRedraw(0);
         m_last_panel_update = TimeCurrent();
        }
      return;
     }

   ManageOpenPositions();
   CleanExpiredPendingOrders();
   if(InpCancelOppositePend)
      CancelOppositePendingOnFill();

   double spread_points = (Ask - Bid) / Point;
   if(!m_user_paused && spread_points <= InpMaxSpreadPoints)
     {
      for(int i = 0; i < 9; i++)
        {
         if(!m_strategies[i].active)
            continue;

         int magic = InpMagicNumber + m_strategies[i].id;
         ProcessStrategy(i, m_strategies[i], magic);
        }
     }

   if(can_render && (TimeCurrent() - m_last_panel_update >= 1))
     {
      if(m_show_swing_lines)
         RenderSwingLines();
      if(InpShowPanel)
         RenderDashboard();
      if(InpShowEquityPanel)
         RenderEquityCurvePanel();
      ChartRedraw(0);
      m_last_panel_update = TimeCurrent();
     }
  }

//+------------------------------------------------------------------+
//| Drawdown Safeguard Check (Daily & HWM Total DD)                  |
//+------------------------------------------------------------------+
bool CheckDrawdownBreach()
  {
   if(m_daily_halted || m_total_halted)
      return true;

   double current_equity = AccountEquity();
   double daily_dd = (m_initial_daily_equity > 0) ? ((m_initial_daily_equity - current_equity) / m_initial_daily_equity) * 100.0 : 0.0;
   if(daily_dd >= InpMaxDailyDDPercent)
     {
      Print(StringFormat("CRITICAL: Daily Drawdown limit hit (%.2f%%). Halting trading today.", daily_dd));
      CloseAllPositionsAndOrders();
      m_daily_halted = true;
      return true;
     }

   double ref_peak = MathMax(m_peak_equity, AccountBalance());
   double total_dd = (ref_peak > 0) ? ((ref_peak - current_equity) / ref_peak) * 100.0 : 0.0;
   if(total_dd >= InpMaxTotalDDPercent)
     {
      Print(StringFormat("CRITICAL: Total HWM Drawdown limit hit (%.2f%%). Halting trading.", total_dd));
      CloseAllPositionsAndOrders();
      m_total_halted = true;
      return true;
     }

   return false;
  }

//+------------------------------------------------------------------+
//| Close All EA Orders and Positions (MT4)                          |
//+------------------------------------------------------------------+
void CloseAllPositionsAndOrders()
  {
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
         continue;
      if(OrderSymbol() != Symbol())
         continue;

      int magic = OrderMagicNumber();
      if(magic < InpMagicNumber + 1 || magic > InpMagicNumber + 9)
         continue;

      RefreshRates();
      int type = OrderType();
      if(type == OP_BUY)
        {
         if(!OrderClose(OrderTicket(), OrderLots(), NormalizeDouble(Bid, Digits), InpSlippagePoints, clrRed))
            Print("Error closing buy order #", OrderTicket(), ": ", GetLastError());
        }
      else if(type == OP_SELL)
        {
         if(!OrderClose(OrderTicket(), OrderLots(), NormalizeDouble(Ask, Digits), InpSlippagePoints, clrRed))
            Print("Error closing sell order #", OrderTicket(), ": ", GetLastError());
        }
      else if(type > OP_SELL)
        {
         if(!OrderDelete(OrderTicket()))
            Print("Error deleting pending order #", OrderTicket(), ": ", GetLastError());
        }
     }
  }

//+------------------------------------------------------------------+
//| Close Positions By Type (OP_BUY or OP_SELL)                      |
//+------------------------------------------------------------------+
void ClosePositionsByType(int close_type)
  {
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
         continue;
      if(OrderSymbol() != Symbol())
         continue;
      int magic = OrderMagicNumber();
      if(magic < InpMagicNumber + 1 || magic > InpMagicNumber + 9)
         continue;
      if(OrderType() != close_type)
         continue;

      RefreshRates();
      if(close_type == OP_BUY)
        {
         if(!OrderClose(OrderTicket(), OrderLots(), NormalizeDouble(Bid, Digits), InpSlippagePoints, clrRed))
            Print("Close BUY error #", OrderTicket(), ": ", GetLastError());
        }
      else if(close_type == OP_SELL)
        {
         if(!OrderClose(OrderTicket(), OrderLots(), NormalizeDouble(Ask, Digits), InpSlippagePoints, clrRed))
            Print("Close SELL error #", OrderTicket(), ": ", GetLastError());
        }
     }
  }

//+------------------------------------------------------------------+
//| Delete All Pending Orders for EA                                 |
//+------------------------------------------------------------------+
void DeleteAllPendingOrders()
  {
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
         continue;
      if(OrderSymbol() != Symbol())
         continue;
      int magic = OrderMagicNumber();
      if(magic < InpMagicNumber + 1 || magic > InpMagicNumber + 9)
         continue;
      if(OrderType() > OP_SELL)
        {
         if(!OrderDelete(OrderTicket()))
            Print("Delete pending error #", OrderTicket(), ": ", GetLastError());
        }
     }
  }

//+------------------------------------------------------------------+
//| Apply Breakeven to All Eligible Open Positions                   |
//+------------------------------------------------------------------+
void ApplyBreakevenAll()
  {
   double stop_level = MathMax((double)MarketInfo(Symbol(), MODE_STOPLEVEL), 1.0) * Point;
   double freeze_level = (double)MarketInfo(Symbol(), MODE_FREEZELEVEL) * Point;
   double min_dist = MathMax(stop_level, freeze_level);

   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
         continue;
      if(OrderSymbol() != Symbol())
         continue;
      int magic = OrderMagicNumber();
      if(magic < InpMagicNumber + 1 || magic > InpMagicNumber + 9)
         continue;
      int type = OrderType();
      if(type > OP_SELL)
         continue;

      int strat_index = (magic - InpMagicNumber) - 1;
      SubStrategyConfig strat = m_strategies[strat_index];
      RefreshRates();
      double open_price = OrderOpenPrice();
      double current_sl = NormalizeDouble(OrderStopLoss(), Digits);
      double current_tp = NormalizeDouble(OrderTakeProfit(), Digits);

      if(type == OP_BUY)
        {
         double profit_pct = ((Bid - open_price) / open_price) * 100.0;
         if(profit_pct >= strat.breakeven_trigger_pct)
           {
            double new_sl = NormalizeDouble(open_price * (1.0 + (strat.breakeven_lock_pct / 100.0)), Digits);
            if(new_sl <= Bid - min_dist && (current_sl == 0.0 || new_sl >= current_sl + Point))
               if(!OrderModify(OrderTicket(), open_price, new_sl, current_tp, 0, clrDodgerBlue))
                  Print("BE All Buy Error #", OrderTicket(), ": ", GetLastError());
           }
        }
      else if(type == OP_SELL)
        {
         double profit_pct = ((open_price - Ask) / open_price) * 100.0;
         if(profit_pct >= strat.breakeven_trigger_pct)
           {
            double new_sl = NormalizeDouble(open_price * (1.0 - (strat.breakeven_lock_pct / 100.0)), Digits);
            if(new_sl >= Ask + min_dist && (current_sl == 0.0 || new_sl <= current_sl - Point))
               if(!OrderModify(OrderTicket(), open_price, new_sl, current_tp, 0, clrDodgerBlue))
                  Print("BE All Sell Error #", OrderTicket(), ": ", GetLastError());
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| Apply Trailing to All Eligible Open Positions                    |
//+------------------------------------------------------------------+
void ApplyTrailingAll()
  {
   double stop_level = MathMax((double)MarketInfo(Symbol(), MODE_STOPLEVEL), 1.0) * Point;
   double freeze_level = (double)MarketInfo(Symbol(), MODE_FREEZELEVEL) * Point;
   double min_dist = MathMax(stop_level, freeze_level);

   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
         continue;
      if(OrderSymbol() != Symbol())
         continue;
      int magic = OrderMagicNumber();
      if(magic < InpMagicNumber + 1 || magic > InpMagicNumber + 9)
         continue;
      int type = OrderType();
      if(type > OP_SELL)
         continue;

      int strat_index = (magic - InpMagicNumber) - 1;
      SubStrategyConfig strat = m_strategies[strat_index];
      RefreshRates();
      double open_price = OrderOpenPrice();
      double current_sl = NormalizeDouble(OrderStopLoss(), Digits);
      double current_tp = NormalizeDouble(OrderTakeProfit(), Digits);

      if(type == OP_BUY)
        {
         double profit_pct = ((Bid - open_price) / open_price) * 100.0;
         if(profit_pct >= strat.trailing_trigger_pct)
           {
            double max_sl = NormalizeDouble(open_price * (1.0 + (strat.max_trailing_pct / 100.0)), Digits);
            double new_sl = NormalizeDouble(Bid * (1.0 - (strat.trailing_dist_pct / 100.0)), Digits);
            if(new_sl > max_sl) new_sl = max_sl;
            if(new_sl <= Bid - min_dist && (current_sl == 0.0 || new_sl >= current_sl + Point))
               if(!OrderModify(OrderTicket(), open_price, new_sl, current_tp, 0, clrLimeGreen))
                  Print("Trail All Buy Error #", OrderTicket(), ": ", GetLastError());
           }
        }
      else if(type == OP_SELL)
        {
         double profit_pct = ((open_price - Ask) / open_price) * 100.0;
         if(profit_pct >= strat.trailing_trigger_pct)
           {
            double min_sl = NormalizeDouble(open_price * (1.0 - (strat.max_trailing_pct / 100.0)), Digits);
            double new_sl = NormalizeDouble(Ask * (1.0 + (strat.trailing_dist_pct / 100.0)), Digits);
            if(new_sl < min_sl) new_sl = min_sl;
            if(new_sl >= Ask + min_dist && (current_sl == 0.0 || new_sl <= current_sl - Point))
               if(!OrderModify(OrderTicket(), open_price, new_sl, current_tp, 0, clrLimeGreen))
                  Print("Trail All Sell Error #", OrderTicket(), ": ", GetLastError());
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| OCO: Cancel Opposite Pending Order When One Side Fills           |
//+------------------------------------------------------------------+
void CancelOppositePendingOnFill()
  {
   for(int s = 0; s < 9; s++)
     {
      int magic = InpMagicNumber + m_strategies[s].id;
      bool has_open_pos = false;

      for(int i = 0; i < OrdersTotal(); i++)
        {
         if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
           {
            if(OrderSymbol() == Symbol() && OrderMagicNumber() == magic && OrderType() <= OP_SELL)
              {
               has_open_pos = true;
               break;
              }
           }
        }

      if(!has_open_pos)
         continue;

      for(int i = OrdersTotal() - 1; i >= 0; i--)
        {
         if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
           {
            if(OrderSymbol() == Symbol() && OrderMagicNumber() == magic && OrderType() > OP_SELL)
              {
               if(!OrderDelete(OrderTicket()))
                  Print("OCO OrderDelete Error #", OrderTicket(), ": ", GetLastError());
              }
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| Process Strategy Logic & Swing Detection                         |
//+------------------------------------------------------------------+
void ProcessStrategy(int idx, SubStrategyConfig &strat, int magic)
  {
   int active_count = 0;
   for(int i = 0; i < OrdersTotal(); i++)
     {
      if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
        {
         if(OrderSymbol() == Symbol() && OrderMagicNumber() == magic)
            active_count++;
        }
     }

   if(active_count > 0)
      return;

   if(InpMaxOpenPositions > 0 && CountTotalEAOpenPositions() >= InpMaxOpenPositions)
      return;

   // Cooldown check after recent close on this magic
   if(InpCooldownMinutes > 0)
     {
      datetime last_close = GetLastCloseTimeForMagic(magic);
      if(last_close > 0 && (TimeCurrent() - last_close) < InpCooldownMinutes * 60)
         return;
     }

   double swing_high = 0.0, swing_low = 0.0;
   if(!GetCachedFractalSwing(idx, strat.tf, strat.fractal_left, strat.fractal_right, swing_high, swing_low))
      return;

   RefreshRates();
   double clearance_dist = (InpMinClearancePct / 100.0) * Ask;
   double stop_level = MathMax((double)MarketInfo(Symbol(), MODE_STOPLEVEL), 1.0) * Point;

   // Buy Stop Setup
   if(swing_high > 0.0 && (swing_high - Ask) > clearance_dist)
     {
      double buy_entry = swing_high * (1.0 + (strat.buy_offset_pct / 100.0));
      if(InpEnableRandomizer && InpRandomMaxPoints > 0)
         buy_entry += GetRandomPointOffset() * Point;

      buy_entry = NormalizeDouble(buy_entry, Digits);

      if(buy_entry > Ask + stop_level && !HasNearbyOrder(OP_BUY, buy_entry))
        {
         double sl = NormalizeDouble(buy_entry * (1.0 - (strat.stop_loss_pct / 100.0)), Digits);
         double tp = NormalizeDouble(buy_entry * (1.0 + (strat.take_profit_pct / 100.0)), Digits);
         if((buy_entry - sl) >= stop_level && (tp - buy_entry) >= stop_level)
           {
            double lot_size = CalculateLotSize(strat.risk_weight, buy_entry, sl);
            if(AccountFreeMarginCheck(Symbol(), OP_BUY, lot_size) > 0 && GetLastError() != 134)
              {
               int res = OrderSend(Symbol(), OP_BUYSTOP, lot_size, buy_entry, InpSlippagePoints, sl, tp, InpTradeComment, magic, 0, clrDodgerBlue);
               if(res < 0) Print("OrderSend BuyStop Error (S", strat.id, "): ", GetLastError());
              }
           }
        }
     }

   // Sell Stop Setup
   if(swing_low > 0.0 && (Bid - swing_low) > clearance_dist)
     {
      double sell_entry = swing_low * (1.0 - (strat.sell_offset_pct / 100.0));
      if(InpEnableRandomizer && InpRandomMaxPoints > 0)
         sell_entry += GetRandomPointOffset() * Point;

      sell_entry = NormalizeDouble(sell_entry, Digits);

      if(sell_entry < Bid - stop_level && !HasNearbyOrder(OP_SELL, sell_entry))
        {
         double sl = NormalizeDouble(sell_entry * (1.0 + (strat.stop_loss_pct / 100.0)), Digits);
         double tp = NormalizeDouble(sell_entry * (1.0 - (strat.take_profit_pct / 100.0)), Digits);
         if((sl - sell_entry) >= stop_level && (sell_entry - tp) >= stop_level)
           {
            double lot_size = CalculateLotSize(strat.risk_weight, sell_entry, sl);
            if(AccountFreeMarginCheck(Symbol(), OP_SELL, lot_size) > 0 && GetLastError() != 134)
              {
               int res = OrderSend(Symbol(), OP_SELLSTOP, lot_size, sell_entry, InpSlippagePoints, sl, tp, InpTradeComment, magic, 0, clrTomato);
               if(res < 0) Print("OrderSend SellStop Error (S", strat.id, "): ", GetLastError());
              }
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| Random Point Offset in [-InpRandomMaxPoints, +InpRandomMaxPoints]|
//+------------------------------------------------------------------+
int GetRandomPointOffset()
  {
   int span = InpRandomMaxPoints * 2 + 1;
   return (MathRand() % span) - InpRandomMaxPoints;
  }

//+------------------------------------------------------------------+
//| Count Total Open Market Positions Across All 9 EA Strategies     |
//+------------------------------------------------------------------+
int CountTotalEAOpenPositions()
  {
   int cnt = 0;
   for(int i = 0; i < OrdersTotal(); i++)
     {
      if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
        {
         int magic = OrderMagicNumber();
         if(OrderSymbol() == Symbol() && magic >= InpMagicNumber + 1 && magic <= InpMagicNumber + 9 && OrderType() <= OP_SELL)
            cnt++;
        }
     }
   return cnt;
  }

//+------------------------------------------------------------------+
//| Prevent Stacking Same-Side Orders at Nearly Identical Prices     |
//+------------------------------------------------------------------+
bool HasNearbyOrder(int dir, double target_price)
  {
   if(InpMinOrderSpacingPct <= 0.0)
      return false;

   double min_gap = target_price * (InpMinOrderSpacingPct / 100.0);
   for(int i = 0; i < OrdersTotal(); i++)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
         continue;
      int magic = OrderMagicNumber();
      if(OrderSymbol() != Symbol() || magic < InpMagicNumber + 1 || magic > InpMagicNumber + 9)
         continue;

      int t = OrderType();
      bool same_side = (dir == OP_BUY && (t == OP_BUY || t == OP_BUYSTOP)) ||
                       (dir == OP_SELL && (t == OP_SELL || t == OP_SELLSTOP));
      if(same_side && MathAbs(OrderOpenPrice() - target_price) < min_gap)
         return true;
     }
   return false;
  }

//+------------------------------------------------------------------+
//| Last Closed Order Time for Strategy Magic                        |
//+------------------------------------------------------------------+
datetime GetLastCloseTimeForMagic(int magic)
  {
   datetime latest = 0;
   int total = OrdersHistoryTotal();
   int scan_start = MathMax(0, total - 40);
   for(int i = total - 1; i >= scan_start; i--)
     {
      if(OrderSelect(i, SELECT_BY_POS, MODE_HISTORY))
        {
         if(OrderSymbol() == Symbol() && OrderMagicNumber() == magic && OrderType() <= OP_SELL)
           {
            if(OrderCloseTime() > latest)
               latest = OrderCloseTime();
           }
        }
     }
   return latest;
  }

//+------------------------------------------------------------------+
//| Cached Fractal Swing Lookup (Per-Bar Memoization)                |
//+------------------------------------------------------------------+
bool GetCachedFractalSwing(int idx, ENUM_TIMEFRAMES tf, int left, int right, double &out_high, double &out_low)
  {
   datetime cur_bar = iTime(Symbol(), tf, 0);
   if(cur_bar > 0 && m_runtime[idx].last_bar_time == cur_bar)
     {
      out_high = m_runtime[idx].cached_swing_high;
      out_low  = m_runtime[idx].cached_swing_low;
      return m_runtime[idx].cached_valid;
     }

   bool ok = FindFractalSwing(tf, left, right, out_high, out_low);
   m_runtime[idx].last_bar_time     = cur_bar;
   m_runtime[idx].cached_swing_high = out_high;
   m_runtime[idx].cached_swing_low  = out_low;
   m_runtime[idx].cached_valid      = ok;
   return ok;
  }

//+------------------------------------------------------------------+
//| Multi-Bar Scan Fractal Swing Detection Engine (MT4)              |
//+------------------------------------------------------------------+
bool FindFractalSwing(ENUM_TIMEFRAMES tf, int left, int right, double &out_high, double &out_low)
  {
   int search_bars = MathMin(InpFractalMaxSearch, iBars(Symbol(), tf));
   if(search_bars < left + right + 5)
      return false;

   out_high = 0.0;
   out_low = 0.0;

   // Scan Swing High
   for(int c = right + 1; c < search_bars - left; c++)
     {
      bool is_high = true;
      double candidate_high = iHigh(Symbol(), tf, c);

      for(int l = 1; l <= left; l++)
        {
         if(iHigh(Symbol(), tf, c + l) >= candidate_high) { is_high = false; break; }
        }
      if(is_high)
        {
         for(int r = 1; r <= right; r++)
           {
            if(iHigh(Symbol(), tf, c - r) >= candidate_high) { is_high = false; break; }
           }
        }
      if(is_high)
        {
         out_high = candidate_high;
         break;
        }
     }

   // Scan Swing Low
   for(int c = right + 1; c < search_bars - left; c++)
     {
      bool is_low = true;
      double candidate_low = iLow(Symbol(), tf, c);

      for(int l = 1; l <= left; l++)
        {
         if(iLow(Symbol(), tf, c + l) <= candidate_low) { is_low = false; break; }
        }
      if(is_low)
        {
         for(int r = 1; r <= right; r++)
           {
            if(iLow(Symbol(), tf, c - r) <= candidate_low) { is_low = false; break; }
           }
        }
      if(is_low)
        {
         out_low = candidate_low;
         break;
        }
     }

   return (out_high > 0.0 || out_low > 0.0);
  }

//+------------------------------------------------------------------+
//| Manage Open Positions (Breakeven, Trailing, Salvage)              |
//+------------------------------------------------------------------+
void ManageOpenPositions()
  {
   double stop_level = MathMax((double)MarketInfo(Symbol(), MODE_STOPLEVEL), 1.0) * Point;
   double freeze_level = (double)MarketInfo(Symbol(), MODE_FREEZELEVEL) * Point;
   double min_dist = MathMax(stop_level, freeze_level);

   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
         continue;
      if(OrderSymbol() != Symbol())
         continue;

      int magic = OrderMagicNumber();
      if(magic < InpMagicNumber + 1 || magic > InpMagicNumber + 9)
         continue;

      int strat_index = (magic - InpMagicNumber) - 1;
      SubStrategyConfig strat = m_strategies[strat_index];
      int type = OrderType();
      if(type > OP_SELL)
         continue;

      RefreshRates();
      double open_price = OrderOpenPrice();
      double current_sl = NormalizeDouble(OrderStopLoss(), Digits);
      double current_tp = NormalizeDouble(OrderTakeProfit(), Digits);

      if(type == OP_BUY)
        {
         double profit_pct = ((Bid - open_price) / open_price) * 100.0;
         double loss_pct   = -profit_pct;

         if(loss_pct >= strat.salvage_trigger_pct)
           {
            double new_tp = NormalizeDouble(open_price * (1.0 + (strat.salvage_target_pct / 100.0)), Digits);
            if(new_tp > Bid + min_dist && MathAbs(current_tp - new_tp) >= Point * 10)
              {
               if(!OrderModify(OrderTicket(), open_price, current_sl, new_tp, 0, clrGold))
                  Print("OrderModify Salvage Buy Error #", OrderTicket(), ": ", GetLastError());
              }
           }
         else if(profit_pct >= strat.trailing_trigger_pct)
           {
            double max_sl = NormalizeDouble(open_price * (1.0 + (strat.max_trailing_pct / 100.0)), Digits);
            double new_sl = NormalizeDouble(Bid * (1.0 - (strat.trailing_dist_pct / 100.0)), Digits);
            if(new_sl > max_sl) new_sl = max_sl;

            if(new_sl <= Bid - min_dist && (current_sl == 0.0 || new_sl >= current_sl + Point))
              {
               if(!OrderModify(OrderTicket(), open_price, new_sl, current_tp, 0, clrLimeGreen))
                  Print("OrderModify Trailing Buy Error #", OrderTicket(), ": ", GetLastError());
              }
           }
         else if(profit_pct >= strat.breakeven_trigger_pct)
           {
            double new_sl = NormalizeDouble(open_price * (1.0 + (strat.breakeven_lock_pct / 100.0)), Digits);
            if(new_sl <= Bid - min_dist && (current_sl == 0.0 || new_sl >= current_sl + Point))
              {
               if(!OrderModify(OrderTicket(), open_price, new_sl, current_tp, 0, clrDodgerBlue))
                  Print("OrderModify BE Buy Error #", OrderTicket(), ": ", GetLastError());
              }
           }
        }
      else if(type == OP_SELL)
        {
         double profit_pct = ((open_price - Ask) / open_price) * 100.0;
         double loss_pct   = -profit_pct;

         if(loss_pct >= strat.salvage_trigger_pct)
           {
            double new_tp = NormalizeDouble(open_price * (1.0 - (strat.salvage_target_pct / 100.0)), Digits);
            if(new_tp < Ask - min_dist && new_tp > 0 && MathAbs(current_tp - new_tp) >= Point * 10)
              {
               if(!OrderModify(OrderTicket(), open_price, current_sl, new_tp, 0, clrGold))
                  Print("OrderModify Salvage Sell Error #", OrderTicket(), ": ", GetLastError());
              }
           }
         else if(profit_pct >= strat.trailing_trigger_pct)
           {
            double min_sl = NormalizeDouble(open_price * (1.0 - (strat.max_trailing_pct / 100.0)), Digits);
            double new_sl = NormalizeDouble(Ask * (1.0 + (strat.trailing_dist_pct / 100.0)), Digits);
            if(new_sl < min_sl) new_sl = min_sl;

            if(new_sl >= Ask + min_dist && (current_sl == 0.0 || new_sl <= current_sl - Point))
              {
               if(!OrderModify(OrderTicket(), open_price, new_sl, current_tp, 0, clrLimeGreen))
                  Print("OrderModify Trailing Sell Error #", OrderTicket(), ": ", GetLastError());
              }
           }
         else if(profit_pct >= strat.breakeven_trigger_pct)
           {
            double new_sl = NormalizeDouble(open_price * (1.0 - (strat.breakeven_lock_pct / 100.0)), Digits);
            if(new_sl >= Ask + min_dist && (current_sl == 0.0 || new_sl <= current_sl - Point))
              {
               if(!OrderModify(OrderTicket(), open_price, new_sl, current_tp, 0, clrDodgerBlue))
                  Print("OrderModify BE Sell Error #", OrderTicket(), ": ", GetLastError());
              }
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| Clean Expired Pending Orders                                     |
//+------------------------------------------------------------------+
void CleanExpiredPendingOrders()
  {
   datetime now = TimeCurrent();
   double expiry_seconds = InpPendingExpiryHours * 3600.0;

   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
         continue;
      if(OrderSymbol() != Symbol())
         continue;

      int magic = OrderMagicNumber();
      if(magic >= InpMagicNumber + 1 && magic <= InpMagicNumber + 9)
        {
         if(OrderType() > OP_SELL && (now - OrderOpenTime() >= expiry_seconds))
           {
            if(!OrderDelete(OrderTicket()))
               Print("OrderDelete Expired Pending Error #", OrderTicket(), ": ", GetLastError());
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| Calculate Lot Size (Fixed, Tiered, Scale Factor, or True Risk %) |
//+------------------------------------------------------------------+
double CalculateLotSize(double weight, double entry_price, double sl_price)
  {
   double lot = InpFixedLotSize;
   double balance = AccountBalance();

   if(InpLotSizingMethod == LOT_TIERED)
     {
      lot = (balance / 10000.0) * (InpTieredLotsValue / 50.0) * weight;
     }
   else if(InpLotSizingMethod == LOT_RISK_FACTOR)
     {
      lot = (balance / 100.0) * (InpRiskScaleFactor / 100.0) * weight;
     }
   else if(InpLotSizingMethod == LOT_TRUE_RISK_PCT)
     {
      double sl_dist = MathAbs(entry_price - sl_price);
      double tick_size  = MarketInfo(Symbol(), MODE_TICKSIZE);
      double tick_value = MarketInfo(Symbol(), MODE_TICKVALUE);
      if(sl_dist > 0 && tick_size > 0 && tick_value > 0)
        {
         double risk_money = balance * (InpRiskScaleFactor / 100.0) * weight;
         double loss_per_lot = (sl_dist / tick_size) * tick_value;
         if(loss_per_lot > 0)
            lot = risk_money / loss_per_lot;
        }
     }

   double min_lot  = MarketInfo(Symbol(), MODE_MINLOT);
   double max_lot  = MarketInfo(Symbol(), MODE_MAXLOT);
   double lot_step = MarketInfo(Symbol(), MODE_LOTSTEP);
   if(lot_step <= 0) lot_step = 0.01;

   lot = MathFloor(lot / lot_step) * lot_step;
   if(lot < min_lot) lot = min_lot;
   if(lot > max_lot) lot = max_lot;
   if(lot > InpMaxLotCap) lot = InpMaxLotCap;

   int lot_digits = (lot_step >= 1.0) ? 0 : (lot_step >= 0.1 ? 1 : 2);
   return NormalizeDouble(lot, lot_digits);
  }

//+------------------------------------------------------------------+
//| Render Subtle On-Chart Fractal Swing Levels                      |
//+------------------------------------------------------------------+
void RenderSwingLines()
  {
   for(int i = 0; i < 9; i++)
     {
      string h_name = StringFormat("%sS%d_H", SWING_PREFIX, m_strategies[i].id);
      string l_name = StringFormat("%sS%d_L", SWING_PREFIX, m_strategies[i].id);

      if(!m_strategies[i].active || !m_runtime[i].cached_valid)
        {
         ObjectDelete(0, h_name);
         ObjectDelete(0, l_name);
         continue;
        }

      if(m_runtime[i].cached_swing_high > 0)
         DrawSwingHLine(h_name, m_runtime[i].cached_swing_high, C'56,189,248', StringFormat("S%d High", m_strategies[i].id));
      else
         ObjectDelete(0, h_name);

      if(m_runtime[i].cached_swing_low > 0)
         DrawSwingHLine(l_name, m_runtime[i].cached_swing_low, C'244,63,94', StringFormat("S%d Low", m_strategies[i].id));
      else
         ObjectDelete(0, l_name);
     }
  }

void DrawSwingHLine(string name, double price, color clr, string tooltip)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_HLINE, 0, 0, price);
      ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DOT);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
     }
   ObjectSetDouble(0, name, OBJPROP_PRICE, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TOOLTIP, tooltip);
  }

//+------------------------------------------------------------------+
//| Left Command HUD — TradingView Slate Pro (Mockup #2, MQL4 Only)  |
//+------------------------------------------------------------------+
void RenderDashboard()
  {
   int width = 402;
   int x = InpPanelX;
   int y = InpPanelY;

   bool halted = (m_daily_halted || m_total_halted);
   string status_str = halted ? "HALTED" : (m_user_paused ? "PAUSED" : "LIVE");
   color  status_clr = halted ? CLR_NEGATIVE : (m_user_paused ? CLR_WARNING : CLR_POSITIVE);

   //--- Minimized view
   if(m_panel_minimized)
     {
      CreateOrUpdateRect(GUI_PREFIX + "Bg", x, y, width, 34, InpPanelBgColor, CLR_BORDER);
      CreateOrUpdateRect(GUI_PREFIX + "AccentTop", x, y, width, 3, InpPanelHeaderColor, InpPanelHeaderColor);
      CreateOrUpdateText(GUI_PREFIX + "Title", "GOLD X9", x + 12, y + 9, CLR_WHITE, 10, true, "Segoe UI");
      CreateOrUpdateRect(GUI_PREFIX + "ProBadge", x + 86, y + 9, 40, 17, InpPanelHeaderColor, InpPanelHeaderColor);
      CreateOrUpdateText(GUI_PREFIX + "ProTxt", "PRO", x + 95, y + 11, CLR_WHITE, 8, true, "Segoe UI");
      CreateOrUpdateText(GUI_PREFIX + "MiniStat", "● " + status_str, x + 136, y + 10, status_clr, 9, true, "Segoe UI");
      CreateOrUpdateTextAnchored(GUI_PREFIX + "TimeTxt", TimeToString(TimeCurrent(), TIME_SECONDS), x + width - 40, y + 11, InpPanelMutedColor, 8, false, "Consolas", ANCHOR_RIGHT_UPPER);
      CreateOrUpdateButtonEx(GUI_PREFIX + "BtnMin", "+", x + width - 30, y + 7, 22, 20, CLR_BTN_BG, InpPanelTextColor, CLR_BTN_BORDER, 10);
      return;
     }

   int height = 574;

   //--- Main Panel Frame + 3px TradingView Blue Accent Bar
   CreateOrUpdateRect(GUI_PREFIX + "Bg", x, y, width, height, InpPanelBgColor, CLR_BORDER);
   CreateOrUpdateRect(GUI_PREFIX + "AccentTop", x, y, width, 3, InpPanelHeaderColor, InpPanelHeaderColor);

   //--- Header Row
   CreateOrUpdateText(GUI_PREFIX + "Title", "GOLD X9", x + 12, y + 9, CLR_WHITE, 10, true, "Segoe UI");
   CreateOrUpdateRect(GUI_PREFIX + "ProBadge", x + 86, y + 9, 40, 17, InpPanelHeaderColor, InpPanelHeaderColor);
   CreateOrUpdateText(GUI_PREFIX + "ProTxt", "PRO", x + 95, y + 11, CLR_WHITE, 8, true, "Segoe UI");
   CreateOrUpdateText(GUI_PREFIX + "StatusTxt", "● " + status_str, x + 136, y + 10, status_clr, 9, true, "Segoe UI");
   CreateOrUpdateTextAnchored(GUI_PREFIX + "TimeTxt", TimeToString(TimeCurrent(), TIME_SECONDS), x + width - 40, y + 11, InpPanelMutedColor, 8, false, "Consolas", ANCHOR_RIGHT_UPPER);
   CreateOrUpdateButtonEx(GUI_PREFIX + "BtnMin", "-", x + width - 30, y + 8, 22, 20, CLR_BTN_BG, InpPanelTextColor, CLR_BTN_BORDER, 10);

   //--- Account & Performance Data
   double balance         = AccountBalance();
   double equity          = AccountEquity();
   double margin          = AccountMargin();
   double free_margin     = AccountFreeMargin();
   double floating_profit = equity - balance;
   double floating_pct    = (balance > 0.0) ? (floating_profit / balance) * 100.0 : 0.0;
   double ref_peak        = MathMax(m_peak_equity, MathMax(balance, equity));
   int    open_pos        = CountTotalEAOpenPositions();

   double today_realized = 0.0;
   int    today_wins = 0, today_losses = 0;
   GetTodayStats(today_realized, today_wins, today_losses);
   int    today_total = today_wins + today_losses;
   double today_wr    = (today_total > 0) ? (100.0 * (double)today_wins / (double)today_total) : 0.0;

   //--- 2x2 KPI Metric Cards
   int cur_y = y + 36;
   int kpi_w = (width - 28) / 2;
   int kpi_h = 48;
   int kpi_gap_x = 8;
   int kpi_gap_y = 6;
   int kx1 = x + 10;
   int kx2 = kx1 + kpi_w + kpi_gap_x;

   // KPI 1: BALANCE
   CreateOrUpdateRect(GUI_PREFIX + "Kpi1Bg", kx1, cur_y, kpi_w, kpi_h, InpPanelCardColor, CLR_BORDER);
   CreateOrUpdateText(GUI_PREFIX + "Kpi1Lbl", "BALANCE", kx1 + 9, cur_y + 4, InpPanelMutedColor, 7, true, "Segoe UI");
   CreateOrUpdateText(GUI_PREFIX + "Kpi1Val", StringFormat("$%.2f", balance), kx1 + 9, cur_y + 16, InpPanelTextColor, 10, true, "Consolas");
   CreateOrUpdateText(GUI_PREFIX + "Kpi1Sub", StringFormat("MGN %s | FREE %s", FormatCompactMoney(margin), FormatCompactMoney(free_margin)), kx1 + 9, cur_y + 33, InpPanelMutedColor, 7, false, "Consolas");

   // KPI 2: EQUITY
   CreateOrUpdateRect(GUI_PREFIX + "Kpi2Bg", kx2, cur_y, kpi_w, kpi_h, InpPanelCardColor, CLR_BORDER);
   CreateOrUpdateText(GUI_PREFIX + "Kpi2Lbl", "EQUITY", kx2 + 9, cur_y + 4, InpPanelMutedColor, 7, true, "Segoe UI");
   CreateOrUpdateText(GUI_PREFIX + "Kpi2Val", StringFormat("$%.2f", equity), kx2 + 9, cur_y + 16, CLR_WHITE, 10, true, "Consolas");
   CreateOrUpdateText(GUI_PREFIX + "Kpi2Sub", StringFormat("HWM PEAK $%.2f", ref_peak), kx2 + 9, cur_y + 33, InpPanelMutedColor, 7, false, "Consolas");

   // KPI 3: FLOATING P/L
   int ky2 = cur_y + kpi_h + kpi_gap_y;
   color flt_clr = (floating_profit > 0.001) ? CLR_POSITIVE : (floating_profit < -0.001 ? CLR_NEGATIVE : InpPanelTextColor);
   CreateOrUpdateRect(GUI_PREFIX + "Kpi3Bg", kx1, ky2, kpi_w, kpi_h, InpPanelCardColor, CLR_BORDER);
   CreateOrUpdateText(GUI_PREFIX + "Kpi3Lbl", "FLOATING P/L", kx1 + 9, ky2 + 4, InpPanelMutedColor, 7, true, "Segoe UI");
   CreateOrUpdateText(GUI_PREFIX + "Kpi3Val", StringFormat("%s$%.2f", (floating_profit >= 0.0 ? "+" : "-"), MathAbs(floating_profit)), kx1 + 9, ky2 + 16, flt_clr, 10, true, "Consolas");
   CreateOrUpdateText(GUI_PREFIX + "Kpi3Sub", StringFormat("%+.2f%% | %d/%d POS", floating_pct, open_pos, InpMaxOpenPositions), kx1 + 9, ky2 + 33, InpPanelMutedColor, 7, false, "Consolas");

   // KPI 4: TODAY REALIZED
   color day_clr = (today_realized > 0.001) ? CLR_POSITIVE : (today_realized < -0.001 ? CLR_NEGATIVE : InpPanelTextColor);
   CreateOrUpdateRect(GUI_PREFIX + "Kpi4Bg", kx2, ky2, kpi_w, kpi_h, InpPanelCardColor, CLR_BORDER);
   CreateOrUpdateText(GUI_PREFIX + "Kpi4Lbl", "TODAY REALIZED", kx2 + 9, ky2 + 4, InpPanelMutedColor, 7, true, "Segoe UI");
   CreateOrUpdateText(GUI_PREFIX + "Kpi4Val", StringFormat("%s$%.2f", (today_realized >= 0.0 ? "+" : "-"), MathAbs(today_realized)), kx2 + 9, ky2 + 16, day_clr, 10, true, "Consolas");
   string day_sub = (today_total > 0) ? StringFormat("%dW / %dL (%.0f%%)", today_wins, today_losses, today_wr) : "NO CLOSED TRADES";
   CreateOrUpdateText(GUI_PREFIX + "Kpi4Sub", day_sub, kx2 + 9, ky2 + 33, InpPanelMutedColor, 7, false, "Consolas");

   //--- Telemetry Strip
   cur_y += 108;
   double spread_points = (Point > 0.0) ? ((Ask - Bid) / Point) : 0.0;
   color  spread_clr    = (spread_points <= InpMaxSpreadPoints) ? InpPanelMutedColor : CLR_NEGATIVE;
   CreateOrUpdateRect(GUI_PREFIX + "TeleBar", x + 10, cur_y, width - 20, 22, CLR_CARD2, CLR_BORDER);
   CreateOrUpdateText(GUI_PREFIX + "TeleSpr", StringFormat("SPREAD %.0f/%.0f", spread_points, InpMaxSpreadPoints), x + 18, cur_y + 5, spread_clr, 7, (spread_points > InpMaxSpreadPoints), "Consolas");
   CreateOrUpdateText(GUI_PREFIX + "TeleCfg", StringFormat("|  OCO:%s  |  CD:%dm  |  EXP:%.0fh", (InpCancelOppositePend ? "ON" : "OFF"), InpCooldownMinutes, InpPendingExpiryHours), x + 122, cur_y + 5, InpPanelMutedColor, 7, false, "Consolas");

   //--- Risk Limits (Drawdown Meters)
   cur_y += 29;
   double daily_dd  = (m_initial_daily_equity > 0.0) ? MathMax(0.0, ((m_initial_daily_equity - equity) / m_initial_daily_equity) * 100.0) : 0.0;
   double total_dd  = (ref_peak > 0.0) ? MathMax(0.0, ((ref_peak - equity) / ref_peak) * 100.0) : 0.0;
   double daily_rem = MathMax(0.0, m_initial_daily_equity * (InpMaxDailyDDPercent - daily_dd) / 100.0);
   double total_rem = MathMax(0.0, ref_peak * (InpMaxTotalDDPercent - total_dd) / 100.0);

   CreateOrUpdateRect(GUI_PREFIX + "DDCard", x + 10, cur_y, width - 20, 78, InpPanelCardColor, CLR_BORDER);
   CreateOrUpdateText(GUI_PREFIX + "DDHdr", "RISK LIMITS", x + 18, cur_y + 6, CLR_INFO, 8, true, "Segoe UI");
   DrawProgressBar(GUI_PREFIX + "DailyDD", x + 18, cur_y + 22, width - 36, "DAILY DD", daily_dd, InpMaxDailyDDPercent, daily_rem, CLR_POSITIVE);
   DrawProgressBar(GUI_PREFIX + "TotalDD", x + 18, cur_y + 49, width - 36, "HWM DD  ", total_dd, InpMaxTotalDDPercent, total_rem, InpPanelHeaderColor);

   //--- Strategy Matrix (3x3 Grid with 2px Top Accent Strip)
   cur_y += 85;
   int active_cnt = 0;
   for(int a = 0; a < 9; a++)
     {
      if(m_strategies[a].active)
         active_cnt++;
     }

   CreateOrUpdateRect(GUI_PREFIX + "StratCard", x + 10, cur_y, width - 20, 198, InpPanelCardColor, CLR_BORDER);
   CreateOrUpdateText(GUI_PREFIX + "StratHdr", StringFormat("STRATEGY MATRIX (%d/9)", active_cnt), x + 18, cur_y + 6, CLR_INFO, 8, true, "Segoe UI");

   int grid_x = x + 18;
   int grid_y = cur_y + 24;
   int gap    = 6;
   int cell_w = (width - 36 - 2 * gap) / 3;
   int cell_h = 50;

   for(int i = 0; i < 9; i++)
     {
      int row = i / 3;
      int col = i % 3;
      int cx  = grid_x + col * (cell_w + gap);
      int cy  = grid_y + row * (cell_h + gap);

      string st_label = "OFF";
      color  st_color = CLR_MUTED;
      double strat_pl = 0.0;
      GetStrategyLiveStatus(i, st_label, st_color, strat_pl);

      color cell_bg     = CLR_CARD2;
      color cell_border = CLR_BORDER;
      color top_strip   = CLR_MUTED;

      if(st_label == "BUY")
        { cell_bg = C'24,52,55'; cell_border = C'30,104,96'; top_strip = CLR_POSITIVE; }
      else if(st_label == "TRAIL")
        { cell_bg = C'26,56,60'; cell_border = C'38,118,112'; top_strip = CLR_LIME; }
      else if(st_label == "BE")
        { cell_bg = C'24,54,68'; cell_border = C'26,120,145'; top_strip = CLR_CYAN; }
      else if(st_label == "SELL" || st_label == "SALV")
        { cell_bg = C'58,34,46'; cell_border = C'138,54,70'; top_strip = (st_label == "SALV") ? CLR_WARNING : CLR_NEGATIVE; }
      else if(StringFind(st_label, "PEND") == 0)
        { cell_bg = C'56,48,34'; cell_border = C'134,102,38'; top_strip = CLR_WARNING; }
      else if(st_label == "WAIT")
        { cell_bg = CLR_CARD2; cell_border = CLR_BORDER; top_strip = CLR_MUTED; }
      else
        { cell_bg = InpPanelBgColor; cell_border = C'40,45,60'; top_strip = C'68,75,92'; }

      CreateOrUpdateRect(StringFormat("%sCell%d", GUI_PREFIX, i), cx, cy, cell_w, cell_h, cell_bg, cell_border);
      CreateOrUpdateRect(StringFormat("%sTop%d", GUI_PREFIX, i), cx, cy, cell_w, 2, top_strip, top_strip);

      string tf_name = TFToString(m_strategies[i].tf);
      CreateOrUpdateText(StringFormat("%sS%d_ID", GUI_PREFIX, i), StringFormat("S%d %s", m_strategies[i].id, tf_name), cx + 7, cy + 5, InpPanelTextColor, 8, true, "Consolas");
      CreateOrUpdateText(StringFormat("%sS%d_ST", GUI_PREFIX, i), st_label, cx + 7, cy + 19, st_color, 8, true, "Segoe UI");

      bool is_open = (st_label == "BUY" || st_label == "SELL" || st_label == "BE" || st_label == "TRAIL" || st_label == "SALV");
      string pl_txt = is_open
                      ? StringFormat("%s$%.2f", (strat_pl >= 0.0 ? "+" : "-"), MathAbs(strat_pl))
                      : (StringFind(st_label, "PEND") == 0 ? "ARMED" : (st_label == "WAIT" ? "IDLE" : "OFF"));
      color pl_clr = is_open
                     ? ((strat_pl > 0.001) ? CLR_POSITIVE : (strat_pl < -0.001 ? CLR_NEGATIVE : InpPanelMutedColor))
                     : InpPanelMutedColor;
      CreateOrUpdateText(StringFormat("%sS%d_PL", GUI_PREFIX, i), pl_txt, cx + 7, cy + 34, pl_clr, 7, is_open, "Consolas");
     }

   //--- Order Execution Bar
   cur_y += 205;
   CreateOrUpdateRect(GUI_PREFIX + "ActCard", x + 10, cur_y, width - 20, 100, InpPanelCardColor, CLR_BORDER);
   CreateOrUpdateText(GUI_PREFIX + "ActHdr", "ORDER EXECUTION", x + 18, cur_y + 6, CLR_INFO, 8, true, "Segoe UI");

   int bx     = x + 18;
   int btn_y1 = cur_y + 23;
   int btn_y2 = cur_y + 50;
   int btn_y3 = cur_y + 77;
   int gapb   = 5;
   int bw     = (width - 36 - 3 * gapb) / 4;
   int bh     = 22;

   string pause_lbl = m_user_paused ? "RESUME" : "PAUSE";
   color  pause_fg  = m_user_paused ? CLR_POSITIVE : CLR_WARNING;
   CreateOrUpdateButtonEx(GUI_PREFIX + "BtnPause",      pause_lbl,                               bx + 0*(bw+gapb), btn_y1, bw, bh, CLR_BTN_BG, pause_fg, CLR_BTN_BORDER, 8);
   CreateOrUpdateButtonEx(GUI_PREFIX + "BtnLevels",     m_show_swing_lines ? "LVLS ON" : "LVLS OFF", bx + 1*(bw+gapb), btn_y1, bw, bh, CLR_BTN_BG, m_show_swing_lines ? CLR_CYAN : InpPanelMutedColor, CLR_BTN_BORDER, 8);
   CreateOrUpdateButtonEx(GUI_PREFIX + "BtnCloseBuys",  "CLS BUY",                               bx + 2*(bw+gapb), btn_y1, bw, bh, CLR_BTN_BG, CLR_BUY_BTN_FG, CLR_BTN_BORDER, 8);
   CreateOrUpdateButtonEx(GUI_PREFIX + "BtnCloseSells", "CLS SELL",                              bx + 3*(bw+gapb), btn_y1, bw, bh, CLR_BTN_BG, CLR_SELL_BTN_FG, CLR_BTN_BORDER, 8);

   CreateOrUpdateButtonEx(GUI_PREFIX + "BtnDelPend",    "DEL PEND",  bx + 0*(bw+gapb), btn_y2, bw, bh, CLR_BTN_BG,  CLR_WARNING,    CLR_BTN_BORDER, 8);
   CreateOrUpdateButtonEx(GUI_PREFIX + "BtnCloseAll",   "CLOSE ALL", bx + 1*(bw+gapb), btn_y2, bw, bh, CLR_BTN_RED, CLR_BTN_RED_FG, CLR_BTN_RED_BD, 8);
   CreateOrUpdateButtonEx(GUI_PREFIX + "BtnBEAll",      "BE ALL",    bx + 2*(bw+gapb), btn_y2, bw, bh, CLR_BTN_BG,  CLR_CYAN,       CLR_BTN_BORDER, 8);
   CreateOrUpdateButtonEx(GUI_PREFIX + "BtnTrailAll",   "TRAIL",     bx + 3*(bw+gapb), btn_y2, bw, bh, CLR_BTN_BG,  CLR_LIME,       CLR_BTN_BORDER, 8);

   CreateOrUpdateText(GUI_PREFIX + "FooterInfo", StringFormat("MAGIC: %d  |  FREQ: %s", InpMagicNumber, FreqToString(InpTradeFrequency)), x + 18, btn_y3 + 2, InpPanelMutedColor, 7, false, "Consolas");
   CreateOrUpdateButtonEx(GUI_PREFIX + "BtnRefresh", "REFRESH", x + width - 92, btn_y3 - 1, 74, 17, CLR_CARD2, InpPanelTextColor, CLR_BTN_BORDER, 7);
  }

//+------------------------------------------------------------------+
//| Helper: Draw Flat Progress Bar (TradingView Slate Pro)           |
//+------------------------------------------------------------------+
void DrawProgressBar(string prefix, int x, int y, int w, string label, double val, double max_val, double rem_money, color safe_clr)
  {
   double ratio = (max_val > 0.0) ? MathMin(1.0, MathMax(0.0, val / max_val)) : 0.0;
   color bar_clr = safe_clr;
   if(ratio >= 0.75)      bar_clr = CLR_NEGATIVE;
   else if(ratio >= 0.45) bar_clr = CLR_WARNING;

   string txt = StringFormat("%s  %.2f%% / %.2f%%", label, val, max_val);
   CreateOrUpdateText(prefix + "_Txt", txt, x, y, InpPanelTextColor, 8, false, "Consolas");
   color rem_clr = (ratio >= 0.75) ? CLR_NEGATIVE : (ratio >= 0.45 ? CLR_WARNING : (safe_clr == CLR_POSITIVE ? CLR_POSITIVE : InpPanelMutedColor));
   CreateOrUpdateTextAnchored(prefix + "_Rem", StringFormat("REM %s", FormatCompactMoney(rem_money)), x + w, y, rem_clr, 8, (ratio >= 0.45 || safe_clr == CLR_POSITIVE), "Consolas", ANCHOR_RIGHT_UPPER);

   int bar_y = y + 15;
   CreateOrUpdateRect(prefix + "_Track", x, bar_y, w, 7, CLR_TRACK_BG, CLR_BORDER);
   int fill_w = (int)MathMax(0, MathRound((double)(w - 2) * ratio));
   if(fill_w > 0)
      CreateOrUpdateRect(prefix + "_Fill", x + 1, bar_y + 1, fill_w, 5, bar_clr, bar_clr);
   else
      ObjectDelete(0, prefix + "_Fill");
  }

//+------------------------------------------------------------------+
//| Seed Equity Curve from Closed EA Trade History                   |
//+------------------------------------------------------------------+
void SeedEquityHistory()
  {
   m_eq_count = 0;

   //--- Collect closed trades for this symbol & EA magic range
   datetime close_times[];
   double   trade_nets[];
   int      closed_cnt = 0;
   double   total_closed_net = 0.0;

   int hist_total = OrdersHistoryTotal();
   for(int i = 0; i < hist_total; i++)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY))
         continue;
      if(OrderSymbol() != Symbol())
         continue;
      int magic = OrderMagicNumber();
      if(magic < InpMagicNumber + 1 || magic > InpMagicNumber + 9)
         continue;
      if(OrderType() > OP_SELL)
         continue;

      double net = OrderProfit() + OrderSwap() + OrderCommission();
      ArrayResize(close_times, closed_cnt + 1);
      ArrayResize(trade_nets,  closed_cnt + 1);
      close_times[closed_cnt] = OrderCloseTime();
      trade_nets[closed_cnt]  = net;
      total_closed_net += net;
      closed_cnt++;
     }

   //--- Sort chronologically by close time (insertion sort)
   for(int s = 1; s < closed_cnt; s++)
     {
      datetime kt = close_times[s];
      double   kn = trade_nets[s];
      int      p  = s - 1;
      while(p >= 0 && close_times[p] > kt)
        {
         close_times[p + 1] = close_times[p];
         trade_nets[p + 1]  = trade_nets[p];
         p--;
        }
      close_times[p + 1] = kt;
      trade_nets[p + 1]  = kn;
     }

   double cur_bal = AccountBalance();
   double cur_eq  = AccountEquity();
   double start_bal = cur_bal - total_closed_net;
   if(start_bal <= 0.0)
      start_bal = MathMax(cur_bal, cur_eq);
   m_eq_start_balance = start_bal;

   //--- Starting anchor point
   datetime t0 = (closed_cnt > 0) ? (close_times[0] - 60) : TimeCurrent();
   AppendEquityPoint(t0, start_bal, start_bal, start_bal);

   //--- Replay closed trades (downsample cleanly if > EQ_MAX_POINTS - 10)
   int max_hist_pts = EQ_MAX_POINTS - 10;
   double running_bal = start_bal;
   double running_hwm = start_bal;

   if(closed_cnt <= max_hist_pts)
     {
      for(int k = 0; k < closed_cnt; k++)
        {
         running_bal += trade_nets[k];
         if(running_bal > running_hwm)
            running_hwm = running_bal;
         AppendEquityPoint(close_times[k], running_bal, running_bal, running_hwm);
        }
     }
   else
     {
      double step = (double)closed_cnt / (double)max_hist_pts;
      int next_idx = 0;
      for(int k = 0; k < closed_cnt; k++)
        {
         running_bal += trade_nets[k];
         if(running_bal > running_hwm)
            running_hwm = running_bal;
         if(k >= (int)MathFloor(next_idx * step) || k == closed_cnt - 1)
           {
            AppendEquityPoint(close_times[k], running_bal, running_bal, running_hwm);
            next_idx++;
           }
        }
     }

   //--- Append current live state
   double live_hwm = MathMax(running_hwm, MathMax(cur_bal, MathMax(cur_eq, m_peak_equity)));
   AppendEquityPoint(TimeCurrent(), cur_bal, cur_eq, live_hwm);
   m_last_eq_sample = TimeCurrent();
  }

//+------------------------------------------------------------------+
//| Append Point to Ring Buffer (Shifts Left When Full)              |
//+------------------------------------------------------------------+
void AppendEquityPoint(datetime pt_time, double pt_bal, double pt_eq, double pt_hwm)
  {
   if(m_eq_count >= EQ_MAX_POINTS)
     {
      for(int i = 1; i < EQ_MAX_POINTS; i++)
         m_eq_points[i - 1] = m_eq_points[i];
      m_eq_count = EQ_MAX_POINTS - 1;
     }
   m_eq_points[m_eq_count].time    = pt_time;
   m_eq_points[m_eq_count].balance = pt_bal;
   m_eq_points[m_eq_count].equity  = pt_eq;
   m_eq_points[m_eq_count].hwm     = pt_hwm;
   m_eq_count++;
  }

//+------------------------------------------------------------------+
//| Record Live Equity/Balance Tick Sample (Throttled)               |
//+------------------------------------------------------------------+
void RecordLiveEquitySample(bool force)
  {
   datetime now = TimeCurrent();
   double bal   = AccountBalance();
   double eq    = AccountEquity();
   double hwm   = MathMax(m_peak_equity, MathMax(bal, eq));

   if(m_eq_count <= 0)
     {
      m_eq_start_balance = bal;
      AppendEquityPoint(now, bal, eq, hwm);
      m_last_eq_sample = now;
      return;
     }

   int last_idx = m_eq_count - 1;
   if(m_eq_points[last_idx].hwm > hwm)
      hwm = m_eq_points[last_idx].hwm;

   int sample_sec = MathMax(1, InpEqSampleSeconds);
   double eq_diff = MathAbs(eq - m_eq_points[last_idx].equity);
   double bal_diff = MathAbs(bal - m_eq_points[last_idx].balance);
   double move_thresh = MathMax(0.50, bal * 0.0005);

   if(force || (now - m_last_eq_sample >= sample_sec) || eq_diff >= move_thresh || bal_diff >= 0.01)
     {
      AppendEquityPoint(now, bal, eq, hwm);
      m_last_eq_sample = now;
     }
   else
     {
      //--- Keep latest sample live-updated without flooding array
      m_eq_points[last_idx].time    = now;
      m_eq_points[last_idx].balance = bal;
      m_eq_points[last_idx].equity  = eq;
      m_eq_points[last_idx].hwm     = hwm;
     }
  }

//+------------------------------------------------------------------+
//| Bottom-Right Equity Curve Analytics Widget (OBJ_BITMAP_LABEL)    |
//| Draws 100% INSIDE the panel — NEVER draws lines on the chart!    |
//+------------------------------------------------------------------+
void RenderEquityCurvePanel()
  {
   int chart_w = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
   int chart_h = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
   if(chart_w <= 0) chart_w = 1280;
   if(chart_h <= 0) chart_h = 760;

   int ew = EQ_PANEL_W;
   int eh = m_eq_minimized ? 34 : EQ_PANEL_H;
   int ex = chart_w - ew - InpEqPanelMarginX;
   int ey = chart_h - eh - InpEqPanelMarginY;
   if(ex < 12) ex = 12;
   if(ey < 26) ey = 26;

   //--- Compute performance stats
   double hist_gp = 0.0, hist_gl = 0.0;
   int    hist_wins = 0, hist_losses = 0;
   GetAllTimeStats(hist_gp, hist_gl, hist_wins, hist_losses);
   double pf = (hist_gl > 0.001) ? (hist_gp / hist_gl) : (hist_gp > 0.001 ? 9.99 : 0.0);
   double wr = (hist_wins + hist_losses > 0) ? (100.0 * (double)hist_wins / (double)(hist_wins + hist_losses)) : 0.0;

   //--- Minimized Equity Bar
   if(m_eq_minimized)
     {
      double cur_eq  = AccountEquity();
      double base_eq = (m_eq_start_balance > 0.0) ? m_eq_start_balance : AccountBalance();
      double roi_min = (base_eq > 0.0) ? ((cur_eq - base_eq) / base_eq) * 100.0 : 0.0;
      color  roi_clr = (roi_min >= 0.0) ? CLR_POSITIVE : CLR_NEGATIVE;

      CreateOrUpdateRect(GUI_EQ_PREFIX + "Bg", ex, ey, ew, eh, InpPanelBgColor, CLR_BORDER);
      CreateOrUpdateRect(GUI_EQ_PREFIX + "AccentTop", ex, ey, ew, 3, CLR_LIME, CLR_LIME);
      CreateOrUpdateText(GUI_EQ_PREFIX + "Title", "EQUITY CURVE ANALYTICS", ex + 12, ey + 10, CLR_WHITE, 9, true, "Segoe UI");
      CreateOrUpdateTextAnchored(GUI_EQ_PREFIX + "MiniROI", StringFormat("EQ $%.2f (%+.2f%%)", cur_eq, roi_min), ex + ew - 40, ey + 10, roi_clr, 8, true, "Consolas", ANCHOR_RIGHT_UPPER);
      CreateOrUpdateButtonEx(GUI_EQ_PREFIX + "BtnEqMin", "+", ex + ew - 30, ey + 7, 22, 20, CLR_BTN_BG, InpPanelTextColor, CLR_BTN_BORDER, 10);
      return;
     }

   //--- Expanded Panel Frame + 3px Teal Accent Bar
   CreateOrUpdateRect(GUI_EQ_PREFIX + "Bg", ex, ey, ew, eh, InpPanelBgColor, CLR_BORDER);
   CreateOrUpdateRect(GUI_EQ_PREFIX + "AccentTop", ex, ey, ew, 3, CLR_LIME, CLR_LIME);

   //--- Header & Interactive Filter Buttons (ALL / TODAY / HWM / -)
   CreateOrUpdateText(GUI_EQ_PREFIX + "Title", "EQUITY CURVE ANALYTICS", ex + 12, ey + 10, CLR_WHITE, 9, true, "Segoe UI");

   color all_bg   = (m_eq_filter_mode == 0) ? InpPanelHeaderColor : CLR_BTN_BG;
   color all_fg   = (m_eq_filter_mode == 0) ? CLR_WHITE : InpPanelMutedColor;
   color all_bd   = (m_eq_filter_mode == 0) ? InpPanelHeaderColor : CLR_BTN_BORDER;

   color tod_bg   = (m_eq_filter_mode == 1) ? InpPanelHeaderColor : CLR_BTN_BG;
   color tod_fg   = (m_eq_filter_mode == 1) ? CLR_WHITE : InpPanelMutedColor;
   color tod_bd   = (m_eq_filter_mode == 1) ? InpPanelHeaderColor : CLR_BTN_BORDER;

   color hwm_bg   = m_eq_show_hwm ? C'56,48,34' : CLR_BTN_BG;
   color hwm_fg   = m_eq_show_hwm ? CLR_WARNING : InpPanelMutedColor;
   color hwm_bd   = m_eq_show_hwm ? C'134,102,38' : CLR_BTN_BORDER;

   CreateOrUpdateButtonEx(GUI_EQ_PREFIX + "BtnAll",   "ALL",   ex + ew - 178, ey + 8, 42, 18, all_bg, all_fg, all_bd, 7);
   CreateOrUpdateButtonEx(GUI_EQ_PREFIX + "BtnToday", "TODAY", ex + ew - 132, ey + 8, 44, 18, tod_bg, tod_fg, tod_bd, 7);
   CreateOrUpdateButtonEx(GUI_EQ_PREFIX + "BtnHWM",   "HWM",   ex + ew - 84,  ey + 8, 48, 18, hwm_bg, hwm_fg, hwm_bd, 7);
   CreateOrUpdateButtonEx(GUI_EQ_PREFIX + "BtnEqMin", "-",     ex + ew - 30,  ey + 8, 22, 18, CLR_BTN_BG, InpPanelTextColor, CLR_BTN_BORDER, 9);

   //--- Build filtered point slice (ALL or TODAY)
   datetime day_start = iTime(Symbol(), PERIOD_D1, 0);
   double   s_bal[];
   double   s_eq[];
   double   s_hwm[];
   int      n = 0;

   for(int i = 0; i < m_eq_count; i++)
     {
      if(m_eq_filter_mode == 1 && m_eq_points[i].time < day_start)
         continue;
      ArrayResize(s_bal, n + 1);
      ArrayResize(s_eq,  n + 1);
      ArrayResize(s_hwm, n + 1);
      s_bal[n] = m_eq_points[i].balance;
      s_eq[n]  = m_eq_points[i].equity;
      s_hwm[n] = m_eq_points[i].hwm;
      n++;
     }

   //--- Guarantee at least 2 points so flat line / live tick always renders cleanly
   if(n == 0)
     {
      double cb = AccountBalance();
      double ce = AccountEquity();
      double ch = MathMax(m_peak_equity, MathMax(cb, ce));
      ArrayResize(s_bal, 2); ArrayResize(s_eq, 2); ArrayResize(s_hwm, 2);
      s_bal[0] = (m_eq_filter_mode == 1 && m_initial_daily_equity > 0.0) ? m_initial_daily_equity : cb;
      s_eq[0]  = s_bal[0];
      s_hwm[0] = s_bal[0];
      s_bal[1] = cb;
      s_eq[1]  = ce;
      s_hwm[1] = MathMax(s_bal[0], ch);
      n = 2;
     }
   else if(n == 1)
     {
      ArrayResize(s_bal, 2); ArrayResize(s_eq, 2); ArrayResize(s_hwm, 2);
      s_bal[1] = AccountBalance();
      s_eq[1]  = AccountEquity();
      s_hwm[1] = MathMax(s_hwm[0], MathMax(s_bal[1], s_eq[1]));
      n = 2;
     }

   //--- Compute min/max, ROI, Peak, and Max DD across displayed slice
   double start_eq = s_eq[0];
   double cur_eq   = s_eq[n - 1];
   double v_min    = s_eq[0];
   double v_max    = s_eq[0];
   double peak_run = s_eq[0];
   double max_dd   = 0.0;
   double slice_peak = s_eq[0];

   for(int i = 0; i < n; i++)
     {
      if(s_eq[i]  < v_min) v_min = s_eq[i];
      if(s_bal[i] < v_min) v_min = s_bal[i];
      if(s_eq[i]  > v_max) v_max = s_eq[i];
      if(s_bal[i] > v_max) v_max = s_bal[i];
      if(m_eq_show_hwm && s_hwm[i] > v_max) v_max = s_hwm[i];
      if(s_eq[i] > slice_peak) slice_peak = s_eq[i];

      if(s_eq[i] > peak_run) peak_run = s_eq[i];
      if(peak_run > 0.0)
        {
         double dd_here = ((peak_run - s_eq[i]) / peak_run) * 100.0;
         if(dd_here > max_dd) max_dd = dd_here;
        }
     }

   double span = v_max - v_min;
   if(span < MathMax(10.0, start_eq * 0.002))
     {
      double pad = MathMax(10.0, start_eq * 0.002);
      v_min -= pad;
      v_max += pad;
     }
   else
     {
      v_min -= span * 0.10;
      v_max += span * 0.10;
     }

   double net_gain = cur_eq - start_eq;
   double roi_pct  = (start_eq > 0.0) ? (net_gain / start_eq) * 100.0 : 0.0;
   bool   is_up    = (net_gain >= 0.0);

   //--- Rasterize Equity Curve into ARGB pixel array (100% INSIDE panel!)
   int pad_l = 8;
   int pad_r = 58;
   int pad_t = 24;
   int pad_b = 20;
   int plot_x = pad_l;
   int plot_y = pad_t;
   int plot_w = EQ_BMP_W - pad_l - pad_r;
   int plot_h = EQ_BMP_H - pad_t - pad_b;

   uint argb_bg     = EqMakeARGB(255, 20, 24, 36);    // #141824
   uint argb_border = EqMakeARGB(255, 54, 60, 78);    // #363C4E
   uint argb_grid   = EqMakeARGB(255, 35, 41, 58);    // #23293A
   uint argb_base   = EqMakeARGB(255, 86, 94, 114);   // Baseline dashed
   uint argb_bal    = EqMakeARGB(255, 96, 165, 250);  // #60A5FA Balance Blue
   uint argb_hwm    = EqMakeARGB(255, 247, 166, 0);   // #F7A600 HWM Amber
   uint argb_eq     = is_up ? EqMakeARGB(255, 38, 166, 154) : EqMakeARGB(255, 242, 54, 69);
   uchar fill_r     = is_up ? (uchar)38  : (uchar)242;
   uchar fill_g     = is_up ? (uchar)166 : (uchar)54;
   uchar fill_b     = is_up ? (uchar)154 : (uchar)69;

   // 1) Clear background + 1px border + inline legend swatches
   EqClearCanvas(argb_bg);
   EqDrawRectOutline(0, 0, EQ_BMP_W, EQ_BMP_H, argb_border);
   EqFillRect(8,   9, 10, 2, argb_eq);
   EqFillRect(72,  9, 10, 2, argb_bal);
   EqFillRect(146, 9, 10, 2, m_eq_show_hwm ? argb_hwm : argb_border);

   // 2) Dotted horizontal & vertical gridlines
   int grid_steps = 4;
   for(int g = 0; g <= grid_steps; g++)
     {
      int gy = plot_y + (int)MathRound(((double)g / (double)grid_steps) * (double)plot_h);
      EqDrawHLineDashed(plot_x, plot_x + plot_w, gy, argb_grid, 2, 4);
     }
   for(int vg = 1; vg < 5; vg++)
     {
      int vx = plot_x + (int)MathRound(((double)vg / 5.0) * (double)plot_w);
      EqDrawVLineDashed(vx, plot_y, plot_y + plot_h, argb_grid, 2, 4);
     }

   // 3) Starting Equity Dashed Baseline
   int base_y = EqValToY(start_eq, v_min, v_max, plot_y, plot_h);
   EqDrawHLineDashed(plot_x, plot_x + plot_w, base_y, argb_base, 4, 4);

   // 4) Precompute pixel coordinates for Equity, Balance, HWM
   int px_arr[];
   int py_eq[];
   int py_bal[];
   int py_hwm[];
   ArrayResize(px_arr, n);
   ArrayResize(py_eq,  n);
   ArrayResize(py_bal, n);
   ArrayResize(py_hwm, n);

   for(int i = 0; i < n; i++)
     {
      px_arr[i] = plot_x + (int)MathRound(((double)i / (double)(n - 1)) * (double)plot_w);
      py_eq[i]  = EqValToY(s_eq[i],  v_min, v_max, plot_y, plot_h);
      py_bal[i] = EqValToY(s_bal[i], v_min, v_max, plot_y, plot_h);
      py_hwm[i] = EqValToY(s_hwm[i], v_min, v_max, plot_y, plot_h);
     }

   // 5) Vertical Gradient Area Fill Under Equity Curve
   int bottom_y = plot_y + plot_h;
   for(int i = 0; i < n - 1; i++)
     {
      int x0 = px_arr[i];
      int y0 = py_eq[i];
      int x1 = px_arr[i + 1];
      int y1 = py_eq[i + 1];
      int dx = MathMax(1, x1 - x0);
      for(int px = x0; px <= x1; px++)
        {
         double frac = (double)(px - x0) / (double)dx;
         int py_top  = (int)MathRound((double)y0 + frac * (double)(y1 - y0));
         int col_h   = MathMax(1, bottom_y - py_top);
         for(int yy = py_top; yy <= bottom_y; yy++)
           {
            double vfrac = (double)(yy - py_top) / (double)col_h;
            int alpha_i  = (int)MathRound(72.0 * (1.0 - vfrac) * (1.0 - vfrac));
            if(alpha_i > 2)
               EqBlendPixel(px, yy, fill_r, fill_g, fill_b, (uchar)alpha_i);
           }
        }
     }

   // 6) HWM Envelope (dashed gold line)
   if(m_eq_show_hwm)
     {
      for(int i = 0; i < n - 1; i++)
        {
         if((i % 2) == 0)
            EqDrawLine(px_arr[i], py_hwm[i], px_arr[i + 1], py_hwm[i + 1], argb_hwm, 1);
        }
     }

   // 7) Balance Curve (1px slate blue)
   for(int i = 0; i < n - 1; i++)
      EqDrawLine(px_arr[i], py_bal[i], px_arr[i + 1], py_bal[i + 1], argb_bal, 1);

   // 8) Equity Curve (2px bold teal / red)
   for(int i = 0; i < n - 1; i++)
      EqDrawLine(px_arr[i], py_eq[i], px_arr[i + 1], py_eq[i + 1], argb_eq, 2);

   // 9) Live Current Equity Marker Dot (7x7 with crisp white outline)
   int lx = px_arr[n - 1];
   int ly = py_eq[n - 1];
   EqFillRect(lx - 3, ly - 3, 7, 7, argb_eq);
   EqDrawRectOutline(lx - 3, ly - 3, 7, 7, EqMakeARGB(255, 255, 255, 255));

   // 10) Upload ARGB Pixel Buffer to MT4 Memory Resource & Bind to OBJ_BITMAP_LABEL
   int canvas_x = ex + 12;
   int canvas_y = ey + 34;
   string bmp_name = GUI_EQ_PREFIX + "Canvas";
   if(ResourceCreate(m_eq_res_name, m_eq_pixels, (uint)EQ_BMP_W, (uint)EQ_BMP_H, 0, 0, (uint)EQ_BMP_W, COLOR_FORMAT_ARGB_NORMALIZE))
     {
      if(ObjectFind(0, bmp_name) < 0)
        {
         ObjectCreate(0, bmp_name, OBJ_BITMAP_LABEL, 0, 0, 0);
         ObjectSetInteger(0, bmp_name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, bmp_name, OBJPROP_BACK, false);
         ObjectSetInteger(0, bmp_name, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, bmp_name, OBJPROP_HIDDEN, true);
         ObjectSetInteger(0, bmp_name, OBJPROP_XOFFSET, 0);
         ObjectSetInteger(0, bmp_name, OBJPROP_YOFFSET, 0);
        }
      ObjectSetInteger(0, bmp_name, OBJPROP_XDISTANCE, canvas_x);
      ObjectSetInteger(0, bmp_name, OBJPROP_YDISTANCE, canvas_y);
      ObjectSetInteger(0, bmp_name, OBJPROP_XSIZE, EQ_BMP_W);
      ObjectSetInteger(0, bmp_name, OBJPROP_YSIZE, EQ_BMP_H);
      ObjectSetString(0, bmp_name, OBJPROP_BMPFILE, 0, m_eq_res_name);
      ObjectSetString(0, bmp_name, OBJPROP_BMPFILE, 1, m_eq_res_name);
     }

   //--- Crisp OBJ_LABEL Overlays Inside Canvas Borders
   // Top Legend (color bars drawn directly onto bitmap above)
   CreateOrUpdateText(GUI_EQ_PREFIX + "LegEq",  "EQUITY",  canvas_x + 22,  canvas_y + 4, is_up ? CLR_LIME : CLR_NEGATIVE, 7, true,  "Consolas");
   CreateOrUpdateText(GUI_EQ_PREFIX + "LegBal", "BALANCE", canvas_x + 86,  canvas_y + 4, CLR_INFO, 7, false, "Consolas");
   CreateOrUpdateText(GUI_EQ_PREFIX + "LegHwm", "HWM",     canvas_x + 160, canvas_y + 4, m_eq_show_hwm ? CLR_WARNING : CLR_BORDER, 7, false, "Consolas");
   CreateOrUpdateTextAnchored(GUI_EQ_PREFIX + "LegROI", StringFormat("%+.2f%% | PF %.2f", roi_pct, pf), canvas_x + EQ_BMP_W - 8, canvas_y + 4, is_up ? CLR_POSITIVE : CLR_NEGATIVE, 7, true, "Consolas", ANCHOR_RIGHT_UPPER);

   // Right Y-Axis Scale Ticks + Live Value Badge (auto-hides overlapping ticks!)
   int tag_y = (int)MathMax((double)(plot_y + 7), MathMin((double)(plot_y + plot_h - 7), (double)ly));
   for(int g = 0; g <= grid_steps; g++)
     {
      int gy = plot_y + (int)MathRound(((double)g / (double)grid_steps) * (double)plot_h);
      double gv = v_max - ((double)g / (double)grid_steps) * (v_max - v_min);
      string tick_name = StringFormat("%sYTick%d", GUI_EQ_PREFIX, g);
      if(MathAbs(gy - tag_y) >= 13)
         CreateOrUpdateText(tick_name, FormatCompactMoney(gv), canvas_x + plot_x + plot_w + 5, canvas_y + gy - 5, InpPanelMutedColor, 7, false, "Consolas");
      else
         ObjectDelete(0, tick_name);
     }

   color tag_bg = is_up ? CLR_LIME : CLR_NEGATIVE;
   CreateOrUpdateRect(GUI_EQ_PREFIX + "LiveTagBg", canvas_x + plot_x + plot_w + 2, canvas_y + tag_y - 7, pad_r - 4, 14, tag_bg, tag_bg);
   CreateOrUpdateText(GUI_EQ_PREFIX + "LiveTagTxt", FormatCompactMoney(cur_eq), canvas_x + plot_x + plot_w + 5, canvas_y + tag_y - 6, C'10,14,18', 7, true, "Consolas");

   // Bottom Canvas Axis Captions
   CreateOrUpdateText(GUI_EQ_PREFIX + "BotStart", StringFormat("START %s", FormatCompactMoney(start_eq)), canvas_x + plot_x, canvas_y + EQ_BMP_H - 15, InpPanelMutedColor, 7, false, "Consolas");
   CreateOrUpdateTextAnchored(GUI_EQ_PREFIX + "BotMid", StringFormat("%d SAMPLES (%s)", n, (m_eq_filter_mode == 0 ? "ALL" : "TODAY")), canvas_x + plot_x + plot_w / 2, canvas_y + EQ_BMP_H - 15, InpPanelMutedColor, 7, false, "Consolas", ANCHOR_UPPER);
   CreateOrUpdateTextAnchored(GUI_EQ_PREFIX + "BotPeak", StringFormat("PEAK %s", FormatCompactMoney(slice_peak)), canvas_x + plot_x + plot_w, canvas_y + EQ_BMP_H - 15, CLR_WARNING, 7, false, "Consolas", ANCHOR_RIGHT_UPPER);

   //--- Bottom 4-Column Performance Stats Strip
   int sy = ey + 210;
   int sw_total = ew - 24;
   int sw_col   = sw_total / 4;
   CreateOrUpdateRect(GUI_EQ_PREFIX + "StatBg", ex + 12, sy, sw_total, 30, InpPanelCardColor, CLR_BORDER);

   for(int d = 1; d < 4; d++)
      CreateOrUpdateRect(StringFormat("%sStatDiv%d", GUI_EQ_PREFIX, d), ex + 12 + d * sw_col, sy + 5, 1, 20, CLR_BORDER, CLR_BORDER);

   color gain_clr = (net_gain >= 0.0) ? CLR_POSITIVE : CLR_NEGATIVE;
   color dd_clr   = (max_dd >= InpMaxTotalDDPercent * 0.75) ? CLR_NEGATIVE : CLR_WARNING;

   // Col 1: NET GAIN
   CreateOrUpdateText(GUI_EQ_PREFIX + "St1Lbl", "NET GAIN", ex + 20 + 0 * sw_col, sy + 3, InpPanelMutedColor, 6, true, "Segoe UI");
   CreateOrUpdateText(GUI_EQ_PREFIX + "St1Val", StringFormat("%s$%.2f", (net_gain >= 0.0 ? "+" : "-"), MathAbs(net_gain)), ex + 20 + 0 * sw_col, sy + 14, gain_clr, 8, true, "Consolas");

   // Col 2: ROI
   CreateOrUpdateText(GUI_EQ_PREFIX + "St2Lbl", "ROI", ex + 20 + 1 * sw_col, sy + 3, InpPanelMutedColor, 6, true, "Segoe UI");
   CreateOrUpdateText(GUI_EQ_PREFIX + "St2Val", StringFormat("%+.2f%%", roi_pct), ex + 20 + 1 * sw_col, sy + 14, gain_clr, 8, true, "Consolas");

   // Col 3: MAX DD
   CreateOrUpdateText(GUI_EQ_PREFIX + "St3Lbl", "MAX DD", ex + 20 + 2 * sw_col, sy + 3, InpPanelMutedColor, 6, true, "Segoe UI");
   CreateOrUpdateText(GUI_EQ_PREFIX + "St3Val", StringFormat("%.2f%%", max_dd), ex + 20 + 2 * sw_col, sy + 14, dd_clr, 8, true, "Consolas");

   // Col 4: WIN RATE
   CreateOrUpdateText(GUI_EQ_PREFIX + "St4Lbl", "WIN RATE", ex + 20 + 3 * sw_col, sy + 3, InpPanelMutedColor, 6, true, "Segoe UI");
   CreateOrUpdateText(GUI_EQ_PREFIX + "St4Val", (hist_wins + hist_losses > 0) ? StringFormat("%.1f%%", wr) : "--", ex + 20 + 3 * sw_col, sy + 14, CLR_CYAN, 8, true, "Consolas");
  }

//+------------------------------------------------------------------+
//| Pure MQL4 ARGB Pixel Rasterizer Helpers (In-Panel Bitmap Canvas) |
//+------------------------------------------------------------------+
uint EqMakeARGB(uchar a, uchar r, uchar g, uchar b)
  {
   return (((uint)a << 24) | ((uint)r << 16) | ((uint)g << 8) | (uint)b);
  }

void EqClearCanvas(uint argb)
  {
   int total = ArraySize(m_eq_pixels);
   for(int p = 0; p < total; p++)
      m_eq_pixels[p] = argb;
  }

void EqPutPixel(int px, int py, uint argb)
  {
   if(px < 0 || px >= EQ_BMP_W || py < 0 || py >= EQ_BMP_H)
      return;
   m_eq_pixels[py * EQ_BMP_W + px] = argb;
  }

void EqBlendPixel(int px, int py, uchar r, uchar g, uchar b, uchar alpha)
  {
   if(px < 0 || px >= EQ_BMP_W || py < 0 || py >= EQ_BMP_H)
      return;
   int idx = py * EQ_BMP_W + px;
   uint dst = m_eq_pixels[idx];
   uint dr  = (dst >> 16) & 0xFF;
   uint dg  = (dst >> 8)  & 0xFF;
   uint db  =  dst        & 0xFF;
   uint a   = (uint)alpha;
   uint inv = 255 - a;
   uchar nr = (uchar)(((uint)r * a + dr * inv) / 255);
   uchar ng = (uchar)(((uint)g * a + dg * inv) / 255);
   uchar nb = (uchar)(((uint)b * a + db * inv) / 255);
   m_eq_pixels[idx] = EqMakeARGB(255, nr, ng, nb);
  }

void EqFillRect(int rx, int ry, int rw, int rh, uint argb)
  {
   for(int yy = ry; yy < ry + rh; yy++)
     {
      if(yy < 0 || yy >= EQ_BMP_H) continue;
      int row_off = yy * EQ_BMP_W;
      for(int xx = rx; xx < rx + rw; xx++)
        {
         if(xx < 0 || xx >= EQ_BMP_W) continue;
         m_eq_pixels[row_off + xx] = argb;
        }
     }
  }

void EqDrawRectOutline(int rx, int ry, int rw, int rh, uint argb)
  {
   for(int xx = rx; xx < rx + rw; xx++)
     {
      EqPutPixel(xx, ry, argb);
      EqPutPixel(xx, ry + rh - 1, argb);
     }
   for(int yy = ry; yy < ry + rh; yy++)
     {
      EqPutPixel(rx, yy, argb);
      EqPutPixel(rx + rw - 1, yy, argb);
     }
  }

void EqDrawHLineDashed(int x1, int x2, int py, uint argb, int dash, int gap)
  {
   int step = MathMax(1, dash + gap);
   for(int xx = x1; xx <= x2; xx += step)
     {
      int end_x = (int)MathMin((double)(xx + dash - 1), (double)x2);
      for(int dx = xx; dx <= end_x; dx++)
         EqPutPixel(dx, py, argb);
     }
  }

void EqDrawVLineDashed(int px, int y1, int y2, uint argb, int dash, int gap)
  {
   int step = MathMax(1, dash + gap);
   for(int yy = y1; yy <= y2; yy += step)
     {
      int end_y = (int)MathMin((double)(yy + dash - 1), (double)y2);
      for(int dy = yy; dy <= end_y; dy++)
         EqPutPixel(px, dy, argb);
     }
  }

void EqDrawLine(int x0, int y0, int x1, int y1, uint argb, int thickness)
  {
   int dx  = MathAbs(x1 - x0);
   int dy  = -MathAbs(y1 - y0);
   int sx  = (x0 < x1) ? 1 : -1;
   int sy  = (y0 < y1) ? 1 : -1;
   int err = dx + dy;

   while(true)
     {
      EqPutPixel(x0, y0, argb);
      if(thickness >= 2)
        {
         EqPutPixel(x0, y0 + 1, argb);
         EqPutPixel(x0 + 1, y0, argb);
        }
      if(x0 == x1 && y0 == y1)
         break;
      int e2 = 2 * err;
      if(e2 >= dy) { err += dy; x0 += sx; }
      if(e2 <= dx) { err += dx; y0 += sy; }
     }
  }

int EqValToY(double val, double v_min, double v_max, int plot_y, int plot_h)
  {
   double denom = MathMax(1e-6, v_max - v_min);
   double frac  = (val - v_min) / denom;
   if(frac < 0.0) frac = 0.0;
   if(frac > 1.0) frac = 1.0;
   return (plot_y + plot_h - (int)MathRound(frac * (double)plot_h));
  }

string FormatCompactMoney(double val)
  {
   double av = MathAbs(val);
   string sign = (val < 0.0) ? "-" : "";
   if(av >= 1000000.0)
      return StringFormat("%s$%.2fM", sign, av / 1000000.0);
   if(av >= 1000.0)
      return StringFormat("%s$%.1fk", sign, av / 1000.0);
   return StringFormat("%s$%.0f", sign, av);
  }

//+------------------------------------------------------------------+
//| Helper: All-Time Closed Stats (Profit Factor & Win Rate)         |
//+------------------------------------------------------------------+
void GetAllTimeStats(double &out_gp, double &out_gl, int &out_wins, int &out_losses)
  {
   out_gp = 0.0;
   out_gl = 0.0;
   out_wins = 0;
   out_losses = 0;

   int total = OrdersHistoryTotal();
   for(int i = total - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY))
         continue;
      if(OrderSymbol() != Symbol())
         continue;
      int magic = OrderMagicNumber();
      if(magic < InpMagicNumber + 1 || magic > InpMagicNumber + 9)
         continue;
      if(OrderType() > OP_SELL)
         continue;

      double net = OrderProfit() + OrderSwap() + OrderCommission();
      if(net >= 0.0)
        {
         out_gp += net;
         out_wins++;
        }
      else
        {
         out_gl += MathAbs(net);
         out_losses++;
        }
     }
  }

//+------------------------------------------------------------------+
//| Helper: Today's Realized P/L and Win/Loss for EA Magic Range     |
//+------------------------------------------------------------------+
void GetTodayStats(double &out_profit, int &out_wins, int &out_losses)
  {
   out_profit = 0.0;
   out_wins = 0;
   out_losses = 0;
   datetime day_start = iTime(Symbol(), PERIOD_D1, 0);

   int total = OrdersHistoryTotal();
   for(int i = total - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY))
         continue;
      if(OrderCloseTime() < day_start)
         continue;
      if(OrderSymbol() != Symbol())
         continue;
      int magic = OrderMagicNumber();
      if(magic < InpMagicNumber + 1 || magic > InpMagicNumber + 9)
         continue;
      if(OrderType() > OP_SELL)
         continue;

      double net = OrderProfit() + OrderSwap() + OrderCommission();
      out_profit += net;
      if(net >= 0.0) out_wins++;
      else out_losses++;
     }
  }

//+------------------------------------------------------------------+
//| Helper: Get Live Status & Floating P/L for Strategy i            |
//+------------------------------------------------------------------+
void GetStrategyLiveStatus(int idx, string &out_label, color &out_clr, double &out_pl)
  {
   out_pl = 0.0;
   if(!m_strategies[idx].active)
     {
      out_label = "OFF";
      out_clr   = CLR_MUTED;
      return;
     }

   int magic = InpMagicNumber + m_strategies[idx].id;
   int pend_cnt = 0;
   bool has_pos = false;

   for(int i = 0; i < OrdersTotal(); i++)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
         continue;
      if(OrderSymbol() != Symbol() || OrderMagicNumber() != magic)
         continue;

      int type = OrderType();
      if(type <= OP_SELL)
        {
         has_pos = true;
         out_pl += OrderProfit() + OrderSwap() + OrderCommission();
         double open_p = OrderOpenPrice();
         double profit_pct = (type == OP_BUY) ? ((Bid - open_p) / open_p) * 100.0 : ((open_p - Ask) / open_p) * 100.0;

         if(-profit_pct >= m_strategies[idx].salvage_trigger_pct)
           { out_label = "SALV"; out_clr = CLR_ORANGE; }
         else if(profit_pct >= m_strategies[idx].trailing_trigger_pct)
           { out_label = "TRAIL"; out_clr = CLR_LIME; }
         else if(profit_pct >= m_strategies[idx].breakeven_trigger_pct)
           { out_label = "BE"; out_clr = CLR_CYAN; }
         else if(type == OP_BUY)
           { out_label = "BUY"; out_clr = CLR_POSITIVE; }
         else
           { out_label = "SELL"; out_clr = CLR_NEGATIVE; }
        }
      else
        {
         pend_cnt++;
        }
     }

   if(!has_pos)
     {
      if(pend_cnt > 0)
        {
         out_label = StringFormat("PEND(%d)", pend_cnt);
         out_clr   = CLR_WARNING;
        }
      else
        {
         out_label = "WAIT";
         out_clr   = InpPanelMutedColor;
        }
     }
  }

//+------------------------------------------------------------------+
//| Helpers                                                          |
//+------------------------------------------------------------------+
string TFToString(ENUM_TIMEFRAMES tf)
  {
   switch(tf)
     {
      case PERIOD_M1:  return "M1";
      case PERIOD_M5:  return "M5";
      case PERIOD_M15: return "M15";
      case PERIOD_M30: return "M30";
      case PERIOD_H1:  return "H1";
      case PERIOD_H4:  return "H4";
      case PERIOD_D1:  return "D1";
      case PERIOD_W1:  return "W1";
      case PERIOD_MN1: return "MN";
      default:         return "TF";
     }
  }

string FreqToString(ENUM_TRADE_FREQ f)
  {
   switch(f)
     {
      case FREQ_EXTREMELY_LOW: return "XLOW";
      case FREQ_LOW:           return "LOW";
      case FREQ_MODERATE:      return "MOD";
      case FREQ_HIGH:          return "HIGH";
      case FREQ_VERY_HIGH:     return "VHIGH";
      case FREQ_MANUAL:        return "MANUAL";
      default:                 return "?";
     }
  }

//+------------------------------------------------------------------+
//| Native MQL4 GUI Primitives                                       |
//+------------------------------------------------------------------+
void CreateOrUpdateRect(string name, int x, int y, int w, int h, color bg_color, color border_color)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bg_color);
   ObjectSetInteger(0, name, OBJPROP_COLOR, border_color);
  }

void CreateOrUpdateText(string name, string text, int x, int y, color text_color, int font_size, bool is_bold, string font_name)
  {
   CreateOrUpdateTextAnchored(name, text, x, y, text_color, font_size, is_bold, font_name, ANCHOR_LEFT_UPPER);
  }

void CreateOrUpdateTextAnchored(string name, string text, int x, int y, color text_color, int font_size, bool is_bold, string font_name, ENUM_ANCHOR_POINT anchor)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   string font = font_name;
   if(is_bold && StringFind(font_name, "Bold") < 0)
      font = font_name + " Bold";
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
   ObjectSetString(0, name, OBJPROP_FONT, font);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, font_size);
   ObjectSetInteger(0, name, OBJPROP_COLOR, text_color);
  }

void CreateOrUpdateButtonEx(string name, string text, int x, int y, int w, int h, color bg_color, color text_color, color border_color, int font_size)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_BUTTON, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0, name, OBJPROP_FONT, "Segoe UI Bold");
     }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, font_size);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bg_color);
   ObjectSetInteger(0, name, OBJPROP_COLOR, text_color);
   ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, border_color);
  }
//+------------------------------------------------------------------+