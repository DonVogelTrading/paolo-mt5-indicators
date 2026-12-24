//+------------------------------------------------------------------+
//|                                    Paolo_Polarity_Alignment.mq5 |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"
#property version   "1.10"
#property indicator_separate_window

#property indicator_minimum 0.0
#property indicator_maximum 2.4

#property indicator_buffers 13
#property indicator_plots   6

//--- Plot 1: Polarity Ribbon (Top Band 1.1 -> 1.5)
#property indicator_label1  "Polarity Ribbon"
#property indicator_type1   DRAW_COLOR_HISTOGRAM2
#property indicator_color1  clrCrimson, clrLimeGreen, clrDimGray
#property indicator_style1  STYLE_SOLID
#property indicator_width1  4

//--- Plot 2: Alignment Ribbon (Middle Band 0.5 -> 0.9)
#property indicator_label2  "Alignment Ribbon"
#property indicator_type2   DRAW_COLOR_HISTOGRAM2
#property indicator_color2  clrLimeGreen, clrCrimson, clrOrange
#property indicator_style2  STYLE_SOLID
#property indicator_width2  4

//--- Plot 3: Macro Trend Lock Ribbon (Bottom Band 0.0 -> 0.4)
#property indicator_label3  "Macro Lock Ribbon"
#property indicator_type3   DRAW_COLOR_HISTOGRAM2
#property indicator_color3  clrLimeGreen, clrCrimson, clrDimGray
#property indicator_style3  STYLE_SOLID
#property indicator_width3  4

//--- Plot 4: Macro Unlock Marker
#property indicator_label4  "Macro Unlock Marker"
#property indicator_type4   DRAW_ARROW
#property indicator_style4  STYLE_SOLID
#property indicator_width4  2

//--- Plot 5: Alignment Start: 1280 cross
#property indicator_label5  "Alignment: 1280 cross"
#property indicator_type5   DRAW_ARROW
#property indicator_style5  STYLE_SOLID
#property indicator_width5  2

//--- Plot 6: Alignment Start: continuation
#property indicator_label6  "Alignment: continuation"
#property indicator_type6   DRAW_ARROW
#property indicator_style6  STYLE_SOLID
#property indicator_width6  2

#include <Paolo/PolarityAlignmentEngine.mqh>

//+------------------------------------------------------------------+
//| Enums                                                            |
//+------------------------------------------------------------------+
enum ENUM_APP_LANG
{
   LANG_AUTO = 0, // Auto (Terminal Language)
   LANG_EN   = 1, // English
   LANG_FR   = 2  // Français
};

//+------------------------------------------------------------------+
//| Input Parameters                                                 |
//+------------------------------------------------------------------+
input group "=== 0. Langue / Language ==="
input ENUM_APP_LANG      InpLanguage            = LANG_AUTO;    // Langue / Language (Auto/EN/FR)

input group "=== 1. Moyennes Mobiles / Moving Averages ==="
input int                InpFast                = 5;            // MM Rapide Entrée / Fast Entry MA (5)
input int                InpSignal              = 20;           // MM Signal & Polarité / Signal & Polarity MA (20)
input int                InpMA1                 = 80;           // Période MM 1 / MA 1 Period (80)
input int                InpMA2                 = 320;          // Période MM 2 / MA 2 Period (320)
input int                InpMA3                 = 1280;         // Période MM 3 / MA 3 Period (1280)
input int                InpMA4                 = 5120;         // Période MM 4 / MA 4 Period (5120)
input int                InpFilterMA            = 81920;        // Période Filtre Polarité / Filter MA (81920)
input ENUM_MA_METHOD     InpMAMethod            = MODE_SMA;     // Méthode des MM / MA Method
input ENUM_APPLIED_PRICE InpPrice               = PRICE_CLOSE;  // Prix appliqué / Applied Price

input group "=== 2. Système 1 : Polarité / System 1: Polarity ==="
input bool               InpShowPOL             = true;         // [✔] Afficher Système Polarité / Show Polarity
input ENUM_TRADE_DIR     InpDirectionPOL        = DIR_BOTH;     // Direction autorisée POL / Allowed POL Direction
input ENUM_FILTER_MODE   InpFilterMode          = FILTER_AUTO;  // Filtre MM81920 / Macro Trend Lock Mode
input int                InpCloudMA             = 20480;        // MM du cloud hybride / Hybrid cloud MA (20480)
input int                InpHybridSlope         = 1280;         // Pente MM5120 sur N bougies / MA5120 slope bars (1280)
input bool               InpShowUnlockMark      = true;         // [✔] Marqueur déverrouillage macro / Show Unlock Mark
input color              InpColorUnlock         = clrGold;      // Couleur déverrouillage macro / Unlock Color
input bool               InpEnablePOL1A         = true;         // [✔] Activer POL1-A / Enable POL1-A
input bool               InpEnablePOL1B         = true;         // [✔] Activer POL1-B / Enable POL1-B
input bool               InpEnablePOL2          = true;         // [✔] Activer POL2 / Enable POL2
input ENUM_POL1B_EXIT    InpPOL1BExit           = POL1B_EXIT_POLARITY; // Sortie POL1-B / POL1-B exit (Polarité ou croisement MM1280/MM5120)
input double             InpMinSLPercent        = 0.15;         // Distance SL min (% du prix) / Min SL Dist (%)
input color              InpColorPol1ABuy       = clrDodgerBlue;// Couleur POL1-A Achat / POL1-A Buy Color
input color              InpColorPol1ASell      = clrOrangeRed; // Couleur POL1-A Vente / POL1-A Sell Color
input color              InpColorPol1BBuy       = clrDeepSkyBlue;// Couleur POL1-B Achat / POL1-B Buy Color
input color              InpColorPol1BSell      = clrTomato;    // Couleur POL1-B Vente / POL1-B Sell Color
input color              InpColorPol2Buy        = clrLimeGreen; // Couleur POL2 Achat / POL2 Buy Color
input color              InpColorPol2Sell       = clrMagenta;   // Couleur POL2 Vente / POL2 Sell Color

input group "=== 3. Système 2 : Alignement / System 2: Alignment ==="
input bool               InpShowAliRibbon       = true;         // [✔] Afficher le ruban Alignement / Show Alignment ribbon
input bool               InpShowAliSignals      = false;        // [ ] Afficher les signaux ALI / Show ALI signals
input ENUM_TRADE_DIR     InpDirectionALI        = DIR_BOTH;     // Direction autorisée ALI / Allowed ALI Direction
input color              InpColorAliBuy         = clrLime;      // Couleur ALI Achat / ALI Buy Color
input color              InpColorAliSell        = clrCrimson;   // Couleur ALI Vente / ALI Sell Color
input bool               InpShowAlignMarks      = false;        // [ ] Afficher marqueurs alignement dans sous-fenêtre
input color              InpColorCross          = clrDodgerBlue;// Couleur croisement 1280 / 1280 cross color
input color              InpColorCont           = clrMagenta;   // Couleur continuation / Continuation color

input group "=== 4. Télémétrie Graphique / Chart Telemetry ==="
input int                InpPriceMarkSize       = 5;            // Taille marqueurs bougies / Candle marker size
input double             InpPriceMarkOffsetATR  = 0.5;          // Écart bougie en ATR(14) / Candle offset in ATR
input bool               InpPriceLabel          = true;         // Étiquettes de prix / Price text labels
input int                InpPriceLabelSize      = 9;            // Taille police étiquettes / Label font size
input bool               InpPriceVLine          = true;         // Lignes verticales de signal / Vertical lines
input bool               InpShowStatusLines     = true;         // [✔] Afficher les 2 lignes d'état en sous-fenêtre
input int                InpStatusFontSize      = 9;            // Taille police de l'état / Status font size

input group "=== 5. Alertes / Alerts ==="
input bool               InpAlertMacro          = false;        // [ ] Déverrouillage tendance longue (MACRO) / Macro unlock
input bool               InpAlertPolarity       = false;        // [ ] Changement de polarité / Polarity change
input bool               InpAlertPOL1           = false;        // [ ] POL1-A/B : signaux et sorties / POL1 signals & exits
input bool               InpAlertPOL2           = false;        // [ ] POL2 : signaux et sorties / POL2 signals & exits
input bool               InpAlertALI            = false;        // [ ] ALI : signaux et sorties (si InpShowAliSignals) / ALI signals & exits
input bool               InpAlertPerfect        = true;         // [✔] Alignement parfait 80→81920 / Perfect alignment
input bool               InpAlertPerfectPB      = true;         // [✔] Pullback 20/80 + breakout (alignement parfait) / Pullback & breakout
input bool               InpAlertPopup          = true;         // [✔] Canal : pop-up & son sur le PC / Channel: PC pop-up & sound
input bool               InpEnablePush          = false;        // [ ] Canal : notification push téléphone / Channel: mobile push

input group "=== 6. Debug & Export ==="
input bool               InpDebugExport         = false;        // [ ] Exporter signaux dans PPA_signals.csv / Export signals

//+------------------------------------------------------------------+
//| Indicator Buffers                                                |
//+------------------------------------------------------------------+
double BufferPolLow[];
double BufferPolHigh[];
double BufferPolColor[];
double BufferAliLow[];
double BufferAliHigh[];
double BufferAliColor[];
double BufferLockLow[];
double BufferLockHigh[];
double BufferLockColor[];
double BufferUnlock[];
double BufferCross1280[];
double BufferContinuation[];
double BufferAliHold[];

