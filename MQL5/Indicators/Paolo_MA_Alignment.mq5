//+------------------------------------------------------------------+
//|                                         Paolo_MA_Alignment.mq5 |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"
#property version   "1.11"
#property indicator_separate_window

#include <Paolo/MAAlignmentEngine.mqh>

#property indicator_minimum 0.0
#property indicator_maximum 1.6

#property indicator_buffers 5
#property indicator_plots   3

//--- Plot 1: 4-MA Strict-with-Hold Alignment Ribbon
#property indicator_label1  "Alignment"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_style1  STYLE_SOLID
#property indicator_width1  4

//--- Plot 2: 1280 Cross Start Marker
#property indicator_label2  "Start: 1280 cross"
#property indicator_type2   DRAW_ARROW
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

//--- Plot 3: Continuation Start Marker
#property indicator_label3  "Start: continuation"
#property indicator_type3   DRAW_ARROW
#property indicator_style3  STYLE_SOLID
#property indicator_width3  2

//+------------------------------------------------------------------+
//| Language Enumeration                                             |
//+------------------------------------------------------------------+
enum ENUM_APP_LANG
{
   LANG_AUTO = 0, // Auto (Terminal Language)
   LANG_EN   = 1, // English
   LANG_FR   = 2  // Français
};

enum ENUM_FILTER_MODE
{
   FILTER_AUTO = 0, // Auto (M1 uniquement / M1 only)
   FILTER_ON   = 1, // Toujours actif / Always on
   FILTER_OFF  = 2  // Désactivé / Disabled
};

enum ENUM_FILTER_SRC
{
   FILTSRC_MA4    = 0, // MM 4 (5120) vs MM81920
   FILTSRC_PRICE  = 1, // Prix de clôture vs MM81920 / Close vs MA81920
   FILTSRC_HYBRID = 2  // Hybride cloud 20480/81920 / Hybrid cloud 20480/81920
};

//+------------------------------------------------------------------+
//| Input Parameters                                                 |
//+------------------------------------------------------------------+
input group "=== 0. Langue / Language ==="
input ENUM_APP_LANG      InpLanguage            = LANG_AUTO;    // Langue / Language (Auto/EN/FR)

input group "=== 1. Moyennes Mobiles / Moving Averages ==="
input int                InpMA1                 = 80;           // Période MM 1 / MA 1 Period
input int                InpMA2                 = 320;          // Période MM 2 / MA 2 Period
input int                InpMA3                 = 1280;         // Période MM 3 / MA 3 Period
input int                InpMA4                 = 5120;         // Période MM 4 / MA 4 Period
input int                InpFast                = 5;            // Période MM Rapide Entrée / Fast Entry MA (5)
input int                InpSignal              = 20;           // Période MM Signal Entrée / Signal Entry MA (20)
input ENUM_MA_METHOD     InpMAMethod            = MODE_SMA;     // Méthode des MM / MA Method
input ENUM_APPLIED_PRICE InpPrice               = PRICE_CLOSE;  // Prix appliqué / Applied Price

input group "=== 2. Ruban & Couleurs / Ribbon & Colors ==="
input color              InpColorBull           = clrLimeGreen; // Couleur tendance haussière / Bullish color
input color              InpColorBear           = clrCrimson;   // Couleur tendance baissière / Bearish color
input color              InpColorNeutral        = clrOrange;    // Couleur neutre / Neutral color
input int                InpRibbonWidth         = 4;            // Épaisseur du ruban (1-5) / Ribbon width (1-5)

input group "=== 3. Marqueurs d'Alignement / Alignment Markers ==="
input bool               InpShowStartMarks      = true;         // Afficher marqueurs début / Show start markers
input bool               InpShowOnPrice         = true;         // Marqueurs sur bougies / Show markers on candles
input int                InpPriceMarkSize       = 5;            // Taille marqueurs bougies (1-5) / Candle marker size
input double             InpPriceMarkOffsetATR  = 0.5;          // Écart bougie en ATR(14) / Candle offset in ATR(14)
input bool               InpPriceLabel          = true;         // Étiquette texte (1280/CONT) / Text label
input int                InpPriceLabelSize      = 9;            // Taille police étiquette / Label font size
input bool               InpPriceVLine          = true;         // Ligne verticale pointillée / Dotted vertical line
input color              InpColorCross          = clrDodgerBlue;// Couleur croisement 1280 / 1280 cross color
input color              InpColorCont           = clrMagenta;   // Couleur continuation / Continuation color

input group "=== 4. Signaux & Trade Virtuel / Signals & Virtual Trade ==="
input ENUM_MAA_TRADE_MODE InpTradeMode          = MAA_MODE_TRAIL;// Mode du trade virtuel / Virtual trade mode
input bool               InpShowSignals         = true;         // [✔] Afficher Trade Virtuel / Show Virtual Trade
input bool               InpUseBackground       = true;         // [✔] Tendance de fond MA4 > MM20480 > MM81920 / Background trend filter
input bool               InpUseTrailing         = true;         // [✔] Trailing sur pullbacks MA1/MA2 / Trailing on MA1/MA2 pullbacks
input bool               InpUseSecurity         = true;         // [✔] Sécurité croisement MA3/MA4 / MA3/MA4 safety exit
input double             InpMinSLPercent        = 0.15;         // Distance SL min (% du prix) / Min SL Distance (%)
input ENUM_FILTER_MODE   InpFilterMode          = FILTER_AUTO;  // Filtre MM81920 / MA81920 filter (Auto = M1)
input ENUM_FILTER_SRC    InpFilterSource        = FILTSRC_MA4;  // Filtre classique basé sur / Classic filter based on
input int                InpFilterMA            = 81920;        // Période filtre / Filter MA (81920)
input int                InpCloudMA             = 20480;        // MM du cloud hybride & fond / Hybrid & background MA
input int                InpHybridSlope         = 1280;         // Pente MM5120 sur N bougies / MA5120 slope bars
input color              InpColorBuy            = clrLime;      // Couleur niveau & entrée achat / Buy color
input color              InpColorSell           = clrCrimson;   // Couleur niveau & entrée vente / Sell color
input color              InpColorSL             = clrRed;       // Couleur ligne Stop Loss / Stop Loss line color
input bool               InpShowStatus          = true;         // [✔] Afficher la ligne d'état / Show status line
input int                InpStatusFontSize      = 9;            // Taille police de l'état / Status font size
input bool               InpDebugExport         = false;        // Exporter signaux vers CSV / Export signals to CSV

input group "=== 5. Alertes / Alerts ==="
input bool               InpAlerts              = false;        // [✔] Alertes sonores & pop-up / Sound & pop-up alerts
input bool               InpEnablePush          = false;        // Notifications push mobiles / Mobile push notifications

//+------------------------------------------------------------------+
//| Indicator Buffers (5 buffers, 3 plots)                           |
//+------------------------------------------------------------------+
double BufferRibbon[];
double BufferColors[];
double BufferCross1280[];
double BufferContinuation[];
double BufferHoldState[];

int      h_ma1, h_ma2, h_ma3, h_ma4, h_fast, h_signal, h_atr;
int      h_filt = INVALID_HANDLE, h_mid = INVALID_HANDLE;
bool     g_useFilt = false, g_hybrid = false;
bool     isFrench = false;
bool     firstRun = true;
datetime lastAlertTime = 0;
string   objPrefix = "";

// Virtual Trade Engine Structure
struct VirtualTradeState
{
   int      ribbonState;       // +1 Green, -1 Red, 0 Orange
   int      armState;          // 0 None, +1 Armed Buy, -1 Armed Sell
   double   extPrice;          // Extreme price tracked during MM5 > MM20
   double   freezeLevel;       // Trigger level frozen upon MM5 <= MM20
   datetime freezeTime;        // Time when level was frozen
   bool     tradeActive;       // True if virtual trade is currently open
   int      tradeDir;          // +1 Buy, -1 Sell
   datetime entryTime;
   double   entryPrice;
   double   slPrice;
   double   initialRisk;
};

VirtualTradeState g_stateHistory[];
MAA_State         g_maaStateHistory[];
int               g_debugFileHandle = INVALID_HANDLE;
datetime          g_lastExportBarTime = 0;
string            g_exportedKeysThisBar[];

//+------------------------------------------------------------------+
//| Export Signal to CSV                                             |
//+------------------------------------------------------------------+
void ExportReset()
{
   if(g_debugFileHandle != INVALID_HANDLE)
   {
      FileClose(g_debugFileHandle);
      g_debugFileHandle = INVALID_HANDLE;
   }
   g_lastExportBarTime = 0;
   ArrayResize(g_exportedKeysThisBar, 0);

   if(InpDebugExport)
   {
      g_debugFileHandle = FileOpen("MAA_signals.csv", FILE_WRITE|FILE_CSV|FILE_ANSI, ',');
      if(g_debugFileHandle != INVALID_HANDLE)
         FileWrite(g_debugFileHandle, "Time", "Action", "Direction", "EntryPrice", "SLPrice", "ExitPrice", "R", "Reason");
   }
}

