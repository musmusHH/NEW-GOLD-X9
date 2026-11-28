//+------------------------------------------------------------------+
//|                                  GoldVanguard_X9_BreakoutSuite_MT4 |
//|                             Copyright 2026, GoldVanguard X9 System |
//|  GoldVanguard X9 Multi-Strategy Breakout EA                      |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, GoldVanguard X9 System"
#property link      "https://example.com"
#property version   "5.00"
#property strict
#property description "GoldVanguard X9 Multi-Strategy Breakout EA for MetaTrader 4"
#property description "v5.00: Multi-strategy fractal breakout with most-recent-swing detection, ATR entry-distance filter, ATR stops/targets, partial take-profit, pending caps and throttled logging."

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
   double            tp2_pct;           // TP2 for remainder after partial close (% mode)
   double            atr_sl_mult;       // ATR multiplier for stop loss
   double            atr_tp_mult;       // ATR multiplier for TP1
   double            atr_tp2_mult;      // ATR multiplier for TP2
   double            atr_trail_mult;    // ATR multiplier for trailing distance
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
   double            cached_atr;
   datetime          last_close_time;
  };

//--- Input Parameters
extern string           InpHeader0             = "=== 0. Visual Dashboard Panel ===";
extern bool             InpShowPanel           = true;           // Enable On-Chart GUI Panel
extern bool             InpShowSwingLines      = true;           // Draw Fractal Swing Lines on Chart
extern bool             InpApplyChartTheme     = true;           // Apply Magma Chart Theme on Init
extern color            InpPanelBgColor        = C'18,12,14';    // Panel Background Color
extern color            InpPanelCardColor      = C'34,20,22';    // Inner Card Background Color
extern color            InpPanelHeaderColor    = C'255,87,34';   // Panel Accent/Header Color
extern color            InpPanelTextColor      = C'245,245,245'; // Primary Text Color
extern color            InpPanelMutedColor     = C'160,140,140'; // Muted Label Color
extern int              InpPanelX              = 18;             // Panel X Position (Pixels)
extern int              InpPanelY              = 26;             // Panel Y Position (Pixels)

extern string           InpHeader1             = "=== 1. Trade Setup ===";
extern int              InpMagicNumber         = 919191;         // EA Base Magic Number (unique - avoids collision with the previous EA install)
extern string           InpTradeComment        = "GoldVanguard_X9"; // Order Comment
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

extern string           InpHeader5             = "=== 5. ATR & Exit Enhancements ===";
extern bool             InpUseATRStops        = true;           // Use ATR-based SL/TP distances (else % of price)
extern int              InpATRPeriod          = 14;              // ATR period
extern double           InpMaxEntryDistanceATR = 1.5;            // Max pending distance from market (ATR multiples, 0=off)
extern bool             InpEnablePartialTP    = true;           // Close partial position at TP1, move rest to TP2
extern double           InpPartialTPFraction  = 0.50;           // Fraction of lots closed at TP1 (0-1)
extern int              InpMaxTotalPendings  = 8;               // Max total pending orders across all strategies (0=unlimited)

//--- Global Variables
SubStrategyConfig m_strategies[9];
StrategyRuntime   m_runtime[9];
double            m_initial_daily_equity = 0.0;
double            m_peak_equity          = 0.0;
datetime          m_last_day_bar         = 0;
bool              m_daily_halted         = false;
bool              m_total_halted         = false;
bool              m_user_paused          = false;
bool              m_panel_minimized      = false;
bool              m_show_swing_lines     = true;
string            m_last_err_key         = "";
int               m_partial_ticket[9];
datetime          m_last_panel_update    = 0;
string            m_gv_prefix            = "";

//--- GUI Object Prefix
#define GUI_PREFIX "GVX9_GUI_"
#define SWING_PREFIX "GVX9_SWING_"

//--- Theme colors (vivid, MT4-safe flat colors)
#define CLR_POSITIVE   C'0,230,118'
#define CLR_NEGATIVE   C'255,82,82'
#define CLR_WARNING    C'255,171,0'
#define CLR_INFO       C'0,229,255'
#define CLR_LIME       C'118,255,3'
#define CLR_CYAN       C'0,229,255'
#define CLR_ORANGE     C'255,152,0'
#define CLR_MUTED      C'150,130,130'
#define CLR_CARD2      C'42,24,26'
#define CLR_BORDER     C'90,45,40'
#define CLR_BTN_BG     C'48,28,30'
#define CLR_BTN_RED    C'120,30,30'

//+------------------------------------------------------------------+
//| Throttled error logging (avoids log spam on repeated failures)   |
//+------------------------------------------------------------------+
void PrintThrottled(string msg)
  {
   if(msg == m_last_err_key)
      return;
   m_last_err_key = msg;
   Print(msg);
  }

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   MathSrand((uint)(GetTickCount() + AccountNumber() + InpMagicNumber));

   if(InpApplyChartTheme)
      ApplyMagmaChartTheme();

   m_gv_prefix = StringFormat("GVX9_%d_%s_%d_", AccountNumber(), Symbol(), InpMagicNumber);
   m_show_swing_lines = InpShowSwingLines;

   LoadOrInitEquityState();
   InitSubStrategies();
   ResetRuntimeCache();

   if(InpShowPanel)
      RenderDashboard();

   Print("GoldVanguard X9 Breakout Suite MT4 v5.00 initialized successfully.");
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, GUI_PREFIX);
   ObjectsDeleteAll(0, SWING_PREFIX);
   ChartRedraw(0);
   Print("GoldVanguard X9 Breakout Suite MT4 deinitialized (Reason: ", reason, ").");
  }

//+------------------------------------------------------------------+
//| Apply MT4 chart theme (candlesticks by default)                  |
//+------------------------------------------------------------------+
void ApplyMagmaChartTheme()
  {
   ChartSetInteger(0, CHART_MODE, CHART_CANDLES);
   ChartSetInteger(0, CHART_SHOW_GRID, false);
   ChartSetInteger(0, CHART_AUTOSCROLL, true);
   ChartSetInteger(0, CHART_SHIFT, true);
   ChartSetInteger(0, CHART_FOREGROUND, false);

   color bg   = C'20,20,24';
   color fg   = C'190,190,190';
   color grid = C'45,45,50';
   color bull = C'0,200,83';
   color bear = C'230,57,70';

   ChartSetInteger(0, CHART_COLOR_BACKGROUND, bg);
   ChartSetInteger(0, CHART_COLOR_FOREGROUND, fg);
   ChartSetInteger(0, CHART_COLOR_GRID, grid);
   ChartSetInteger(0, CHART_COLOR_CHART_UP, bull);
   ChartSetInteger(0, CHART_COLOR_CHART_DOWN, bear);
   ChartSetInteger(0, CHART_COLOR_CANDLE_BULL, bull);
   ChartSetInteger(0, CHART_COLOR_CANDLE_BEAR, bear);
   ChartSetInteger(0, CHART_COLOR_CHART_LINE, fg);
   ChartSetInteger(0, CHART_COLOR_VOLUME, C'70,70,80');
   ChartSetInteger(0, CHART_COLOR_BID, bull);
   ChartSetInteger(0, CHART_COLOR_ASK, bear);
  }

