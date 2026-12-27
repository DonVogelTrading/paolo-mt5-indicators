//+------------------------------------------------------------------+
//|                                    Paolo_Momentum_Explosion.mq5  |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"
#property version   "1.28"
#property indicator_separate_window

#include <Paolo/MomentumExplosionEngine.mqh>

#property indicator_minimum 0.0

#property indicator_buffers 13
#property indicator_plots   7

// Plot 1: Background Trend Ribbon (0.0 -> 0.9)
#property indicator_label1  "Background Trend"
#property indicator_type1   DRAW_COLOR_HISTOGRAM2
#property indicator_style1  STYLE_SOLID
#property indicator_width1  4

// Plot 2: Structure Alignment Ribbon (1.1 -> 2.0)
#property indicator_label2  "Structure Alignment"
#property indicator_type2   DRAW_COLOR_HISTOGRAM2
#property indicator_style2  STYLE_SOLID
#property indicator_width2  4

// Plot 3: Subwindow Arrows - Buy Trend
#property indicator_label3  "Buy Trend"
#property indicator_type3   DRAW_ARROW
#property indicator_style3  STYLE_SOLID
#property indicator_width3  3

// Plot 4: Subwindow Arrows - Buy Counter
#property indicator_label4  "Buy Counter"
#property indicator_type4   DRAW_ARROW
#property indicator_style4  STYLE_SOLID
#property indicator_width4  1

// Plot 5: Subwindow Arrows - Sell Trend
#property indicator_label5  "Sell Trend"
#property indicator_type5   DRAW_ARROW
#property indicator_style5  STYLE_SOLID
#property indicator_width5  3

// Plot 6: Subwindow Arrows - Sell Counter
#property indicator_label6  "Sell Counter"
#property indicator_type6   DRAW_ARROW
#property indicator_style6  STYLE_SOLID
#property indicator_width6  1

// Plot 7: Polarity Ribbon (2.2 -> 3.1, Display only)
#property indicator_label7  "Polarity Ribbon"
#property indicator_type7   DRAW_COLOR_HISTOGRAM2
#property indicator_style7  STYLE_SOLID
#property indicator_width7  4

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "=== 1. Moyennes Mobiles / Moving Averages ==="
input int                InpMAFast              = 5;            // MM Pullback Rapide / Fast Pullback MA (5)
input int                InpMA20                = 20;           // MM Pullback Lente / Signal 1 (20)
input int                InpMA80                = 80;           // MM 80 / MA 80
input int                InpMA320               = 320;          // MM 320 / MA 320
input int                InpMA1280              = 1280;         // MM 1280 / MA 1280
input int                InpMA5120              = 5120;         // MM 5120 / MA 5120
input int                InpMA20480             = 20480;        // MM Fond Optionnel / Background MA 1 (20480)
input int                InpMA81920             = 81920;        // MM Fond / Background MA 2 (81920)
input ENUM_MA_METHOD     InpMAMethod            = MODE_SMA;     // Méthode MM / MA Method
input ENUM_APPLIED_PRICE InpPrice               = PRICE_CLOSE;  // Prix appliqué / Applied Price

input group "=== 2. Filtres & Tendance / Filters & Trend ==="
input ENUM_ME_ENTRY      InpEntryMode           = ME_ENTRY_5MA; // Mode d'entrée du signal / Signal Entry Mode
input bool               InpUse20480            = true;         // [✔] Tendance de fond avec MM 20480 / Background with 20480
input bool               InpUseSlope5120        = true;         // [✔] Filtre de pente MM 5120 / Slope filter on MA 5120
input int                InpSlopeBars           = 1440;         // Pente sur N bougies (1440 = 24h M1) / Slope lookback bars
input bool               InpAllowCounter        = false;        // [ ] Autoriser signaux Contre-Tendance / Allow Counter-trend

input group "=== 3. Stop & Gestion / Stop & Position Management ==="
input ENUM_ME_MODE       InpMode                = ME_MODE_1280; // Mode de gestion / Management Mode
input int                InpMaxPyramid          = 2;            // Positions max en pyramidage / Max pyramid positions
input double             InpPyramidRiskFactor   = 0.5;          // Facteur de risque des ajouts (0.1-1.0) / Pyramid risk factor
input double             InpMinSLPercent        = 0.15;         // Distance SL minimum (% prix) / Min SL Dist (%)
input bool               InpAutoPairs           = true;         // [✔] Paires Trailing/Sécurité automatiques / Auto pairs
input int                InpTrailFast           = 80;           // Trailing manuel Rapide / Manual Trail Fast
input int                InpTrailSlow           = 320;          // Trailing manuel Lent / Manual Trail Slow
input int                InpSecFast             = 320;          // Sécurité manuelle Rapide / Manual Security Fast
input int                InpSecSlow             = 1280;         // Sécurité manuelle Lente / Manual Security Slow
input bool               InpUseTrailing         = true;         // [✔] Trailing stop actif / Active Trailing Stop
input bool               InpUseSecurity         = true;         // [✔] Sortie sécurité active / Active Safety Exit

input group "=== 4. Affichage Graphique / Visuals & Display ==="
input bool               InpArrowsOnChart       = true;         // [✔] Flèches sur graphique principal / Arrows on main chart
input bool               InpShowTrades          = true;         // [✔] Afficher segments SL et sorties / Show trade segments & exits
input bool               InpShowFilteredSignals = true;         // [✔] Afficher signaux filtrés/ignorés (gris) / Show filtered dots
input bool               InpShowHUD             = true;         // [✔] Afficher panneau HUD en sous-fenêtre / Show subwindow HUD
input int                InpHUDLines            = 6;            // Nombre de lignes du panneau (1-6) / HUD lines count
input bool               InpShowLabels          = true;         // [✔] Étiquettes de signaux sur le graphique / Show signal labels
input int                InpLabelFontSize       = 8;            // Taille police étiquettes / Label font size
input bool               InpObjectsOnTop        = true;         // [✔] Forcer objets au premier plan / Force objects on top
input color              InpColorTrendBuy       = clrLime;      // Achat Tendance / Trend Buy color
input color              InpColorTrendSell      = clrCrimson;   // Vente Tendance / Trend Sell color
input color              InpColorCounterBuy     = clrMagenta;   // Achat Contre-Tendance / Counter Buy color
input color              InpColorCounterSell    = clrOrange;    // Vente Contre-Tendance / Counter Sell color
input color              InpColorNeutral        = clrGray;      // Neutre / Neutral color

input group "=== 5. Alertes / Notifications ==="
input bool               InpAlerts              = false;        // [✔] Alertes sonores & pop-up / Sound & popup alerts
input bool               InpPush                = false;        // Notifications push mobiles / Mobile push notifications

enum ENUM_ME_HUD_FORMAT
{
   HUD_AUTO    = 0, // Auto (< 900 px = Court / Compact)
   HUD_FULL    = 1, // Complet / Full
   HUD_COMPACT = 2  // Court / Compact
};

input group "=== 6. Polarité & Verrou (affichage) / Polarity & Lock (display only) ==="
input bool               InpShowPolarityBand    = true;         // [✔] Bande de polarité (affichage seulement) / Polarity band
input bool               InpShowMacroLock       = true;         // [✔] État du verrou macro dans le panneau / Macro lock HUD
input ENUM_ME_HUD_FORMAT InpHUDFormat           = HUD_AUTO;     // Format du panneau (Auto / Complet / Court)
input bool               InpShowLiveR           = true;         // [✔] R en cours à côté du prix (affichage)
input color              InpLiveRColor          = clrYellow;    // Couleur de l'étiquette du R en cours
input int                InpLiveRFontSize       = 11;           // Taille de l'étiquette du R en cours
input int                InpExitFontSize        = 11;           // Taille de l'étiquette de sortie (Sécurité / Trail / Stop)
input bool               InpAlertPolarity       = true;         // [✔] Alerte au changement de polarité (info, aucun signal) / Polarity change alert

//+------------------------------------------------------------------+
//| Indicator Buffers                                                |
//+------------------------------------------------------------------+
double BufBgLow[];
double BufBgHigh[];
double BufBgColor[];

double BufStructLow[];
double BufStructHigh[];
double BufStructColor[];

double BufBuyTrend[];
double BufBuyCounter[];
double BufSellTrend[];
double BufSellCounter[];

double BufPolLow[];
double BufPolHigh[];
double BufPolColor[];

// Display-only Polarity & Macro Lock State
struct ME_DispState
{
   int      polState;
   datetime polSince;
   int      macroTrend;
   bool     macroUnlocked;
   datetime macroUnlockTime;
};

// Indicator Handles
int    h_maFast  = INVALID_HANDLE;
int    h_ma20    = INVALID_HANDLE;
int    h_ma80    = INVALID_HANDLE;
int    h_ma320   = INVALID_HANDLE;
int    h_ma1280  = INVALID_HANDLE;
int    h_ma5120  = INVALID_HANDLE;
int    h_ma20480 = INVALID_HANDLE;
int    h_ma81920 = INVALID_HANDLE;