int      h_fast, h_sig, h_ma1, h_ma2, h_ma3, h_ma4, h_filt, h_atr;
int      h_mid = INVALID_HANDLE;   // MM20480 du cloud hybride
bool     isFrench = false;
bool     firstRun = true;
datetime lastAlertTime = 0;
datetime lastPerfectAlertTime = 0;
string   objPrefix = "";
static bool g_warnedHistory = false;

int      g_perfDir = 0;
bool     g_pbActive = false;
double   g_pbExt = 0.0;

FullState g_stateHistory[];
int       g_debugFileHandle = INVALID_HANDLE;
datetime  g_lastExportBarTime = 0;
string    g_exportedKeysThisBar[];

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
//| Alert Dispatcher Helper                                          |
//+------------------------------------------------------------------+
void SendPaoloAlert(const string msg)
{
   if(InpAlertPopup) Alert(msg);
   if(InpEnablePush) SendNotification(msg);
}

//+------------------------------------------------------------------+
//| Graphic Helpers (Window 0 & Subwindow)                           |
//+------------------------------------------------------------------+
bool DrawSignal(string tag, datetime t, double price, int arrowCode, color c, string text, bool below, double curATR)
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

   if(InpPriceLabel)
   {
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
   }
   return true;
}

bool DrawPriceVLine(string tag, datetime t, color c)
{
   string name = objPrefix + tag;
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
      ObjectSetInteger(0, name, OBJPROP_COLOR, c); // Consistance couleur SL
   }
}