//+------------------------------------------------------------------+
//| Chart Event Handler (Interactive Dashboard Buttons)              |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id != CHARTEVENT_OBJECT_CLICK)
      return;

   if(sparam == GUI_PREFIX + "BtnMin")
     {
      m_panel_minimized = !m_panel_minimized;
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ObjectsDeleteAll(0, GUI_PREFIX);
      RenderDashboard();
     }
   else if(sparam == GUI_PREFIX + "BtnPause")
     {
      m_user_paused = !m_user_paused;
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      RenderDashboard();
      Print(m_user_paused ? "GoldVanguard X9: Trading PAUSED by user." : "GoldVanguard X9: Trading RESUMED by user.");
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
     }
   else if(sparam == GUI_PREFIX + "BtnCloseAll")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      CloseAllPositionsAndOrders();
      RenderDashboard();
      Print("GoldVanguard X9: Emergency CLOSE ALL triggered from Dashboard.");
     }
   else if(sparam == GUI_PREFIX + "BtnCloseBuys")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ClosePositionsByType(OP_BUY);
      RenderDashboard();
     }
   else if(sparam == GUI_PREFIX + "BtnCloseSells")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ClosePositionsByType(OP_SELL);
      RenderDashboard();
     }
   else if(sparam == GUI_PREFIX + "BtnDelPend")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      DeleteAllPendingOrders();
      RenderDashboard();
     }
   else if(sparam == GUI_PREFIX + "BtnBEAll")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ApplyBreakevenAll();
      RenderDashboard();
     }
   else if(sparam == GUI_PREFIX + "BtnTrailAll")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ApplyTrailingAll();
      RenderDashboard();
     }
   else if(sparam == GUI_PREFIX + "BtnRefresh")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ObjectsDeleteAll(0, GUI_PREFIX);
      RenderDashboard();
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
      m_runtime[i].cached_atr         = 0.0;
      m_runtime[i].last_close_time   = 0;
      m_partial_ticket[i]            = 0;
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
   m_strategies[0].salvage_target_pct = -0.20;
   m_strategies[0].tp2_pct        = 2.4;
   m_strategies[0].atr_sl_mult     = 2.5;
   m_strategies[0].atr_tp_mult     = 1.6;
   m_strategies[0].atr_tp2_mult    = 4.0;
   m_strategies[0].atr_trail_mult  = 1.5;
   m_strategies[0].risk_weight = 0.15;

   // Strategy 2 (D1 Mid Swing)
   m_strategies[1].id = 2; m_strategies[1].name = "D1 Mid Swing"; m_strategies[1].short_name = "S2 D1"; m_strategies[1].tf = PERIOD_D1;
   m_strategies[1].fractal_left = 15; m_strategies[1].fractal_right = 3;
   m_strategies[1].buy_offset_pct = -0.12; m_strategies[1].sell_offset_pct = 0.12;
   m_strategies[1].stop_loss_pct = 3.0; m_strategies[1].take_profit_pct = 1.0;
   m_strategies[1].breakeven_trigger_pct = 0.25; m_strategies[1].breakeven_lock_pct = 0.04;
   m_strategies[1].trailing_trigger_pct = 0.4; m_strategies[1].trailing_dist_pct = 0.35;
   m_strategies[1].max_trailing_pct = 1.8; m_strategies[1].salvage_trigger_pct = 1.2;
   m_strategies[1].salvage_target_pct = -0.18;
   m_strategies[1].tp2_pct        = 2.0;
   m_strategies[1].atr_sl_mult     = 2.2;
   m_strategies[1].atr_tp_mult     = 1.4;
   m_strategies[1].atr_tp2_mult    = 3.5;
   m_strategies[1].atr_trail_mult  = 1.3;
   m_strategies[1].risk_weight = 0.13;

   // Strategy 3 (D1 Fast Swing)
   m_strategies[2].id = 3; m_strategies[2].name = "D1 Fast Swing"; m_strategies[2].short_name = "S3 D1"; m_strategies[2].tf = PERIOD_D1;
   m_strategies[2].fractal_left = 7; m_strategies[2].fractal_right = 2;
   m_strategies[2].buy_offset_pct = -0.10; m_strategies[2].sell_offset_pct = 0.10;
   m_strategies[2].stop_loss_pct = 2.5; m_strategies[2].take_profit_pct = 0.85;
   m_strategies[2].breakeven_trigger_pct = 0.2; m_strategies[2].breakeven_lock_pct = 0.03;
   m_strategies[2].trailing_trigger_pct = 0.35; m_strategies[2].trailing_dist_pct = 0.3;
   m_strategies[2].max_trailing_pct = 1.5; m_strategies[2].salvage_trigger_pct = 1.0;
   m_strategies[2].salvage_target_pct = -0.15;
   m_strategies[2].tp2_pct        = 1.7;
   m_strategies[2].atr_sl_mult     = 2.0;
   m_strategies[2].atr_tp_mult     = 1.2;
   m_strategies[2].atr_tp2_mult    = 3.0;
   m_strategies[2].atr_trail_mult  = 1.2;
   m_strategies[2].risk_weight = 0.12;

   // Strategy 4 (H4 Trend Breakout)
   m_strategies[3].id = 4; m_strategies[3].name = "H4 Trend Breakout"; m_strategies[3].short_name = "S4 H4"; m_strategies[3].tf = PERIOD_H4;
   m_strategies[3].fractal_left = 12; m_strategies[3].fractal_right = 8;
   m_strategies[3].buy_offset_pct = -0.09; m_strategies[3].sell_offset_pct = 0.09;
   m_strategies[3].stop_loss_pct = 2.2; m_strategies[3].take_profit_pct = 0.8;
   m_strategies[3].breakeven_trigger_pct = 0.15; m_strategies[3].breakeven_lock_pct = 0.03;
   m_strategies[3].trailing_trigger_pct = 0.3; m_strategies[3].trailing_dist_pct = 0.25;
   m_strategies[3].max_trailing_pct = 1.2; m_strategies[3].salvage_trigger_pct = 1.0;
   m_strategies[3].salvage_target_pct = -0.15;
   m_strategies[3].tp2_pct        = 1.6;
   m_strategies[3].atr_sl_mult     = 1.8;
   m_strategies[3].atr_tp_mult     = 1.1;
   m_strategies[3].atr_tp2_mult    = 2.8;
   m_strategies[3].atr_trail_mult  = 1.1;
   m_strategies[3].risk_weight = 0.12;

   // Strategy 5 (H1 Room Wide)
   m_strategies[4].id = 5; m_strategies[4].name = "H1 Room Wide"; m_strategies[4].short_name = "S5 H1"; m_strategies[4].tf = PERIOD_H1;
   m_strategies[4].fractal_left = 10; m_strategies[4].fractal_right = 6;
   m_strategies[4].buy_offset_pct = -0.08; m_strategies[4].sell_offset_pct = 0.08;
   m_strategies[4].stop_loss_pct = 2.0; m_strategies[4].take_profit_pct = 0.75;
   m_strategies[4].breakeven_trigger_pct = 0.12; m_strategies[4].breakeven_lock_pct = 0.025;
   m_strategies[4].trailing_trigger_pct = 0.25; m_strategies[4].trailing_dist_pct = 0.2;
   m_strategies[4].max_trailing_pct = 1.0; m_strategies[4].salvage_trigger_pct = 1.0;
   m_strategies[4].salvage_target_pct = -0.15;
   m_strategies[4].tp2_pct        = 1.5;
   m_strategies[4].atr_sl_mult     = 1.6;
   m_strategies[4].atr_tp_mult     = 1.0;
   m_strategies[4].atr_tp2_mult    = 2.4;
   m_strategies[4].atr_trail_mult  = 1.0;
   m_strategies[4].risk_weight = 0.11;

   // Strategy 6 (H1 Room Mid)
   m_strategies[5].id = 6; m_strategies[5].name = "H1 Room Mid"; m_strategies[5].short_name = "S6 H1"; m_strategies[5].tf = PERIOD_H1;
   m_strategies[5].fractal_left = 8; m_strategies[5].fractal_right = 5;
   m_strategies[5].buy_offset_pct = -0.08; m_strategies[5].sell_offset_pct = 0.08;
   m_strategies[5].stop_loss_pct = 2.0; m_strategies[5].take_profit_pct = 0.7;
   m_strategies[5].breakeven_trigger_pct = 0.1; m_strategies[5].breakeven_lock_pct = 0.025;
   m_strategies[5].trailing_trigger_pct = 0.2; m_strategies[5].trailing_dist_pct = 0.2;
   m_strategies[5].max_trailing_pct = 1.0; m_strategies[5].salvage_trigger_pct = 1.0;
   m_strategies[5].salvage_target_pct = -0.15;
   m_strategies[5].tp2_pct        = 1.4;
   m_strategies[5].atr_sl_mult     = 1.5;
   m_strategies[5].atr_tp_mult     = 0.9;
   m_strategies[5].atr_tp2_mult    = 2.2;
   m_strategies[5].atr_trail_mult  = 0.9;
   m_strategies[5].risk_weight = 0.10;

   // Strategy 7 (H1 Tight Leash)
   m_strategies[6].id = 7; m_strategies[6].name = "H1 Tight Leash"; m_strategies[6].short_name = "S7 H1"; m_strategies[6].tf = PERIOD_H1;
   m_strategies[6].fractal_left = 6; m_strategies[6].fractal_right = 4;
   m_strategies[6].buy_offset_pct = -0.07; m_strategies[6].sell_offset_pct = 0.07;
   m_strategies[6].stop_loss_pct = 1.8; m_strategies[6].take_profit_pct = 0.65;
   m_strategies[6].breakeven_trigger_pct = 0.1; m_strategies[6].breakeven_lock_pct = 0.02;
   m_strategies[6].trailing_trigger_pct = 0.18; m_strategies[6].trailing_dist_pct = 0.18;
   m_strategies[6].max_trailing_pct = 0.9; m_strategies[6].salvage_trigger_pct = 0.9;
   m_strategies[6].salvage_target_pct = -0.12;
   m_strategies[6].tp2_pct        = 1.3;
   m_strategies[6].atr_sl_mult     = 1.4;
   m_strategies[6].atr_tp_mult     = 0.8;
   m_strategies[6].atr_tp2_mult    = 2.0;
   m_strategies[6].atr_trail_mult  = 0.8;
   m_strategies[6].risk_weight = 0.09;

   // Strategy 8 (H1 Scalp Leash)
   m_strategies[7].id = 8; m_strategies[7].name = "H1 Scalp Leash"; m_strategies[7].short_name = "S8 H1"; m_strategies[7].tf = PERIOD_H1;
   m_strategies[7].fractal_left = 5; m_strategies[7].fractal_right = 3;
   m_strategies[7].buy_offset_pct = -0.06; m_strategies[7].sell_offset_pct = 0.06;
   m_strategies[7].stop_loss_pct = 1.5; m_strategies[7].take_profit_pct = 0.6;
   m_strategies[7].breakeven_trigger_pct = 0.08; m_strategies[7].breakeven_lock_pct = 0.02;
   m_strategies[7].trailing_trigger_pct = 0.15; m_strategies[7].trailing_dist_pct = 0.15;
   m_strategies[7].max_trailing_pct = 0.8; m_strategies[7].salvage_trigger_pct = 0.8;
   m_strategies[7].salvage_target_pct = -0.10;
   m_strategies[7].tp2_pct        = 1.2;
   m_strategies[7].atr_sl_mult     = 1.3;
   m_strategies[7].atr_tp_mult     = 0.7;
   m_strategies[7].atr_tp2_mult    = 1.8;
   m_strategies[7].atr_trail_mult  = 0.7;
   m_strategies[7].risk_weight = 0.08;

   // Strategy 9 (M15 Benchmark Base)
   m_strategies[8].id = 9; m_strategies[8].name = "M15 Base Benchmark"; m_strategies[8].short_name = "S9 M15"; m_strategies[8].tf = PERIOD_M15;
   m_strategies[8].fractal_left = 5; m_strategies[8].fractal_right = 5;
   m_strategies[8].buy_offset_pct = -0.08; m_strategies[8].sell_offset_pct = 0.08;
   m_strategies[8].stop_loss_pct = 2.0; m_strategies[8].take_profit_pct = 0.7;
   m_strategies[8].breakeven_trigger_pct = 0.1; m_strategies[8].breakeven_lock_pct = 0.025;
   m_strategies[8].trailing_trigger_pct = 0.2; m_strategies[8].trailing_dist_pct = 0.2;
   m_strategies[8].max_trailing_pct = 1.0; m_strategies[8].salvage_trigger_pct = 1.0;
   m_strategies[8].salvage_target_pct = -0.15;
   m_strategies[8].tp2_pct        = 1.4;
   m_strategies[8].atr_sl_mult     = 1.5;
   m_strategies[8].atr_tp_mult     = 0.9;
   m_strategies[8].atr_tp2_mult    = 2.2;
   m_strategies[8].atr_trail_mult  = 0.9;
   m_strategies[8].risk_weight = 0.10;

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

   if(CheckDrawdownBreach())
     {
      if(InpShowPanel && can_render) RenderDashboard();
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

   if(can_render && m_show_swing_lines && (TimeCurrent() - m_last_panel_update >= 1))
      RenderSwingLines();

   if(can_render && InpShowPanel && (TimeCurrent() - m_last_panel_update >= 1))
     {
      RenderDashboard();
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
            PrintThrottled("Error closing buy order #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
        }
      else if(type == OP_SELL)
        {
         if(!OrderClose(OrderTicket(), OrderLots(), NormalizeDouble(Ask, Digits), InpSlippagePoints, clrRed))
            PrintThrottled("Error closing sell order #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
        }
      else if(type > OP_SELL)
        {
         if(!OrderDelete(OrderTicket()))
            PrintThrottled("Error deleting pending order #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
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
            PrintThrottled("Close BUY error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
        }
      else if(close_type == OP_SELL)
        {
         if(!OrderClose(OrderTicket(), OrderLots(), NormalizeDouble(Ask, Digits), InpSlippagePoints, clrRed))
            PrintThrottled("Close SELL error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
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
            PrintThrottled("Delete pending error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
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
                  PrintThrottled("BE All Buy Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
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
                  PrintThrottled("BE All Sell Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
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
         double atr_pos    = GetCachedATR(strat_index, strat.tf);
         double profit_pct = ((Bid - open_price) / open_price) * 100.0;
         if(profit_pct >= strat.trailing_trigger_pct)
           {
            double trail_dist = (InpUseATRStops && atr_pos > 0.0) ? (strat.atr_trail_mult * atr_pos)
                                                                 : (Bid * (strat.trailing_dist_pct / 100.0));
            double max_sl = NormalizeDouble(open_price * (1.0 + (strat.max_trailing_pct / 100.0)), Digits);
            double new_sl = NormalizeDouble(Bid - trail_dist, Digits);
            if(new_sl > max_sl) new_sl = max_sl;

            if(new_sl <= Bid - min_dist && (current_sl == 0.0 || new_sl >= current_sl + Point))
              {
               if(!OrderModify(OrderTicket(), open_price, new_sl, current_tp, 0, clrLimeGreen))
                  PrintThrottled("Trail All Buy Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
              }
           }
        }
      else if(type == OP_SELL)
        {
         double atr_pos    = GetCachedATR(strat_index, strat.tf);
         double profit_pct = ((open_price - Ask) / open_price) * 100.0;
         if(profit_pct >= strat.trailing_trigger_pct)
           {
            double trail_dist = (InpUseATRStops && atr_pos > 0.0) ? (strat.atr_trail_mult * atr_pos)
                                                                 : (Ask * (strat.trailing_dist_pct / 100.0));
            double min_sl = NormalizeDouble(open_price * (1.0 - (strat.max_trailing_pct / 100.0)), Digits);
            double new_sl = NormalizeDouble(Ask + trail_dist, Digits);
            if(new_sl < min_sl) new_sl = min_sl;

            if(new_sl >= Ask + min_dist && (current_sl == 0.0 || new_sl <= current_sl - Point))
              {
               if(!OrderModify(OrderTicket(), open_price, new_sl, current_tp, 0, clrLimeGreen))
                  PrintThrottled("Trail All Sell Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
              }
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
                  PrintThrottled("OCO OrderDelete Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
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

   m_partial_ticket[idx] = 0;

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

   double atr = GetCachedATR(idx, strat.tf);
   if((InpUseATRStops || InpMaxEntryDistanceATR > 0.0) && atr <= 0.0)
      return;

   if(InpMaxTotalPendings > 0 && CountEAPendingOrders() >= InpMaxTotalPendings)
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

      bool near_market = (InpMaxEntryDistanceATR <= 0.0) || (atr <= 0.0) || ((buy_entry - Ask) <= InpMaxEntryDistanceATR * atr);

      if(buy_entry > Ask + stop_level && near_market && !HasNearbyOrder(OP_BUY, buy_entry) && !HasPendingForMagicSide(magic, OP_BUYSTOP))
        {
         double sl_dist = 0.0, tp_dist = 0.0;
         if(InpUseATRStops && atr > 0.0)
           {
            sl_dist = strat.atr_sl_mult * atr;
            tp_dist = strat.atr_tp_mult * atr;
           }
         else
           {
            sl_dist = buy_entry * (strat.stop_loss_pct / 100.0);
            tp_dist = buy_entry * (strat.take_profit_pct / 100.0);
           }

         double sl = NormalizeDouble(buy_entry - sl_dist, Digits);
         double tp = NormalizeDouble(buy_entry + tp_dist, Digits);
         if((buy_entry - sl) >= stop_level && (tp - buy_entry) >= stop_level)
           {
            double lot_size = CalculateLotSize(strat.risk_weight, buy_entry, sl);
            if(AccountFreeMarginCheck(Symbol(), OP_BUY, lot_size) > 0 && GetLastError() != 134)
              {
               datetime expiry = (InpPendingExpiryHours > 0.0) ? (datetime)(TimeCurrent() + InpPendingExpiryHours * 3600.0) : 0;
               int res = OrderSend(Symbol(), OP_BUYSTOP, lot_size, buy_entry, InpSlippagePoints, sl, tp, InpTradeComment, magic, expiry, clrDodgerBlue);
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

      bool near_market = (InpMaxEntryDistanceATR <= 0.0) || (atr <= 0.0) || ((Bid - sell_entry) <= InpMaxEntryDistanceATR * atr);

      if(sell_entry < Bid - stop_level && near_market && !HasNearbyOrder(OP_SELL, sell_entry) && !HasPendingForMagicSide(magic, OP_SELLSTOP))
        {
         double sl_dist = 0.0, tp_dist = 0.0;
         if(InpUseATRStops && atr > 0.0)
           {
            sl_dist = strat.atr_sl_mult * atr;
            tp_dist = strat.atr_tp_mult * atr;
           }
         else
           {
            sl_dist = sell_entry * (strat.stop_loss_pct / 100.0);
            tp_dist = sell_entry * (strat.take_profit_pct / 100.0);
           }

         double sl = NormalizeDouble(sell_entry + sl_dist, Digits);
         double tp = NormalizeDouble(sell_entry - tp_dist, Digits);
         if((sl - sell_entry) >= stop_level && (sell_entry - tp) >= stop_level)
           {
            double lot_size = CalculateLotSize(strat.risk_weight, sell_entry, sl);
            if(AccountFreeMarginCheck(Symbol(), OP_SELL, lot_size) > 0 && GetLastError() != 134)
              {
               datetime expiry = (InpPendingExpiryHours > 0.0) ? (datetime)(TimeCurrent() + InpPendingExpiryHours * 3600.0) : 0;
               int res = OrderSend(Symbol(), OP_SELLSTOP, lot_size, sell_entry, InpSlippagePoints, sl, tp, InpTradeComment, magic, expiry, clrTomato);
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
//| Count Total Pending Orders Across All 9 EA Strategies           |
//+------------------------------------------------------------------+
int CountEAPendingOrders()
  {
   int cnt = 0;
   for(int i = 0; i < OrdersTotal(); i++)
      {
       if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
         {
          int magic = OrderMagicNumber();
          if(OrderSymbol() == Symbol() && magic >= InpMagicNumber + 1 && magic <= InpMagicNumber + 9 && OrderType() > OP_SELL)
            cnt++;
         }
      }
   return cnt;
  }

//+------------------------------------------------------------------+
//| Check If a Pending Order Already Exists for Magic & Side         |
//+------------------------------------------------------------------+
bool HasPendingForMagicSide(int magic, int dir)
  {
   for(int i = 0; i < OrdersTotal(); i++)
      {
       if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
          continue;
       if(OrderSymbol() != Symbol() || OrderMagicNumber() != magic)
          continue;
       int t = OrderType();
       if(t > OP_SELL)
          {
           if(dir == OP_BUY && t == OP_BUYSTOP)
              return true;
           if(dir == OP_SELL && t == OP_SELLSTOP)
              return true;
          }
      }
   return false;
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
//| Simple ATR (mean true range) - iATR-free for max compatibility  |
//+------------------------------------------------------------------+
double CalcATR(ENUM_TIMEFRAMES tf, int period)
  {
   int bars = iBars(Symbol(), tf);
   if(bars < 2 || period <= 0)
      return 0.0;

   int start = bars - period;
   if(start < 1)
      start = 1;

   double sum = 0.0;
   for(int i = start; i < bars; i++)
      {
       double h  = iHigh(Symbol(), tf, i);
       double l  = iLow(Symbol(), tf, i);
       double pc = iClose(Symbol(), tf, i - 1);
       double tr = MathMax(h - l, MathMax(MathAbs(h - pc), MathAbs(l - pc)));
       sum += tr;
      }
   return sum / (bars - start);
  }

//+------------------------------------------------------------------+
//| Cached ATR Lookup (Per-Bar Memoization)                         |
//+------------------------------------------------------------------+
double GetCachedATR(int idx, ENUM_TIMEFRAMES tf)
  {
   datetime cur_bar = iTime(Symbol(), tf, 0);
   if(cur_bar > 0 && m_runtime[idx].last_bar_time == cur_bar && m_runtime[idx].cached_atr > 0.0)
      return m_runtime[idx].cached_atr;

   double atr = 0.0;
   if(InpATRPeriod > 0)
      atr = CalcATR(tf, InpATRPeriod);
   if(atr > 0.0)
     {
      m_runtime[idx].last_bar_time = cur_bar;
      m_runtime[idx].cached_atr     = atr;
     }
   return atr;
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

   // Scan Swing High from the MOST RECENT bar backwards (latest fractal first)
   for(int c = search_bars - 1 - left; c > right; c--)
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

   // Scan Swing Low from the MOST RECENT bar backwards (latest fractal first)
   for(int c = search_bars - 1 - left; c > right; c--)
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
         double atr_pos    = GetCachedATR(strat_index, strat.tf);

         // Partial take-profit: close fraction at TP1, move remainder to TP2
         if(InpEnablePartialTP && m_partial_ticket[strat_index] != OrderTicket())
           {
            double tp1_dist = (InpUseATRStops && atr_pos > 0.0) ? (strat.atr_tp_mult * atr_pos)
                                                               : (open_price * (strat.take_profit_pct / 100.0));
            if((Bid - open_price) >= tp1_dist)
              {
               double lot_step  = MarketInfo(Symbol(), MODE_LOTSTEP);
               if(lot_step <= 0.0) lot_step = 0.01;
               double min_lot   = MarketInfo(Symbol(), MODE_MINLOT);
               double frac_lots = NormalizeDouble(MathFloor((OrderLots() * InpPartialTPFraction) / lot_step) * lot_step, (lot_step >= 1.0) ? 0 : (lot_step >= 0.1 ? 1 : 2));
               if(frac_lots >= min_lot && frac_lots < OrderLots())
                  {
                  if(!OrderClose(OrderTicket(), frac_lots, NormalizeDouble(Bid, Digits), InpSlippagePoints, clrYellow))
                     PrintThrottled("Partial TP Buy Close Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));

                  double tp2_dist = (InpUseATRStops && atr_pos > 0.0) ? (strat.atr_tp2_mult * atr_pos)
                                                                     : (open_price * (strat.tp2_pct / 100.0));
                  double new_tp   = NormalizeDouble(open_price + tp2_dist, Digits);
                  if(new_tp > Bid + min_dist && MathAbs(current_tp - new_tp) >= Point * 10)
                     {
                      if(!OrderModify(OrderTicket(), open_price, current_sl, new_tp, 0, clrYellow))
                         PrintThrottled("Partial TP Buy Modify Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
                      else
                         m_partial_ticket[strat_index] = OrderTicket();
                     }
                  }
              }
           }

         if(loss_pct >= strat.salvage_trigger_pct)
           {
            double new_tp = NormalizeDouble(open_price * (1.0 + (strat.salvage_target_pct / 100.0)), Digits);
            if(new_tp > Bid + min_dist && MathAbs(current_tp - new_tp) >= Point * 10)
              {
               if(!OrderModify(OrderTicket(), open_price, current_sl, new_tp, 0, clrGold))
                  PrintThrottled("OrderModify Salvage Buy Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
              }
           }
         else if(profit_pct >= strat.trailing_trigger_pct)
           {
            double trail_dist = (InpUseATRStops && atr_pos > 0.0) ? (strat.atr_trail_mult * atr_pos)
                                                                 : (Bid * (strat.trailing_dist_pct / 100.0));
            double max_sl = NormalizeDouble(open_price * (1.0 + (strat.max_trailing_pct / 100.0)), Digits);
            double new_sl = NormalizeDouble(Bid - trail_dist, Digits);
            if(new_sl > max_sl) new_sl = max_sl;

            if(new_sl <= Bid - min_dist && (current_sl == 0.0 || new_sl >= current_sl + Point))
              {
               if(!OrderModify(OrderTicket(), open_price, new_sl, current_tp, 0, clrLimeGreen))
                  PrintThrottled("OrderModify Trailing Buy Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
              }
           }
         else if(profit_pct >= strat.breakeven_trigger_pct)
           {
            double new_sl = NormalizeDouble(open_price * (1.0 + (strat.breakeven_lock_pct / 100.0)), Digits);
            if(new_sl <= Bid - min_dist && (current_sl == 0.0 || new_sl >= current_sl + Point))
              {
               if(!OrderModify(OrderTicket(), open_price, new_sl, current_tp, 0, clrDodgerBlue))
                  PrintThrottled("OrderModify BE Buy Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
              }
           }
        }
      else if(type == OP_SELL)
        {
         double profit_pct = ((open_price - Ask) / open_price) * 100.0;
         double loss_pct   = -profit_pct;
         double atr_pos    = GetCachedATR(strat_index, strat.tf);

         // Partial take-profit: close fraction at TP1, move remainder to TP2
         if(InpEnablePartialTP && m_partial_ticket[strat_index] != OrderTicket())
           {
            double tp1_dist = (InpUseATRStops && atr_pos > 0.0) ? (strat.atr_tp_mult * atr_pos)
                                                               : (open_price * (strat.take_profit_pct / 100.0));
            if((open_price - Ask) >= tp1_dist)
              {
               double lot_step  = MarketInfo(Symbol(), MODE_LOTSTEP);
               if(lot_step <= 0.0) lot_step = 0.01;
               double min_lot   = MarketInfo(Symbol(), MODE_MINLOT);
               double frac_lots = NormalizeDouble(MathFloor((OrderLots() * InpPartialTPFraction) / lot_step) * lot_step, (lot_step >= 1.0) ? 0 : (lot_step >= 0.1 ? 1 : 2));
               if(frac_lots >= min_lot && frac_lots < OrderLots())
                  {
                  if(!OrderClose(OrderTicket(), frac_lots, NormalizeDouble(Ask, Digits), InpSlippagePoints, clrYellow))
                     PrintThrottled("Partial TP Sell Close Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));

                  double tp2_dist = (InpUseATRStops && atr_pos > 0.0) ? (strat.atr_tp2_mult * atr_pos)
                                                                     : (open_price * (strat.tp2_pct / 100.0));
                  double new_tp   = NormalizeDouble(open_price - tp2_dist, Digits);
                  if(new_tp < Ask - min_dist && new_tp > 0 && MathAbs(current_tp - new_tp) >= Point * 10)
                     {
                      if(!OrderModify(OrderTicket(), open_price, current_sl, new_tp, 0, clrYellow))
                         PrintThrottled("Partial TP Sell Modify Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
                      else
                         m_partial_ticket[strat_index] = OrderTicket();
                     }
                  }
              }
           }

         if(loss_pct >= strat.salvage_trigger_pct)
           {
            double new_tp = NormalizeDouble(open_price * (1.0 - (strat.salvage_target_pct / 100.0)), Digits);
            if(new_tp < Ask - min_dist && new_tp > 0 && MathAbs(current_tp - new_tp) >= Point * 10)
              {
               if(!OrderModify(OrderTicket(), open_price, current_sl, new_tp, 0, clrGold))
                  PrintThrottled("OrderModify Salvage Sell Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
              }
           }
         else if(profit_pct >= strat.trailing_trigger_pct)
           {
            double trail_dist = (InpUseATRStops && atr_pos > 0.0) ? (strat.atr_trail_mult * atr_pos)
                                                                 : (Ask * (strat.trailing_dist_pct / 100.0));
            double min_sl = NormalizeDouble(open_price * (1.0 - (strat.max_trailing_pct / 100.0)), Digits);
            double new_sl = NormalizeDouble(Ask + trail_dist, Digits);
            if(new_sl < min_sl) new_sl = min_sl;

            if(new_sl >= Ask + min_dist && (current_sl == 0.0 || new_sl <= current_sl - Point))
              {
               if(!OrderModify(OrderTicket(), open_price, new_sl, current_tp, 0, clrLimeGreen))
                  PrintThrottled("OrderModify Trailing Sell Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
              }
           }
         else if(profit_pct >= strat.breakeven_trigger_pct)
           {
            double new_sl = NormalizeDouble(open_price * (1.0 - (strat.breakeven_lock_pct / 100.0)), Digits);
            if(new_sl >= Ask + min_dist && (current_sl == 0.0 || new_sl <= current_sl - Point))
              {
               if(!OrderModify(OrderTicket(), open_price, new_sl, current_tp, 0, clrDodgerBlue))
                  PrintThrottled("OrderModify BE Sell Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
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
               PrintThrottled("OrderDelete Expired Pending Error #" + IntegerToString(OrderTicket()) + ": " + IntegerToString(GetLastError()));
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
         DrawSwingHLine(h_name, m_runtime[i].cached_swing_high, C'80,160,255', StringFormat("S%d High", m_strategies[i].id));
      else
         ObjectDelete(0, h_name);

      if(m_runtime[i].cached_swing_low > 0)
         DrawSwingHLine(l_name, m_runtime[i].cached_swing_low, C'255,100,100', StringFormat("S%d Low", m_strategies[i].id));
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
//| On-Chart Visual Dashboard Rendering Engine (MQL4)                |
//+------------------------------------------------------------------+
void RenderDashboard()
  {
   int width = 392;
   int x = InpPanelX;
   int y = InpPanelY;

   //--- Minimized view
   if(m_panel_minimized)
     {
      CreateOrUpdateRect(GUI_PREFIX + "Bg", x, y, width, 36, InpPanelBgColor, InpPanelHeaderColor);
      CreateOrUpdateRect(GUI_PREFIX + "Accent", x, y, width, 3, InpPanelHeaderColor, InpPanelHeaderColor);
      CreateOrUpdateText(GUI_PREFIX + "Title", "GOLDVANGUARD X9 BREAKOUT SUITE", x + 10, y + 10, InpPanelHeaderColor, 9, true, "Segoe UI");
      bool halted = (m_daily_halted || m_total_halted);
      string mini_stat = halted ? "HALTED" : (m_user_paused ? "PAUSED" : "LIVE");
      color  mini_clr  = halted ? CLR_NEGATIVE : (m_user_paused ? CLR_WARNING : CLR_POSITIVE);
      CreateOrUpdateText(GUI_PREFIX + "MiniStat", mini_stat, x + 260, y + 11, mini_clr, 9, true, "Segoe UI");
      CreateOrUpdateButton(GUI_PREFIX + "BtnMin", "+", x + width - 30, y + 7, 22, 22, CLR_BTN_BG, InpPanelHeaderColor, 10);
      ChartRedraw(0);
      return;
     }

   int height = 605;

   //--- Main frame
   CreateOrUpdateRect(GUI_PREFIX + "Bg", x, y, width, height, InpPanelBgColor, CLR_BORDER);
   CreateOrUpdateRect(GUI_PREFIX + "AccentTop", x, y, width, 3, InpPanelHeaderColor, InpPanelHeaderColor);

   //--- Header
   CreateOrUpdateText(GUI_PREFIX + "Title", "GOLDVANGUARD X9 BREAKOUT SUITE v5.00", x + 10, y + 10, InpPanelHeaderColor, 10, true, "Segoe UI");
   CreateOrUpdateButton(GUI_PREFIX + "BtnMin", "-", x + width - 30, y + 8, 22, 20, CLR_BTN_BG, InpPanelTextColor, 10);

   string status_str = "LIVE ENGINE";
   color  status_clr = CLR_POSITIVE;
   if(m_total_halted)       { status_str = "TOTAL DD HALTED"; status_clr = CLR_NEGATIVE; }
   else if(m_daily_halted)  { status_str = "DAILY DD HALTED"; status_clr = CLR_NEGATIVE; }
   else if(m_user_paused)   { status_str = "PAUSED";          status_clr = CLR_WARNING;  }

   int cur_y = y + 34;
   CreateOrUpdateRect(GUI_PREFIX + "StatusCard", x + 8, cur_y, width - 16, 28, CLR_CARD2, CLR_BORDER);
   CreateOrUpdateText(GUI_PREFIX + "StatusTxt", "* " + status_str, x + 16, cur_y + 7, status_clr, 9, true, "Segoe UI");

   double spread_points = (Ask - Bid) / Point;
   color spread_clr = (spread_points <= InpMaxSpreadPoints) ? InpPanelTextColor : CLR_NEGATIVE;
   CreateOrUpdateText(GUI_PREFIX + "SpreadTxt", StringFormat("Spread  %.0f/%.0f", spread_points, InpMaxSpreadPoints), x + 150, cur_y + 7, spread_clr, 8, (spread_points > InpMaxSpreadPoints), "Consolas");
   CreateOrUpdateText(GUI_PREFIX + "PosTxt", StringFormat("Pos %d/%d", CountTotalEAOpenPositions(), InpMaxOpenPositions), x + 255, cur_y + 7, InpPanelTextColor, 8, true, "Consolas");
   CreateOrUpdateText(GUI_PREFIX + "TimeTxt", TimeToString(TimeCurrent(), TIME_SECONDS), x + 325, cur_y + 7, InpPanelMutedColor, 8, false, "Consolas");
   cur_y += 34;

   //--- Capital & Risk
   double balance = AccountBalance();
   double equity  = AccountEquity();
   double margin  = AccountMargin();
   double free_margin = AccountFreeMargin();
   double floating_profit = equity - balance;
   double floating_pct = (balance > 0) ? (floating_profit / balance) * 100.0 : 0.0;
   double today_realized = 0.0;
   int today_wins = 0, today_losses = 0;
   GetTodayStats(today_realized, today_wins, today_losses);

   CreateOrUpdateRect(GUI_PREFIX + "AccCard", x + 8, cur_y, width - 16, 92, InpPanelCardColor, CLR_BORDER);
   CreateOrUpdateText(GUI_PREFIX + "AccHdr", "CAPITAL & RISK", x + 16, cur_y + 6, InpPanelHeaderColor, 8, true, "Segoe UI");

   int col1 = x + 16;
   int col2 = x + 210;
   int row1 = cur_y + 24;
   int row2 = cur_y + 40;
   int row3 = cur_y + 56;
   int row4 = cur_y + 72;

   CreateOrUpdateText(GUI_PREFIX + "BalLbl", "Balance", col1, row1, InpPanelMutedColor, 8, false, "Segoe UI");
   CreateOrUpdateText(GUI_PREFIX + "BalVal", StringFormat("$%.2f", balance), col1 + 62, row1, InpPanelTextColor, 8, true, "Consolas");
   CreateOrUpdateText(GUI_PREFIX + "EqLbl", "Equity", col2, row1, InpPanelMutedColor, 8, false, "Segoe UI");
   CreateOrUpdateText(GUI_PREFIX + "EqVal", StringFormat("$%.2f", equity), col2 + 52, row1, InpPanelTextColor, 8, true, "Consolas");

   color flt_clr = (floating_profit > 0) ? CLR_POSITIVE : (floating_profit < 0 ? CLR_NEGATIVE : InpPanelTextColor);
   CreateOrUpdateText(GUI_PREFIX + "FltLbl", "Floating", col1, row2, InpPanelMutedColor, 8, false, "Segoe UI");
   CreateOrUpdateText(GUI_PREFIX + "FltVal", StringFormat("%s$%.2f (%+.2f%%)", (floating_profit >= 0 ? "+" : ""), floating_profit, floating_pct), col1 + 62, row2, flt_clr, 8, (floating_profit != 0), "Consolas");

   color day_clr = (today_realized > 0) ? CLR_POSITIVE : (today_realized < 0 ? CLR_NEGATIVE : InpPanelTextColor);
   CreateOrUpdateText(GUI_PREFIX + "DayLbl", "Today", col2, row2, InpPanelMutedColor, 8, false, "Segoe UI");
   CreateOrUpdateText(GUI_PREFIX + "DayVal", StringFormat("%s$%.2f (%dW/%dL)", (today_realized >= 0 ? "+" : ""), today_realized, today_wins, today_losses), col2 + 52, row2, day_clr, 8, (today_realized != 0), "Consolas");

   CreateOrUpdateText(GUI_PREFIX + "MgLbl", "Margin", col1, row3, InpPanelMutedColor, 8, false, "Segoe UI");
   CreateOrUpdateText(GUI_PREFIX + "MgVal", StringFormat("$%.2f", margin), col1 + 62, row3, InpPanelTextColor, 8, false, "Consolas");
   CreateOrUpdateText(GUI_PREFIX + "FrLbl", "Free", col2, row3, InpPanelMutedColor, 8, false, "Segoe UI");
   CreateOrUpdateText(GUI_PREFIX + "FrVal", StringFormat("$%.2f", free_margin), col2 + 52, row3, InpPanelTextColor, 8, false, "Consolas");

   CreateOrUpdateText(GUI_PREFIX + "CfgLbl", StringFormat("OCO:%s  CD:%dm  EXP:%.0fh  RND:%s", (InpCancelOppositePend?"ON":"OFF"), InpCooldownMinutes, InpPendingExpiryHours, (InpEnableRandomizer?"ON":"OFF")), col1, row4, InpPanelMutedColor, 7, false, "Consolas");
   cur_y += 98;

   //--- Drawdown
   double daily_dd = (m_initial_daily_equity > 0) ? MathMax(0.0, ((m_initial_daily_equity - equity) / m_initial_daily_equity) * 100.0) : 0.0;
   double ref_peak = MathMax(m_peak_equity, balance);
   double total_dd = (ref_peak > 0) ? MathMax(0.0, ((ref_peak - equity) / ref_peak) * 100.0) : 0.0;
   double daily_rem = MathMax(0.0, m_initial_daily_equity * (InpMaxDailyDDPercent - daily_dd) / 100.0);
   double total_rem = MathMax(0.0, ref_peak * (InpMaxTotalDDPercent - total_dd) / 100.0);

   CreateOrUpdateRect(GUI_PREFIX + "DDCard", x + 8, cur_y, width - 16, 74, InpPanelCardColor, CLR_BORDER);
   CreateOrUpdateText(GUI_PREFIX + "DDHdr", "DRAWDOWN", x + 16, cur_y + 6, InpPanelHeaderColor, 8, true, "Segoe UI");
   DrawProgressBar(GUI_PREFIX + "DailyDD", x + 16, cur_y + 24, width - 32, "DAILY DD", daily_dd, InpMaxDailyDDPercent, daily_rem);
   DrawProgressBar(GUI_PREFIX + "TotalDD", x + 16, cur_y + 48, width - 32, "HWM DD", total_dd, InpMaxTotalDDPercent, total_rem);
   cur_y += 80;

   //--- Strategy Battlefield (3x3 grid)
   int active_cnt = 0;
   for(int i = 0; i < 9; i++) if(m_strategies[i].active) active_cnt++;
   CreateOrUpdateRect(GUI_PREFIX + "StratCard", x + 8, cur_y, width - 16, 196, InpPanelCardColor, CLR_BORDER);
   CreateOrUpdateText(GUI_PREFIX + "StratHdr", StringFormat("STRATEGY BATTLEFIELD  (%d/9 ACTIVE)", active_cnt), x + 16, cur_y + 6, InpPanelHeaderColor, 8, true, "Segoe UI");

   int grid_x = x + 14;
   int grid_y = cur_y + 24;
   int cell_w = (width - 40) / 3;
   int cell_h = 52;
   int gap = 6;

   for(int i = 0; i < 9; i++)
     {
      int row = i / 3;
      int col = i % 3;
      int cx = grid_x + col * (cell_w + gap);
      int cy = grid_y + row * (cell_h + gap);

      string st_label = "OFF";
      color  st_color = CLR_MUTED;
      double strat_pl = 0.0;
      GetStrategyLiveStatus(i, st_label, st_color, strat_pl);

      color cell_bg = C'38,22,24';
      color cell_border = CLR_BORDER;
      if(st_label == "BUY" || st_label == "TRAIL" || st_label == "BE") { cell_bg = C'20,45,28'; cell_border = C'40,110,60'; }
      else if(st_label == "SELL" || st_label == "SALV") { cell_bg = C'55,22,24'; cell_border = C'120,50,50'; }
      else if(StringFind(st_label, "PEND") == 0) { cell_bg = C'55,42,18'; cell_border = C'140,100,30'; }
      else if(st_label == "WAIT") { cell_bg = C'36,30,32'; cell_border = CLR_BORDER; }
      else if(st_label == "OFF") { cell_bg = C'30,24,26'; cell_border = C'70,55,55'; }

      string cell_name = StringFormat("%sCell%d", GUI_PREFIX, i);
      CreateOrUpdateRect(cell_name, cx, cy, cell_w, cell_h, cell_bg, cell_border);

      string tf_name = TFToString(m_strategies[i].tf);
      CreateOrUpdateText(StringFormat("%sS%d_ID", GUI_PREFIX, i), StringFormat("S%d", m_strategies[i].id), cx + 6, cy + 4, InpPanelTextColor, 8, true, "Segoe UI");
      CreateOrUpdateText(StringFormat("%sS%d_TF", GUI_PREFIX, i), tf_name, cx + 34, cy + 5, InpPanelMutedColor, 7, false, "Consolas");
      CreateOrUpdateText(StringFormat("%sS%d_ST", GUI_PREFIX, i), st_label, cx + 6, cy + 20, st_color, 8, true, "Segoe UI");

      string pl_txt = (st_label == "BUY" || st_label == "SELL" || st_label == "BE" || st_label == "TRAIL" || st_label == "SALV")
                      ? StringFormat("%s$%.2f", (strat_pl >= 0 ? "+" : ""), strat_pl)
                      : " ";
      color pl_clr = (strat_pl > 0) ? CLR_POSITIVE : (strat_pl < 0 ? CLR_NEGATIVE : InpPanelMutedColor);
      CreateOrUpdateText(StringFormat("%sS%d_PL", GUI_PREFIX, i), pl_txt, cx + 6, cy + 35, pl_clr, 7, (strat_pl != 0), "Consolas");
     }
   cur_y += 202;

   //--- Rapid Action Bar
   CreateOrUpdateRect(GUI_PREFIX + "ActCard", x + 8, cur_y, width - 16, 88, InpPanelCardColor, CLR_BORDER);
   CreateOrUpdateText(GUI_PREFIX + "ActHdr", "RAPID ACTION BAR", x + 16, cur_y + 5, InpPanelHeaderColor, 8, true, "Segoe UI");

   int btn_y1 = cur_y + 22;
   int btn_y2 = cur_y + 48;
   int btn_y3 = cur_y + 72;
   int bw = (width - 36) / 4;
   int bh = 22;
   int bx = x + 12;
   int gapb = 4;

   string pause_lbl = m_user_paused ? "RESUME" : "PAUSE";
   color pause_fg = m_user_paused ? CLR_POSITIVE : CLR_WARNING;
   CreateOrUpdateButton(GUI_PREFIX + "BtnPause", pause_lbl, bx + 0*(bw+gapb), btn_y1, bw, bh, CLR_BTN_BG, pause_fg, 8);
   CreateOrUpdateButton(GUI_PREFIX + "BtnLevels", m_show_swing_lines ? "LVLS ON" : "LVLS OFF", bx + 1*(bw+gapb), btn_y1, bw, bh, CLR_BTN_BG, m_show_swing_lines ? CLR_CYAN : InpPanelMutedColor, 8);
   CreateOrUpdateButton(GUI_PREFIX + "BtnCloseBuys", "CLOSE BUYS", bx + 2*(bw+gapb), btn_y1, bw, bh, CLR_BTN_BG, C'100,180,255', 8);
   CreateOrUpdateButton(GUI_PREFIX + "BtnCloseSells", "CLOSE SELLS", bx + 3*(bw+gapb), btn_y1, bw, bh, CLR_BTN_BG, C'255,130,130', 8);

   CreateOrUpdateButton(GUI_PREFIX + "BtnDelPend", "DEL PEND", bx + 0*(bw+gapb), btn_y2, bw, bh, CLR_BTN_BG, CLR_ORANGE, 8);
   CreateOrUpdateButton(GUI_PREFIX + "BtnCloseAll", "CLOSE ALL", bx + 1*(bw+gapb), btn_y2, bw, bh, CLR_BTN_RED, CLR_NEGATIVE, 8);
   CreateOrUpdateButton(GUI_PREFIX + "BtnBEAll", "BE ALL", bx + 2*(bw+gapb), btn_y2, bw, bh, CLR_BTN_BG, CLR_CYAN, 8);
   CreateOrUpdateButton(GUI_PREFIX + "BtnTrailAll", "TRAIL ALL", bx + 3*(bw+gapb), btn_y2, bw, bh, CLR_BTN_BG, CLR_LIME, 8);

   // Third row - smaller utility buttons
   int bw2 = (width - 28) / 3;
   CreateOrUpdateButton(GUI_PREFIX + "BtnRefresh", "REFRESH", bx + 0*(bw2+gapb), btn_y3, bw2, 14, CLR_BTN_BG, InpPanelMutedColor, 7);
   CreateOrUpdateButton(GUI_PREFIX + "BtnInfo1", StringFormat("MAGIC:%d", InpMagicNumber), bx + 1*(bw2+gapb), btn_y3, bw2, 14, C'30,20,22', InpPanelMutedColor, 7);
   CreateOrUpdateButton(GUI_PREFIX + "BtnInfo2", StringFormat("FREQ:%s", FreqToString(InpTradeFrequency)), bx + 2*(bw2+gapb), btn_y3, bw2, 14, C'30,20,22', InpPanelMutedColor, 7);

   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Helper: Draw DD Progress Bar                                     |
//+------------------------------------------------------------------+
void DrawProgressBar(string prefix, int x, int y, int w, string label, double val, double max_val, double rem_money)
  {
   double ratio = (max_val > 0) ? MathMin(1.0, MathMax(0.0, val / max_val)) : 0.0;
   color bar_clr = CLR_POSITIVE;
   if(ratio >= 0.75) bar_clr = CLR_NEGATIVE;
   else if(ratio >= 0.45) bar_clr = CLR_WARNING;

   string txt = StringFormat("%s  %.2f%% / %.2f%%", label, val, max_val);
   CreateOrUpdateText(prefix + "_Txt", txt, x, y, InpPanelTextColor, 8, false, "Consolas");
   CreateOrUpdateText(prefix + "_Rem", StringFormat("REM $%.2f", rem_money), x + w - 95, y, (ratio >= 0.75 ? CLR_NEGATIVE : InpPanelMutedColor), 8, (ratio >= 0.75), "Consolas");

   int bar_y = y + 14;
   int bar_w = w;
   CreateOrUpdateRect(prefix + "_Track", x, bar_y, bar_w, 6, C'14,10,12', CLR_BORDER);
   int fill_w = (int)MathMax(0, MathRound(bar_w * ratio));
   if(fill_w > 0)
      CreateOrUpdateRect(prefix + "_Fill", x, bar_y, fill_w, 6, bar_clr, bar_clr);
   else
      ObjectDelete(0, prefix + "_Fill");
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
      if(net >= 0) out_wins++;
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
//| GUI Primitives                                                   |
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
   ObjectSetString(0, name, OBJPROP_FONT, font);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, font_size);
   ObjectSetInteger(0, name, OBJPROP_COLOR, text_color);
  }

void CreateOrUpdateButton(string name, string text, int x, int y, int w, int h, color bg_color, color text_color, int font_size)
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
   ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, CLR_BORDER);
  }
//+------------------------------------------------------------------+