int    h_tFast   = INVALID_HANDLE;
int    h_tSlow   = INVALID_HANDLE;
int    h_sFast   = INVALID_HANDLE;
int    h_sSlow   = INVALID_HANDLE;

ME_Params    g_params;
ME_State     g_stateClosed;
ME_DispState g_dispClosed;
ME_State     g_stateLastCur;
ME_DispState g_dispLastCur;
datetime     g_lastClosedBarTime = 0;
string       g_prefix            = "";
datetime     g_lastAlertBar      = 0;
datetime     g_lastPolAlertBar   = 0;
bool         g_warnedHistory     = false;
bool         g_origChartFg       = false;
bool         g_chartFgModified   = false;
int          g_lastHudLineCount  = 0;
double       g_lastMaxScale      = 0.0;
int          g_subWin            = -1;
double       g_lastClosePrice    = 0.0;
datetime     g_lastBarTime       = 0;
double       g_lastAvgH          = 0.0;
ulong        g_activePosIds[];
int          g_activePosCount    = 0;

// Statistics
int    g_statTrendTrades   = 0;
int    g_statCounterTrades = 0;
double g_statTrendR        = 0.0;
double g_statCounterR      = 0.0;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   g_prefix = StringFormat("PME_%d_%d_%d_", InpMA80, InpMA320, InpMA1280);

   g_params.use20480      = InpUse20480;
   g_params.useSlope5120  = InpUseSlope5120;
   g_params.slopeBars     = InpSlopeBars;
   g_params.allowCounter  = InpAllowCounter;
   g_params.entryMode     = InpEntryMode;
   g_params.mode          = InpMode;
   g_params.minSLPercent  = InpMinSLPercent;
   g_params.useTrailing   = InpUseTrailing;
   g_params.useSecurity   = InpUseSecurity;
   g_params.autoPairs     = InpAutoPairs;
   g_params.trailFast     = InpTrailFast;
   g_params.trailSlow     = InpTrailSlow;
   g_params.secFast       = InpSecFast;
   g_params.secSlow       = InpSecSlow;
   g_params.maxPyramid    = InpMaxPyramid;
   double rFactor = InpPyramidRiskFactor;
   if(rFactor < 0.1) rFactor = 0.1;
   if(rFactor > 1.0) rFactor = 1.0;
   g_params.pyramidRiskFactor = rFactor;
   g_params.allowedDir = 0;

   // Bind Buffers
   SetIndexBuffer(0, BufBgLow,       INDICATOR_DATA);
   SetIndexBuffer(1, BufBgHigh,      INDICATOR_DATA);
   SetIndexBuffer(2, BufBgColor,     INDICATOR_COLOR_INDEX);

   SetIndexBuffer(3, BufStructLow,   INDICATOR_DATA);
   SetIndexBuffer(4, BufStructHigh,  INDICATOR_DATA);
   SetIndexBuffer(5, BufStructColor, INDICATOR_COLOR_INDEX);

   SetIndexBuffer(6, BufBuyTrend,    INDICATOR_DATA);
   SetIndexBuffer(7, BufBuyCounter,  INDICATOR_DATA);
   SetIndexBuffer(8, BufSellTrend,   INDICATOR_DATA);
   SetIndexBuffer(9, BufSellCounter, INDICATOR_DATA);

   SetIndexBuffer(10, BufPolLow,     INDICATOR_DATA);
   SetIndexBuffer(11, BufPolHigh,    INDICATOR_DATA);
   SetIndexBuffer(12, BufPolColor,   INDICATOR_COLOR_INDEX);

   // Configure Plot 1: Background Trend Ribbon (0.0 to 0.9)
   PlotIndexSetInteger(0, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, InpColorTrendBuy);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, InpColorTrendSell);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 2, InpColorNeutral);
   PlotIndexSetDouble(0,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Configure Plot 2: Structure Alignment Ribbon (1.1 to 2.0)
   PlotIndexSetInteger(1, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 0, InpColorTrendBuy);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 1, InpColorTrendSell);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 2, clrOrange);
   PlotIndexSetDouble(1,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Configure Plot 3: Buy Trend
   PlotIndexSetInteger(2, PLOT_ARROW, 233);
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, InpColorTrendBuy);
   PlotIndexSetDouble(2,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Configure Plot 4: Buy Counter
   PlotIndexSetInteger(3, PLOT_ARROW, 233);
   PlotIndexSetInteger(3, PLOT_LINE_COLOR, InpColorCounterBuy);
   PlotIndexSetDouble(3,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Configure Plot 5: Sell Trend
   PlotIndexSetInteger(4, PLOT_ARROW, 234);
   PlotIndexSetInteger(4, PLOT_LINE_COLOR, InpColorTrendSell);
   PlotIndexSetDouble(4,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Configure Plot 6: Sell Counter
   PlotIndexSetInteger(5, PLOT_ARROW, 234);
   PlotIndexSetInteger(5, PLOT_LINE_COLOR, InpColorCounterSell);
   PlotIndexSetDouble(5,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Configure Plot 7: Polarity Ribbon (2.2 to 3.1)
   PlotIndexSetInteger(6, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(6, PLOT_LINE_COLOR, 0, InpColorTrendBuy);
   PlotIndexSetInteger(6, PLOT_LINE_COLOR, 1, InpColorTrendSell);
   PlotIndexSetInteger(6, PLOT_LINE_COLOR, 2, InpColorNeutral);
   PlotIndexSetInteger(6, PLOT_DRAW_TYPE, InpShowPolarityBand ? DRAW_COLOR_HISTOGRAM2 : DRAW_NONE);
   PlotIndexSetDouble(6,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   IndicatorSetInteger(INDICATOR_LEVELS, 0);
   IndicatorSetString(INDICATOR_SHORTNAME, "Paolo Momentum Explosion");

   // Indicator Handles
   h_maFast  = iMA(_Symbol, _Period, InpMAFast,  0, InpMAMethod, InpPrice);
   h_ma20    = iMA(_Symbol, _Period, InpMA20,    0, InpMAMethod, InpPrice);
   h_ma80    = iMA(_Symbol, _Period, InpMA80,    0, InpMAMethod, InpPrice);
   h_ma320   = iMA(_Symbol, _Period, InpMA320,   0, InpMAMethod, InpPrice);
   h_ma1280  = iMA(_Symbol, _Period, InpMA1280,  0, InpMAMethod, InpPrice);
   h_ma5120  = iMA(_Symbol, _Period, InpMA5120,  0, InpMAMethod, InpPrice);
   h_ma81920 = iMA(_Symbol, _Period, InpMA81920, 0, InpMAMethod, InpPrice);
   if(InpUse20480)
      h_ma20480 = iMA(_Symbol, _Period, InpMA20480, 0, InpMAMethod, InpPrice);

   if(!InpAutoPairs)
   {
      h_tFast = iMA(_Symbol, _Period, InpTrailFast, 0, InpMAMethod, InpPrice);
      h_tSlow = iMA(_Symbol, _Period, InpTrailSlow, 0, InpMAMethod, InpPrice);
      h_sFast = iMA(_Symbol, _Period, InpSecFast,   0, InpMAMethod, InpPrice);
      h_sSlow = iMA(_Symbol, _Period, InpSecSlow,   0, InpMAMethod, InpPrice);
   }

   if(h_maFast == INVALID_HANDLE || h_ma20 == INVALID_HANDLE || h_ma80 == INVALID_HANDLE ||
      h_ma320 == INVALID_HANDLE || h_ma1280 == INVALID_HANDLE || h_ma5120 == INVALID_HANDLE ||
      h_ma81920 == INVALID_HANDLE || (InpUse20480 && h_ma20480 == INVALID_HANDLE))
   {
      Print("[Momentum Explosion] Échec de création des handles MA.");
      return INIT_FAILED;
   }

   if(InpObjectsOnTop)
   {
      g_origChartFg = (bool)ChartGetInteger(0, CHART_FOREGROUND);
      if(g_origChartFg)
      {
         ChartSetInteger(0, CHART_FOREGROUND, false);
         g_chartFgModified = true;
         Print("[Paolo Momentum Explosion] Graphique au premier plan désactivé pour afficher les étiquettes");
      }
   }

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   IndicatorRelease(h_maFast);
   IndicatorRelease(h_ma20);
   IndicatorRelease(h_ma80);
   IndicatorRelease(h_ma320);
   IndicatorRelease(h_ma1280);
   IndicatorRelease(h_ma5120);
   IndicatorRelease(h_ma81920);
   if(h_ma20480 != INVALID_HANDLE) IndicatorRelease(h_ma20480);
   if(h_tFast   != INVALID_HANDLE) IndicatorRelease(h_tFast);
   if(h_tSlow   != INVALID_HANDLE) IndicatorRelease(h_tSlow);
   if(h_sFast   != INVALID_HANDLE) IndicatorRelease(h_sFast);
   if(h_sSlow   != INVALID_HANDLE) IndicatorRelease(h_sSlow);

   if(g_chartFgModified)
      ChartSetInteger(0, CHART_FOREGROUND, g_origChartFg);

   for(int k = 0; k < g_activePosCount; k++)
      ObjectDelete(0, g_prefix + "LIVE_R_" + IntegerToString(g_activePosIds[k]));
   g_activePosCount = 0;

   ObjectsDeleteAll(0, g_prefix);
}

//+------------------------------------------------------------------+
//| Visual Drawing Helpers on Main Chart                             |
//+------------------------------------------------------------------+
color GetSignalColor(int dir, int sigType)
{
   if(dir == 1)
      return (sigType == ME_SIG_TREND ? InpColorTrendBuy : InpColorCounterBuy);
   return (sigType == ME_SIG_TREND ? InpColorTrendSell : InpColorCounterSell);
}

void DrawChartArrow(datetime t, double price, int dir, int sigType)
{
   if(!InpArrowsOnChart) return;
   string name = g_prefix + "ARR_" + IntegerToString((long)t);
   color clr = GetSignalColor(dir, sigType);
   int code = (dir == 1) ? 233 : 234;
   int width = (sigType == ME_SIG_TREND) ? 3 : 1;
   ENUM_ARROW_ANCHOR anchor = (dir == 1) ? ANCHOR_TOP : ANCHOR_BOTTOM;

   ObjectDelete(0, name);
   if(ObjectCreate(0, name, OBJ_ARROW, 0, t, price))
   {
      ObjectSetInteger(0, name, OBJPROP_ARROWCODE, code);
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
}

void DrawChartSignalLabel(datetime t, double candleHigh, double candleLow, double avgH,
                          int dir, int sigType, bool isAdd, double entryP, double slP)
{
   if(!InpShowLabels) return;
   string name = g_prefix + "LBL_" + IntegerToString((long)t);
   color clr = GetSignalColor(dir, sigType);

   string txt = (sigType == ME_SIG_TREND ? "TREND" : "COUNTER");
   if(isAdd) txt += " ADD";
   txt += (dir == 1 ? " BUY" : " SELL");

   double pricePos = (dir == 1) ? (candleLow - 1.5 * avgH) : (candleHigh + 1.5 * avgH);
   ENUM_ANCHOR_POINT anchor = (dir == 1) ? ANCHOR_UPPER : ANCHOR_LOWER;

   string entryModeStr = (g_params.entryMode == ME_ENTRY_5MA) ? "5 MM" : "4 MM";
   string modeStr = (g_params.mode == ME_MODE_1280) ? "1280" : (g_params.mode == ME_MODE_5120 ? "5120" : "Pyramide");
   string tooltip = StringFormat("%s (%s)\nEntrée: %s | SL: %s\nMode entrée: %s | Mode: %s",
                                 txt, (dir == 1 ? "Achat" : "Vente"),
                                 DoubleToString(entryP, _Digits), DoubleToString(slP, _Digits),
                                 entryModeStr, modeStr);

   ObjectDelete(0, name);
   if(ObjectCreate(0, name, OBJ_TEXT, 0, t, pricePos))
   {
      ObjectSetString(0,  name, OBJPROP_TEXT, txt);
      ObjectSetString(0,  name, OBJPROP_FONT, "Segoe UI Bold");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpLabelFontSize);
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0,  name, OBJPROP_TOOLTIP, tooltip);
   }
}

void DrawChartIgnoredDot(datetime t, double candleHigh, double candleLow, double avgH, int dir, int reason)
{
   if(!InpArrowsOnChart || !InpShowFilteredSignals) return;
   string nameDot = g_prefix + "IGN_" + IntegerToString((long)t);
   string nameLbl = g_prefix + "IGN_T_" + IntegerToString((long)t);

   double priceDot = (dir == 1) ? candleLow : candleHigh;
   ENUM_ARROW_ANCHOR anchorDot = (dir == 1) ? ANCHOR_TOP : ANCHOR_BOTTOM;

   ObjectDelete(0, nameDot);
   if(ObjectCreate(0, nameDot, OBJ_ARROW, 0, t, priceDot))
   {
      ObjectSetInteger(0, nameDot, OBJPROP_ARROWCODE, 159);
      ObjectSetInteger(0, nameDot, OBJPROP_COLOR, InpColorNeutral);
      ObjectSetInteger(0, nameDot, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, nameDot, OBJPROP_ANCHOR, anchorDot);
      ObjectSetInteger(0, nameDot, OBJPROP_BACK, false);
      ObjectSetInteger(0, nameDot, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nameDot, OBJPROP_HIDDEN, true);
   }

   if(InpShowLabels)
   {
      string shortR = "filtre";
      string fullR  = "Signal filtré";
      switch(reason)
      {
         case ME_IGN_SLOT_BUSY:   shortR = "slot";   fullR = "Ignoré : slot occupé (position en cours)"; break;
         case ME_IGN_CYCLE_USED:  shortR = "cycle";  fullR = "Ignoré : cycle d'alignement déjà tradé"; break;
         case ME_IGN_MAX_TRADES:  shortR = "max";    fullR = "Ignoré : nombre max de positions atteint"; break;
         case ME_IGN_COUNTER_OFF: shortR = "contre"; fullR = "Ignoré : signaux contre-tendance désactivés"; break;
         case ME_IGN_SLOPE_FAIL:  shortR = "pente";  fullR = "Ignoré : pente MM 5120 non conforme"; break;
         case ME_IGN_INVALID_SL:  shortR = "stop";   fullR = "Ignoré : stop loss invalide (mauvais côté)"; break;
         case ME_IGN_DIRECTION:   shortR = "sens";   fullR = "Ignoré : direction non autorisée"; break;
      }

      double priceLbl = (dir == 1) ? (candleLow - 1.2 * avgH) : (candleHigh + 1.2 * avgH);
      ENUM_ANCHOR_POINT anchorLbl = (dir == 1) ? ANCHOR_UPPER : ANCHOR_LOWER;

      ObjectDelete(0, nameLbl);
      if(ObjectCreate(0, nameLbl, OBJ_TEXT, 0, t, priceLbl))
      {
         ObjectSetString(0,  nameLbl, OBJPROP_TEXT, shortR);
         ObjectSetString(0,  nameLbl, OBJPROP_FONT, "Segoe UI");
         ObjectSetInteger(0, nameLbl, OBJPROP_FONTSIZE, InpLabelFontSize);
         ObjectSetInteger(0, nameLbl, OBJPROP_COLOR, InpColorNeutral);
         ObjectSetInteger(0, nameLbl, OBJPROP_ANCHOR, anchorLbl);
         ObjectSetInteger(0, nameLbl, OBJPROP_BACK, false);
         ObjectSetInteger(0, nameLbl, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, nameLbl, OBJPROP_HIDDEN, true);
         ObjectSetString(0,  nameLbl, OBJPROP_TOOLTIP, fullR);
      }
   }
}

void DrawHLineSegment(string tag, datetime t1, datetime t2, double price, color c, ENUM_LINE_STYLE style, int width, string tooltip="")
{
   if(!InpShowTrades) return;
   string name = g_prefix + tag;
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_STYLE, style);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      if(tooltip != "") ObjectSetString(0, name, OBJPROP_TOOLTIP, tooltip);
   }
   else
   {
      ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
      ObjectSetDouble(0,  name, OBJPROP_PRICE, 0, price);
      ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
      ObjectSetDouble(0,  name, OBJPROP_PRICE, 1, price);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_STYLE, style);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
   }
}

void DrawCustomText(string tag, datetime t, double price, string text, color c, ENUM_ANCHOR_POINT anchor)
{
   if(!InpShowTrades) return;
   string name = g_prefix + tag;
   ObjectDelete(0, name);
   if(ObjectCreate(0, name, OBJ_TEXT, 0, t, price))
   {
      ObjectSetString(0,  name, OBJPROP_TEXT, text);
      ObjectSetString(0,  name, OBJPROP_FONT, "Segoe UI Bold");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpLabelFontSize);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
}

void DrawExitCross(datetime t, double price, double rVal, string exitLabelTxt, double avgH)
{
   if(!InpShowTrades) return;
   string nameCross = g_prefix + "X_" + IntegerToString((long)t);
   string nameLbl   = g_prefix + "X_T_" + IntegerToString((long)t);
   color clr = (rVal >= 0.0) ? InpColorTrendBuy : InpColorTrendSell;

   ObjectDelete(0, nameCross);
   if(ObjectCreate(0, nameCross, OBJ_ARROW, 0, t, price))
   {
      ObjectSetInteger(0, nameCross, OBJPROP_ARROWCODE, 251);
      ObjectSetInteger(0, nameCross, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, nameCross, OBJPROP_WIDTH, 2);
      ObjectSetInteger(0, nameCross, OBJPROP_BACK, false);
      ObjectSetInteger(0, nameCross, OBJPROP_SELECTABLE, false);
      ObjectSetString(0,  nameCross, OBJPROP_TOOLTIP, exitLabelTxt);
      ObjectSetInteger(0, nameCross, OBJPROP_HIDDEN, true);
   }

   if(InpShowLabels)
   {
      double priceLbl = price + 0.8 * avgH;
      ObjectDelete(0, nameLbl);
      if(ObjectCreate(0, nameLbl, OBJ_TEXT, 0, t, priceLbl))
      {
         ObjectSetString(0,  nameLbl, OBJPROP_TEXT, exitLabelTxt);
         ObjectSetString(0,  nameLbl, OBJPROP_FONT, "Arial Black");
         ObjectSetInteger(0, nameLbl, OBJPROP_FONTSIZE, InpExitFontSize);
         ObjectSetInteger(0, nameLbl, OBJPROP_COLOR, clr);
         ObjectSetInteger(0, nameLbl, OBJPROP_ANCHOR, ANCHOR_LEFT);
         ObjectSetInteger(0, nameLbl, OBJPROP_BACK, false);
         ObjectSetInteger(0, nameLbl, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, nameLbl, OBJPROP_HIDDEN, true);
         ObjectSetString(0,  nameLbl, OBJPROP_TOOLTIP, StringFormat("Résultat sortie: %s", exitLabelTxt));
      }
   }
}

//+------------------------------------------------------------------+
//| Update HUD Label in Subwindow (5 lines)                          |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| Ajustement dynamique de l'échelle verticale de la sous-fenêtre   |
//+------------------------------------------------------------------+
void AdjustScale()
{
   if(g_subWin < 1)
      g_subWin = ChartWindowFind();

   if(g_subWin < 1)
      return;

   long P = ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, g_subWin);
   if(P <= 0) return;

   int totalLines = InpHUDLines;
   if(totalLines < 1) totalLines = 1;
   if(totalLines > 6) totalLines = 6;
   int lines = InpShowHUD ? totalLines : 0;

   int H = (lines > 0) ? (18 + lines * (InpLabelFontSize + 6) + 8) : 0;
   long B = P - H;
   if(B < 45) B = 45;

   double topRibbon = InpShowPolarityBand ? 3.1 : 2.0;
   double maxScale = topRibbon * (double)P / (double)B;

   if(g_lastMaxScale <= 0.0 || MathAbs(maxScale - g_lastMaxScale) / g_lastMaxScale > 0.01)
   {
      IndicatorSetDouble(INDICATOR_MAXIMUM, maxScale);
      IndicatorSetDouble(INDICATOR_MINIMUM, 0.0);
      g_lastMaxScale = maxScale;
   }
}