void ExportSignal(string action, datetime t, int dir, double entryP, double slP, double exitP, double r, int reason, bool isClosed)
{
   if(!InpDebugExport || !isClosed) return;

   if(t < g_lastExportBarTime) return;

   string key = StringFormat("%s|%s|%d|%.5f|%.5f|%.5f|%.2f|%d",
                             TimeToString(t, TIME_DATE|TIME_MINUTES), action, dir, entryP, slP, exitP, r, reason);

   if(t > g_lastExportBarTime)
   {
      g_lastExportBarTime = t;
      ArrayResize(g_exportedKeysThisBar, 0);
   }
   else
   {
      int n = ArraySize(g_exportedKeysThisBar);
      for(int k = 0; k < n; k++)
      {
         if(g_exportedKeysThisBar[k] == key)
            return;
      }
   }

   int nKeys = ArraySize(g_exportedKeysThisBar);
   ArrayResize(g_exportedKeysThisBar, nKeys + 1);
   g_exportedKeysThisBar[nKeys] = key;

   if(g_debugFileHandle == INVALID_HANDLE)
   {
      g_debugFileHandle = FileOpen("MAA_signals.csv", FILE_WRITE|FILE_CSV|FILE_ANSI, ',');
      if(g_debugFileHandle != INVALID_HANDLE)
         FileWrite(g_debugFileHandle, "Time", "Action", "Direction", "EntryPrice", "SLPrice", "ExitPrice", "R", "Reason");
   }
   if(g_debugFileHandle != INVALID_HANDLE)
   {
      string dirStr = (dir == 1) ? "BUY" : (dir == -1 ? "SELL" : "NONE");
      FileWrite(g_debugFileHandle,
                TimeToString(t, TIME_DATE | TIME_MINUTES),
                action,
                dirStr,
                DoubleToString(entryP, _Digits),
                DoubleToString(slP, _Digits),
                DoubleToString(exitP, _Digits),
                DoubleToString(r, 2),
                IntegerToString(reason));
      FileFlush(g_debugFileHandle);
   }
}

//+------------------------------------------------------------------+
//| Language Initialization                                          |
//+------------------------------------------------------------------+
void InitLanguage()
{
   if(InpLanguage == LANG_FR) isFrench = true;
   else if(InpLanguage == LANG_EN) isFrench = false;
   else
   {
      string lang = TerminalInfoString(TERMINAL_LANGUAGE);
      isFrench = (StringFind(lang, "French") >= 0 || StringFind(lang, "Français") >= 0 || StringFind(lang, "french") >= 0);
   }
}

//+------------------------------------------------------------------+
//| Signal Marker Helper (Arrow + Visible Text Label)                |
//+------------------------------------------------------------------+
bool DrawSignal(string tag, datetime t, double price, int arrowCode, color c, string text, bool below, double curATR = 0.0)
{
   if(curATR <= 0.0) curATR = _Point * 10;
   string arrowName = objPrefix + tag;
   string textName  = objPrefix + tag + "_T";

   ObjectDelete(0, arrowName);
   ObjectDelete(0, textName);

   if(ObjectCreate(0, arrowName, OBJ_ARROW, 0, t, price))
   {
      ObjectSetInteger(0, arrowName, OBJPROP_ARROWCODE, arrowCode);
      ObjectSetInteger(0, arrowName, OBJPROP_COLOR, c);
      ObjectSetInteger(0, arrowName, OBJPROP_WIDTH, 3);
      ObjectSetInteger(0, arrowName, OBJPROP_ANCHOR, below ? ANCHOR_TOP : ANCHOR_BOTTOM);
      ObjectSetInteger(0, arrowName, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, arrowName, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, arrowName, OBJPROP_BACK, false);
      ObjectSetString(0,  arrowName, OBJPROP_TOOLTIP, text);
   }

   double textPrice = below ? (price - 0.6 * curATR) : (price + 0.6 * curATR);
   ENUM_ANCHOR_POINT txtAnchor = below ? ANCHOR_UPPER : ANCHOR_LOWER;

   if(ObjectCreate(0, textName, OBJ_TEXT, 0, t, textPrice))
   {
      ObjectSetString(0,  textName, OBJPROP_TEXT, text);
      ObjectSetString(0,  textName, OBJPROP_FONT, "Arial Black");
      ObjectSetInteger(0, textName, OBJPROP_FONTSIZE, InpPriceLabelSize);
      ObjectSetInteger(0, textName, OBJPROP_COLOR, c);
      ObjectSetInteger(0, textName, OBJPROP_ANCHOR, txtAnchor);
      ObjectSetInteger(0, textName, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, textName, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, textName, OBJPROP_BACK, false);
      ObjectSetString(0,  textName, OBJPROP_TOOLTIP, text);
   }

   return true;
}

//+------------------------------------------------------------------+
//| Graphic Helpers (Window 0 - Main Chart)                          |
//+------------------------------------------------------------------+
bool DrawPriceMarker(datetime t, double price, int arrowCode, color c, ENUM_ARROW_ANCHOR anchor, string tooltip, int sz=0)
{
   string name = objPrefix + "M_" + IntegerToString((long)t);
   ObjectDelete(0, name);
   if(ObjectCreate(0, name, OBJ_ARROW, 0, t, price))
   {
      ObjectSetInteger(0, name, OBJPROP_ARROWCODE, arrowCode);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, (sz > 0) ? sz : InpPriceMarkSize);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetString(0,  name, OBJPROP_TOOLTIP, tooltip);
      return true;
   }
   return false;
}

bool DrawPriceText(datetime t, double price, string text, color c, ENUM_ANCHOR_POINT anchor)
{
   string name = objPrefix + "T_" + IntegerToString((long)t);
   ObjectDelete(0, name);
   if(ObjectCreate(0, name, OBJ_TEXT, 0, t, price))
   {
      ObjectSetString(0,  name, OBJPROP_TEXT, text);
      ObjectSetString(0,  name, OBJPROP_FONT, "Arial Black");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpPriceLabelSize);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      return true;
   }
   return false;
}

bool DrawPriceVLine(datetime t, color c)
{
   string name = objPrefix + "V_" + IntegerToString((long)t);
   ObjectDelete(0, name);
   if(ObjectCreate(0, name, OBJ_VLINE, 0, t, 0))
   {
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DOT);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      return true;
   }
   return false;
}

void DrawHLineSegment(string tag, datetime t1, datetime t2, double price, color c, ENUM_LINE_STYLE style, int width, string tooltip)
{
   string name = objPrefix + tag;
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_STYLE, style);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
      ObjectSetString(0,  name, OBJPROP_TOOLTIP, tooltip);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   else
   {
      ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
      ObjectSetDouble(0,  name, OBJPROP_PRICE, 0, price);
      ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
      ObjectSetDouble(0,  name, OBJPROP_PRICE, 1, price);
   }
}

void DeleteHLineSegment(string tag)
{
   ObjectDelete(0, objPrefix + tag);
}

void DrawCustomText(string tag, datetime t, double price, string text, color c, ENUM_ANCHOR_POINT anchor)
{
   string name = objPrefix + tag;
   ObjectDelete(0, name);
   if(ObjectCreate(0, name, OBJ_TEXT, 0, t, price))
   {
      ObjectSetString(0,  name, OBJPROP_TEXT, text);
      ObjectSetString(0,  name, OBJPROP_FONT, "Arial Black");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
   }
}