void PerfectStep(int i, double v20, double v80, double v320, double v1280, double v5120, double v20480, double v81920,
                 const double &high[], const double &low[], bool sendAlerts)
{
   bool validMAs = (v20 > 0.0 && v20 != EMPTY_VALUE &&
                    v80 > 0.0 && v80 != EMPTY_VALUE &&
                    v320 > 0.0 && v320 != EMPTY_VALUE &&
                    v1280 > 0.0 && v1280 != EMPTY_VALUE &&
                    v5120 > 0.0 && v5120 != EMPTY_VALUE &&
                    v20480 > 0.0 && v20480 != EMPTY_VALUE &&
                    v81920 > 0.0 && v81920 != EMPTY_VALUE);

   if(!validMAs) return;

   int perfectDir = 0;
   if(v80 > v320 && v320 > v1280 && v1280 > v5120 && v5120 > v20480 && v20480 > v81920)
      perfectDir = 1;
   else if(v80 < v320 && v320 < v1280 && v1280 < v5120 && v5120 < v20480 && v20480 < v81920)
      perfectDir = -1;

   string tfStr = EnumToString(_Period);

   // Début d'épisode
   if(g_perfDir == 0 && perfectDir != 0)
   {
      g_perfDir = perfectDir;
      g_pbActive = false;
      g_pbExt = (g_perfDir == 1) ? high[i] : low[i];

      if(sendAlerts && InpAlertPerfect)
      {
         string msg = isFrench ? StringFormat("[ALIGNEMENT PARFAIT] 80→81920 %s [%s] [%s]", (g_perfDir == 1 ? "ACHAT" : "VENTE"), _Symbol, tfStr)
                               : StringFormat("[PERFECT ALIGNMENT] 80→81920 %s [%s] [%s]", (g_perfDir == 1 ? "BUY" : "SELL"), _Symbol, tfStr);
         SendPaoloAlert(msg);
      }
   }
   // Fin d'épisode : MM80 croise MM1280 contre l'alignement
   else if(g_perfDir != 0 && (v80 - v1280) * (double)g_perfDir < 0.0)
   {
      g_perfDir = 0;
      g_pbActive = false;
      g_pbExt = 0.0;
   }

   // Suivi et pullback pendant un épisode actif
   if(g_perfDir != 0)
   {
      if(!g_pbActive)
      {
         // Suivi de l'extrême avant pullback
         if(g_perfDir == 1)
         {
            if(high[i] > g_pbExt) g_pbExt = high[i];
         }
         else
         {
            if(low[i] < g_pbExt) g_pbExt = low[i];
         }

         // Détection de pullback MM20 / MM80
         if((v20 - v80) * (double)g_perfDir < 0.0)
         {
            g_pbActive = true;

            if(sendAlerts && InpAlertPerfectPB)
            {
               string msg = isFrench ? StringFormat("[PULLBACK 20/80] %s – niveau breakout : %s [%s] [%s]",
                                                    (g_perfDir == 1 ? "ACHAT" : "VENTE"),
                                                    DoubleToString(g_pbExt, _Digits), _Symbol, tfStr)
                                     : StringFormat("[PULLBACK 20/80] %s – breakout level : %s [%s] [%s]",
                                                    (g_perfDir == 1 ? "BUY" : "SELL"),
                                                    DoubleToString(g_pbExt, _Digits), _Symbol, tfStr);
               SendPaoloAlert(msg);
            }
         }
      }
      else
      {
         // Breakout : 20 revenue du bon côté de la 80, alignement 80->81920 toujours valide dans le même sens, et franchissement de l'extrême
         bool recross2080 = ((v20 - v80) * (double)g_perfDir > 0.0);
         bool stillAligned = (perfectDir == g_perfDir);
         bool priceBreak   = (g_perfDir == 1 && high[i] > g_pbExt) ||
                             (g_perfDir == -1 && low[i] < g_pbExt);

         if(recross2080 && stillAligned && priceBreak)
         {
            if(sendAlerts && InpAlertPerfectPB)
            {
               double stopSL = v320;
               double minDist = (InpMinSLPercent / 100.0) * g_pbExt;
               if(MathAbs(g_pbExt - stopSL) < minDist)
               {
                  stopSL = (g_perfDir == 1) ? (g_pbExt - minDist) : (g_pbExt + minDist);
               }

               string msg = isFrench ? StringFormat("[BREAKOUT] %s au-delà de %s – stop MM320 : %s – sortie : 80 croise 1280 [%s] [%s]",
                                                    (g_perfDir == 1 ? "ACHAT" : "VENTE"),
                                                    DoubleToString(g_pbExt, _Digits),
                                                    DoubleToString(stopSL, _Digits),
                                                    _Symbol, tfStr)
                                     : StringFormat("[BREAKOUT] %s beyond %s – stop MA320 : %s – exit : 80 crosses 1280 [%s] [%s]",
                                                    (g_perfDir == 1 ? "BUY" : "SELL"),
                                                    DoubleToString(g_pbExt, _Digits),
                                                    DoubleToString(stopSL, _Digits),
                                                    _Symbol, tfStr);
               SendPaoloAlert(msg);
            }

            g_pbActive = false;
            g_pbExt = (g_perfDir == 1) ? high[i] : low[i];
         }
      }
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

void RenderStackedStatus(string line1, string line2, color c1, color c2)
{
   string name1 = objPrefix + "STATUS_L1";
   string name2 = objPrefix + "STATUS_L2";

   if(!InpShowStatusLines)
   {
      ObjectDelete(0, name1);
      ObjectDelete(0, name2);
      return;
   }

   int subwin = ChartWindowFind();
   if(subwin < 0) subwin = 1;

   int w1 = ObjectFind(0, name1);
   if(w1 >= 0 && w1 != subwin) ObjectDelete(0, name1);
   int w2 = ObjectFind(0, name2);
   if(w2 >= 0 && w2 != subwin) ObjectDelete(0, name2);

   // Truncate safely <= 63 chars
   string t1 = line1;
   if(StringLen(t1) > 63) t1 = StringSubstr(t1, 0, 63);
   string t2 = line2;
   if(StringLen(t2) > 63) t2 = StringSubstr(t2, 0, 63);

   if(ObjectFind(0, name1) < 0)
   {
      ObjectCreate(0, name1, OBJ_LABEL, subwin, 0, 0);
      ObjectSetInteger(0, name1, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, name1, OBJPROP_ANCHOR, ANCHOR_RIGHT_UPPER);
      ObjectSetInteger(0, name1, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, name1, OBJPROP_YDISTANCE, 4);
      ObjectSetString(0,  name1, OBJPROP_FONT, "Segoe UI");
      ObjectSetInteger(0, name1, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name1, OBJPROP_HIDDEN, true);
   }
   ObjectSetString(0,  name1, OBJPROP_TEXT, t1);
   ObjectSetInteger(0, name1, OBJPROP_FONTSIZE, InpStatusFontSize);
   ObjectSetInteger(0, name1, OBJPROP_COLOR, c1);

   if(ObjectFind(0, name2) < 0)
   {
      ObjectCreate(0, name2, OBJ_LABEL, subwin, 0, 0);
      ObjectSetInteger(0, name2, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, name2, OBJPROP_ANCHOR, ANCHOR_RIGHT_UPPER);
      ObjectSetInteger(0, name2, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, name2, OBJPROP_YDISTANCE, 20);
      ObjectSetString(0,  name2, OBJPROP_FONT, "Segoe UI");
      ObjectSetInteger(0, name2, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name2, OBJPROP_HIDDEN, true);
   }
   ObjectSetString(0,  name2, OBJPROP_TEXT, t2);
   ObjectSetInteger(0, name2, OBJPROP_FONTSIZE, InpStatusFontSize);
   ObjectSetInteger(0, name2, OBJPROP_COLOR, c2);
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

   objPrefix = StringFormat("PPA_%d_%d_%d_%d_", InpMA1, InpMA2, InpMA3, InpMA4);

   SetIndexBuffer(0,  BufferPolLow,       INDICATOR_DATA);
   SetIndexBuffer(1,  BufferPolHigh,      INDICATOR_DATA);
   SetIndexBuffer(2,  BufferPolColor,     INDICATOR_COLOR_INDEX);
   SetIndexBuffer(3,  BufferAliLow,       INDICATOR_DATA);
   SetIndexBuffer(4,  BufferAliHigh,      INDICATOR_DATA);
   SetIndexBuffer(5,  BufferAliColor,     INDICATOR_COLOR_INDEX);
   SetIndexBuffer(6,  BufferLockLow,      INDICATOR_DATA);
   SetIndexBuffer(7,  BufferLockHigh,     INDICATOR_DATA);
   SetIndexBuffer(8,  BufferLockColor,    INDICATOR_COLOR_INDEX);
   SetIndexBuffer(9,  BufferUnlock,       INDICATOR_DATA);
   SetIndexBuffer(10, BufferCross1280,    INDICATOR_DATA);
   SetIndexBuffer(11, BufferContinuation, INDICATOR_DATA);
   SetIndexBuffer(12, BufferAliHold,      INDICATOR_CALCULATIONS);

   // Plot 1: Polarity Ribbon (1.1 -> 1.5)
   PlotIndexSetInteger(0, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, clrCrimson);   // Bearish
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, clrLimeGreen); // Bullish
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 2, clrDimGray);   // Undefined
   PlotIndexSetDouble(0,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 2: Alignment Ribbon (0.5 -> 0.9)
   PlotIndexSetInteger(1, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 0, clrLimeGreen); // Bullish
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 1, clrCrimson);   // Bearish
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 2, clrOrange);    // Neutral
   PlotIndexSetDouble(1,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 3: Macro Trend Lock Ribbon (0.0 -> 0.4)
   PlotIndexSetInteger(2, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, 0, clrLimeGreen); // Unlocked Bullish
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, 1, clrCrimson);   // Unlocked Bearish
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, 2, clrDimGray);   // Locked / Disabled
   PlotIndexSetDouble(2,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 4: Macro Unlock Marker
   PlotIndexSetInteger(3, PLOT_DRAW_TYPE, InpShowUnlockMark ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(3, PLOT_ARROW, 233);
   PlotIndexSetInteger(3, PLOT_LINE_COLOR, InpColorUnlock);
   PlotIndexSetInteger(3, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(3,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 5: Alignment Start: 1280 cross
   PlotIndexSetInteger(4, PLOT_DRAW_TYPE, InpShowAlignMarks ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(4, PLOT_ARROW, 117);
   PlotIndexSetInteger(4, PLOT_LINE_COLOR, InpColorCross);
   PlotIndexSetInteger(4, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(4,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 6: Alignment Start: continuation
   PlotIndexSetInteger(5, PLOT_DRAW_TYPE, InpShowAlignMarks ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(5, PLOT_ARROW, 159);
   PlotIndexSetInteger(5, PLOT_LINE_COLOR, InpColorCont);
   PlotIndexSetInteger(5, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(5,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   int maxMA = MathMax(MathMax(InpMA1, InpMA2), MathMax(InpMA3, InpMA4));
   for(int p = 0; p < 6; p++)
      PlotIndexSetInteger(p, PLOT_DRAW_BEGIN, maxMA);

   IndicatorSetInteger(INDICATOR_LEVELS, 0);

   string shortName = StringFormat("Paolo Polarity + Alignment (moteur %s)", PPA_ENGINE_VERSION);
   IndicatorSetString(INDICATOR_SHORTNAME, shortName);

   PlotIndexSetString(0, PLOT_LABEL, isFrench ? "Ruban Polarité (1.1-1.5)" : "Polarity Ribbon (1.1-1.5)");
   PlotIndexSetString(1, PLOT_LABEL, isFrench ? "Ruban Alignement (0.5-0.9)" : "Alignment Ribbon (0.5-0.9)");
   PlotIndexSetString(2, PLOT_LABEL, isFrench ? "Ruban Verrou Macro (0.0-0.4)" : "Macro Lock Ribbon (0.0-0.4)");
   PlotIndexSetString(3, PLOT_LABEL, isFrench ? "Déverrouillage Macro (1280/5120)" : "Macro Unlock (1280/5120)");
   PlotIndexSetString(4, PLOT_LABEL, isFrench ? "Alignement : croisement 1280" : "Alignment: 1280 cross");
   PlotIndexSetString(5, PLOT_LABEL, isFrench ? "Alignement : continuation" : "Alignment: continuation");

   h_fast   = iMA(_Symbol, _Period, InpFast,     0, InpMAMethod, InpPrice);
   h_sig    = iMA(_Symbol, _Period, InpSignal,   0, InpMAMethod, InpPrice);
   h_ma1    = iMA(_Symbol, _Period, InpMA1,      0, InpMAMethod, InpPrice);
   h_ma2    = iMA(_Symbol, _Period, InpMA2,      0, InpMAMethod, InpPrice);
   h_ma3    = iMA(_Symbol, _Period, InpMA3,      0, InpMAMethod, InpPrice);
   h_ma4    = iMA(_Symbol, _Period, InpMA4,      0, InpMAMethod, InpPrice);
   h_filt   = iMA(_Symbol, _Period, InpFilterMA, 0, InpMAMethod, InpPrice);
   h_mid    = iMA(_Symbol, _Period, InpCloudMA,  0, InpMAMethod, InpPrice);
   h_atr    = iATR(_Symbol, _Period, 14);

   if(h_fast == INVALID_HANDLE || h_sig == INVALID_HANDLE || h_ma1 == INVALID_HANDLE || 
      h_ma2 == INVALID_HANDLE || h_ma3 == INVALID_HANDLE || h_ma4 == INVALID_HANDLE || 
      h_filt == INVALID_HANDLE || h_mid == INVALID_HANDLE || h_atr == INVALID_HANDLE)
   {
      Print(isFrench ? "Erreur initialisation handles MA." : "Failed to initialize MA handles.");
      return INIT_FAILED;
   }

   return INIT_SUCCEEDED;
}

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
      g_debugFileHandle = FileOpen("PPA_signals.csv", FILE_WRITE|FILE_CSV|FILE_ANSI, ',');
      if(g_debugFileHandle != INVALID_HANDLE)
         FileWrite(g_debugFileHandle, "Time", "Action", "Type", "Direction", "EntryPrice", "SLPrice", "ExitPrice", "R");
   }
}

void ExportSignal(const string action, datetime t, int type, int dir, double entryP, double slP, double exitP, double rVal, bool isClosed)
{
   if(!InpDebugExport || !isClosed) return;

   if(t < g_lastExportBarTime) return;

   string key = StringFormat("%s|%s|%d|%d|%.5f|%.5f|%.5f|%.2f",
                             TimeToString(t, TIME_DATE|TIME_MINUTES), action, type, dir, entryP, slP, exitP, rVal);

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
      g_debugFileHandle = FileOpen("PPA_signals.csv", FILE_WRITE|FILE_CSV|FILE_ANSI, ',');
      if(g_debugFileHandle != INVALID_HANDLE)
         FileWrite(g_debugFileHandle, "Time", "Action", "Type", "Direction", "EntryPrice", "SLPrice", "ExitPrice", "R");
   }
   if(g_debugFileHandle != INVALID_HANDLE)
   {
      string sType = (type == 1 ? "POL1-A" : (type == 2 ? "POL1-B" : (type == 3 ? "POL2" : "ALI")));
      string sDir  = (dir == 1 ? "BUY" : "SELL");
      FileWrite(g_debugFileHandle, TimeToString(t, TIME_DATE|TIME_MINUTES), action, sType, sDir,
                DoubleToString(entryP, _Digits), DoubleToString(slP, _Digits),
                DoubleToString(exitP, _Digits), DoubleToString(rVal, 2));
      FileFlush(g_debugFileHandle);
   }
}

void OnDeinit(const int reason)
{
   if(g_debugFileHandle != INVALID_HANDLE)
   {
      FileClose(g_debugFileHandle);
      g_debugFileHandle = INVALID_HANDLE;
   }
   IndicatorRelease(h_fast);
   IndicatorRelease(h_sig);
   IndicatorRelease(h_ma1);
   IndicatorRelease(h_ma2);
   IndicatorRelease(h_ma3);
   IndicatorRelease(h_ma4);
   IndicatorRelease(h_filt);
   if(h_mid != INVALID_HANDLE) IndicatorRelease(h_mid);
   IndicatorRelease(h_atr);
   ObjectsDeleteAll(0, objPrefix);
}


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

   if(BarsCalculated(h_fast) < rates_total || BarsCalculated(h_sig) < rates_total ||
      BarsCalculated(h_ma1) < rates_total || BarsCalculated(h_ma2) < rates_total ||
      BarsCalculated(h_ma3) < rates_total || BarsCalculated(h_ma4) < rates_total ||
      BarsCalculated(h_atr) < rates_total)
      return 0;

   bool filterActive = (InpFilterMode == FILTER_ON || (InpFilterMode == FILTER_AUTO && _Period == PERIOD_M1));

   // Avertissement historique insuffisant pour la MM81920
   bool hasEnoughHistory = (rates_total >= InpFilterMA + 10);
   if(filterActive && !hasEnoughHistory)
   {
      if(!g_warnedHistory)
      {
         Print(isFrench ? "MACRO: historique insuffisant (81920 bougies requises)"
                        : "MACRO: not enough history (81920 bars required)");
         g_warnedHistory = true;
      }
   }

   if(filterActive && hasEnoughHistory)
   {
      if(BarsCalculated(h_filt) < rates_total) return 0;
      if(BarsCalculated(h_mid) < rates_total)  return 0;
   }

   if(firstRun)
   {
      if(rates_total > 2)
      {
         lastAlertTime = time[rates_total - 2];
         lastPerfectAlertTime = time[rates_total - 2];
      }
      firstRun = false;
   }

   int start = (prev_calculated == 0) ? 0 : prev_calculated - 1;
   int to_copy = (prev_calculated == 0) ? rates_total : (rates_total - start + 2);
   if(to_copy > rates_total) to_copy = rates_total;

   double mF[], mS[], a1[], a2[], a3[], a4[], mFilt[], atr[];
   ArraySetAsSeries(mF, false);
   ArraySetAsSeries(mS, false);
   ArraySetAsSeries(a1, false);
   ArraySetAsSeries(a2, false);
   ArraySetAsSeries(a3, false);
   ArraySetAsSeries(a4, false);
   ArraySetAsSeries(mFilt, false);
   ArraySetAsSeries(atr, false);

   if(CopyBuffer(h_fast,   0, 0, to_copy, mF) != to_copy) return 0;
   if(CopyBuffer(h_sig,    0, 0, to_copy, mS) != to_copy) return 0;
   if(CopyBuffer(h_ma1,    0, 0, to_copy, a1) != to_copy) return 0;
   if(CopyBuffer(h_ma2,    0, 0, to_copy, a2) != to_copy) return 0;
   if(CopyBuffer(h_ma3,    0, 0, to_copy, a3) != to_copy) return 0;
   if(CopyBuffer(h_ma4,    0, 0, to_copy, a4) != to_copy) return 0;
   if(CopyBuffer(h_atr,    0, 0, to_copy, atr) != to_copy) return 0;

   bool filtCopied = false;
   if(hasEnoughHistory && CopyBuffer(h_filt, 0, 0, to_copy, mFilt) == to_copy)
      filtCopied = true;

   double mMid[], a4x[];
   ArraySetAsSeries(mMid, false);
   ArraySetAsSeries(a4x, false);
   int base_x = 0;
   bool midCopied = false;
   if(hasEnoughHistory && CopyBuffer(h_mid, 0, 0, to_copy, mMid) == to_copy)
   {
      int ext = MathMin(rates_total, to_copy + InpHybridSlope);
      if(CopyBuffer(h_ma4, 0, 0, ext, a4x) == ext)
      {
         base_x = rates_total - ext;
         midCopied = true;
      }
   }

   int base_idx = rates_total - to_copy;

   if(prev_calculated == 0 && filtCopied && midCopied)
   {
      g_perfDir  = 0;
      g_pbActive = false;
      g_pbExt    = 0.0;

      for(int bar = base_idx; bar <= rates_total - 2; bar++)
      {
         int kb = bar - base_idx;
         if(kb >= 0 && kb < ArraySize(mS) && kb < ArraySize(a1) &&
            kb < ArraySize(a2) && kb < ArraySize(a3) && kb < ArraySize(a4) &&
            kb < ArraySize(mMid) && kb < ArraySize(mFilt))
         {
            PerfectStep(bar, mS[kb], a1[kb], a2[kb], a3[kb], a4[kb], mMid[kb], mFilt[kb],
                        high, low, false);
         }
      }

      if(rates_total > 2)
         lastPerfectAlertTime = time[rates_total - 2];
   }

   if(ArraySize(g_stateHistory) < rates_total)
      ArrayResize(g_stateHistory, rates_total + 500);

   PPA_Params params;
   params.fast           = InpFast;
   params.signal         = InpSignal;
   params.ma1            = InpMA1;
   params.ma2            = InpMA2;
   params.ma3            = InpMA3;
   params.ma4            = InpMA4;
   params.filterMA       = InpFilterMA;
   params.cloudMA        = InpCloudMA;
   params.hybridSlope    = InpHybridSlope;
   params.showPOL        = InpShowPOL;
   params.directionPOL   = InpDirectionPOL;
   params.filterMode     = InpFilterMode;
   params.enablePOL1A    = InpEnablePOL1A;
   params.enablePOL1B    = InpEnablePOL1B;
   params.enablePOL2     = InpEnablePOL2;
   params.pol1bExit      = InpPOL1BExit;
   params.minSLPercent   = InpMinSLPercent;
   params.showAliRibbon  = InpShowAliRibbon;
   params.showAliSignals = InpShowAliSignals;
   params.directionALI   = InpDirectionALI;

   bool lastMacroUnlocked = false;
   int  lastMacroTrend = 0;

   for(int i = start; i < rates_total; i++)
   {
      BufferUnlock[i]       = EMPTY_VALUE;
      BufferCross1280[i]    = EMPTY_VALUE;
      BufferContinuation[i] = EMPTY_VALUE;
      datetime cTime = time[i];

      // Clean intrabar temporary objects on current bar
      if(prev_calculated > 0)
      {
         string tStr = IntegerToString((long)cTime);
         string prefixes[5] = {"P1_", "P1B_", "P2_", "AL_", "MACRO_"};
         for(int p=0; p<5; p++)
         {
            string pr = objPrefix + prefixes[p];
            if(ObjectFind(0, pr + "E_" + tStr) >= 0)        { ObjectDelete(0, pr + "E_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "E_" + tStr + "_T") >= 0)   { ObjectDelete(0, pr + "E_" + tStr + "_T"); objChanged = true; }
            if(ObjectFind(0, pr + "IGN_" + tStr) >= 0)      { ObjectDelete(0, pr + "IGN_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "IGN_" + tStr + "_T") >= 0) { ObjectDelete(0, pr + "IGN_" + tStr + "_T"); objChanged = true; }
            if(ObjectFind(0, pr + "X_" + tStr) >= 0)        { ObjectDelete(0, pr + "X_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "X_" + tStr + "_T") >= 0)   { ObjectDelete(0, pr + "X_" + tStr + "_T"); objChanged = true; }
            if(ObjectFind(0, pr + "V_" + tStr) >= 0)        { ObjectDelete(0, pr + "V_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "TXT_" + tStr) >= 0)      { ObjectDelete(0, pr + "TXT_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "SL_" + tStr) >= 0)       { ObjectDelete(0, pr + "SL_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "SL_TXT_" + tStr) >= 0)   { ObjectDelete(0, pr + "SL_TXT_" + tStr); objChanged = true; }
         }
      }

      if(i < maxMA - 1)
      {
         BufferPolLow[i]    = EMPTY_VALUE;
         BufferPolHigh[i]   = EMPTY_VALUE;
         BufferPolColor[i]  = 2;
         BufferAliLow[i]    = EMPTY_VALUE;
         BufferAliHigh[i]   = EMPTY_VALUE;
         BufferAliColor[i]  = 2;
         BufferLockLow[i]   = EMPTY_VALUE;
         BufferLockHigh[i]  = EMPTY_VALUE;
         BufferLockColor[i] = 2;
         BufferAliHold[i]   = 0.0;
         FullState emp; ZeroMemory(emp);
         g_stateHistory[i] = emp;
         continue;
      }

      int k = i - base_idx;
      double curATR = atr[k];
      if(curATR <= 0.0) curATR = _Point * 10;

      int k_prev = (i > 0) ? (i - 1 - base_idx) : 0;
      if(k_prev < 0) k_prev = 0;

      // Prepare PPA_Bar
      PPA_Bar b;
      b.time             = cTime;
      b.open             = open[i];
      b.high             = high[i];
      b.low              = low[i];
      b.close            = close[i];
      b.barIndex         = i;
      b.maFast           = mF[k];
      b.maSig            = mS[k];
      b.ma1              = a1[k];
      b.ma2              = a2[k];
      b.ma3              = a3[k];
      b.ma4              = a4[k];
      b.maCloud          = (midCopied && ArraySize(mMid) > k) ? mMid[k] : 0.0;
      b.maFilt           = (filtCopied && ArraySize(mFilt) > k) ? mFilt[k] : 0.0;
      int kx             = i - base_x;
      b.ma4SlopePrior    = (midCopied && kx - InpHybridSlope >= 0 && ArraySize(a4x) > kx - InpHybridSlope) ? a4x[kx - InpHybridSlope] : 0.0;
      b.ma1_p            = a1[k_prev];
      b.ma2_p            = a2[k_prev];
      b.ma3_p            = a3[k_prev];
      b.ma4_p            = a4[k_prev];
      b.filterActive     = filterActive;
      b.hasEnoughHistory = hasEnoughHistory;
      b.cloudCopied      = midCopied;
      b.slopeCopied      = (midCopied && kx - InpHybridSlope >= 0);

      // Pre-check open trade SL update prior to step
      FullState stPrior = (i > 0) ? g_stateHistory[i - 1] : g_stateHistory[0];
      if(stPrior.tradeE1.active && cTime > stPrior.tradeE1.entryTime)
      {
         color cPol1A = (stPrior.tradeE1.tradeDir == 1) ? InpColorPol1ABuy : InpColorPol1ASell;
         DrawHLineSegment("P1_SL_" + IntegerToString((long)stPrior.tradeE1.entryTime), stPrior.tradeE1.entryTime, cTime, stPrior.tradeE1.slPrice, cPol1A, STYLE_SOLID, 2, "SL POL1-A");
      }
      if(stPrior.tradeB1.active && cTime > stPrior.tradeB1.entryTime)
      {
         color cPol1B = (stPrior.tradeB1.tradeDir == 1) ? InpColorPol1BBuy : InpColorPol1BSell;
         DrawHLineSegment("P1B_SL_" + IntegerToString((long)stPrior.tradeB1.entryTime), stPrior.tradeB1.entryTime, cTime, stPrior.tradeB1.slPrice, cPol1B, STYLE_SOLID, 2, "SL POL1-B");
      }
      if(stPrior.tradeD2.active && cTime > stPrior.tradeD2.entryTime)
      {
         color cPol2 = (stPrior.tradeD2.tradeDir == 1) ? InpColorPol2Buy : InpColorPol2Sell;
         DrawHLineSegment("P2_SL_" + IntegerToString((long)stPrior.tradeD2.entryTime), stPrior.tradeD2.entryTime, cTime, stPrior.tradeD2.slPrice, cPol2, STYLE_SOLID, 2, "SL POL2");
      }
      if(stPrior.tradeALI.active && cTime > stPrior.tradeALI.entryTime)
      {
         color cAli = (stPrior.tradeALI.tradeDir == 1) ? InpColorAliBuy : InpColorAliSell;
         DrawHLineSegment("AL_SL_" + IntegerToString((long)stPrior.tradeALI.entryTime), stPrior.tradeALI.entryTime, cTime, stPrior.tradeALI.slPrice, cAli, STYLE_SOLID, 2, "SL ALI");
      }

      FullState st = stPrior;
      PPA_Events ev;
      PPA_Step(params, b, st, ev);

      // -------------------------------------------------------------
      // Graphical rendering of Buffers & Objects from st & ev
      // -------------------------------------------------------------
      // Macro unlock marker & vline
      if(ev.macroUnlockDir != 0)
      {
         BufferUnlock[i] = 0.45;
         if(InpPriceVLine)
         {
            DrawPriceVLine("MACRO_V_" + IntegerToString((long)cTime), cTime, InpColorUnlock);
            string uTxt = (ev.macroUnlockDir == 1) ? (isFrench ? "Déverrouillage achat" : "Unlock buy")
                                                   : (isFrench ? "Déverrouillage vente" : "Unlock sell");
            double uP   = (ev.macroUnlockDir == 1) ? (b.high + curATR) : (b.low - curATR);
            ENUM_ANCHOR_POINT uAnch = (ev.macroUnlockDir == 1) ? ANCHOR_LOWER : ANCHOR_UPPER;
            DrawCustomText("MACRO_TXT_" + IntegerToString((long)cTime), cTime, uP, uTxt, InpColorUnlock, uAnch);
         }
      }

      // Macro lock ribbon (0.0 -> 0.4)
      BufferLockLow[i]  = 0.0;
      BufferLockHigh[i] = 0.4;
      if(!filterActive)
         BufferLockColor[i] = 2;
      else if(!st.macroUnlocked)
         BufferLockColor[i] = 2;
      else
         BufferLockColor[i] = (st.macroTrend == 1) ? 0 : 1;

      // Polarity ribbon (1.1 -> 1.5)
      BufferPolLow[i]  = 1.1;
      BufferPolHigh[i] = 1.5;
      BufferPolColor[i] = (st.polState == 1) ? 1 : (st.polState == -1 ? 0 : 2);

      // Alignment ribbon (0.5 -> 0.9)
      BufferAliHold[i] = (double)st.aliRibbonState;
      if(InpShowAliRibbon)
      {
         BufferAliLow[i]   = 0.5;
         BufferAliHigh[i]  = 0.9;
         BufferAliColor[i] = (st.aliRibbonState == 1) ? 0 : (st.aliRibbonState == -1 ? 1 : 2);
      }
      else
      {
         BufferAliLow[i]   = EMPTY_VALUE;
         BufferAliHigh[i]  = EMPTY_VALUE;
         BufferAliColor[i] = 2;
      }

      // Alignment Markers
      if(InpShowAlignMarks && ev.isAliStart)
      {
         if(ev.isAliCross1280) BufferCross1280[i] = 1.05;
         else                  BufferContinuation[i] = 1.05;
      }

      // Cancellation of waiting lines
      if(ev.cancelWaitE1)  DeleteHLineSegment("P1_LVL_WAIT");
      if(ev.cancelWaitD2)  DeleteHLineSegment("P2_LVL_WAIT");
      if(ev.cancelWaitALI) DeleteHLineSegment("AL_LVL_WAIT");

      // Waiting breakout lines (Armed setups)
      for(int a = 0; a < ev.numArmed; a++)
      {
         int armType = ev.armed[a].type;
         double armLvl = ev.armed[a].level;
         datetime aTime = ev.armed[a].freezeTime;
         if(armType == 1 || armType == 2)
         {
            color cPol = (armType == 1) ? ((ev.armed[a].dir == 1) ? InpColorPol1ABuy : InpColorPol1ASell)
                                        : ((ev.armed[a].dir == 1) ? InpColorPol1BBuy : InpColorPol1BSell);
            string pName = (armType == 1) ? "POL1-A" : "POL1-B";
            DrawHLineSegment("P1_LVL_WAIT", aTime, cTime, armLvl, cPol, STYLE_DOT, 1, pName + " Entrée si cassure: " + DoubleToString(armLvl, _Digits));
         }
         else if(armType == 3)
         {
            color cPol2 = (ev.armed[a].dir == 1) ? InpColorPol2Buy : InpColorPol2Sell;
            DrawHLineSegment("P2_LVL_WAIT", aTime, cTime, armLvl, cPol2, STYLE_DOT, 1, "POL2 Entrée si cassure: " + DoubleToString(armLvl, _Digits));
         }
         else if(armType == 4)
         {
            color cAli = (ev.armed[a].dir == 1) ? InpColorAliBuy : InpColorAliSell;
            DrawHLineSegment("AL_LVL_WAIT", aTime, cTime, armLvl, cAli, STYLE_DOT, 1, "ALI Entrée si cassure: " + DoubleToString(armLvl, _Digits));
         }
      }

      // Trade Entries
      for(int e = 0; e < ev.numEntries; e++)
      {
         int eType = ev.entries[e].type;
         int eDir  = ev.entries[e].dir;
         double entryP = ev.entries[e].entryPrice;
         double slP    = ev.entries[e].slPrice;

         if(eType == 1 || eType == 2)
         {
            color cPol = (eType == 1) ? (eDir == 1 ? InpColorPol1ABuy : InpColorPol1ASell)
                                      : (eDir == 1 ? InpColorPol1BBuy : InpColorPol1BSell);
            string polName = (eType == 1) ? "POL1-A" : "POL1-B";
            string pfx = (eType == 1) ? "P1_" : "P1B_";
            int aCode = (eDir == 1) ? (eType == 1 ? 233 : 241) : (eType == 1 ? 234 : 242);
            double markP = (eDir == 1) ? (b.low - InpPriceMarkOffsetATR * curATR) : (b.high + InpPriceMarkOffsetATR * curATR);
            DrawSignal(pfx + "E_" + IntegerToString((long)cTime), cTime, markP, aCode, cPol, polName + (eDir==1?" Achat ":" Vente ") + DoubleToString(entryP, _Digits), (eDir == 1), curATR);

            string slTag = pfx + "SL_" + IntegerToString((long)cTime);
            DrawHLineSegment(slTag, cTime, cTime, slP, cPol, STYLE_SOLID, 2, "SL " + polName);
            DrawCustomText(pfx + "SL_TXT_" + IntegerToString((long)cTime), cTime, slP, polName + " SL " + DoubleToString(slP, _Digits), cPol, (eDir==1?ANCHOR_LEFT_LOWER:ANCHOR_LEFT_UPPER));
            DeleteHLineSegment("P1_LVL_WAIT");
            objChanged = true;
            ExportSignal("ENTRY", cTime, eType, eDir, entryP, slP, 0.0, 0.0, (i < rates_total - 1));
         }
         else if(eType == 3)
         {
            color cPol2 = (eDir == 1) ? InpColorPol2Buy : InpColorPol2Sell;
            int aCode = 221;
            double markP = (eDir == 1) ? (b.low - InpPriceMarkOffsetATR * curATR) : (b.high + InpPriceMarkOffsetATR * curATR);
            DrawSignal("P2_E_" + IntegerToString((long)cTime), cTime, markP, aCode, cPol2, "POL2 " + (eDir==1?"Achat ":"Vente ") + DoubleToString(entryP, _Digits), (eDir == 1), curATR);

            string slTag = "P2_SL_" + IntegerToString((long)cTime);
            DrawHLineSegment(slTag, cTime, cTime, slP, cPol2, STYLE_SOLID, 2, "SL POL2");
            DrawCustomText("P2_SL_TXT_" + IntegerToString((long)cTime), cTime, slP, "POL2 SL " + DoubleToString(slP, _Digits), cPol2, (eDir==1?ANCHOR_LEFT_LOWER:ANCHOR_LEFT_UPPER));
            DeleteHLineSegment("P2_LVL_WAIT");
            objChanged = true;
            ExportSignal("ENTRY", cTime, eType, eDir, entryP, slP, 0.0, 0.0, (i < rates_total - 1));
         }
         else if(eType == 4)
         {
            color cAli = (eDir == 1) ? InpColorAliBuy : InpColorAliSell;
            double markP = (eDir == 1) ? (b.low - InpPriceMarkOffsetATR * curATR) : (b.high + InpPriceMarkOffsetATR * curATR);
            DrawSignal("AL_E_" + IntegerToString((long)cTime), cTime, markP, (eDir == 1 ? 233 : 234), cAli, "ALI " + (eDir==1?"Achat ":"Vente ") + DoubleToString(entryP, _Digits), (eDir == 1), curATR);

            string slTag = "AL_SL_" + IntegerToString((long)cTime);
            DrawHLineSegment(slTag, cTime, cTime, slP, cAli, STYLE_SOLID, 2, "SL ALI");
            DrawCustomText("AL_SL_TXT_" + IntegerToString((long)cTime), cTime, slP, "ALI SL " + DoubleToString(slP, _Digits), cAli, (eDir==1?ANCHOR_LEFT_LOWER:ANCHOR_LEFT_UPPER));
            DeleteHLineSegment("AL_LVL_WAIT");
            objChanged = true;
            ExportSignal("ENTRY", cTime, eType, eDir, entryP, slP, 0.0, 0.0, (i < rates_total - 1));
         }
      }

      // Ignored / Blocked setups
      for(int g = 0; g < ev.numIgnored; g++)
      {
         int iType = ev.ignored[g].type;
         int iDir  = ev.ignored[g].dir;
         double markP = (iDir == 1) ? (b.low - InpPriceMarkOffsetATR * curATR) : (b.high + InpPriceMarkOffsetATR * curATR);

         if(iType == 1 || iType == 2)
         {
            string ignLbl = (iType == 1) ? "POL1-A Ignoré" : "POL1-B Ignoré";
            DrawSignal("P1_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, ignLbl, (iDir == 1), curATR);
            DeleteHLineSegment("P1_LVL_WAIT");
            objChanged = true;
         }
         else if(iType == 3)
         {
            DrawSignal("P2_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, "POL2 Ignoré", (iDir == 1), curATR);
            DeleteHLineSegment("P2_LVL_WAIT");
            objChanged = true;
         }
         else if(iType == 4)
         {
            string txt = ev.ignored[g].blocked ? (isFrench ? "ALI Bloqué" : "ALI Blocked") : "ALI Ignoré";
            DrawSignal("AL_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, txt, (iDir == 1), curATR);
            DeleteHLineSegment("AL_LVL_WAIT");
            objChanged = true;
         }
      }

      // Trade Exits
      for(int x = 0; x < ev.numExits; x++)
      {
         int xType     = ev.exits[x].type;
         int xDir      = ev.exits[x].dir;
         double exitP  = ev.exits[x].exitPrice;
         double slP    = ev.exits[x].slPrice;
         double exitR  = ev.exits[x].exitR;
         int reason    = ev.exits[x].reason;
         datetime eTime = ev.exits[x].entryTime;

         string sign = (exitR > 0.0) ? "+" : "";

         if(xType == 1 || xType == 2)
         {
            color cPol1 = (xDir == 1) ? ((xType == 1) ? InpColorPol1ABuy : InpColorPol1BBuy)
                                      : ((xType == 1) ? InpColorPol1ASell : InpColorPol1BSell);
            string lbl = (xType == 1) ? "POL1-A" : "POL1-B";
            string pfx = (xType == 1) ? "P1_" : "P1B_";
            DrawHLineSegment(pfx + "SL_" + IntegerToString((long)eTime), eTime, cTime, slP, cPol1, STYLE_SOLID, 2, "SL " + lbl);
            if(reason == 1)
               DrawSignal(pfx + "X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrRed, lbl + " Stop -1.0R", (xDir == 1), curATR);
            else if(reason == 5)
               DrawSignal(pfx + "X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrDarkOrange, StringFormat("%s (1280/5120) %s%.1fR", lbl, sign, exitR), (xDir == 1), curATR);
            else
               DrawSignal(pfx + "X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrDarkOrange, StringFormat("%s %s%.1fR", lbl, sign, exitR), (xDir == 1), curATR);
            objChanged = true;
            ExportSignal("EXIT", cTime, xType, xDir, 0.0, slP, exitP, exitR, (i < rates_total - 1));
         }
         else if(xType == 3)
         {
            color cPol2 = (xDir == 1) ? InpColorPol2Buy : InpColorPol2Sell;
            DrawHLineSegment("P2_SL_" + IntegerToString((long)eTime), eTime, cTime, slP, cPol2, STYLE_SOLID, 2, "SL POL2");
            if(reason == 1)
               DrawSignal("P2_X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrRed, "POL2 Stop -1.0R", (xDir == 1), curATR);
            else
               DrawSignal("P2_X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrDarkOrange, StringFormat("POL2 %s%.1fR", sign, exitR), (xDir == 1), curATR);
            objChanged = true;
            ExportSignal("EXIT", cTime, xType, xDir, 0.0, slP, exitP, exitR, (i < rates_total - 1));
         }
         else if(xType == 4)
         {
            color cAli = (xDir == 1) ? InpColorAliBuy : InpColorAliSell;
            DrawHLineSegment("AL_SL_" + IntegerToString((long)eTime), eTime, cTime, slP, cAli, STYLE_SOLID, 2, "SL ALI");
            if(reason == 1)
               DrawSignal("AL_X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrRed, "ALI Stop -1.0R", (xDir == 1), curATR);
            else
               DrawSignal("AL_X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrOrange, StringFormat("ALI %s%.1fR", sign, exitR), (xDir == 1), curATR);
            objChanged = true;
            ExportSignal("EXIT", cTime, xType, xDir, 0.0, slP, exitP, exitR, (i < rates_total - 1));
         }
      }

      lastMacroUnlocked = st.macroUnlocked;
      lastMacroTrend    = st.macroTrend;
      g_stateHistory[i] = st;
   }

   // ==============================================================
   // SUBWINDOW STATUS LINES (L1: Polarity, L2: Alignment)
   // ==============================================================
   FullState curSt = g_stateHistory[rates_total - 1];

   // 1. Line 1: Polarity
   color colL1 = (curSt.polState == 1) ? clrLimeGreen : (curSt.polState == -1 ? clrCrimson : clrDimGray);
   string txtL1 = "";

   int activeCount = (curSt.tradeE1.active ? 1 : 0) + (curSt.tradeB1.active ? 1 : 0) + (curSt.tradeD2.active ? 1 : 0);
   if(activeCount > 1)
   {
      txtL1 = "POL: ";
      bool first = true;
      if(curSt.tradeE1.active)
      {
         double r = (close[rates_total-1] - curSt.tradeE1.entryPrice) * (double)curSt.tradeE1.tradeDir / curSt.tradeE1.initialRisk;
         txtL1 += StringFormat("POL1-A %s%.1fR", (r>0?"+":""), r);
         first = false;
      }
      if(curSt.tradeB1.active)
      {
         double r = (close[rates_total-1] - curSt.tradeB1.entryPrice) * (double)curSt.tradeB1.tradeDir / curSt.tradeB1.initialRisk;
         if(!first) txtL1 += " | ";
         txtL1 += StringFormat("POL1-B %s%.1fR", (r>0?"+":""), r);
         first = false;
      }
      if(curSt.tradeD2.active)
      {
         double r = (close[rates_total-1] - curSt.tradeD2.entryPrice) * (double)curSt.tradeD2.tradeDir / curSt.tradeD2.initialRisk;
         if(!first) txtL1 += " | ";
         txtL1 += StringFormat("POL2 %s%.1fR", (r>0?"+":""), r);
      }
   }
   else if(curSt.tradeE1.active)
   {
      double r1 = (close[rates_total-1] - curSt.tradeE1.entryPrice) * (double)curSt.tradeE1.tradeDir / curSt.tradeE1.initialRisk;
      txtL1 = StringFormat("POL: POL1-A %s | SL %s | %s%.1fR", DoubleToString(curSt.tradeE1.entryPrice, _Digits), DoubleToString(curSt.tradeE1.slPrice, _Digits), (r1>0?"+":""), r1);
   }
   else if(curSt.tradeB1.active)
   {
      double rb = (close[rates_total-1] - curSt.tradeB1.entryPrice) * (double)curSt.tradeB1.tradeDir / curSt.tradeB1.initialRisk;
      txtL1 = StringFormat("POL: POL1-B %s | SL %s | %s%.1fR", DoubleToString(curSt.tradeB1.entryPrice, _Digits), DoubleToString(curSt.tradeB1.slPrice, _Digits), (rb>0?"+":""), rb);
   }
   else if(curSt.tradeD2.active)
   {
      double r2 = (close[rates_total-1] - curSt.tradeD2.entryPrice) * (double)curSt.tradeD2.tradeDir / curSt.tradeD2.initialRisk;
      txtL1 = StringFormat("POL: POL2 %s | SL %s | %s%.1fR", DoubleToString(curSt.tradeD2.entryPrice, _Digits), DoubleToString(curSt.tradeD2.slPrice, _Digits), (r2>0?"+":""), r2);
   }
   else if(curSt.polState != 0)
   {
      int lastK = rates_total - 1 - base_idx;
      double curV3 = a3[lastK];
      double curV4 = a4[lastK];
      double curFV = (filtCopied && ArraySize(mFilt) > lastK) ? mFilt[lastK] : 0.0;

      // Evaluation statut POL1
      int p1Type = 0;
      if(filterActive && curFV > 0.0 && curFV != EMPTY_VALUE)
      {
         if(curSt.polState == 1)
         {
            if(curV3 > curV4 && curV4 > curFV)      p1Type = 1;
            else if(curV4 > curV3 && curV3 > curFV) p1Type = 2;
         }
         else if(curSt.polState == -1)
         {
            if(curV3 < curV4 && curV4 < curFV)      p1Type = 1;
            else if(curV4 < curV3 && curV3 < curFV) p1Type = 2;
         }
      }
      else
      {
         if(curSt.polState == 1)
            p1Type = (curV3 > curV4) ? 1 : 2;
         else if(curSt.polState == -1)
            p1Type = (curV3 < curV4) ? 1 : 2;
      }

      bool wrongSide81920 = false;
      if(filterActive && curFV > 0.0 && curFV != EMPTY_VALUE)
      {
         if(curSt.polState == 1 && curV3 <= curFV) wrongSide81920 = true;
         if(curSt.polState == -1 && curV3 >= curFV) wrongSide81920 = true;
      }

      bool cloudBlocked = false;
      if(filterActive && midCopied && curFV > 0.0 && curFV != EMPTY_VALUE)
      {
         double mid = mMid[lastK];
         int kx = rates_total - 1 - base_x;
         if(mid > 0.0 && mid != EMPTY_VALUE && kx - InpHybridSlope >= 0)
         {
            double cLo = MathMin(mid, curFV), cHi = MathMax(mid, curFV);
            if(curV4 > cLo && curV4 < cHi)
            {
               double slope = a4x[kx] - a4x[kx - InpHybridSlope];
               if(curSt.polState == 1 && !(close[rates_total-1] > curV4 && curV3 > curV4 && slope > 0.0)) cloudBlocked = true;
               if(curSt.polState == -1 && !(close[rates_total-1] < curV4 && curV3 < curV4 && slope < 0.0)) cloudBlocked = true;
            }
         }
      }

      bool p1Enabled = (p1Type == 1 && InpEnablePOL1A) || (p1Type == 2 && InpEnablePOL1B);

      if(filterActive && !hasEnoughHistory)
         txtL1 = isFrench ? "POL: Historique insuffisant" : "POL: Not enough history";
      else if(filterActive && (!lastMacroUnlocked || lastMacroTrend != curSt.polState))
         txtL1 = isFrench ? "POL: Verrou macro bloque" : "POL: Macro lock blocks";
      else if(wrongSide81920)
         txtL1 = isFrench ? "POL: POL1 interdit (1280 / 81920)" : "POL: POL1 forbidden (1280 / 81920)";
      else if(cloudBlocked)
         txtL1 = isFrench ? "POL: Bloqué par le cloud 20480/81920" : "POL: Blocked by cloud 20480/81920";
      else if(curSt.setupE1.freezeLevel > 0.0 && curSt.setupE1.nbEntrees < 1 && p1Type > 0 && p1Enabled && ((p1Type == 1 && !curSt.tradeE1.active) || (p1Type == 2 && !curSt.tradeB1.active)))
      {
         string p1Lbl = (p1Type == 1) ? "POL1-A" : "POL1-B";
         txtL1 = StringFormat("POL: %s cassure %s | SL %s", p1Lbl, DoubleToString(curSt.setupE1.freezeLevel, _Digits), DoubleToString(curSt.prevExt, _Digits));
      }
      else if(curSt.setupD2.freezeLevel > 0.0 && curSt.setupD2.nbEntrees < 1 && InpEnablePOL2 && curSt.d2_profond && curSt.d2_realigne)
      {
         double d2SL = (curV3 + curV4) / 2.0;
         txtL1 = StringFormat("POL: POL2 cassure %s | SL %s", DoubleToString(curSt.setupD2.freezeLevel, _Digits), DoubleToString(d2SL, _Digits));
      }
      else
         txtL1 = isFrench ? StringFormat("POL: %s, attente pullback 5/20", (curSt.polState==1?"Haussière":"Vendeuse"))
                          : StringFormat("POL: %s, waiting 5/20 pullback", (curSt.polState==1?"Bullish":"Bearish"));
   }
   else
   {
      txtL1 = isFrench ? "POL: Attente polarité | Neutre" : "POL: Waiting polarity | Neutral";
   }

   if(g_perfDir != 0)
   {
      if(isFrench)
         txtL1 += (g_perfDir == 1) ? " | ALIGNEMENT PARFAIT ACHAT" : " | ALIGNEMENT PARFAIT VENTE";
      else
         txtL1 += (g_perfDir == 1) ? " | PERFECT ALIGNMENT BUY" : " | PERFECT ALIGNMENT SELL";
   }

   // 2. Line 2: Macro Trend Lock & Alignment
   color colL2 = clrDimGray;
   string txtL2 = "";

   if(!filterActive)
   {
      colL2 = clrDimGray;
      txtL2 = isFrench ? "MACRO: filtre désactivé" : "MACRO: filter off";
   }
   else if(!hasEnoughHistory)
   {
      colL2 = clrOrangeRed;
      txtL2 = isFrench ? "MACRO: historique insuffisant (81920 bougies requises)"
                       : "MACRO: not enough history (81920 bars required)";
   }
   else if(!lastMacroUnlocked)
   {
      colL2 = clrDimGray;
      txtL2 = isFrench ? StringFormat("MACRO: VERROUILLÉ (%s) | Attente 1280/5120", (lastMacroTrend==1?"Acheteur":"Vendeur"))
                       : StringFormat("MACRO: LOCKED (%s) | Waiting 1280/5120", (lastMacroTrend==1?"Bullish":"Bearish"));
   }
   else
   {
      colL2 = (lastMacroTrend == 1) ? clrLimeGreen : clrCrimson;
      txtL2 = isFrench ? StringFormat("MACRO: DÉVERROUILLÉ (%s)", (lastMacroTrend==1?"Acheteur":"Vendeur"))
                       : StringFormat("MACRO: UNLOCKED (%s)", (lastMacroTrend==1?"Bullish":"Bearish"));
   }

   RenderStackedStatus(txtL1, txtL2, colL1, colL2);

   if(objChanged) ChartRedraw(0);

   // ==============================================================
   // ALERTES SUR BARRE CLÔTURÉE
   // ==============================================================
   bool anyStandardAlert = (InpAlertMacro || InpAlertPolarity || InpAlertPOL1 || InpAlertPOL2 || InpAlertALI);
   if(anyStandardAlert && rates_total > 2 && prev_calculated > 0)
   {
      int lastClosedBar = rates_total - 2;
      datetime barTime  = time[lastClosedBar];

      if(barTime != lastAlertTime)
      {
         FullState stClosed = g_stateHistory[lastClosedBar];
         FullState stPrior  = g_stateHistory[lastClosedBar - 1];
         string tfStr = EnumToString(_Period);

         // 1. Déverrouillage de la Tendance Longue
         if(InpAlertMacro && stClosed.unlockTrigger != 0)
         {
            string alertMsg = isFrench ? StringFormat("[MACRO] Tendance Longue Déverrouillée -> %s", (stClosed.unlockTrigger==1?"ACHAT":"VENTE"))
                                       : StringFormat("[MACRO] Macro Trend Unlocked -> %s", (stClosed.unlockTrigger==1?"BUY":"SELL"));
            string fullAlert = StringFormat("%s [%s] [%s]", alertMsg, _Symbol, tfStr);
            SendPaoloAlert(fullAlert);
         }

         // 2. Changement de Polarité
         if(InpAlertPolarity && stClosed.polState != stPrior.polState && stPrior.polState != 0)
         {
            string alertMsg = isFrench ? StringFormat("[POL] Inversion de Polarité -> %s", (stClosed.polState==1?"Acheteuse":"Vendeuse"))
                                       : StringFormat("[POL] Polarity Reversal -> %s", (stClosed.polState==1?"Bullish":"Bearish"));
            string fullAlert = StringFormat("%s [%s] [%s]", alertMsg, _Symbol, tfStr);
            SendPaoloAlert(fullAlert);
         }

         // 3. POL1 (POL1-A / POL1-B) Sorties & Entrées
         if(InpAlertPOL1)
         {
            // POL1-A
            if(stClosed.tradeE1.exitReason != 0)
            {
               string alertMsg = "";
               if(stClosed.tradeE1.exitReason == 1)
                  alertMsg = isFrench ? StringFormat("[POL1-A] Stop -1.0R sur %s [%s]", _Symbol, tfStr)
                                      : StringFormat("[POL1-A] Stop -1.0R on %s [%s]", _Symbol, tfStr);
               else if(stClosed.tradeE1.exitReason == 2)
                  alertMsg = isFrench ? StringFormat("[POL1-A] Sortie %+.1fR sur %s [%s]", stClosed.tradeE1.exitR, _Symbol, tfStr)
                                      : StringFormat("[POL1-A] Exit %+.1fR on %s [%s]", stClosed.tradeE1.exitR, _Symbol, tfStr);

               if(alertMsg != "")
                  SendPaoloAlert(alertMsg);
            }
            if(stClosed.tradeE1.active && (!stPrior.tradeE1.active || stClosed.tradeE1.entryTime != stPrior.tradeE1.entryTime))
            {
               string dirStr = isFrench ? (stClosed.tradeE1.tradeDir==1 ? "Signal ACHAT" : "Signal VENTE")
                                        : (stClosed.tradeE1.tradeDir==1 ? "BUY Signal" : "SELL Signal");
               string alertMsg = StringFormat("[POL1-A] %s %s | SL: %s [%s] [%s]", dirStr, DoubleToString(stClosed.tradeE1.entryPrice, _Digits), DoubleToString(stClosed.tradeE1.slPrice, _Digits), _Symbol, tfStr);
               SendPaoloAlert(alertMsg);
            }

            // POL1-B
            if(stClosed.tradeB1.exitReason != 0)
            {
               string alertMsg = "";
               if(stClosed.tradeB1.exitReason == 1)
                  alertMsg = isFrench ? StringFormat("[POL1-B] Stop -1.0R sur %s [%s]", _Symbol, tfStr)
                                      : StringFormat("[POL1-B] Stop -1.0R on %s [%s]", _Symbol, tfStr);
               else if(stClosed.tradeB1.exitReason == 2)
                  alertMsg = isFrench ? StringFormat("[POL1-B] Sortie %+.1fR sur %s [%s]", stClosed.tradeB1.exitR, _Symbol, tfStr)
                                      : StringFormat("[POL1-B] Exit %+.1fR on %s [%s]", stClosed.tradeB1.exitR, _Symbol, tfStr);
               else if(stClosed.tradeB1.exitReason == 5)
                  alertMsg = isFrench ? StringFormat("[POL1-B] Sortie %+.1fR (croisement 1280/5120) sur %s [%s]", stClosed.tradeB1.exitR, _Symbol, tfStr)
                                      : StringFormat("[POL1-B] Exit %+.1fR (1280/5120 cross) on %s [%s]", stClosed.tradeB1.exitR, _Symbol, tfStr);

               if(alertMsg != "")
                  SendPaoloAlert(alertMsg);
            }
            if(stClosed.tradeB1.active && (!stPrior.tradeB1.active || stClosed.tradeB1.entryTime != stPrior.tradeB1.entryTime))
            {
               string dirStr = isFrench ? (stClosed.tradeB1.tradeDir==1 ? "Signal ACHAT" : "Signal VENTE")
                                        : (stClosed.tradeB1.tradeDir==1 ? "BUY Signal" : "SELL Signal");
               string alertMsg = StringFormat("[POL1-B] %s %s | SL: %s [%s] [%s]", dirStr, DoubleToString(stClosed.tradeB1.entryPrice, _Digits), DoubleToString(stClosed.tradeB1.slPrice, _Digits), _Symbol, tfStr);
               SendPaoloAlert(alertMsg);
            }
         }

         // 4. POL2 Sorties & Entrées
         if(InpAlertPOL2)
         {
            if(stClosed.tradeD2.exitReason != 0)
            {
               string alertMsg = "";
               if(stClosed.tradeD2.exitReason == 1)
                  alertMsg = isFrench ? StringFormat("[POL2] Stop -1.0R sur %s [%s]", _Symbol, tfStr)
                                      : StringFormat("[POL2] Stop -1.0R on %s [%s]", _Symbol, tfStr);
               else if(stClosed.tradeD2.exitReason == 2)
                  alertMsg = isFrench ? StringFormat("[POL2] Sortie %+.1fR sur %s [%s]", stClosed.tradeD2.exitR, _Symbol, tfStr)
                                      : StringFormat("[POL2] Exit %+.1fR on %s [%s]", stClosed.tradeD2.exitR, _Symbol, tfStr);

               if(alertMsg != "")
                  SendPaoloAlert(alertMsg);
            }
            if(stClosed.tradeD2.active && (!stPrior.tradeD2.active || stClosed.tradeD2.entryTime != stPrior.tradeD2.entryTime))
            {
               string dirStr = isFrench ? (stClosed.tradeD2.tradeDir==1 ? "Signal ACHAT" : "Signal VENTE")
                                        : (stClosed.tradeD2.tradeDir==1 ? "BUY Signal" : "SELL Signal");
               string alertMsg = StringFormat("[POL2] %s %s | SL: %s [%s] [%s]", dirStr, DoubleToString(stClosed.tradeD2.entryPrice, _Digits), DoubleToString(stClosed.tradeD2.slPrice, _Digits), _Symbol, tfStr);
               SendPaoloAlert(alertMsg);
            }
         }

         // 5. ALI Sorties & Entrées
         if(InpAlertALI && InpShowAliSignals)
         {
            if(stClosed.tradeALI.exitReason != 0)
            {
               string alertMsg = "";
               if(stClosed.tradeALI.exitReason == 1)
                  alertMsg = isFrench ? StringFormat("[ALI] Stop -1.0R sur %s [%s]", _Symbol, tfStr)
                                      : StringFormat("[ALI] Stop -1.0R on %s [%s]", _Symbol, tfStr);
               else if(stClosed.tradeALI.exitReason == 3)
                  alertMsg = isFrench ? StringFormat("[ALI] Sortie ruban orange (pullback profond) %+.1fR sur %s [%s]", stClosed.tradeALI.exitR, _Symbol, tfStr)
                                      : StringFormat("[ALI] Exit orange ribbon (deep pullback) %+.1fR on %s [%s]", stClosed.tradeALI.exitR, _Symbol, tfStr);
               else if(stClosed.tradeALI.exitReason == 4)
                  alertMsg = isFrench ? StringFormat("[ALI] Sortie ruban orange (croisement 1280-5120) %+.1fR sur %s [%s]", stClosed.tradeALI.exitR, _Symbol, tfStr)
                                      : StringFormat("[ALI] Exit orange ribbon (1280-5120 cross) %+.1fR on %s [%s]", stClosed.tradeALI.exitR, _Symbol, tfStr);

               if(alertMsg != "")
                  SendPaoloAlert(alertMsg);
            }
            if(stClosed.tradeALI.active && (!stPrior.tradeALI.active || stClosed.tradeALI.entryTime != stPrior.tradeALI.entryTime))
            {
               string dirStr = isFrench ? (stClosed.tradeALI.tradeDir==1 ? "Signal ACHAT" : "Signal VENTE")
                                        : (stClosed.tradeALI.tradeDir==1 ? "BUY Signal" : "SELL Signal");
               string alertMsg = StringFormat("[ALI] %s %s | SL: %s [%s] [%s]", dirStr, DoubleToString(stClosed.tradeALI.entryPrice, _Digits), DoubleToString(stClosed.tradeALI.slPrice, _Digits), _Symbol, tfStr);
               SendPaoloAlert(alertMsg);
            }
         }

         lastAlertTime = barTime;
      }
   }

   // ==============================================================
   // ALERTES ALIGNEMENT PARFAIT (80 -> 81920) SUR BARRE CLÔTURÉE
   // ==============================================================
   if((InpAlertPerfect || InpAlertPerfectPB) && rates_total > 2 && prev_calculated > 0)
   {
      int lastClosedBar = rates_total - 2;
      datetime barTime  = time[lastClosedBar];

      if(barTime != lastPerfectAlertTime)
      {
         int kClosed = lastClosedBar - base_idx;
         if(kClosed >= 0 && kClosed < ArraySize(mS) && kClosed < ArraySize(a1) &&
            kClosed < ArraySize(a2) && kClosed < ArraySize(a3) && kClosed < ArraySize(a4))
         {
            double v20    = mS[kClosed];
            double v80    = a1[kClosed];
            double v320   = a2[kClosed];
            double v1280  = a3[kClosed];
            double v5120  = a4[kClosed];
            double v20480 = (midCopied && ArraySize(mMid) > kClosed) ? mMid[kClosed] : 0.0;
            double v81920 = (filtCopied && ArraySize(mFilt) > kClosed) ? mFilt[kClosed] : 0.0;

            PerfectStep(lastClosedBar, v20, v80, v320, v1280, v5120, v20480, v81920, high, low, true);
         }

         lastPerfectAlertTime = barTime;
      }
   }

   return rates_total;
}
//+------------------------------------------------------------------+