void ClearHUD(int fromIndex = 0)
{
   for(int k = fromIndex; k < g_lastHudLineCount; k++)
   {
      ObjectDelete(0, g_prefix + "HUD_" + IntegerToString(k));
      ObjectDelete(0, g_prefix + "HUD_" + IntegerToString(k) + "_b");
   }
   if(fromIndex == 0)
      g_lastHudLineCount = 0;
}

string PolSinceText(datetime t)
{
   if(t <= 0) return "";

   datetime now = TimeCurrent();
   MqlDateTime dt_t, dt_now;
   TimeToStruct(t, dt_t);
   TimeToStruct(now, dt_now);

   string baseStr = "";
   if(dt_t.year == dt_now.year && dt_t.mon == dt_now.mon && dt_t.day == dt_now.day)
   {
      baseStr = StringFormat("%02d:%02d", dt_t.hour, dt_t.min);
   }
   else
   {
      string days[7] = {"dim.", "lun.", "mar.", "mer.", "jeu.", "ven.", "sam."};
      int dow = dt_t.day_of_week;
      if(dow < 0 || dow > 6) dow = 0;
      baseStr = StringFormat("%s %02d/%02d %02d:%02d", days[dow], dt_t.day, dt_t.mon, dt_t.hour, dt_t.min);
   }

   long diff = (long)(now - t);
   if(diff < 0) diff = 0;

   string elapsed = "";
   if(diff >= 86400)
   {
      long d = diff / 86400;
      long h = (diff % 86400) / 3600;
      elapsed = StringFormat(" (%dj %dh)", (int)d, (int)h);
   }
   else
   {
      long h = diff / 3600;
      long m = (diff % 3600) / 60;
      elapsed = StringFormat(" (%dh %dmin)", (int)h, (int)m);
   }

   return baseStr + elapsed;
}