//+------------------------------------------------------------------+
//| Render Subwindow Status Line (Top-Right, Length <= 63 chars)     |
//+------------------------------------------------------------------+
void RenderSubwindowStatus(string text, color c)
{
   string name = objPrefix + "STATUS";
   if(!InpShowStatus || text == "")
   {
      ObjectDelete(0, name);
      return;
   }

   int subwin = ChartWindowFind();
   if(subwin < 0) subwin = 1;

   // Recreate object if subwindow index has shifted
   int curWin = ObjectFind(0, name);
   if(curWin >= 0 && curWin != subwin)
      ObjectDelete(0, name);

   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, subwin, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_RIGHT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 4);
      ObjectSetString(0,  name, OBJPROP_FONT, "Segoe UI");
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }

   // 2. Sécurité absolue : limite de 63 caractères des objets MT5
   string finalText = text;
   if(StringLen(finalText) > 63)
   {
      int lastPipe = -1;
      int pos = 0;
      while((pos = StringFind(finalText, " |", pos)) >= 0)
      {
         lastPipe = pos;
         pos += 2;
      }
      if(lastPipe > 0)
         finalText = StringSubstr(finalText, 0, lastPipe);

      if(StringLen(finalText) > 63)
         finalText = StringSubstr(finalText, 0, 63);
   }

   ObjectSetString(0,  name, OBJPROP_TEXT, finalText);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpStatusFontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, c);
}

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   InitLanguage();

   if(InpMA1 <= 0 || InpMA2 <= 0 || InpMA3 <= 0 || InpMA4 <= 0 || InpFast <= 0 || InpSignal <= 0)
   {
      Print(isFrench ? "Erreur : Toutes les périodes des moyennes doivent être > 0."
                     : "Error: All moving average periods must be > 0.");
      return INIT_PARAMETERS_INCORRECT;
   }

   if(!(InpMA1 < InpMA2 && InpMA2 < InpMA3 && InpMA3 < InpMA4))
   {
      Print(isFrench ? "Avertissement : Les périodes des moyennes ne sont pas strictement croissantes (MA1 < MA2 < MA3 < MA4)."
                     : "Warning: Moving average periods are not strictly ascending (MA1 < MA2 < MA3 < MA4).");
   }

   objPrefix = StringFormat("PMA_SYS_%d_%d_%d_%d_", InpMA1, InpMA2, InpMA3, InpMA4);

   SetIndexBuffer(0, BufferRibbon,       INDICATOR_DATA);
   SetIndexBuffer(1, BufferColors,       INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, BufferCross1280,    INDICATOR_DATA);
   SetIndexBuffer(3, BufferContinuation, INDICATOR_DATA);
   SetIndexBuffer(4, BufferHoldState,    INDICATOR_CALCULATIONS);

   PlotIndexSetInteger(0, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, InpColorBull);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, InpColorBear);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 2, InpColorNeutral);
   PlotIndexSetInteger(0, PLOT_LINE_WIDTH, InpRibbonWidth);
   PlotIndexSetDouble(0,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetInteger(1, PLOT_DRAW_TYPE, InpShowStartMarks ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(1, PLOT_ARROW, 117);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpColorCross);
   PlotIndexSetInteger(1, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(1,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetInteger(2, PLOT_DRAW_TYPE, InpShowStartMarks ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(2, PLOT_ARROW, 159);
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, InpColorCont);
   PlotIndexSetInteger(2, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(2,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   int maxMA = MathMax(MathMax(InpMA1, InpMA2), MathMax(InpMA3, InpMA4));
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, maxMA);
   PlotIndexSetInteger(1, PLOT_DRAW_BEGIN, maxMA);
   PlotIndexSetInteger(2, PLOT_DRAW_BEGIN, maxMA);

   IndicatorSetInteger(INDICATOR_LEVELS, 0);

   string shortName = StringFormat("Paolo MA Alignment (%d/%d/%d/%d)", InpMA1, InpMA2, InpMA3, InpMA4);
   IndicatorSetString(INDICATOR_SHORTNAME, shortName);

   PlotIndexSetString(0, PLOT_LABEL, isFrench ? "Ruban d'Alignement" : "Alignment Ribbon");
   PlotIndexSetString(1, PLOT_LABEL, isFrench ? "Début : croisement 1280" : "Start: 1280 cross");
   PlotIndexSetString(2, PLOT_LABEL, isFrench ? "Début : continuation" : "Start: continuation");

   h_ma1    = iMA(_Symbol, _Period, InpMA1,    0, InpMAMethod, InpPrice);
   h_ma2    = iMA(_Symbol, _Period, InpMA2,    0, InpMAMethod, InpPrice);
   h_ma3    = iMA(_Symbol, _Period, InpMA3,    0, InpMAMethod, InpPrice);
   h_ma4    = iMA(_Symbol, _Period, InpMA4,    0, InpMAMethod, InpPrice);
   h_fast   = iMA(_Symbol, _Period, InpFast,   0, InpMAMethod, InpPrice);
   h_signal = iMA(_Symbol, _Period, InpSignal, 0, InpMAMethod, InpPrice);
   h_atr    = iATR(_Symbol, _Period, 14);

   g_useFilt = (InpFilterMode == FILTER_ON || (InpFilterMode == FILTER_AUTO && _Period == PERIOD_M1));
   g_hybrid  = (g_useFilt && (InpFilterSource == FILTSRC_HYBRID || InpTradeMode == MAA_MODE_TRAIL));
   if(g_useFilt)
   {
      h_filt = iMA(_Symbol, _Period, InpFilterMA, 0, InpMAMethod, InpPrice);
      if(h_filt == INVALID_HANDLE) return INIT_FAILED;
   }
   if(g_hybrid || (InpTradeMode == MAA_MODE_TRAIL && g_useFilt && InpUseBackground))
   {
      h_mid = iMA(_Symbol, _Period, InpCloudMA, 0, InpMAMethod, InpPrice);
      if(h_mid == INVALID_HANDLE) return INIT_FAILED;
   }

   if(h_ma1 == INVALID_HANDLE || h_ma2 == INVALID_HANDLE || h_ma3 == INVALID_HANDLE || 
      h_ma4 == INVALID_HANDLE || h_fast == INVALID_HANDLE || h_signal == INVALID_HANDLE || h_atr == INVALID_HANDLE)
   {
      Print(isFrench ? "Erreur création handles MA/ATR." : "Failed to create MA/ATR handles.");
      return INIT_FAILED;
   }

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   if(g_debugFileHandle != INVALID_HANDLE)
   {
      FileClose(g_debugFileHandle);
      g_debugFileHandle = INVALID_HANDLE;
   }
   IndicatorRelease(h_ma1);
   IndicatorRelease(h_ma2);
   IndicatorRelease(h_ma3);
   IndicatorRelease(h_ma4);
   IndicatorRelease(h_fast);
   IndicatorRelease(h_signal);
   IndicatorRelease(h_atr);
   if(h_filt != INVALID_HANDLE) IndicatorRelease(h_filt);
   if(h_mid  != INVALID_HANDLE) IndicatorRelease(h_mid);
   ObjectsDeleteAll(0, objPrefix);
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
   int maxMA = MathMax(MathMax(InpMA1, InpMA2), MathMax(InpMA3, InpMA4));
   if(rates_total < maxMA + 25) return 0;

   bool objChanged = false;

   if(prev_calculated == 0)
   {
      ObjectsDeleteAll(0, objPrefix);
      objChanged = true;
      ExportReset();
   }

   if(BarsCalculated(h_ma1) < rates_total || BarsCalculated(h_ma2) < rates_total ||
      BarsCalculated(h_ma3) < rates_total || BarsCalculated(h_ma4) < rates_total ||
      BarsCalculated(h_fast) < rates_total || BarsCalculated(h_signal) < rates_total ||
      BarsCalculated(h_atr) < rates_total)
      return 0;

   if(g_useFilt && BarsCalculated(h_filt) < rates_total) return 0;
   if(g_hybrid  && BarsCalculated(h_mid)  < rates_total) return 0;

   if(firstRun)
   {
      if(rates_total > 2)
         lastAlertTime = time[rates_total - 2];
      firstRun = false;
   }

   int start = (prev_calculated == 0) ? 0 : prev_calculated - 1;
   int to_copy = (prev_calculated == 0) ? rates_total : (rates_total - start + 2);
   if(to_copy > rates_total) to_copy = rates_total;

   double ma1[], ma2[], ma3[], ma4[], mFast[], mSig[], atr[];
   ArraySetAsSeries(ma1, false);
   ArraySetAsSeries(ma2, false);
   ArraySetAsSeries(ma3, false);
   ArraySetAsSeries(ma4, false);
   ArraySetAsSeries(mFast, false);
   ArraySetAsSeries(mSig, false);
   ArraySetAsSeries(atr, false);

   if(CopyBuffer(h_ma1, 0, 0, to_copy, ma1) != to_copy) return 0;
   if(CopyBuffer(h_ma2, 0, 0, to_copy, ma2) != to_copy) return 0;
   if(CopyBuffer(h_ma3, 0, 0, to_copy, ma3) != to_copy) return 0;
   if(CopyBuffer(h_ma4, 0, 0, to_copy, ma4) != to_copy) return 0;
   if(CopyBuffer(h_fast, 0, 0, to_copy, mFast) != to_copy) return 0;
   if(CopyBuffer(h_signal, 0, 0, to_copy, mSig) != to_copy) return 0;
   if(CopyBuffer(h_atr, 0, 0, to_copy, atr) != to_copy) return 0;

   double mFilt[], mMid[], ma4x[];
   ArraySetAsSeries(mFilt, false); ArraySetAsSeries(mMid, false); ArraySetAsSeries(ma4x, false);
   int base_x = 0;
   if(g_useFilt && CopyBuffer(h_filt, 0, 0, to_copy, mFilt) != to_copy) return 0;
   if(g_hybrid)
   {
      if(CopyBuffer(h_mid, 0, 0, to_copy, mMid) != to_copy) return 0;
      int ext = MathMin(rates_total, to_copy + InpHybridSlope);
      if(CopyBuffer(h_ma4, 0, 0, ext, ma4x) != ext) return 0;
      base_x = rates_total - ext;
   }

   int base_idx = rates_total - to_copy;

   if(ArraySize(g_stateHistory) < rates_total)
      ArrayResize(g_stateHistory, rates_total + 500);
   if(ArraySize(g_maaStateHistory) < rates_total)
      ArrayResize(g_maaStateHistory, rates_total + 500);

   for(int i = start; i < rates_total; i++)
   {
      BufferCross1280[i]    = EMPTY_VALUE;
      BufferContinuation[i] = EMPTY_VALUE;

      datetime cTime = time[i];

      // Clean existing candle objects on recalculated bar
      if(prev_calculated > 0)
      {
         string tStr = IntegerToString((long)cTime);
         if(ObjectFind(0, objPrefix + "M_" + tStr) >= 0) { ObjectDelete(0, objPrefix + "M_" + tStr); objChanged = true; }
         if(ObjectFind(0, objPrefix + "T_" + tStr) >= 0) { ObjectDelete(0, objPrefix + "T_" + tStr); objChanged = true; }
         if(ObjectFind(0, objPrefix + "V_" + tStr) >= 0) { ObjectDelete(0, objPrefix + "V_" + tStr); objChanged = true; }

         if(ObjectFind(0, objPrefix + "TR_E_" + tStr) >= 0)        { ObjectDelete(0, objPrefix + "TR_E_" + tStr);        objChanged = true; }
         if(ObjectFind(0, objPrefix + "TR_E_" + tStr + "_T") >= 0)   { ObjectDelete(0, objPrefix + "TR_E_" + tStr + "_T");   objChanged = true; }
         if(ObjectFind(0, objPrefix + "TR_IGN_" + tStr) >= 0)      { ObjectDelete(0, objPrefix + "TR_IGN_" + tStr);      objChanged = true; }
         if(ObjectFind(0, objPrefix + "TR_IGN_" + tStr + "_T") >= 0) { ObjectDelete(0, objPrefix + "TR_IGN_" + tStr + "_T"); objChanged = true; }
         if(ObjectFind(0, objPrefix + "TR_X_" + tStr) >= 0)        { ObjectDelete(0, objPrefix + "TR_X_" + tStr);        objChanged = true; }
         if(ObjectFind(0, objPrefix + "TR_X_" + tStr + "_T") >= 0)   { ObjectDelete(0, objPrefix + "TR_X_" + tStr + "_T");   objChanged = true; }

         if(ObjectFind(0, objPrefix + "SL_" + tStr) >= 0)          { ObjectDelete(0, objPrefix + "SL_" + tStr);          objChanged = true; }
         if(ObjectFind(0, objPrefix + "SL_TXT_" + tStr) >= 0)      { ObjectDelete(0, objPrefix + "SL_TXT_" + tStr);      objChanged = true; }
         if(ObjectFind(0, objPrefix + "SLM_" + tStr) >= 0)         { ObjectDelete(0, objPrefix + "SLM_" + tStr);         objChanged = true; }
         if(ObjectFind(0, objPrefix + "SLM_" + tStr + "_T") >= 0)   { ObjectDelete(0, objPrefix + "SLM_" + tStr + "_T");   objChanged = true; }
      }

      if(i < maxMA - 1)
      {
         BufferRibbon[i]      = EMPTY_VALUE;
         BufferColors[i]      = 2;
         BufferHoldState[i]   = 0.0;
         VirtualTradeState emptySt;
         ZeroMemory(emptySt);
         g_stateHistory[i] = emptySt;
         MAA_State emptyMaa;
         ZeroMemory(emptyMaa);
         g_maaStateHistory[i] = emptyMaa;
         continue;
      }

      int k = i - base_idx;

      double a1 = ma1[k];
      double a2 = ma2[k];
      double a3 = ma3[k];
      double a4 = ma4[k];
      double mf = mFast[k];
      double ms = mSig[k];
      double cHigh  = high[i];
      double cLow   = low[i];
      double cOpen  = open[i];
      double cClose = close[i];
      bool fBuy = true, fSell = true;
      if(g_useFilt)
      {
         fBuy = false; fSell = false;
         double fV = mFilt[k];
         if(i >= InpFilterMA - 1 && fV > 0.0 && fV != EMPTY_VALUE)
         {
            if(InpFilterSource == FILTSRC_HYBRID)
            {
               int kx = i - base_x;
               double mid = mMid[k];
               if(i >= InpCloudMA - 1 && kx - InpHybridSlope >= 0 && mid > 0.0 && mid != EMPTY_VALUE)
               {
                  double cLo = MathMin(mid, fV), cHi = MathMax(mid, fV);
                  bool inCloud = (a4 > cLo && a4 < cHi);
                  double slope = ma4x[kx] - ma4x[kx - InpHybridSlope];
                  if(inCloud)
                  {
                     fBuy  = (cClose > a4 && a3 > a4 && slope > 0.0);
                     fSell = (cClose < a4 && a3 < a4 && slope < 0.0);
                  }
                  else { fBuy = (a4 > fV); fSell = (a4 < fV); }
               }
            }
            else
            {
               double s = (InpFilterSource == FILTSRC_PRICE) ? cClose : a4;
               fBuy = (s > fV); fSell = (s < fV);
            }
         }
      }
      double curATR = atr[k];
      if(curATR <= 0.0) curATR = _Point * 10;

      // Strict-with-Hold Ribbon Engine
      VirtualTradeState st = (i > 0) ? g_stateHistory[i - 1] : g_stateHistory[0];
      int prevHold = st.ribbonState;
      int holdSt   = prevHold;

      // Exit conditions from Green (+1) or Red (-1)
      if(holdSt == 1 && ((a1 < a3 && a2 < a3) || a3 < a4))
         holdSt = 0;
      else if(holdSt == -1 && ((a1 > a3 && a2 > a3) || a3 > a4))
         holdSt = 0;

      // Entry condition (Strict Alignment from 0, or direct flip)
      bool strictBull = (a1 > a2 && a2 > a3 && a3 > a4);
      bool strictBear = (a1 < a2 && a2 < a3 && a3 < a4);

      if(holdSt == 0)
      {
         if(strictBull) holdSt = 1;
         else if(strictBear) holdSt = -1;
      }

      st.ribbonState     = holdSt;
      BufferHoldState[i] = (double)holdSt;
      BufferRibbon[i]    = 1.0;

      if(holdSt == 1)      BufferColors[i] = 0; // Green
      else if(holdSt == -1) BufferColors[i] = 1; // Red
      else                 BufferColors[i] = 2; // Orange

      if(i < maxMA)
      {
         g_stateHistory[i] = st;
         MAA_State emptyMaa;
         ZeroMemory(emptyMaa);
         g_maaStateHistory[i] = emptyMaa;
         continue;
      }

      int k_prev = i - 1 - base_idx;
      if(k_prev < 0) k_prev = 0;
      double a1_prev = ma1[k_prev];
      double a2_prev = ma2[k_prev];
      double a3_prev = ma3[k_prev];
      double a4_prev = ma4[k_prev];

      bool prevStrictBull = (a1_prev > a2_prev && a2_prev > a3_prev && a3_prev > a4_prev);
      bool prevStrictBear = (a1_prev < a2_prev && a2_prev < a3_prev && a3_prev < a4_prev);

      bool isNewStrictBull = (strictBull && !prevStrictBull);
      bool isNewStrictBear = (strictBear && !prevStrictBear);

      // Alignment Markers Logic
      bool isPhaseStartBull  = (holdSt == 1 && prevHold != 1);
      bool isPhaseStartBear  = (holdSt == -1 && prevHold != -1);
      bool isRealignmentBull = (holdSt == 1 && prevHold == 1 && isNewStrictBull);
      bool isRealignmentBear = (holdSt == -1 && prevHold == -1 && isNewStrictBear);

      if(InpShowStartMarks)
      {
         if(isPhaseStartBull || isPhaseStartBear)
         {
            bool isCross = isPhaseStartBull ? (a3_prev <= a4_prev) : (a3_prev >= a4_prev);
            if(isCross) BufferCross1280[i] = 1.2;
            else        BufferContinuation[i] = 1.2;

            if(InpShowOnPrice)
            {
               double priceY = isPhaseStartBull ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
               ENUM_ARROW_ANCHOR anchor = isPhaseStartBull ? ANCHOR_TOP : ANCHOR_BOTTOM;
               int arrowCode = isCross ? 117 : 159;
               color markColor = isCross ? InpColorCross : InpColorCont;
               string tip = isCross ? (isFrench ? "Début : croisement 1280" : "Start: 1280 cross")
                                    : (isFrench ? "Début : continuation" : "Start: continuation");

               if(DrawPriceMarker(cTime, priceY, arrowCode, markColor, anchor, tip)) objChanged = true;
               if(InpPriceLabel)
               {
                  double textPrice = isPhaseStartBull ? (priceY - 0.4 * curATR) : (priceY + 0.4 * curATR);
                  ENUM_ANCHOR_POINT txtAnchor = isPhaseStartBull ? ANCHOR_UPPER : ANCHOR_LOWER;
                  if(DrawPriceText(cTime, textPrice, isCross ? "1280" : "CONT", markColor, txtAnchor)) objChanged = true;
               }
               if(InpPriceVLine)
               {
                  if(DrawPriceVLine(cTime, markColor)) objChanged = true;
               }
            }
         }
         else if(isRealignmentBull || isRealignmentBear)
         {
            BufferContinuation[i] = 1.2;
            if(InpShowOnPrice)
            {
               double priceY = isRealignmentBull ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
               ENUM_ARROW_ANCHOR anchor = isRealignmentBull ? ANCHOR_TOP : ANCHOR_BOTTOM;
               string tip = isFrench ? "Réalignement : continuation" : "Realignment: continuation";
               if(DrawPriceMarker(cTime, priceY, 159, InpColorCont, anchor, tip, 3)) objChanged = true;
            }
         }
      }

      // ==============================================================
      // VIRTUAL TRADE STATE MACHINE
      // ==============================================================
      if(InpShowSignals && InpTradeMode == MAA_MODE_CLASSIC)
      {
         // 1. Arming
         if(!st.tradeActive)
         {
            if(isNewStrictBull && st.armState == 0)
            {
               st.armState    = 1;
               st.extPrice    = cHigh;
               st.freezeLevel = 0.0;
            }
            else if(isNewStrictBear && st.armState == 0)
            {
               st.armState    = -1;
               st.extPrice    = cLow;
               st.freezeLevel = 0.0;
            }

            // 2. Cancellation: strict alignment broken before entry
            if(st.armState == 1 && !strictBull)
            {
               st.armState    = 0;
               st.extPrice    = 0.0;
               st.freezeLevel = 0.0;
               DeleteHLineSegment("LVL_WAIT");
               DeleteHLineSegment("SL_WAIT");
            }
            else if(st.armState == -1 && !strictBear)
            {
               st.armState    = 0;
               st.extPrice    = 0.0;
               st.freezeLevel = 0.0;
               DeleteHLineSegment("LVL_WAIT");
               DeleteHLineSegment("SL_WAIT");
            }

            // 3. Pullback Phase
            if(st.armState == 1) // Bullish
            {
               if(mf > ms && st.freezeLevel == 0.0)
               {
                  st.extPrice = MathMax(st.extPrice, cHigh);
               }
               else if(mf <= ms && st.freezeLevel == 0.0)
               {
                  st.freezeLevel = st.extPrice;
                  st.freezeTime  = cTime;
               }

               // 4. Entry Trigger
               if(st.freezeLevel > 0.0)
               {
                  double plannedSL = (a3 + a4) / 2.0;

                  if(cHigh > st.freezeLevel)
                  {
                     double entryP = MathMax(cOpen, st.freezeLevel);
                     double slDist = entryP - plannedSL;

                     if(fBuy && plannedSL < entryP && (slDist / entryP) >= (InpMinSLPercent / 100.0))
                     {
                        st.tradeActive = true;
                        st.tradeDir    = 1;
                        st.entryTime   = cTime;
                        st.entryPrice  = entryP;
                        st.slPrice     = plannedSL;
                        st.initialRisk = slDist;

                        string eTxt = isFrench ? StringFormat("Achat %s", DoubleToString(entryP, _Digits))
                                               : StringFormat("Buy %s", DoubleToString(entryP, _Digits));
                        double markPrice = cLow - InpPriceMarkOffsetATR * curATR;
                        DrawSignal(StringFormat("TR_E_%I64d", (long)cTime), cTime, markPrice, 233, InpColorBuy, eTxt, true, curATR);

                        string slTag = StringFormat("SL_%I64d", (long)cTime);
                        DrawHLineSegment(slTag, cTime, cTime, plannedSL, InpColorSL, STYLE_SOLID, 2, "Stop Loss");

                        string slTxt = isFrench ? StringFormat("Stop %s", DoubleToString(plannedSL, _Digits))
                                                : StringFormat("SL %s", DoubleToString(plannedSL, _Digits));
                        DrawCustomText(StringFormat("SL_TXT_%I64d", (long)cTime), cTime, plannedSL, slTxt, InpColorSL, ANCHOR_LEFT_LOWER);

                        DeleteHLineSegment("LVL_WAIT");
                        DeleteHLineSegment("SL_WAIT");
                        objChanged = true;
                     }
                     else
                     {
                        string ignTxt = !fBuy ? (isFrench ? "Filtré MM81920" : "Filtered MA81920")
                                              : (isFrench ? "Ignoré (stop trop proche)" : "Ignored (SL too close)");
                        double markPrice = cLow - InpPriceMarkOffsetATR * curATR;
                        DrawSignal(StringFormat("TR_IGN_%I64d", (long)cTime), cTime, markPrice, 251, clrGray, ignTxt, true, curATR);

                        DeleteHLineSegment("LVL_WAIT");
                        DeleteHLineSegment("SL_WAIT");
                        objChanged = true;
                     }
                     st.armState    = 0;
                     st.freezeLevel = 0.0;
                  }
                  else
                  {
                     DrawHLineSegment("LVL_WAIT", st.freezeTime, cTime, st.freezeLevel, InpColorBuy, STYLE_DOT, 1, isFrench ? "Entrée si cassure : " + DoubleToString(st.freezeLevel, _Digits) : "Entry on break: " + DoubleToString(st.freezeLevel, _Digits));
                     DrawHLineSegment("SL_WAIT", st.freezeTime, cTime, plannedSL, clrGray, STYLE_DOT, 1, isFrench ? "Stop prévu : " + DoubleToString(plannedSL, _Digits) : "Projected SL: " + DoubleToString(plannedSL, _Digits));
                  }
               }
            }
            else if(st.armState == -1) // Bearish
            {
               if(mf < ms && st.freezeLevel == 0.0)
               {
                  st.extPrice = (st.extPrice == 0.0) ? cLow : MathMin(st.extPrice, cLow);
               }
               else if(mf >= ms && st.freezeLevel == 0.0)
               {
                  st.freezeLevel = st.extPrice;
                  st.freezeTime  = cTime;
               }

               if(st.freezeLevel > 0.0)
               {
                  double plannedSL = (a3 + a4) / 2.0;

                  if(cLow < st.freezeLevel)
                  {
                     double entryP = MathMin(cOpen, st.freezeLevel);
                     double slDist = plannedSL - entryP;

                     if(fSell && plannedSL > entryP && (slDist / entryP) >= (InpMinSLPercent / 100.0))
                     {
                        st.tradeActive = true;
                        st.tradeDir    = -1;
                        st.entryTime   = cTime;
                        st.entryPrice  = entryP;
                        st.slPrice     = plannedSL;
                        st.initialRisk = slDist;

                        string eTxt = isFrench ? StringFormat("Vente %s", DoubleToString(entryP, _Digits))
                                               : StringFormat("Sell %s", DoubleToString(entryP, _Digits));
                        double markPrice = cHigh + InpPriceMarkOffsetATR * curATR;
                        DrawSignal(StringFormat("TR_E_%I64d", (long)cTime), cTime, markPrice, 234, InpColorSell, eTxt, false, curATR);

                        string slTag = StringFormat("SL_%I64d", (long)cTime);
                        DrawHLineSegment(slTag, cTime, cTime, plannedSL, InpColorSL, STYLE_SOLID, 2, "Stop Loss");

                        string slTxt = isFrench ? StringFormat("Stop %s", DoubleToString(plannedSL, _Digits))
                                                : StringFormat("SL %s", DoubleToString(plannedSL, _Digits));
                        DrawCustomText(StringFormat("SL_TXT_%I64d", (long)cTime), cTime, plannedSL, slTxt, InpColorSL, ANCHOR_LEFT_UPPER);

                        DeleteHLineSegment("LVL_WAIT");
                        DeleteHLineSegment("SL_WAIT");
                        objChanged = true;
                     }
                     else
                     {
                        string ignTxt = !fSell ? (isFrench ? "Filtré MM81920" : "Filtered MA81920")
                                               : (isFrench ? "Ignoré (stop trop proche)" : "Ignored (SL too close)");
                        double markPrice = cHigh + InpPriceMarkOffsetATR * curATR;
                        DrawSignal(StringFormat("TR_IGN_%I64d", (long)cTime), cTime, markPrice, 251, clrGray, ignTxt, false, curATR);

                        DeleteHLineSegment("LVL_WAIT");
                        DeleteHLineSegment("SL_WAIT");
                        objChanged = true;
                     }
                     st.armState    = 0;
                     st.freezeLevel = 0.0;
                  }
                  else
                  {
                     DrawHLineSegment("LVL_WAIT", st.freezeTime, cTime, st.freezeLevel, InpColorSell, STYLE_DOT, 1, isFrench ? "Entrée si cassure : " + DoubleToString(st.freezeLevel, _Digits) : "Entry on break: " + DoubleToString(st.freezeLevel, _Digits));
                     DrawHLineSegment("SL_WAIT", st.freezeTime, cTime, plannedSL, clrGray, STYLE_DOT, 1, isFrench ? "Stop prévu : " + DoubleToString(plannedSL, _Digits) : "Projected SL: " + DoubleToString(plannedSL, _Digits));
                  }
               }
            }
         }
         else // Trade is ACTIVE
         {
            string slTag = StringFormat("SL_%I64d", (long)st.entryTime);
            DrawHLineSegment(slTag, st.entryTime, cTime, st.slPrice, InpColorSL, STYLE_SOLID, 2, "Stop Loss");

            bool slHit = false;
            bool ribbonExit = false;

            if(cTime > st.entryTime)
            {
               if(st.tradeDir == 1 && cLow <= st.slPrice) slHit = true;
               else if(st.tradeDir == -1 && cHigh >= st.slPrice) slHit = true;
            }

            if(st.tradeDir == 1 && holdSt <= 0) ribbonExit = true;
            else if(st.tradeDir == -1 && holdSt >= 0) ribbonExit = true;

            if(slHit)
            {
               double exitP = (st.tradeDir == 1) ? MathMin(cOpen, st.slPrice) : MathMax(cOpen, st.slPrice);
               double rRes  = (exitP - st.entryPrice) * (double)st.tradeDir / st.initialRisk;
               string rStr  = StringFormat("Stop %.1fR", rRes);

               DrawHLineSegment(slTag, st.entryTime, cTime, st.slPrice, InpColorSL, STYLE_SOLID, 2, "Stop Loss");

               double markPrice = (st.tradeDir == 1) ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
               DrawSignal(StringFormat("TR_X_%I64d", (long)cTime), cTime, markPrice, 251, clrRed, rStr, (st.tradeDir == 1), curATR);

               st.tradeActive = false;
               objChanged     = true;
            }
            else if(ribbonExit)
            {
               double exitP = cClose;
               double rRes  = (exitP - st.entryPrice) * (double)st.tradeDir / st.initialRisk;
               string sign  = (rRes > 0.0) ? "+" : "";

               bool byCross = (st.tradeDir == 1) ? (a3 < a4) : (a3 > a4);
               string reasonShort = byCross ? (isFrench ? "croisement 1280" : "1280 cross")
                                            : (isFrench ? "pullback" : "pullback");

               string rStr = isFrench ? StringFormat("Sortie %s%.1fR (%s)", sign, rRes, reasonShort)
                                      : StringFormat("Exit %s%.1fR (%s)", sign, rRes, reasonShort);

               DrawHLineSegment(slTag, st.entryTime, cTime, st.slPrice, InpColorSL, STYLE_SOLID, 2, "Stop Loss");

               double markPrice = (st.tradeDir == 1) ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
               DrawSignal(StringFormat("TR_X_%I64d", (long)cTime), cTime, markPrice, 251, clrOrange, rStr, (st.tradeDir == 1), curATR);

               st.tradeActive = false;
               objChanged     = true;
            }
         }
      }
      else if(InpShowSignals && InpTradeMode == MAA_MODE_TRAIL)
      {
         MAA_Params pMaa;
         pMaa.minSLPercent  = InpMinSLPercent;
         pMaa.useBackground = (g_useFilt && InpUseBackground);
         pMaa.useTrailing   = InpUseTrailing;
         pMaa.useSecurity   = InpUseSecurity;

         MAA_Bar bMaa;
         bMaa.time     = cTime;
         bMaa.open     = cOpen;
         bMaa.high     = cHigh;
         bMaa.low      = cLow;
         bMaa.close    = cClose;
         bMaa.ma1      = a1;
         bMaa.ma2      = a2;
         bMaa.ma3      = a3;
         bMaa.ma4      = a4;
         bMaa.ma4_prev = a4_prev;
         bMaa.maBg1    = (g_useFilt && h_mid != INVALID_HANDLE && k < ArraySize(mMid)) ? mMid[k] : 0.0;
         bMaa.maBg2    = (g_useFilt && h_filt != INVALID_HANDLE && k < ArraySize(mFilt)) ? mFilt[k] : 0.0;

         MAA_State stMaa = (i > 0) ? g_maaStateHistory[i - 1] : g_maaStateHistory[0];
         MAA_Events evMaa;

         // Pre-step segment draw for active trade SL
         if(stMaa.active && cTime > stMaa.entryTime)
         {
            string slTag = StringFormat("SL_%I64d_%d", (long)stMaa.entryTime, stMaa.slMoves);
            datetime segStart = (stMaa.slTime > 0) ? stMaa.slTime : stMaa.entryTime;
            DrawHLineSegment(slTag, segStart, cTime, stMaa.slPrice, InpColorSL, STYLE_SOLID, 2, "Trailing SL");
         }

         MAA_Step(pMaa, bMaa, stMaa, evMaa);

         if(evMaa.cancelArmed)
         {
            DeleteHLineSegment("LVL_WAIT");
            DeleteHLineSegment("SL_WAIT");
            objChanged = true;
         }

         if(evMaa.armed)
         {
            color cLvl = (evMaa.armedDir == 1) ? InpColorBuy : InpColorSell;
            string txtLvl = isFrench ? StringFormat("Entrée si cassure : %s", DoubleToString(evMaa.armedLevel, _Digits))
                                     : StringFormat("Entry on break: %s", DoubleToString(evMaa.armedLevel, _Digits));
            string txtSL  = isFrench ? StringFormat("Stop prévu : %s", DoubleToString(evMaa.armedSL, _Digits))
                                     : StringFormat("Projected SL: %s", DoubleToString(evMaa.armedSL, _Digits));
            DrawHLineSegment("LVL_WAIT", evMaa.armedTime, cTime, evMaa.armedLevel, cLvl, STYLE_DOT, 1, txtLvl);
            DrawHLineSegment("SL_WAIT", evMaa.armedTime, cTime, evMaa.armedSL, clrGray, STYLE_DOT, 1, txtSL);
            objChanged = true;
         }

         if(evMaa.entry)
         {
            color cEntry = (evMaa.entryDir == 1) ? InpColorBuy : InpColorSell;
            string eTxt  = isFrench ? StringFormat("Achat %s", DoubleToString(evMaa.entryPrice, _Digits))
                                    : StringFormat("Buy %s", DoubleToString(evMaa.entryPrice, _Digits));
            double markPrice = (evMaa.entryDir == 1) ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
            int arrCode = (evMaa.entryDir == 1) ? 233 : 234;
            DrawSignal(StringFormat("TR_E_%I64d", (long)cTime), cTime, markPrice, arrCode, cEntry, eTxt, (evMaa.entryDir == 1), curATR);

            string slTag = StringFormat("SL_%I64d_0", (long)cTime);
            DrawHLineSegment(slTag, cTime, cTime, evMaa.entrySL, InpColorSL, STYLE_SOLID, 2, "Stop Loss");

            string slTxt = isFrench ? StringFormat("Stop %s", DoubleToString(evMaa.entrySL, _Digits))
                                    : StringFormat("SL %s", DoubleToString(evMaa.entrySL, _Digits));
            DrawCustomText(StringFormat("SL_TXT_%I64d", (long)cTime), cTime, evMaa.entrySL, slTxt, InpColorSL, (evMaa.entryDir == 1 ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER));

            DeleteHLineSegment("LVL_WAIT");
            DeleteHLineSegment("SL_WAIT");
            objChanged = true;
            ExportSignal("ENTRY", cTime, evMaa.entryDir, evMaa.entryPrice, evMaa.entrySL, 0.0, 0.0, 0, (i < rates_total - 1));
         }

         if(evMaa.slMoved)
         {
            // Close previous SL segment and start new one
            string prevSlTag = StringFormat("SL_%I64d_%d", (long)stMaa.entryTime, stMaa.slMoves - 1);
            datetime segStart = (g_maaStateHistory[i-1].slTime > 0) ? g_maaStateHistory[i-1].slTime : stMaa.entryTime;
            DrawHLineSegment(prevSlTag, segStart, cTime, g_maaStateHistory[i-1].slPrice, InpColorSL, STYLE_SOLID, 2, "Trailing SL");

            string newSlTag = StringFormat("SL_%I64d_%d", (long)stMaa.entryTime, stMaa.slMoves);
            DrawHLineSegment(newSlTag, cTime, cTime, evMaa.newSL, InpColorSL, STYLE_SOLID, 2, "Trailing SL");

            // Marker on candle
            double markPrice = (stMaa.dir == 1) ? (cLow - 0.3 * curATR) : (cHigh + 0.3 * curATR);
            string moveTxt = StringFormat("SL -> %s", DoubleToString(evMaa.newSL, _Digits));
            DrawSignal(StringFormat("SLM_%I64d", (long)cTime), cTime, markPrice, 159, clrDodgerBlue, moveTxt, (stMaa.dir == 1), curATR);
            objChanged = true;
            ExportSignal("SLMOVE", cTime, stMaa.dir, stMaa.entryPrice, evMaa.newSL, 0.0, 0.0, 0, (i < rates_total - 1));
         }

         if(evMaa.exit)
         {
            string sign = (evMaa.exitR > 0.0) ? "+" : "";
            string rStr = "";
            color cExit = clrDarkOrange;

            if(evMaa.exitReason == 1)
            {
               if(g_maaStateHistory[i-1].slMoves > 0)
               {
                  rStr = StringFormat("Trailing %s%.1fR", sign, evMaa.exitR);
                  cExit = (evMaa.exitR >= 0.0) ? clrLimeGreen : clrRed;
               }
               else
               {
                  rStr = StringFormat("Stop %s%.1fR", sign, evMaa.exitR);
                  cExit = clrRed;
               }
            }
            else if(evMaa.exitReason == 2)
            {
               string secLbl = isFrench ? StringFormat("Sécurité %d/%d", InpMA3, InpMA4)
                                        : StringFormat("Safety %d/%d", InpMA3, InpMA4);
               rStr = StringFormat("%s %s%.1fR", secLbl, sign, evMaa.exitR);
               cExit = clrDarkOrange;
            }

            double markPrice = (g_maaStateHistory[i-1].dir == 1) ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
            DrawSignal(StringFormat("TR_X_%I64d", (long)cTime), cTime, markPrice, 251, cExit, rStr, (g_maaStateHistory[i-1].dir == 1), curATR);

            string slTag = StringFormat("SL_%I64d_%d", (long)evMaa.entryTime, g_maaStateHistory[i-1].slMoves);
            datetime segStart = (g_maaStateHistory[i-1].slTime > 0) ? g_maaStateHistory[i-1].slTime : evMaa.entryTime;
            DrawHLineSegment(slTag, segStart, cTime, g_maaStateHistory[i-1].slPrice, InpColorSL, STYLE_SOLID, 2, "Trailing SL");

            objChanged = true;
            ExportSignal("EXIT", cTime, g_maaStateHistory[i-1].dir, g_maaStateHistory[i-1].entryPrice, g_maaStateHistory[i-1].slPrice, evMaa.exitPrice, evMaa.exitR, evMaa.exitReason, (i < rates_total - 1));
         }

         g_maaStateHistory[i] = stMaa;
      }

      g_stateHistory[i] = st;
   }

   // 1 & 2. Subwindow Status Line (Couleur = Ruban, Texte <= 63 caractères)
   VirtualTradeState curSt = g_stateHistory[rates_total - 1];
   int rSt = curSt.ribbonState;
   color statusColor = (rSt == 1) ? InpColorBull : ((rSt == -1) ? InpColorBear : InpColorNeutral);

   string ribbonTag = "";
   if(rSt == 1)       ribbonTag = isFrench ? "Haussier" : "Bullish";
   else if(rSt == -1) ribbonTag = isFrench ? "Baissier" : "Bearish";
   else               ribbonTag = isFrench ? "Orange" : "Orange";

   string fullStatusLine = "";

   if(InpTradeMode == MAA_MODE_TRAIL)
   {
      MAA_State curMaa = g_maaStateHistory[rates_total - 1];
      if(curMaa.active)
      {
         double curClose = close[rates_total - 1];
         double latentR  = (curClose - curMaa.entryPrice) * (double)curMaa.dir / curMaa.initialRisk;
         string signR    = (latentR > 0.0) ? "+" : "";
         string dirStr   = (curMaa.dir == 1) ? (isFrench ? "Achat" : "Buy") : (isFrench ? "Vente" : "Sell");
         string moveStr  = isFrench ? StringFormat("%d dépl.", curMaa.slMoves) : StringFormat("%d moves", curMaa.slMoves);
         fullStatusLine  = StringFormat("%s %s | SL %s | %s%.1fR | %s", dirStr, DoubleToString(curMaa.entryPrice, _Digits), DoubleToString(curMaa.slPrice, _Digits), signR, latentR, moveStr);
      }
      else if(curMaa.dirAlign != 0)
      {
         int k_last = rates_total - 1 - base_idx;
         double ma1_last = ma1[k_last];
         double ma2_last = ma2[k_last];
         bool inPullback = (ma1_last - ma2_last) * (double)curMaa.dirAlign < 0.0;

         if(curMaa.levelSet)
         {
            string dirStr = (curMaa.dirAlign == 1) ? (isFrench ? "Achat" : "Buy") : (isFrench ? "Vente" : "Sell");
            double projSL = ma4[k_last];
            fullStatusLine = isFrench
               ? StringFormat("%s si cassure %s | SL %s", dirStr, DoubleToString(curMaa.level, _Digits), DoubleToString(projSL, _Digits))
               : StringFormat("%s on break %s | SL %s", dirStr, DoubleToString(curMaa.level, _Digits), DoubleToString(projSL, _Digits));
         }
         else if(inPullback)
         {
            fullStatusLine = isFrench ? StringFormat("Pullback %d/%d en cours | %s", InpMA1, InpMA2, ribbonTag)
                                      : StringFormat("%d/%d pullback active | %s", InpMA1, InpMA2, ribbonTag);
         }
         else
         {
            fullStatusLine = isFrench ? StringFormat("Alignement strict | %s", ribbonTag)
                                      : StringFormat("Strict alignment | %s", ribbonTag);
         }
      }
      else
      {
         fullStatusLine = isFrench ? StringFormat("Attente alignement strict | %s", ribbonTag)
                                   : StringFormat("Waiting for strict alignment | %s", ribbonTag);
      }
   }
   else
   {
      if(curSt.tradeActive)
      {
         double curClose = close[rates_total - 1];
         double latentR  = (curClose - curSt.entryPrice) * (double)curSt.tradeDir / curSt.initialRisk;
         string signR    = (latentR > 0.0) ? "+" : "";
         if(curSt.tradeDir == 1)
         {
            fullStatusLine = isFrench
               ? StringFormat("Achat %s | SL %s | %s%.1fR | %s", DoubleToString(curSt.entryPrice, _Digits), DoubleToString(curSt.slPrice, _Digits), signR, latentR, ribbonTag)
               : StringFormat("Buy %s | SL %s | %s%.1fR | %s", DoubleToString(curSt.entryPrice, _Digits), DoubleToString(curSt.slPrice, _Digits), signR, latentR, ribbonTag);
         }
         else
         {
            fullStatusLine = isFrench
               ? StringFormat("Vente %s | SL %s | %s%.1fR | %s", DoubleToString(curSt.entryPrice, _Digits), DoubleToString(curSt.slPrice, _Digits), signR, latentR, ribbonTag)
               : StringFormat("Sell %s | SL %s | %s%.1fR | %s", DoubleToString(curSt.entryPrice, _Digits), DoubleToString(curSt.slPrice, _Digits), signR, latentR, ribbonTag);
         }
      }
      else if(curSt.armState != 0)
      {
         if(curSt.freezeLevel > 0.0)
         {
            double plannedSL = (ma3[rates_total - 1 - base_idx] + ma4[rates_total - 1 - base_idx]) / 2.0;
            if(curSt.armState == 1)
            {
               fullStatusLine = isFrench
                  ? StringFormat("Achat si cassure %s | SL %s | %s", DoubleToString(curSt.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits), ribbonTag)
                  : StringFormat("Buy on break %s | SL %s | %s", DoubleToString(curSt.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits), ribbonTag);
            }
            else
            {
               fullStatusLine = isFrench
                  ? StringFormat("Vente si cassure %s | SL %s | %s", DoubleToString(curSt.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits), ribbonTag)
                  : StringFormat("Sell on break %s | SL %s | %s", DoubleToString(curSt.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits), ribbonTag);
            }
         }
         else
         {
            if(curSt.armState == 1)
               fullStatusLine = isFrench ? StringFormat("Armé achat : attente pullback 5/20 | %s", ribbonTag)
                                         : StringFormat("Armed buy: waiting 5/20 pullback | %s", ribbonTag);
            else
               fullStatusLine = isFrench ? StringFormat("Armé vente : attente pullback 5/20 | %s", ribbonTag)
                                         : StringFormat("Armed sell: waiting 5/20 pullback | %s", ribbonTag);
         }
      }
      else
      {
         fullStatusLine = isFrench ? StringFormat("Attente alignement strict | %s", ribbonTag)
                                   : StringFormat("Waiting for strict alignment | %s", ribbonTag);
      }
   }

   RenderSubwindowStatus(fullStatusLine, statusColor);

   if(InpShowOnPrice && objChanged) ChartRedraw(0);

   // ==============================================================
   // CLOSED BAR LIFECYCLE ALERTS (ANTI-REPAINT)
   // ==============================================================
   if(InpAlerts && rates_total > 2 && prev_calculated > 0)
   {
      int lastClosedBar = rates_total - 2;
      datetime barTime  = time[lastClosedBar];

      if(barTime != lastAlertTime)
      {
         string alertMsg = "";

         if(InpTradeMode == MAA_MODE_TRAIL)
         {
            MAA_State stClosed = g_maaStateHistory[lastClosedBar];
            MAA_State stPrior  = g_maaStateHistory[lastClosedBar - 1];

            // 1. Entrée
            if(stClosed.active && !stPrior.active)
            {
               if(stClosed.dir == 1)
                  alertMsg = isFrench ? StringFormat("🟢 [%s] [%s] Signal ACHAT %s — stop %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.entryPrice, _Digits), DoubleToString(stClosed.slPrice, _Digits))
                                      : StringFormat("🟢 [%s] [%s] BUY Signal %s — SL %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.entryPrice, _Digits), DoubleToString(stClosed.slPrice, _Digits));
               else
                  alertMsg = isFrench ? StringFormat("🔴 [%s] [%s] Signal VENTE %s — stop %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.entryPrice, _Digits), DoubleToString(stClosed.slPrice, _Digits))
                                      : StringFormat("🔴 [%s] [%s] SELL Signal %s — SL %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.entryPrice, _Digits), DoubleToString(stClosed.slPrice, _Digits));
            }
            // 2. Sortie
            else if(!stClosed.active && stPrior.active)
            {
               string sign = (stClosed.exitR > 0.0) ? "+" : "";
               if(stClosed.exitReason == 1)
               {
                  if(stPrior.slMoves > 0)
                     alertMsg = isFrench ? StringFormat("🎯 [%s] [%s] Trailing stop touché %s%.1fR", _Symbol, EnumToString(_Period), sign, stClosed.exitR)
                                         : StringFormat("🎯 [%s] [%s] Trailing Stop Hit %s%.1fR", _Symbol, EnumToString(_Period), sign, stClosed.exitR);
                  else
                     alertMsg = isFrench ? StringFormat("❌ [%s] [%s] Stop initial touché %s%.1fR", _Symbol, EnumToString(_Period), sign, stClosed.exitR)
                                         : StringFormat("❌ [%s] [%s] Initial Stop Hit %s%.1fR", _Symbol, EnumToString(_Period), sign, stClosed.exitR);
               }
               else if(stClosed.exitReason == 2)
               {
                  alertMsg = isFrench ? StringFormat("🟠 [%s] [%s] Sortie sécurité croisement %d/%d %s%.1fR", _Symbol, EnumToString(_Period), InpMA3, InpMA4, sign, stClosed.exitR)
                                      : StringFormat("🟠 [%s] [%s] Safety exit %d/%d cross %s%.1fR", _Symbol, EnumToString(_Period), InpMA3, InpMA4, sign, stClosed.exitR);
               }
            }
            // 3. Déplacement du trailing SL
            else if(stClosed.active && stPrior.active && stClosed.slMoves > stPrior.slMoves)
            {
               alertMsg = isFrench ? StringFormat("🛡️ [%s] [%s] Trailing SL déplacé -> %s (%d déplacements)", _Symbol, EnumToString(_Period), DoubleToString(stClosed.slPrice, _Digits), stClosed.slMoves)
                                   : StringFormat("🛡️ [%s] [%s] Trailing SL moved -> %s (%d moves)", _Symbol, EnumToString(_Period), DoubleToString(stClosed.slPrice, _Digits), stClosed.slMoves);
            }
            // 4. Niveau armé figé
            else if(stClosed.levelSet && !stPrior.levelSet && !stClosed.active)
            {
               double projSL = ma4[lastClosedBar - base_idx];
               if(stClosed.dirAlign == 1)
                  alertMsg = isFrench ? StringFormat("🎯 [%s] [%s] Entrée ACHAT si cassure de %s, stop prévu %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.level, _Digits), DoubleToString(projSL, _Digits))
                                      : StringFormat("🎯 [%s] [%s] BUY entry on break of %s, projected SL %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.level, _Digits), DoubleToString(projSL, _Digits));
               else if(stClosed.dirAlign == -1)
                  alertMsg = isFrench ? StringFormat("🎯 [%s] [%s] Entrée VENTE si cassure de %s, stop prévu %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.level, _Digits), DoubleToString(projSL, _Digits))
                                      : StringFormat("🎯 [%s] [%s] SELL entry on break of %s, projected SL %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.level, _Digits), DoubleToString(projSL, _Digits));
            }
         }
         else
         {
            VirtualTradeState stClosed = g_stateHistory[lastClosedBar];
            VirtualTradeState stPrior  = g_stateHistory[lastClosedBar - 1];

            if(stClosed.tradeActive && !stPrior.tradeActive)
            {
               if(stClosed.tradeDir == 1)
                  alertMsg = isFrench ? StringFormat("🟢 [%s] [%s] Signal ACHAT %s — stop %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.entryPrice, _Digits), DoubleToString(stClosed.slPrice, _Digits))
                                      : StringFormat("🟢 [%s] [%s] BUY Signal %s — SL %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.entryPrice, _Digits), DoubleToString(stClosed.slPrice, _Digits));
               else
                  alertMsg = isFrench ? StringFormat("🔴 [%s] [%s] Signal VENTE %s — stop %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.entryPrice, _Digits), DoubleToString(stClosed.slPrice, _Digits))
                                      : StringFormat("🔴 [%s] [%s] SELL Signal %s — SL %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.entryPrice, _Digits), DoubleToString(stClosed.slPrice, _Digits));
            }
            else if(stClosed.armState != 0 && stPrior.armState == 0 && !stClosed.tradeActive)
            {
               if(stClosed.armState == 1)
                  alertMsg = isFrench ? StringFormat("🔔 [%s] [%s] Alignement strict haussier : attente du pullback 5/20", _Symbol, EnumToString(_Period))
                                      : StringFormat("🔔 [%s] [%s] Strict Bullish Alignment: waiting for 5/20 pullback", _Symbol, EnumToString(_Period));
               else
                  alertMsg = isFrench ? StringFormat("🔔 [%s] [%s] Alignement strict baissier : attente du pullback 5/20", _Symbol, EnumToString(_Period))
                                      : StringFormat("🔔 [%s] [%s] Strict Bearish Alignment: waiting for 5/20 pullback", _Symbol, EnumToString(_Period));
            }
            else if(stClosed.freezeLevel > 0.0 && stPrior.freezeLevel == 0.0 && !stClosed.tradeActive)
            {
               double plannedSL = (ma3[lastClosedBar - base_idx] + ma4[lastClosedBar - base_idx]) / 2.0;
               if(stClosed.armState == 1)
                  alertMsg = isFrench ? StringFormat("🎯 [%s] [%s] Pullback 5/20 : entrée achat si cassure de %s, stop prévu %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits))
                                      : StringFormat("🎯 [%s] [%s] 5/20 Pullback: buy entry on break of %s, projected SL %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits));
               else
                  alertMsg = isFrench ? StringFormat("🎯 [%s] [%s] Pullback 5/20 : entrée vente si cassure de %s, stop prévu %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits))
                                      : StringFormat("🎯 [%s] [%s] 5/20 Pullback: sell entry on break of %s, projected SL %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits));
            }
            else if(!stClosed.tradeActive && stPrior.tradeActive)
            {
               bool slTriggered = (stPrior.tradeDir == 1) ? (low[lastClosedBar] <= stPrior.slPrice) : (high[lastClosedBar] >= stPrior.slPrice);
               if(slTriggered)
               {
                  double exitP = (stPrior.tradeDir == 1) ? MathMin(open[lastClosedBar], stPrior.slPrice) : MathMax(open[lastClosedBar], stPrior.slPrice);
                  double rRes  = (exitP - stPrior.entryPrice) * (double)stPrior.tradeDir / stPrior.initialRisk;
                  alertMsg = isFrench ? StringFormat("❌ [%s] [%s] Stop touché %.1fR", _Symbol, EnumToString(_Period), rRes)
                                      : StringFormat("❌ [%s] [%s] Stop Loss Hit %.1fR", _Symbol, EnumToString(_Period), rRes);
               }
               else
               {
                  double exitP = close[lastClosedBar];
                  double rRes  = (exitP - stPrior.entryPrice) * (double)stPrior.tradeDir / stPrior.initialRisk;
                  string sign  = (rRes > 0.0) ? "+" : "";

                  int k_closed = lastClosedBar - base_idx;
                  bool byCross = (stPrior.tradeDir == 1) ? (ma3[k_closed] < ma4[k_closed]) : (ma3[k_closed] > ma4[k_closed]);
                  string causeStr = byCross ? (isFrench ? StringFormat("croisement %d / %d", InpMA3, InpMA4) : StringFormat("%d / %d cross", InpMA3, InpMA4))
                                            : (isFrench ? "pullback profond" : "deep pullback");

                  alertMsg = isFrench ? StringFormat("🟠 [%s] [%s] Sortie (%s) %s%.1fR", _Symbol, EnumToString(_Period), causeStr, sign, rRes)
                                      : StringFormat("🟠 [%s] [%s] Exit (%s) %s%.1fR", _Symbol, EnumToString(_Period), causeStr, sign, rRes);
               }
            }
            else if(stClosed.ribbonState != stPrior.ribbonState && (stClosed.ribbonState == 1 || stClosed.ribbonState == -1))
            {
               int k_prev = lastClosedBar - 1 - base_idx;
               if(k_prev < 0) k_prev = 0;
               bool isCross = (stClosed.ribbonState == 1) ? (ma3[k_prev] <= ma4[k_prev]) : (ma3[k_prev] >= ma4[k_prev]);
               string typeStr = isCross ? (isFrench ? StringFormat("croisement %d", InpMA3) : StringFormat("%d cross", InpMA3)) : "continuation";

               if(stClosed.ribbonState == 1)
                  alertMsg = isFrench ? StringFormat("🟢 [%s] [%s] Début de phase HAUSSIÈRE — %s", _Symbol, EnumToString(_Period), typeStr)
                                      : StringFormat("🟢 [%s] [%s] Bullish Phase Start — %s", _Symbol, EnumToString(_Period), typeStr);
               else
                  alertMsg = isFrench ? StringFormat("🔴 [%s] [%s] Début de phase BAISSIÈRE — %s", _Symbol, EnumToString(_Period), typeStr)
                                      : StringFormat("🔴 [%s] [%s] Bearish Phase Start — %s", _Symbol, EnumToString(_Period), typeStr);
            }
         }

         if(alertMsg != "")
         {
            lastAlertTime = barTime;
            Alert(alertMsg);
            if(InpEnablePush) SendNotification(alertMsg);
         }
      }
   }

   return rates_total;
}
//+------------------------------------------------------------------+