void UpdateHUD(const ME_State &st, const ME_DispState &disp)
{
   AdjustScale();

   if(!InpShowHUD)
   {
      ClearHUD(0);
      return;
   }

   int subwin = (g_subWin >= 1) ? g_subWin : ChartWindowFind();
   if(subwin < 1) return;
   g_subWin = subwin;

   // Détection du mode compact selon largeur d'écran principal (subwindow 0)
   long chartWidth = ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
   bool isCompact = (InpHUDFormat == HUD_COMPACT) || (InpHUDFormat == HUD_AUTO && chartWidth < 900);

   int tF = 0, tS = 0, sF = 0, sS = 0;
   if(g_params.autoPairs)
   {
      if(g_params.mode == ME_MODE_1280) { tF = 80;  tS = 320;  sF = 320;  sS = 1280; }
      else                              { tF = 320; tS = 1280; sF = 1280; sS = 5120; }
   }
   else
   {
      tF = InpTrailFast; tS = InpTrailSlow; sF = InpSecFast; sS = InpSecSlow;
   }

   color line2Color = clrWhite;
   color line4Color = clrWhite;
   string lines[6];
   color  lineColors[6];
   for(int k = 0; k < 6; k++) lineColors[k] = clrWhite;

   // Calculs du R en cours et du R stop pour chaque position ouverte
   double totalLiveR = 0.0;
   string posDetailsFull = "";
   string posDetailsCompact = "";

   if(st.posCount > 0)
   {
      for(int p = 0; p < st.posCount; p++)
      {
         double initRisk = st.positions[p].initialRisk;
         double liveR = 0.0;
         double stopR = 0.0;
         if(initRisk > 0.0 && g_lastClosePrice > 0.0)
         {
            liveR = (g_lastClosePrice - st.positions[p].entryPrice) * (double)st.positions[p].dir / initRisk;
            stopR = (st.positions[p].slPrice - st.positions[p].entryPrice) * (double)st.positions[p].dir / initRisk;
         }
         totalLiveR += liveR;

         string sType = (st.positions[p].sigType == ME_SIG_TREND) ? "TREND" : "COUNTER";
         if(st.positions[p].isAdd)
            sType += " ADD";

         string entryFull = StringFormat("%s %+.1fR (stop %+.1fR)", sType, liveR, stopR);
         if(p == 0)
            posDetailsFull = entryFull;
         else
            posDetailsFull += " · " + entryFull;

         string entryComp = StringFormat("%+.1fR", liveR);
         if(p == 0)
            posDetailsCompact = (st.posCount == 1) ? StringFormat("%+.1fR (stop %+.1fR)", liveR, stopR) : entryComp;
         else
            posDetailsCompact += " / " + entryComp;
      }

      if(totalLiveR > 0.001)
         line4Color = clrLimeGreen;
      else if(totalLiveR < -0.001)
         line4Color = clrCrimson;
      else
         line4Color = clrWhite;
   }

   if(isCompact)
   {
      // 1. ME | 1280 | 5MM
      string cMode = (g_params.mode == ME_MODE_1280) ? "1280" : (g_params.mode == ME_MODE_5120 ? "5120" : "PYR");
      string cEntry = (g_params.entryMode == ME_ENTRY_5MA) ? "5MM" : "4MM";
      lines[0] = StringFormat("ME | %s | %s", cMode, cEntry);

      // 2. Fond BAISS. | Struct HAUSS. #19
      string cBg = (st.bgTrend == 1) ? "HAUSS." : (st.bgTrend == -1 ? "BAISS." : "NEUTRE");
      string cStruct = (st.structAlign == 1) ? "HAUSS." : (st.structAlign == -1 ? "BAISS." : "AUCUN");
      lines[1] = StringFormat("Fond %s | Struct %s #%d", cBg, cStruct, (int)st.cycleId);

      // 3. Pol ACH 23:16 | Macro DÉVERR. (V)
      string cPol = (disp.polState == 1) ? "ACH" : (disp.polState == -1 ? "VEND" : "—");
      string cPolSince = (disp.polSince > 0) ? " " + PolSinceText(disp.polSince) : "";
      string cMacro = "—";
      if(InpShowMacroLock && disp.macroTrend != 0)
      {
         string sideShort = (disp.macroTrend == 1) ? "A" : "V";
         if(disp.macroUnlocked)
         {
            cMacro     = StringFormat("DÉVERR. (%s)", sideShort);
            line2Color = clrLimeGreen;
         }
         else
         {
            cMacro     = StringFormat("VERR. (%s)", sideShort);
            line2Color = clrCrimson;
         }
      }
      lines[2] = StringFormat("Pol %s%s | Macro %s", cPol, cPolSince, cMacro);
      lineColors[2] = line2Color;

      // 4. EN POSITION (1) | Tr 80/320 | Séc 320/1280
      string cState = "";
      if(st.posCount > 0)
         cState = StringFormat("EN POSITION (%d)", st.posCount);
      else if(st.levelSet)
         cState = StringFormat("FIGÉ @ %s", DoubleToString(st.level, _Digits));
      else if(st.sigAlign != 0)
         cState = "ATTENTE PULLBACK";
      else
         cState = "ATTENTE ALIGN.";
      lines[3] = StringFormat("%s | Tr %d/%d | Séc %d/%d", cState, tF, tS, sF, sS);

      // 5. Pos 1 : +12.4R (stop +3.1R) | Contre ON
      if(st.posCount > 0)
         lines[4] = StringFormat("Pos %d : %s | Contre %s", st.posCount, posDetailsCompact, InpAllowCounter ? "ON" : "OFF");
      else
         lines[4] = StringFormat("Pos 0 | Contre %s", InpAllowCounter ? "ON" : "OFF");
      lineColors[4] = line4Color;

      // 6. TREND 3 : +1.7R | COUNTER 3 : -1.2R
      lines[5] = StringFormat("TREND %d : %+.1fR | COUNTER %d : %+.1fR",
                              g_statTrendTrades, g_statTrendR, g_statCounterTrades, g_statCounterR);
   }
   else
   {
      string bgStr     = (st.bgTrend == 1) ? "HAUSSIER" : (st.bgTrend == -1 ? "BAISSIER" : "NEUTRE");
      string structStr = (st.structAlign == 1) ? "HAUSSIER" : (st.structAlign == -1 ? "BAISSIER" : "AUCUN");
      string entryLabel = (g_params.entryMode == ME_ENTRY_5MA) ? "5-MM (5/20)" : "4-MM (20/80)";
      string modeStr   = (g_params.mode == ME_MODE_1280) ? "MODE_1280" : (g_params.mode == ME_MODE_5120 ? "MODE_5120" : "MODE_PYRAMID");

      string stateStr = "";
      if(st.posCount > 0)
         stateStr = StringFormat("EN POSITION (%d)", st.posCount);
      else if(st.levelSet)
         stateStr = StringFormat("NIVEAU FIGÉ @ %s", DoubleToString(st.level, _Digits));
      else if(st.sigAlign != 0)
         stateStr = StringFormat("ATTENTE PULLBACK (%s)", entryLabel);
      else
         stateStr = StringFormat("ATTENTE ALIGNEMENT (%s)", entryLabel);

      string polStr = (disp.polState == 1) ? "ACHETEUSE" : (disp.polState == -1 ? "VENDEUSE" : "—");
      string polSinceStr = (disp.polSince > 0) ? " depuis " + PolSinceText(disp.polSince) : "";

      string macroLockStr = "—";
      if(InpShowMacroLock)
      {
         string tSide = (disp.macroTrend == 1) ? "Acheteur" : (disp.macroTrend == -1 ? "Vendeur" : "Neutre");
         if(disp.macroTrend != 0)
         {
            if(disp.macroUnlocked)
            {
               macroLockStr = StringFormat("DÉVERROUILLÉ (%s)", tSide);
               line2Color   = clrLimeGreen;
            }
            else
            {
               macroLockStr = StringFormat("VERROUILLÉ (%s)", tSide);
               line2Color   = clrCrimson;
            }
         }
      }

      lines[0] = StringFormat("Paolo Momentum Explosion | %s | %s", modeStr, entryLabel);
      lines[1] = StringFormat("Fond : %s | Structure : %s (cycle #%d)", bgStr, structStr, (int)st.cycleId);
      lines[2] = StringFormat("Polarité : %s%s | Macro : %s", polStr, polSinceStr, macroLockStr);
      lineColors[2] = line2Color;
      lines[3] = StringFormat("Signal : %s | Trailing %d/%d | Sécurité %d/%d", stateStr, tF, tS, sF, sS);

      // 5. Positions : 1 | TREND +12.4R (stop +3.1R) | Contre-tendance : ON
      if(st.posCount > 0)
         lines[4] = StringFormat("Positions : %d | %s | Contre-tendance : %s", st.posCount, posDetailsFull, InpAllowCounter ? "ON" : "OFF");
      else
         lines[4] = StringFormat("Positions : 0 | Contre-tendance : %s", InpAllowCounter ? "ON" : "OFF");
      lineColors[4] = line4Color;

      lines[5] = StringFormat("Historique : TREND %d trades, %+.1f R | COUNTER %d trades, %+.1f R",
                              g_statTrendTrades, g_statTrendR, g_statCounterTrades, g_statCounterR);
   }

   int totalLines = InpHUDLines;
   if(totalLines < 1) totalLines = 1;
   if(totalLines > 6) totalLines = 6;

   for(int n = 0; n < totalLines; n++)
   {
      string name  = g_prefix + "HUD_" + IntegerToString(n);
      string nameB = name + "_b";
      int yDist = 18 + n * (InpLabelFontSize + 6);

      string partA = lines[n];
      string partB = "";
      bool hasPartB = false;

      if(StringLen(lines[n]) > 60)
      {
         string sub60 = StringSubstr(lines[n], 0, 60);
         int lastDelim = -1;
         int findPos = 0;
         while((findPos = StringFind(sub60, " | ", findPos)) != -1)
         {
            lastDelim = findPos;
            findPos += 3;
         }

         if(lastDelim != -1)
         {
            partA = StringSubstr(lines[n], 0, lastDelim);
            partB = "| " + StringSubstr(lines[n], lastDelim + 3);
         }
         else
         {
            partA = StringSubstr(lines[n], 0, 60);
            partB = "| " + StringSubstr(lines[n], 60);
         }

         if(StringLen(partB) > 63)
            partB = StringSubstr(partB, 0, 63);

         hasPartB = true;
      }
      else
      {
         ObjectDelete(0, nameB);
      }

      if(ObjectFind(0, name) < 0)
      {
         ObjectCreate(0, name, OBJ_LABEL, subwin, 0, 0);
         ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 8);
         ObjectSetInteger(0, name, OBJPROP_YDISTANCE, yDist);
         ObjectSetString(0,  name, OBJPROP_FONT, "Consolas");
         ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpLabelFontSize);
         ObjectSetInteger(0, name, OBJPROP_COLOR, lineColors[n]);
         ObjectSetInteger(0, name, OBJPROP_BACK, false);
         ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      }
      else
      {
         ObjectSetInteger(0, name, OBJPROP_YDISTANCE, yDist);
         ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpLabelFontSize);
         ObjectSetInteger(0, name, OBJPROP_COLOR, lineColors[n]);
         ObjectSetInteger(0, name, OBJPROP_BACK, false);
      }
      ObjectSetString(0, name, OBJPROP_TEXT, partA);

      if(hasPartB)
      {
         uint w = 0, h = 0;
         TextSetFont("Consolas", -InpLabelFontSize * 10);
         TextGetSize(partA, w, h);
         int xDistB = 8 + (int)w + 6;

         if(ObjectFind(0, nameB) < 0)
         {
            ObjectCreate(0, nameB, OBJ_LABEL, subwin, 0, 0);
            ObjectSetInteger(0, nameB, OBJPROP_CORNER, CORNER_LEFT_UPPER);
            ObjectSetInteger(0, nameB, OBJPROP_XDISTANCE, xDistB);
            ObjectSetInteger(0, nameB, OBJPROP_YDISTANCE, yDist);
            ObjectSetString(0,  nameB, OBJPROP_FONT, "Consolas");
            ObjectSetInteger(0, nameB, OBJPROP_FONTSIZE, InpLabelFontSize);
            ObjectSetInteger(0, nameB, OBJPROP_COLOR, lineColors[n]);
            ObjectSetInteger(0, nameB, OBJPROP_BACK, false);
            ObjectSetInteger(0, nameB, OBJPROP_SELECTABLE, false);
            ObjectSetInteger(0, nameB, OBJPROP_HIDDEN, true);
         }
         else
         {
            ObjectSetInteger(0, nameB, OBJPROP_XDISTANCE, xDistB);
            ObjectSetInteger(0, nameB, OBJPROP_YDISTANCE, yDist);
            ObjectSetInteger(0, nameB, OBJPROP_FONTSIZE, InpLabelFontSize);
            ObjectSetInteger(0, nameB, OBJPROP_COLOR, lineColors[n]);
            ObjectSetInteger(0, nameB, OBJPROP_BACK, false);
         }
         ObjectSetString(0, nameB, OBJPROP_TEXT, partB);
      }
   }

   if(g_lastHudLineCount > totalLines)
      ClearHUD(totalLines);
   g_lastHudLineCount = totalLines;
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   int reqBars = MathMax(InpMA81920, InpMA5120 + InpSlopeBars) + 20;
   if(rates_total < reqBars)
   {
      if(!g_warnedHistory)
      {
         PrintFormat("[Paolo Momentum Explosion] Historique insuffisant (%d barres disponibles, %d requises).", rates_total, reqBars);
         g_warnedHistory = true;
      }
      return 0;
   }

   if(BarsCalculated(h_maFast) < rates_total || BarsCalculated(h_ma20) < rates_total ||
      BarsCalculated(h_ma80) < rates_total || BarsCalculated(h_ma320) < rates_total ||
      BarsCalculated(h_ma1280) < rates_total || BarsCalculated(h_ma5120) < rates_total ||
      BarsCalculated(h_ma81920) < rates_total ||
      (InpUse20480 && BarsCalculated(h_ma20480) < rates_total))
      return 0;

   if(!InpAutoPairs)
   {
      if(BarsCalculated(h_tFast) < rates_total || BarsCalculated(h_tSlow) < rates_total ||
         BarsCalculated(h_sFast) < rates_total || BarsCalculated(h_sSlow) < rates_total)
         return 0;
   }

   int start = (prev_calculated == 0) ? 0 : prev_calculated - 1;
   int toCopy = rates_total - start;

   double maF[], ma20[], ma80[], ma320[], ma81920[], ma20480[];
   ArraySetAsSeries(maF, false);
   ArraySetAsSeries(ma20, false);
   ArraySetAsSeries(ma80, false);
   ArraySetAsSeries(ma320, false);
   ArraySetAsSeries(ma81920, false);
   ArraySetAsSeries(ma20480, false);

   if(CopyBuffer(h_maFast,  0, 0, toCopy, maF)     != toCopy) return 0;
   if(CopyBuffer(h_ma20,    0, 0, toCopy, ma20)    != toCopy) return 0;
   if(CopyBuffer(h_ma80,    0, 0, toCopy, ma80)    != toCopy) return 0;
   if(CopyBuffer(h_ma320,   0, 0, toCopy, ma320)   != toCopy) return 0;
   if(CopyBuffer(h_ma81920, 0, 0, toCopy, ma81920) != toCopy) return 0;
   if(InpUse20480 && CopyBuffer(h_ma20480, 0, 0, toCopy, ma20480) != toCopy) return 0;

   // Batch copy MM1280 and MM5120 within available history bounds
   int start1280 = MathMax(0, start - 1);
   int start5120 = MathMax(0, start - InpSlopeBars - 1);
   int cnt1280   = rates_total - start1280;
   int cnt5120   = rates_total - start5120;

   double ma1280[], ma5120[];
   ArraySetAsSeries(ma1280, false);
   ArraySetAsSeries(ma5120, false);

   if(CopyBuffer(h_ma1280, 0, 0, cnt1280, ma1280) != cnt1280) return 0;
   if(CopyBuffer(h_ma5120, 0, 0, cnt5120, ma5120) != cnt5120) return 0;

   double tF[], tS[], sF[], sS[];
   ArraySetAsSeries(tF, false); ArraySetAsSeries(tS, false);
   ArraySetAsSeries(sF, false); ArraySetAsSeries(sS, false);
   if(!InpAutoPairs)
   {
      if(CopyBuffer(h_tFast, 0, 0, toCopy, tF) != toCopy) return 0;
      if(CopyBuffer(h_tSlow, 0, 0, toCopy, tS) != toCopy) return 0;
      if(CopyBuffer(h_sFast, 0, 0, toCopy, sF) != toCopy) return 0;
      if(CopyBuffer(h_sSlow, 0, 0, toCopy, sS) != toCopy) return 0;
   }

   if(prev_calculated == 0)
   {
      ObjectsDeleteAll(0, g_prefix);
      g_statTrendTrades   = 0;
      g_statCounterTrades = 0;
      g_statTrendR        = 0.0;
      g_statCounterR      = 0.0;
      ZeroMemory(g_stateClosed);
      ZeroMemory(g_dispClosed);
      g_lastClosedBarTime = 0;
   }

   // Process closed bars up to rates_total - 2
   int lastClosedIdx = rates_total - 2;
   for(int i = start; i <= lastClosedIdx; i++)
   {
      int bufIdx = i - start;

      BufBgLow[i]        = 0.0;
      BufBgHigh[i]       = 0.9;
      BufStructLow[i]    = 1.1;
      BufStructHigh[i]   = 2.0;
      BufBuyTrend[i]     = EMPTY_VALUE;
      BufBuyCounter[i]   = EMPTY_VALUE;
      BufSellTrend[i]    = EMPTY_VALUE;
      BufSellCounter[i]  = EMPTY_VALUE;

      if(i < InpMA81920)
      {
         BufBgColor[i]     = 2;
         BufStructColor[i] = 2;
         BufPolLow[i]      = EMPTY_VALUE;
         BufPolHigh[i]     = EMPTY_VALUE;
         BufPolColor[i]    = 2;
         continue;
      }

      ME_Bar b;
      b.time    = time[i];
      b.open    = open[i];
      b.high    = high[i];
      b.low     = low[i];
      b.close   = close[i];
      b.maFast  = maF[bufIdx];
      b.ma20    = ma20[bufIdx];
      b.ma80    = ma80[bufIdx];
      b.ma320   = ma320[bufIdx];
      b.ma1280  = ma1280[i - start1280];
      b.ma5120  = ma5120[i - start5120];
      b.ma81920 = ma81920[bufIdx];
      b.ma20480 = InpUse20480 ? ma20480[bufIdx] : 0.0;

      b.ma1280_prev = (i - 1 >= start1280) ? ma1280[i - 1 - start1280] : b.ma1280;
      b.ma5120_prev = (i - 1 >= start5120) ? ma5120[i - 1 - start5120] : b.ma5120;

      b.hasSlopeRef     = (i - InpSlopeBars >= start5120);
      b.ma5120_slopeRef = b.hasSlopeRef ? ma5120[i - InpSlopeBars - start5120] : 0.0;

      if(!InpAutoPairs)
      {
         b.maTrailFast = tF[bufIdx];
         b.maTrailSlow = tS[bufIdx];
         b.maSecFast   = sF[bufIdx];
         b.maSecSlow   = sS[bufIdx];
      }

      // Advance display-only Polarity and Macro Lock state
      int prevPolState = g_dispClosed.polState;
      double polTop = MathMax(b.ma320, MathMax(b.ma1280, b.ma5120));
      double polBot = MathMin(b.ma320, MathMin(b.ma1280, b.ma5120));

      if(b.ma20 > polTop)
      {
         if(g_dispClosed.polState != 1)
         {
            g_dispClosed.polState = 1;
            g_dispClosed.polSince = b.time;
         }
      }
      else if(b.ma20 < polBot)
      {
         if(g_dispClosed.polState != -1)
         {
            g_dispClosed.polState = -1;
            g_dispClosed.polSince = b.time;
         }
      }

      if(InpAlertPolarity && (InpAlerts || InpPush) && prev_calculated > 0
         && prevPolState != 0 && g_dispClosed.polState != prevPolState
         && b.time > g_lastPolAlertBar
         && b.time >= TimeCurrent() - 3 * PeriodSeconds())
      {
         string polMsg = StringFormat("[Paolo Momentum Explosion] %s %s : polarité %s (MM20 %s des 320/1280/5120) @ %s – info, aucun signal",
                                      _Symbol, EnumToString((ENUM_TIMEFRAMES)Period()),
                                      (g_dispClosed.polState == 1 ? "ACHETEUSE" : "VENDEUSE"),
                                      (g_dispClosed.polState == 1 ? "au-dessus" : "en dessous"),
                                      DoubleToString(b.close, _Digits));
         if(InpAlerts) Alert(polMsg);
         if(InpPush)   SendNotification(polMsg);
         g_lastPolAlertBar = b.time;
      }

      int curMacro = (b.ma5120 > b.ma81920) ? 1 : ((b.ma5120 < b.ma81920) ? -1 : 0);
      if(curMacro != 0 && curMacro != g_dispClosed.macroTrend)
      {
         g_dispClosed.macroTrend     = curMacro;
         g_dispClosed.macroUnlocked  = false;
         g_dispClosed.macroUnlockTime = 0;
      }
      if(g_dispClosed.macroTrend != 0 && !g_dispClosed.macroUnlocked)
      {
         if(g_dispClosed.macroTrend == 1 && b.ma1280 > b.ma5120 && b.ma1280_prev <= b.ma5120_prev)
         {
            g_dispClosed.macroUnlocked   = true;
            g_dispClosed.macroUnlockTime = b.time;
         }
         else if(g_dispClosed.macroTrend == -1 && b.ma1280 < b.ma5120 && b.ma1280_prev >= b.ma5120_prev)
         {
            g_dispClosed.macroUnlocked   = true;
            g_dispClosed.macroUnlockTime = b.time;
         }
      }

      if(InpShowPolarityBand)
      {
         BufPolLow[i]   = 2.2;
         BufPolHigh[i]  = 3.1;
         BufPolColor[i] = (g_dispClosed.polState == 1) ? 0 : ((g_dispClosed.polState == -1) ? 1 : 2);
      }
      else
      {
         BufPolLow[i]   = EMPTY_VALUE;
         BufPolHigh[i]  = EMPTY_VALUE;
         BufPolColor[i] = 2;
      }

      ME_State stBeforeStep = g_stateClosed;
      ME_Events ev;
      ME_Step(g_params, b, g_stateClosed, ev);

      // Average candle height over last 20 bars
      double avgH = 0.0;
      int countH = 0;
      for(int hIdx = MathMax(0, i - 19); hIdx <= i; hIdx++)
      {
         avgH += (high[hIdx] - low[hIdx]);
         countH++;
      }
      if(countH > 0) avgH /= countH;
      if(avgH <= 0.0) avgH = _Point * 20;

      // Ribbon Colors
      if(g_stateClosed.bgTrend == 1)       BufBgColor[i] = 0;
      else if(g_stateClosed.bgTrend == -1) BufBgColor[i] = 1;
      else                                 BufBgColor[i] = 2;

      if(g_stateClosed.structAlign == 1)       BufStructColor[i] = 0;
      else if(g_stateClosed.structAlign == -1) BufStructColor[i] = 1;
      else                                     BufStructColor[i] = 2;

      if(ev.entry)
      {
         if(ev.entryDir == 1)
         {
            if(ev.entryType == ME_SIG_TREND)
               BufBuyTrend[i] = 1.0;
            else
               BufBuyCounter[i] = 1.0;
         }
         else
         {
            if(ev.entryType == ME_SIG_TREND)
               BufSellTrend[i] = 1.0;
            else
               BufSellCounter[i] = 1.0;
         }

         DrawChartArrow(b.time, ev.entryPrice, ev.entryDir, ev.entryType);
         DrawChartSignalLabel(b.time, b.high, b.low, avgH, ev.entryDir, ev.entryType, ev.isAdd, ev.entryPrice, ev.entrySL);

         color cEntry = GetSignalColor(ev.entryDir, ev.entryType);
         string slTag = StringFormat("SL_%I64d_0", ev.posId);
         DrawHLineSegment(slTag, b.time, b.time, ev.entrySL, cEntry, STYLE_SOLID, 2, "Stop Loss Initial");

         string slTxt = StringFormat("%s%s SL %s",
                                     (ev.entryType == ME_SIG_TREND ? "TREND" : "COUNTER"),
                                     (ev.isAdd ? " ADD" : ""),
                                     DoubleToString(ev.entrySL, _Digits));
         ENUM_ANCHOR_POINT slAnch = (ev.entryDir == 1 ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
         DrawCustomText(StringFormat("SL_T_%I64d_0", ev.posId), b.time, ev.entrySL, slTxt, cEntry, slAnch);

         if(ev.entryType == ME_SIG_TREND)
            g_statTrendTrades++;
         else
            g_statCounterTrades++;

         if((InpAlerts || InpPush) && prev_calculated > 0 && b.time > g_lastAlertBar)
         {
            string typeStr = (ev.entryType == ME_SIG_TREND) ? "TREND" : "COUNTER";
            string msg = StringFormat("[Paolo Momentum Explosion] Signal %s %s @ %.5f, SL: %.5f",
                                      typeStr, (ev.entryDir == 1 ? "ACHAT" : "VENTE"),
                                      ev.entryPrice, ev.entrySL);
            if(InpAlerts) Alert(msg);
            if(InpPush)   SendNotification(msg);
            g_lastAlertBar = b.time;
         }
      }
      else if(ev.ignored)
      {
         DrawChartIgnoredDot(b.time, b.high, b.low, avgH, ev.ignoredDir, ev.ignoredReason);
      }

      // 1 bis: Trailing SL staircase moves
      for(int m = 0; m < ev.slMovedCount; m++)
      {
         int posIdx = -1;
         for(int p = 0; p < g_stateClosed.posCount; p++)
         {
            if(g_stateClosed.positions[p].id == ev.slMovedPosId[m])
            {
               posIdx = p;
               break;
            }
         }

         int dir = (posIdx >= 0) ? g_stateClosed.positions[posIdx].dir : 1;
         int sType = (posIdx >= 0) ? g_stateClosed.positions[posIdx].sigType : ME_SIG_TREND;
         color cMove = GetSignalColor(dir, sType);

         // Terminate previous segment at current bar time
         int prevMoves = 0;
         double prevSL = ev.slMovedNewSL[m];
         datetime prevStart = b.time;
         for(int p = 0; p < stBeforeStep.posCount; p++)
         {
            if(stBeforeStep.positions[p].id == ev.slMovedPosId[m])
            {
               prevMoves = stBeforeStep.positions[p].slMoves;
               prevSL    = stBeforeStep.positions[p].slPrice;
               prevStart = (prevMoves > 0) ? stBeforeStep.positions[p].slTime : stBeforeStep.positions[p].entryTime;
               break;
            }
         }

         ENUM_LINE_STYLE prevStyle = (prevMoves > 0) ? STYLE_DOT : STYLE_SOLID;
         string prevSlTag = StringFormat("SL_%I64d_%d", ev.slMovedPosId[m], prevMoves);
         DrawHLineSegment(prevSlTag, prevStart, b.time, prevSL, cMove, prevStyle, 2, "Stop Loss");

         // Start new segment at current bar time
         string slTag = StringFormat("SL_%I64d_%d", ev.slMovedPosId[m], ev.slMovedMoves[m]);
         DrawHLineSegment(slTag, b.time, b.time, ev.slMovedNewSL[m], cMove, STYLE_DOT, 2, "Trailing SL");

         string trailTxt = StringFormat("TRAIL %d %s", ev.slMovedMoves[m], DoubleToString(ev.slMovedNewSL[m], _Digits));
         ENUM_ANCHOR_POINT trailAnch = (dir == 1 ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
         DrawCustomText(StringFormat("SL_T_%I64d_%d", ev.slMovedPosId[m], ev.slMovedMoves[m]), b.time, ev.slMovedNewSL[m], trailTxt, cMove, trailAnch);
      }

      // 1 bis: Exits with stop segment truncation and descriptive outcome labels
      for(int x = 0; x < ev.exitCount; x++)
      {
         int prevMoves = 0;
         double prevSL = ev.exitPrice[x];
         datetime prevStart = ev.exitEntryTime[x];
         for(int p = 0; p < stBeforeStep.posCount; p++)
         {
            if(stBeforeStep.positions[p].id == ev.exitPosId[x])
            {
               prevMoves = stBeforeStep.positions[p].slMoves;
               prevSL    = stBeforeStep.positions[p].slPrice;
               prevStart = (prevMoves > 0) ? stBeforeStep.positions[p].slTime : stBeforeStep.positions[p].entryTime;
               break;
            }
         }

         // Stop the trailing segment at exit time
         color cExitSeg = GetSignalColor(ev.exitDir[x], ev.exitType[x]);
         ENUM_LINE_STYLE exStyle = (prevMoves > 0) ? STYLE_DOT : STYLE_SOLID;
         string slTag = StringFormat("SL_%I64d_%d", ev.exitPosId[x], prevMoves);
         DrawHLineSegment(slTag, prevStart, b.time, prevSL, cExitSeg, exStyle, 2, "Stop Loss");

         string exitDesc = "";
         string signR = (ev.exitR[x] > 0.0) ? "+" : "";
         if(ev.exitReason[x] == 1)
         {
            if(prevMoves > 0)
               exitDesc = StringFormat("Trail %s%.1fR", signR, ev.exitR[x]);
            else
               exitDesc = StringFormat("Stop %s%.1fR", signR, ev.exitR[x]);
         }
         else // reason 2: sécurité
         {
            exitDesc = StringFormat("Sécurité %s%.1fR", signR, ev.exitR[x]);
         }

         DrawExitCross(b.time, ev.exitPrice[x], ev.exitR[x], exitDesc, avgH);

         if(ev.exitType[x] == ME_SIG_TREND)
            g_statTrendR += ev.exitR[x];
         else
            g_statCounterR += ev.exitR[x];
      }
   }

   // 1 bis: Extend open active positions' SL segments to the current open bar without creating new objects
   if(InpShowTrades && rates_total > 1)
   {
      datetime curBarTime = time[rates_total - 1];
      for(int p = 0; p < g_stateClosed.posCount; p++)
      {
         if(!g_stateClosed.positions[p].active) continue;
         string segTag = StringFormat("SL_%I64d_%d", g_stateClosed.positions[p].id, g_stateClosed.positions[p].slMoves);
         datetime segStart = (g_stateClosed.positions[p].slMoves > 0) ? g_stateClosed.positions[p].slTime : g_stateClosed.positions[p].entryTime;
         color cPos = GetSignalColor(g_stateClosed.positions[p].dir, g_stateClosed.positions[p].sigType);
         ENUM_LINE_STYLE stStyle = (g_stateClosed.positions[p].slMoves > 0) ? STYLE_DOT : STYLE_SOLID;
         DrawHLineSegment(segTag, segStart, curBarTime, g_stateClosed.positions[p].slPrice, cPos, stStyle, 2, "Stop Loss");
      }
   }

   // Process current open bar (rates_total - 1) on a temporary copy of g_stateClosed
   int curIdx = rates_total - 1;
   int curBufIdx = curIdx - start;
   g_lastClosePrice = close[curIdx];
   g_lastBarTime    = time[curIdx];

   BufBgLow[curIdx]        = 0.0;
   BufBgHigh[curIdx]       = 0.9;
   BufStructLow[curIdx]    = 1.1;
   BufStructHigh[curIdx]   = 2.0;
   BufBuyTrend[curIdx]     = EMPTY_VALUE;
   BufBuyCounter[curIdx]   = EMPTY_VALUE;
   BufSellTrend[curIdx]    = EMPTY_VALUE;
   BufSellCounter[curIdx]  = EMPTY_VALUE;

   ME_State     stCur   = g_stateClosed;
   ME_DispState dispCur = g_dispClosed;

   if(curIdx >= InpMA81920)
   {
      ME_Bar bCur;
      bCur.time    = time[curIdx];
      bCur.open    = open[curIdx];
      bCur.high    = high[curIdx];
      bCur.low     = low[curIdx];
      bCur.close   = close[curIdx];
      bCur.maFast  = maF[curBufIdx];
      bCur.ma20    = ma20[curBufIdx];
      bCur.ma80    = ma80[curBufIdx];
      bCur.ma320   = ma320[curBufIdx];
      bCur.ma1280  = ma1280[curIdx - start1280];
      bCur.ma5120  = ma5120[curIdx - start5120];
      bCur.ma81920 = ma81920[curBufIdx];
      bCur.ma20480 = InpUse20480 ? ma20480[curBufIdx] : 0.0;

      bCur.ma1280_prev = (curIdx - 1 >= start1280) ? ma1280[curIdx - 1 - start1280] : bCur.ma1280;
      bCur.ma5120_prev = (curIdx - 1 >= start5120) ? ma5120[curIdx - 1 - start5120] : bCur.ma5120;

      bCur.hasSlopeRef     = (curIdx - InpSlopeBars >= start5120);
      bCur.ma5120_slopeRef = bCur.hasSlopeRef ? ma5120[curIdx - InpSlopeBars - start5120] : 0.0;

      // Update temporary display state on open candle
      double polTopCur = MathMax(bCur.ma320, MathMax(bCur.ma1280, bCur.ma5120));
      double polBotCur = MathMin(bCur.ma320, MathMin(bCur.ma1280, bCur.ma5120));
      if(bCur.ma20 > polTopCur)
      {
         if(dispCur.polState != 1) { dispCur.polState = 1; dispCur.polSince = bCur.time; }
      }
      else if(bCur.ma20 < polBotCur)
      {
         if(dispCur.polState != -1) { dispCur.polState = -1; dispCur.polSince = bCur.time; }
      }

      int curMacroCur = (bCur.ma5120 > bCur.ma81920) ? 1 : ((bCur.ma5120 < bCur.ma81920) ? -1 : 0);
      if(curMacroCur != 0 && curMacroCur != dispCur.macroTrend)
      {
         dispCur.macroTrend     = curMacroCur;
         dispCur.macroUnlocked  = false;
         dispCur.macroUnlockTime = 0;
      }
      if(dispCur.macroTrend != 0 && !dispCur.macroUnlocked)
      {
         if(dispCur.macroTrend == 1 && bCur.ma1280 > bCur.ma5120 && bCur.ma1280_prev <= bCur.ma5120_prev)
         {
            dispCur.macroUnlocked   = true;
            dispCur.macroUnlockTime = bCur.time;
         }
         else if(dispCur.macroTrend == -1 && bCur.ma1280 < bCur.ma5120 && bCur.ma1280_prev >= bCur.ma5120_prev)
         {
            dispCur.macroUnlocked   = true;
            dispCur.macroUnlockTime = bCur.time;
         }
      }

      if(InpShowPolarityBand)
      {
         BufPolLow[curIdx]   = 2.2;
         BufPolHigh[curIdx]  = 3.1;
         BufPolColor[curIdx] = (dispCur.polState == 1) ? 0 : ((dispCur.polState == -1) ? 1 : 2);
      }
      else
      {
         BufPolLow[curIdx]   = EMPTY_VALUE;
         BufPolHigh[curIdx]  = EMPTY_VALUE;
         BufPolColor[curIdx] = 2;
      }

      if(!InpAutoPairs)
      {
         bCur.maTrailFast = tF[curBufIdx];
         bCur.maTrailSlow = tS[curBufIdx];
         bCur.maSecFast   = sF[curBufIdx];
         bCur.maSecSlow   = sS[curBufIdx];
      }

      ME_Events evCur;
      ME_Step(g_params, bCur, stCur, evCur);

      // Calcul hauteur moyenne des bougies pour décalage des étiquettes R
      double avgHCur = 0.0;
      int countHCur = 0;
      for(int hIdx = MathMax(0, curIdx - 19); hIdx <= curIdx; hIdx++)
      {
         avgHCur += (high[hIdx] - low[hIdx]);
         countHCur++;
      }
      if(countHCur > 0) avgHCur /= countHCur;
      if(avgHCur <= 0.0) avgHCur = _Point * 20;
      g_lastAvgH = avgHCur;

      if(stCur.bgTrend == 1)       BufBgColor[curIdx] = 0;
      else if(stCur.bgTrend == -1) BufBgColor[curIdx] = 1;
      else                         BufBgColor[curIdx] = 2;

      if(stCur.structAlign == 1)       BufStructColor[curIdx] = 0;
      else if(stCur.structAlign == -1) BufStructColor[curIdx] = 1;
      else                             BufStructColor[curIdx] = 2;
   }
   else
   {
      BufBgColor[curIdx]     = 2;
      BufStructColor[curIdx] = 2;
      BufPolLow[curIdx]      = EMPTY_VALUE;
      BufPolHigh[curIdx]     = EMPTY_VALUE;
      BufPolColor[curIdx]    = 2;
   }

   // Update HUD with current bar state
   g_stateLastCur = stCur;
   g_dispLastCur  = dispCur;
   UpdateHUD(stCur, dispCur);

   // Gestion des étiquettes de R en direct sur le graphique des prix
   if(InpShowLiveR)
   {
      ulong curPosIds[];
      ArrayResize(curPosIds, stCur.posCount);

      datetime labelTime = g_lastBarTime;

      for(int p = 0; p < stCur.posCount; p++)
      {
         curPosIds[p] = stCur.positions[p].id;
         string name = g_prefix + "LIVE_R_" + IntegerToString(stCur.positions[p].id);

         double initRisk = stCur.positions[p].initialRisk;
         double liveR = 0.0;
         double stopR = 0.0;
         if(initRisk > 0.0)
         {
            liveR = (g_lastClosePrice - stCur.positions[p].entryPrice) * (double)stCur.positions[p].dir / initRisk;
            stopR = (stCur.positions[p].slPrice - stCur.positions[p].entryPrice) * (double)stCur.positions[p].dir / initRisk;
         }

         string sType = (stCur.positions[p].sigType == ME_SIG_TREND) ? "TREND" : "COUNTER";
         if(stCur.positions[p].isAdd)
            sType += " ADD";

         string labelTxt = StringFormat("%s %+.1fR | stop %+.1fR", sType, liveR, stopR);
         color clr = (InpLiveRColor != clrNONE) ? InpLiveRColor : GetSignalColor(stCur.positions[p].dir, stCur.positions[p].sigType);

         double effAvgH = (g_lastAvgH > 0.0) ? g_lastAvgH : (20.0 * _Point);
         int pDir = stCur.positions[p].dir;
         double labelPrice = (pDir == 1) ? (g_lastClosePrice + (0.6 + (double)p) * effAvgH)
                                         : (g_lastClosePrice - (0.6 + (double)p) * effAvgH);
         ENUM_ANCHOR_POINT anchor = (pDir == 1) ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER;

         if(ObjectFind(0, name) < 0)
         {
            ObjectCreate(0, name, OBJ_TEXT, 0, labelTime, labelPrice);
            ObjectSetString(0,  name, OBJPROP_FONT, "Arial Black");
            ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpLiveRFontSize);
            ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
            ObjectSetInteger(0, name, OBJPROP_BACK, false);
            ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
            ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
         }
         else
         {
            ObjectSetInteger(0, name, OBJPROP_TIME, labelTime);
            ObjectSetDouble(0,  name, OBJPROP_PRICE, labelPrice);
            ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
            ObjectSetString(0,  name, OBJPROP_FONT, "Arial Black");
            ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpLiveRFontSize);
         }
         ObjectSetString(0,  name, OBJPROP_TEXT, labelTxt);
         ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      }

      // Nettoyage des étiquettes des positions fermées
      for(int k = 0; k < g_activePosCount; k++)
      {
         bool stillActive = false;
         for(int p = 0; p < stCur.posCount; p++)
         {
            if(g_activePosIds[k] == curPosIds[p])
            {
               stillActive = true;
               break;
            }
         }
         if(!stillActive)
            ObjectDelete(0, g_prefix + "LIVE_R_" + IntegerToString(g_activePosIds[k]));
      }

      ArrayResize(g_activePosIds, stCur.posCount);
      for(int p = 0; p < stCur.posCount; p++)
         g_activePosIds[p] = curPosIds[p];
      g_activePosCount = stCur.posCount;
   }
   else if(g_activePosCount > 0)
   {
      for(int k = 0; k < g_activePosCount; k++)
         ObjectDelete(0, g_prefix + "LIVE_R_" + IntegerToString(g_activePosIds[k]));
      g_activePosCount = 0;
   }

   return rates_total;
}

//+------------------------------------------------------------------+
//| ChartEvent function for responsive HUD redraw on resize          |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   if(id == CHARTEVENT_CHART_CHANGE)
   {
      g_subWin = ChartWindowFind();
      AdjustScale();
      if(InpShowHUD)
         UpdateHUD(g_stateLastCur, g_dispLastCur);
      ChartRedraw();
   }
}
