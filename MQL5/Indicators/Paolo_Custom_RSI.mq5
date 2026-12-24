//+------------------------------------------------------------------+
//|                                             Paolo_Custom_RSI.mq5 |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"
#property version   "1.10"
#property indicator_separate_window

#property indicator_minimum 0.0
#property indicator_maximum 100.0

#property indicator_buffers 17
#property indicator_plots   10

#include <MovingAverages.mqh>

//--- Plot 1: Neutral Zone Cloud (45 to 55 background)
#property indicator_label1  "Cloud Neutral (45-55)"
#property indicator_type1   DRAW_FILLING
#property indicator_color1  C'32,32,38', C'32,32,38'

//--- Plot 2: Bullish Cloud (50 to RSI)
#property indicator_label2  "Cloud Bullish (50 -> RSI)"
#property indicator_type2   DRAW_FILLING
#property indicator_color2  C'18,50,25', C'18,50,25'

//--- Plot 3: Bearish Cloud (50 to RSI)
#property indicator_label3  "Cloud Bearish (50 -> RSI)"
#property indicator_type3   DRAW_FILLING
#property indicator_color3  C'55,18,22', C'55,18,22'

//--- Plot 4: Extreme Overbought Cloud (> 70)
#property indicator_label4  "Cloud Overbought (> 70)"
#property indicator_type4   DRAW_FILLING
#property indicator_color4  clrLimeGreen, clrLimeGreen

//--- Plot 5: Extreme Oversold Cloud (< 30)
#property indicator_label5  "Cloud Oversold (< 30)"
#property indicator_type5   DRAW_FILLING
#property indicator_color5  clrCrimson, clrCrimson

//--- Plot 6: Multi-Color Main RSI Line (MASTER)
#property indicator_label6  "RSI Line"
#property indicator_type6   DRAW_COLOR_LINE
#property indicator_style6  STYLE_SOLID
#property indicator_width6  3

//--- Plot 7: Moving Average on RSI (Optional)
#property indicator_label7  "RSI Moving Average"
#property indicator_type7   DRAW_LINE
#property indicator_style7  STYLE_SOLID
#property indicator_width7  2
#property indicator_color7  clrYellow

//--- Plot 8: RVOL Curve (Secondary - Thin)
#property indicator_label8  "RVOL Curve"
#property indicator_type8   DRAW_LINE
#property indicator_style8  STYLE_SOLID
#property indicator_width8  1
#property indicator_color8  clrAqua

//--- Plot 9: Buy Signal Arrow (Top Zone)
#property indicator_label9  "Buy Breakout Arrow (Top Zone)"
#property indicator_type9   DRAW_ARROW
#property indicator_color9  clrLime
#property indicator_width9  4

//--- Plot 10: Sell Signal Arrow (Top Zone)
#property indicator_label10 "Sell Breakdown Arrow (Top Zone)"
#property indicator_type10  DRAW_ARROW
#property indicator_color10 clrRed
#property indicator_width10 4

//+------------------------------------------------------------------+
//| Language Enumeration                                             |
//+------------------------------------------------------------------+
enum ENUM_APP_LANG
{
   LANG_AUTO = 0, // Auto (Terminal Language)
   LANG_EN   = 1, // English
   LANG_FR   = 2  // Français
};

//+------------------------------------------------------------------+
//| Signal Direction Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_SIGNAL_DIR
{
   DIR_BOTH      = 0, // Les 2 sens / Both
   DIR_BUY_ONLY  = 1, // Achat uniquement / Buy only
   DIR_SELL_ONLY = 2  // Vente uniquement / Sell only
};

//+------------------------------------------------------------------+
//| Input Parameters                                                 |
//+------------------------------------------------------------------+
input group "=== 0. Langue / Language ==="
input ENUM_APP_LANG      InpLanguage         = LANG_AUTO;   // Langue / Language (Auto/EN/FR)

input group "=== 1. Paramètres du RSI / RSI Settings ==="
input int                InpRSIPeriod        = 21;          // Période du RSI / RSI period
input ENUM_APPLIED_PRICE InpRSIAppliedPrice  = PRICE_CLOSE; // Prix appliqué / Applied price
input int                InpWidthRSILine     = 3;           // Épaisseur ligne RSI / RSI line width

input group "=== 2. Stratégie Signaux & Flèches / Signals & Arrows ==="
input bool               InpShowSignals      = true;        // Afficher les signaux / Show signals
input ENUM_SIGNAL_DIR    InpSignalDirection  = DIR_BOTH;    // Sens des signaux / Signal direction
input bool               InpArrowsClosedOnly = true;        // Flèches sur bougie fermée uniquement / Arrows on closed bars only
input color              InpColorSignalBuy   = clrLime;     // Couleur flèche achat / Buy arrow color
input color              InpColorSignalSell  = clrRed;      // Couleur flèche vente / Sell arrow color
input int                InpArrowCodeBuy     = 233;         // Code flèche achat (Wingdings 233) / Buy arrow code
input int                InpArrowCodeSell    = 234;         // Code flèche vente (Wingdings 234) / Sell arrow code
input int                InpSignalArrowSize  = 4;           // Taille des flèches (1-5) / Arrow size (1-5)
input double             InpSignalArrowLevel = 92.0;        // Hauteur des flèches (80-98) / Arrow level (80-98)
input bool               InpAlertOnSignal    = true;        // Alerte sur signal (même flèches masquées) / Signal alert (even if arrows hidden)

input group "=== 2b. Filtre de tendance (facteur 16) / Trend filter (factor 16) ==="
input bool               InpUseTrendFilter   = false;       // Filtrer les flèches avec une MM / Filter arrows with an MA
input int                InpTrendMAPeriod    = 320;         // Période de la MM du filtre / Filter MA period
input ENUM_MA_METHOD     InpTrendMAMethod    = MODE_SMA;    // Méthode de la MM du filtre / Filter MA method

input group "=== 3. Aperçu Volume & RVOL / Volume & RVOL Telemetry ==="
input bool               InpShowRVOLText     = true;        // Vol & RVOL dans le badge / Vol & RVOL in badge
input bool               InpRVOLProrata      = true;        // RVOL au prorata des heures de cotation / RVOL pro-rata (trading hours)
input int                InpVolMAPeriod      = 21;          // Période de référence RVOL / Lookback period
input int                InpSmoothRVOL       = 2;           // Lissage de la courbe RVOL / RVOL curve smoothing
input bool               InpShowRVOLCurve    = true;        // Courbe RVOL dans la sous-fenêtre / RVOL curve in subwindow
input color              InpColorRVOLCurve   = clrAqua;     // Couleur courbe RVOL / RVOL curve color
input int                InpWidthRVOLCurve   = 1;           // Épaisseur courbe RVOL / RVOL curve width

input group "=== 4. Moyenne Mobile sur le RSI / RSI Moving Average ==="
input bool               InpShowRSIMA        = false;       // Afficher la MM sur le RSI / Show MA on RSI
input int                InpRSIMAPeriod      = 50;          // Période de la MM / MA period
input ENUM_MA_METHOD     InpRSIMAMethod      = MODE_SMA;    // Méthode de la MM / MA method
input color              InpColorRSIMA       = clrYellow;   // Couleur de la MM / MA color

input group "=== 5. Niveaux Personnalisables / Custom Levels ==="
input double             InpLevelOverbought  = 70.0;        // Niveau surachat / Overbought level
input double             InpLevelNeutralHigh = 55.0;        // Borne haute neutre / Neutral high level
input double             InpLevelMid         = 50.0;        // Niveau médian / Midline level (50)
input double             InpLevelNeutralLow  = 45.0;        // Borne basse neutre / Neutral low level
input double             InpLevelOversold    = 30.0;        // Niveau survente / Oversold level

input group "=== 6. Badge HUD / HUD Badge ==="
input bool               InpShowHUD          = true;        // Afficher le badge / Show badge
input bool               InpHUDOnMainChart   = false;       // Badge sur le graphique principal / Badge on main chart
input ENUM_BASE_CORNER   InpHUDCorner        = CORNER_LEFT_UPPER; // Coin d'affichage / Display corner
input int                InpHUDSize          = 10;          // Taille de police / Font size
input int                InpHUDWidth         = 660;         // Largeur minimale du badge / Minimum badge width
input bool               InpHUDOnlyExtreme   = false;       // Badge en surachat/survente uniquement / Badge only in OB/OS

input group "=== 7. Alertes de Zone / Zone Alerts ==="
input bool               InpEnableAlerts     = true;        // Alertes sonores & pop-up / Sound & pop-up alerts
input bool               InpEnablePush       = false;       // Notifications push mobiles / Mobile push notifications

input group "=== 8. Couleurs des Nuages / Cloud Colors ==="
input bool               InpShowClouds       = true;        // Afficher les nuages / Show clouds
input color              InpColorCloudBull   = C'18,55,25'; // Nuage hausse (50 -> RSI) / Bullish cloud (50 -> RSI)
input color              InpColorCloudBear   = C'60,18,22'; // Nuage baisse (50 -> RSI) / Bearish cloud (50 -> RSI)
input color              InpColorCloudOB     = clrLimeGreen;// Nuage surachat extrême / Extreme overbought cloud
input color              InpColorCloudOS     = clrCrimson;  // Nuage survente extrême / Extreme oversold cloud
input color              InpColorCloudNeut   = C'32,32,38'; // Nuage zone neutre / Neutral corridor cloud

input group "=== 9. Couleurs de la Ligne / Line Colors ==="
input color              InpColorLineOB      = clrLimeGreen;     // Ligne surachat / Overbought line
input color              InpColorLineBull    = clrMediumSeaGreen;// Ligne hausse / Bullish line
input color              InpColorLineNeut    = clrSilver;        // Ligne neutre / Neutral line
input color              InpColorLineBear    = clrCoral;         // Ligne baisse / Bearish line
input color              InpColorLineOS      = clrCrimson;       // Ligne survente / Oversold line

enum ENUM_RSI_BADGE_LAYOUT
{
   BADGE_AUTO      = 0, // Auto (< largeur dispo = 2 lignes)
   BADGE_ONE_LINE  = 1, // 1 ligne / 1 line
   BADGE_TWO_LINES = 2  // 2 lignes / 2 lines
};

input group "=== 10. Format du badge / Badge layout ==="
input ENUM_RSI_BADGE_LAYOUT InpBadgeLayout   = BADGE_AUTO;       // Format du badge (Auto / 1 ligne / 2 lignes)

//+------------------------------------------------------------------+
//| Indicator Buffers                                                |
//+------------------------------------------------------------------+
double BufferNeutTop[];
double BufferNeutBot[];
double BufferBullRSI[];
double BufferBullMid[];
double BufferBearMid[];
double BufferBearRSI[];
double BufferOB_RSI[];
double BufferOB_Level[];
double BufferOS_Level[];
double BufferOS_RSI[];
double RSIBuffer[];
double ColorBuffer[];
double BufferRSIMA[];
double BufferRVOLCurve[];
double BufferBuySignal[];
double BufferSellSignal[];
double BufferState[];

int      h_rsi;
int      h_trendMA = INVALID_HANDLE;
double   TrendMABuffer[];
bool     isFrench = false;
bool     firstRun = true;
string   objHudBG   = "Paolo_RSI_HUD_BG";
string   objHudTXT1 = "Paolo_RSI_HUD_T1";
string   objHudTXT2 = "Paolo_RSI_HUD_T2";
string   g_lastBlock1      = "";
string   g_lastBlock2      = "";
color    g_lastTextColor   = clrSilver;
color    g_lastBgColor     = C'18,18,24';
color    g_lastBorderColor = clrDimGray;
datetime lastAlertTime = 0;
datetime lastSignalAlertTime = 0;

//+------------------------------------------------------------------+
//| Language Detection                                               |
//+------------------------------------------------------------------+
void InitLanguage()
{
   if(InpLanguage == LANG_FR)
      isFrench = true;
   else if(InpLanguage == LANG_EN)
      isFrench = false;
   else
   {
      string lang = TerminalInfoString(TERMINAL_LANGUAGE);
      if(StringFind(lang, "French") >= 0 || StringFind(lang, "Français") >= 0 || StringFind(lang, "french") >= 0)
         isFrench = true;
      else
         isFrench = false;
   }
}

//+------------------------------------------------------------------+
//| Calculate actual trading seconds between two timestamps          |
//+------------------------------------------------------------------+
long TradingSecondsBetween(datetime from, datetime to)
{
   if(to <= from) return 0;
   long total = 0;
   datetime dayStart = from - (from % 86400);
   for(datetime d = dayStart; d < to; d += 86400)
   {
      MqlDateTime md; TimeToStruct(d, md);
      ENUM_DAY_OF_WEEK dow = (ENUM_DAY_OF_WEEK)md.day_of_week;
      datetime sFrom, sTo;
      for(uint s = 0; SymbolInfoSessionTrade(_Symbol, dow, s, sFrom, sTo); s++)
      {
         long a = (long)sFrom;            // seconds from midnight
         long b = (long)sTo;
         if(b <= a) b += 86400;           // session crossing midnight
         datetime segStart = d + (datetime)a;
         datetime segEnd   = d + (datetime)b;
         datetime x = MathMax(segStart, from);
         datetime y = MathMin(segEnd, to);
         if(y > x) total += (long)(y - x);
      }
   }
   return total;
}

//+------------------------------------------------------------------+
//| Utility function: RVOL calculation (4 parameters)                |
//+------------------------------------------------------------------+
double RVOLAt(int idx, const long &t_vol[], int total, double currentBarFrac)
{
   if(idx < 0 || idx >= total) return 1.0;
   double curVol = (double)t_vol[idx];
   // Pro-rata applied ONLY to current live bar idx == total - 1
   if(idx == total - 1 && currentBarFrac > 0.0)
   {
      curVol = curVol / currentBarFrac;
   }
   int count = 0;
   double sumVol = 0.0;
   for(int v = 1; v <= InpVolMAPeriod && (idx - v) >= 0; v++)
   {
      sumVol += (double)t_vol[idx - v];
      count++;
   }
   double avg = (count > 0) ? (sumVol / (double)count) : curVol;
   return (avg > 0.0) ? (curVol / avg) : 1.0;
}

//+------------------------------------------------------------------+
//| Utility function: Format volume with thousand separator          |
//+------------------------------------------------------------------+
string FormatVolumeProj(long val, bool isFr)
{
   string s = IntegerToString(val);
   int len = StringLen(s);
   if(len > 3)
   {
      string sep = isFr ? " " : ",";
      string res = "";
      int count = 0;
      for(int k = len - 1; k >= 0; k--)
      {
         res = StringSubstr(s, k, 1) + res;
         count++;
         if(count % 3 == 0 && k > 0)
            res = sep + res;
      }
      return res;
   }
   return s;
}

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   InitLanguage();
   ObjectsDeleteAll(0, "Paolo_RSI_HUD_");

   SetIndexBuffer(0,  BufferNeutTop,     INDICATOR_DATA);
   SetIndexBuffer(1,  BufferNeutBot,     INDICATOR_DATA);
   SetIndexBuffer(2,  BufferBullRSI,     INDICATOR_DATA);
   SetIndexBuffer(3,  BufferBullMid,     INDICATOR_DATA);
   SetIndexBuffer(4,  BufferBearMid,     INDICATOR_DATA);
   SetIndexBuffer(5,  BufferBearRSI,     INDICATOR_DATA);
   SetIndexBuffer(6,  BufferOB_RSI,      INDICATOR_DATA);
   SetIndexBuffer(7,  BufferOB_Level,    INDICATOR_DATA);
   SetIndexBuffer(8,  BufferOS_Level,    INDICATOR_DATA);
   SetIndexBuffer(9,  BufferOS_RSI,      INDICATOR_DATA);
   SetIndexBuffer(10, RSIBuffer,         INDICATOR_DATA);
   SetIndexBuffer(11, ColorBuffer,       INDICATOR_COLOR_INDEX);
   SetIndexBuffer(12, BufferRSIMA,       INDICATOR_DATA);
   SetIndexBuffer(13, BufferRVOLCurve,   INDICATOR_DATA);
   SetIndexBuffer(14, BufferBuySignal,   INDICATOR_DATA);
   SetIndexBuffer(15, BufferSellSignal,  INDICATOR_DATA);
   SetIndexBuffer(16, BufferState,       INDICATOR_CALCULATIONS);

   // Dynamic plot labels (PLOT_LABEL) based on language and active levels
   if(isFrench)
   {
      PlotIndexSetString(0, PLOT_LABEL, StringFormat("Nuage Neutre (%.0f-%.0f) Haut;Nuage Neutre (%.0f-%.0f) Bas", InpLevelNeutralLow, InpLevelNeutralHigh, InpLevelNeutralLow, InpLevelNeutralHigh));
      PlotIndexSetString(1, PLOT_LABEL, StringFormat("Nuage Haussier (%.0f->RSI);Médiane (%.0f)", InpLevelMid, InpLevelMid));
      PlotIndexSetString(2, PLOT_LABEL, StringFormat("Médiane (%.0f);Nuage Baissier (%.0f->RSI)", InpLevelMid, InpLevelMid));
      PlotIndexSetString(3, PLOT_LABEL, StringFormat("Nuage Surachat (>%.0f);Seuil Surachat (%.0f)", InpLevelOverbought, InpLevelOverbought));
      PlotIndexSetString(4, PLOT_LABEL, StringFormat("Seuil Survente (%.0f);Nuage Survente (<%.0f)", InpLevelOversold, InpLevelOversold));
      PlotIndexSetString(5, PLOT_LABEL, StringFormat("Ligne RSI (%d)", InpRSIPeriod));
      PlotIndexSetString(6, PLOT_LABEL, StringFormat("Moyenne Mobile RSI (%d)", InpRSIMAPeriod));
      PlotIndexSetString(7, PLOT_LABEL, "Courbe RVOL");
      PlotIndexSetString(8, PLOT_LABEL, "Flèche Achat");
      PlotIndexSetString(9, PLOT_LABEL, "Flèche Vente");
   }
   else
   {
      PlotIndexSetString(0, PLOT_LABEL, StringFormat("Neutral Cloud (%.0f-%.0f) High;Neutral Cloud (%.0f-%.0f) Low", InpLevelNeutralLow, InpLevelNeutralHigh, InpLevelNeutralLow, InpLevelNeutralHigh));
      PlotIndexSetString(1, PLOT_LABEL, StringFormat("Bullish Cloud (%.0f->RSI);Midline (%.0f)", InpLevelMid, InpLevelMid));
      PlotIndexSetString(2, PLOT_LABEL, StringFormat("Midline (%.0f);Bearish Cloud (%.0f->RSI)", InpLevelMid, InpLevelMid));
      PlotIndexSetString(3, PLOT_LABEL, StringFormat("Overbought Cloud (>%.0f);Overbought Level (%.0f)", InpLevelOverbought, InpLevelOverbought));
      PlotIndexSetString(4, PLOT_LABEL, StringFormat("Oversold Level (%.0f);Oversold Cloud (<%.0f)", InpLevelOversold, InpLevelOversold));
      PlotIndexSetString(5, PLOT_LABEL, StringFormat("RSI Line (%d)", InpRSIPeriod));
      PlotIndexSetString(6, PLOT_LABEL, StringFormat("RSI Moving Average (%d)", InpRSIMAPeriod));
      PlotIndexSetString(7, PLOT_LABEL, "RVOL Curve");
      PlotIndexSetString(8, PLOT_LABEL, "Buy Arrow");
      PlotIndexSetString(9, PLOT_LABEL, "Sell Arrow");
   }

   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, InpColorCloudNeut);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, InpColorCloudNeut);
   PlotIndexSetDouble(0,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 0, InpColorCloudBull);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 1, InpColorCloudBull);
   PlotIndexSetDouble(1,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetInteger(2, PLOT_LINE_COLOR, 0, InpColorCloudBear);
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, 1, InpColorCloudBear);
   PlotIndexSetDouble(2,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetInteger(3, PLOT_LINE_COLOR, 0, InpColorCloudOB);
   PlotIndexSetInteger(3, PLOT_LINE_COLOR, 1, InpColorCloudOB);
   PlotIndexSetDouble(3,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetInteger(4, PLOT_LINE_COLOR, 0, InpColorCloudOS);
   PlotIndexSetInteger(4, PLOT_LINE_COLOR, 1, InpColorCloudOS);
   PlotIndexSetDouble(4,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetInteger(5, PLOT_COLOR_INDEXES, 5);
   PlotIndexSetInteger(5, PLOT_LINE_COLOR, 0, InpColorLineOB);
   PlotIndexSetInteger(5, PLOT_LINE_COLOR, 1, InpColorLineBull);
   PlotIndexSetInteger(5, PLOT_LINE_COLOR, 2, InpColorLineNeut);
   PlotIndexSetInteger(5, PLOT_LINE_COLOR, 3, InpColorLineBear);
   PlotIndexSetInteger(5, PLOT_LINE_COLOR, 4, InpColorLineOS);
   PlotIndexSetInteger(5, PLOT_LINE_WIDTH, InpWidthRSILine);
   PlotIndexSetDouble(5,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetInteger(6, PLOT_DRAW_TYPE, InpShowRSIMA ? DRAW_LINE : DRAW_NONE);
   PlotIndexSetInteger(6, PLOT_LINE_COLOR, InpColorRSIMA);
   PlotIndexSetInteger(6, PLOT_LINE_STYLE, STYLE_SOLID);
   PlotIndexSetInteger(6, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(6,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetInteger(7, PLOT_DRAW_TYPE, InpShowRVOLCurve ? DRAW_LINE : DRAW_NONE);
   PlotIndexSetInteger(7, PLOT_LINE_COLOR, InpColorRVOLCurve);
   PlotIndexSetInteger(7, PLOT_LINE_STYLE, STYLE_SOLID);
   PlotIndexSetInteger(7, PLOT_LINE_WIDTH, InpWidthRVOLCurve);
   PlotIndexSetDouble(7,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetInteger(8, PLOT_DRAW_TYPE, (InpShowSignals && InpSignalDirection != DIR_SELL_ONLY) ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(8, PLOT_ARROW, InpArrowCodeBuy);
   PlotIndexSetInteger(8, PLOT_LINE_COLOR, InpColorSignalBuy);
   PlotIndexSetInteger(8, PLOT_LINE_WIDTH, InpSignalArrowSize);
   PlotIndexSetDouble(8,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetInteger(9, PLOT_DRAW_TYPE, (InpShowSignals && InpSignalDirection != DIR_BUY_ONLY) ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(9, PLOT_ARROW, InpArrowCodeSell);
   PlotIndexSetInteger(9, PLOT_LINE_COLOR, InpColorSignalSell);
   PlotIndexSetInteger(9, PLOT_LINE_WIDTH, InpSignalArrowSize);
   PlotIndexSetDouble(9,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   for(int p = 0; p < 10; p++)
   {
      PlotIndexSetInteger(p, PLOT_DRAW_BEGIN, InpRSIPeriod);
   }

   IndicatorSetInteger(INDICATOR_LEVELS, 5);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, InpLevelOversold);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 1, InpLevelNeutralLow);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 2, InpLevelMid);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 3, InpLevelNeutralHigh);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 4, InpLevelOverbought);

   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 0, InpColorLineOS);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 1, clrDimGray);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 2, clrGray);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 3, clrDimGray);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 4, InpColorLineOB);

   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 0, STYLE_SOLID);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 1, STYLE_DOT);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 2, STYLE_DASH);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 3, STYLE_DOT);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 4, STYLE_SOLID);

   string shortName = StringFormat("Paolo Custom RSI (%d)", InpRSIPeriod);
   IndicatorSetString(INDICATOR_SHORTNAME, shortName);
   IndicatorSetInteger(INDICATOR_DIGITS, 2);

   h_rsi = iRSI(_Symbol, _Period, InpRSIPeriod, InpRSIAppliedPrice);
   if(h_rsi == INVALID_HANDLE)
   {
      Print(isFrench ? "Erreur création handle RSI." : "Failed to create RSI handle.");
      return INIT_FAILED;
   }

   if(InpUseTrendFilter)
   {
      h_trendMA = iMA(_Symbol, _Period, InpTrendMAPeriod, 0, InpTrendMAMethod, PRICE_CLOSE);
      if(h_trendMA == INVALID_HANDLE)
      {
         Print(isFrench ? "Erreur création handle MM du filtre." : "Failed to create filter MA handle.");
         return INIT_FAILED;
      }
      ArraySetAsSeries(TrendMABuffer, false);
   }

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   IndicatorRelease(h_rsi);
   if(h_trendMA != INVALID_HANDLE) IndicatorRelease(h_trendMA);
   ObjectDelete(0, objHudBG);
   ObjectDelete(0, objHudTXT1);
   ObjectDelete(0, objHudTXT2);
}

//+------------------------------------------------------------------+
//| Render adaptive HUD badge with zero overlap                      |
//+------------------------------------------------------------------+
void DrawHUD(string block1, string block2, color textColor, color bgColor, color borderColor)
{
   g_lastBlock1      = block1;
   g_lastBlock2      = block2;
   g_lastTextColor   = textColor;
   g_lastBgColor     = bgColor;
   g_lastBorderColor = borderColor;

   if(!InpShowHUD || block1 == "")
   {
      ObjectDelete(0, objHudBG);
      ObjectDelete(0, objHudTXT1);
      ObjectDelete(0, objHudTXT2);
      return;
   }

   int targetWindow = InpHUDOnMainChart ? 0 : ChartWindowFind();
   int xPos = 15;
   int yPos = InpHUDOnMainChart ? 20 : 25;

   int chartW = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
   int avail = chartW - 2 * xPos - 70;
   if(avail < 150) avail = 150;

   // 1. Exact width calculation for Block 1
   uint w1 = 0, h1 = 0;
   if(!TextSetFont("Segoe UI", -InpHUDSize * 10, FW_BOLD) || !TextGetSize(block1, w1, h1) || w1 == 0)
   {
      w1 = (uint)(StringLen(block1) * (InpHUDSize * 0.88));
      h1 = (uint)(InpHUDSize + 4);
   }

   // 2. Exact width calculation for Block 2
   uint w2 = 0, h2 = 0;
   if(block2 != "")
   {
      if(!TextSetFont("Segoe UI", -InpHUDSize * 10, FW_NORMAL) || !TextGetSize(block2, w2, h2) || w2 == 0)
      {
         w2 = (uint)(StringLen(block2) * (InpHUDSize * 0.82));
         h2 = (uint)(InpHUDSize + 4);
      }
   }

   int need = 10 + (int)w1 + 12 + (int)w2 + 20;

   bool useTwoLines = false;
   if(InpBadgeLayout == BADGE_TWO_LINES)
      useTwoLines = (block2 != "");
   else if(InpBadgeLayout == BADGE_ONE_LINE)
      useTwoLines = false;
   else // BADGE_AUTO
      useTwoLines = (block2 != "" && need > avail);

   // Raccourcissement de block2 si même en 2 lignes la largeur disponible est dépassée
   if(useTwoLines && (int)w2 + 30 > avail && block2 != "")
   {
      // a) Retirer le détail entre crochets [...]
      int pOpen = StringFind(block2, "[");
      int pClose = StringFind(block2, "]", pOpen);
      if(pOpen >= 0 && pClose > pOpen)
      {
         string b2Short = StringSubstr(block2, 0, pOpen) + StringSubstr(block2, pClose + 1);
         StringTrimRight(b2Short);
         block2 = b2Short;
         if(!TextSetFont("Segoe UI", -InpHUDSize * 10, FW_NORMAL) || !TextGetSize(block2, w2, h2) || w2 == 0)
            w2 = (uint)(StringLen(block2) * (InpHUDSize * 0.82));
      }

      // b) Si nécessaire, retirer le rappel de la barre précédente "(Préc: ...)" ou "(Prev: ...)"
      if((int)w2 + 30 > avail)
      {
         pOpen = StringFind(block2, "(");
         pClose = StringFind(block2, ")", pOpen);
         if(pOpen >= 0 && pClose > pOpen)
         {
            string b2Short = StringSubstr(block2, 0, pOpen) + StringSubstr(block2, pClose + 1);
            StringTrimRight(b2Short);
            block2 = b2Short;
            if(!TextSetFont("Segoe UI", -InpHUDSize * 10, FW_NORMAL) || !TextGetSize(block2, w2, h2) || w2 == 0)
               w2 = (uint)(StringLen(block2) * (InpHUDSize * 0.82));
         }
      }
   }

   int boxWidth = 0;
   int boxHeight = 0;
   int x1 = xPos + 10;
   int y1 = yPos + 9;
   int x2 = 0;
   int y2 = 0;

   if(useTwoLines)
   {
      int lineHeight = (h1 > 0) ? (int)h1 : (InpHUDSize + 4);
      int lineSpacing = lineHeight + 4;
      x2 = xPos + 10;
      y2 = y1 + lineSpacing;
      boxWidth = (int)MathMax(w1, w2) + 30;
      if(boxWidth > avail) boxWidth = avail;
      boxHeight = (y2 - yPos) + lineHeight + 8;
   }
   else
   {
      int xOffset2 = 10 + (int)w1 + 12;
      x2 = xPos + xOffset2;
      y2 = yPos + 9;
      boxWidth = (block2 != "") ? MathMax(InpHUDWidth, need) : 200;
      if(boxWidth > avail) boxWidth = avail;
      boxHeight = 36;
   }

   // 3. Badge background element
   if(ObjectFind(0, objHudBG) < 0)
   {
      ObjectCreate(0, objHudBG, OBJ_RECTANGLE_LABEL, targetWindow, 0, 0);
      ObjectSetInteger(0, objHudBG, OBJPROP_CORNER, InpHUDCorner);
      ObjectSetInteger(0, objHudBG, OBJPROP_XDISTANCE, xPos);
      ObjectSetInteger(0, objHudBG, OBJPROP_YDISTANCE, yPos);
      ObjectSetInteger(0, objHudBG, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, objHudBG, OBJPROP_WIDTH, 2);
      ObjectSetInteger(0, objHudBG, OBJPROP_SELECTABLE, false);
   }
   ObjectSetInteger(0, objHudBG, OBJPROP_XSIZE, boxWidth);
   ObjectSetInteger(0, objHudBG, OBJPROP_YSIZE, boxHeight);
   ObjectSetInteger(0, objHudBG, OBJPROP_BGCOLOR, bgColor);
   ObjectSetInteger(0, objHudBG, OBJPROP_COLOR, borderColor);

   // 4. Block 1 label (RSI + Volume + Average)
   if(ObjectFind(0, objHudTXT1) < 0)
   {
      ObjectCreate(0, objHudTXT1, OBJ_LABEL, targetWindow, 0, 0);
      ObjectSetInteger(0, objHudTXT1, OBJPROP_CORNER, InpHUDCorner);
      ObjectSetString(0, objHudTXT1, OBJPROP_FONT, "Segoe UI Bold");
      ObjectSetInteger(0, objHudTXT1, OBJPROP_SELECTABLE, false);
   }
   ObjectSetInteger(0, objHudTXT1, OBJPROP_XDISTANCE, x1);
   ObjectSetInteger(0, objHudTXT1, OBJPROP_YDISTANCE, y1);
   ObjectSetString(0, objHudTXT1, OBJPROP_TEXT, block1);
   ObjectSetInteger(0, objHudTXT1, OBJPROP_FONTSIZE, InpHUDSize);
   ObjectSetInteger(0, objHudTXT1, OBJPROP_COLOR, textColor);

   // 5. Block 2 label (RVOL + Prev + Status + %)
   if(block2 != "")
   {
      if(ObjectFind(0, objHudTXT2) < 0)
      {
         ObjectCreate(0, objHudTXT2, OBJ_LABEL, targetWindow, 0, 0);
         ObjectSetInteger(0, objHudTXT2, OBJPROP_CORNER, InpHUDCorner);
         ObjectSetString(0, objHudTXT2, OBJPROP_FONT, "Segoe UI");
         ObjectSetInteger(0, objHudTXT2, OBJPROP_SELECTABLE, false);
      }
      ObjectSetInteger(0, objHudTXT2, OBJPROP_XDISTANCE, x2);
      ObjectSetInteger(0, objHudTXT2, OBJPROP_YDISTANCE, y2);
      ObjectSetString(0, objHudTXT2, OBJPROP_TEXT, block2);
      ObjectSetInteger(0, objHudTXT2, OBJPROP_FONTSIZE, InpHUDSize);
      ObjectSetInteger(0, objHudTXT2, OBJPROP_COLOR, textColor);
   }
   else
   {
      ObjectDelete(0, objHudTXT2);
   }

   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Helper Filtre de Tendance                                        |
//+------------------------------------------------------------------+
bool TrendFilterOK(const int i, const int dir, const double &close[])
{
   if(!InpUseTrendFilter) return true;
   if(i < InpTrendMAPeriod - 1) return false;
   double ma = TrendMABuffer[i];
   if(ma == EMPTY_VALUE || ma <= 0.0) return false;
   return (dir > 0) ? (close[i] > ma) : (close[i] < ma);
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
   if(rates_total < InpRSIPeriod + 5)
      return 0;

   // Verify that RSI has fully completed calculations across all bars
   if(BarsCalculated(h_rsi) < rates_total)
      return 0;

   // Safe full buffer copy (non-series RSIBuffer)
   int copied = CopyBuffer(h_rsi, 0, 0, rates_total, RSIBuffer);
   if(copied <= 0)
      return 0;

   if(InpUseTrendFilter)
   {
      if(BarsCalculated(h_trendMA) < rates_total)
         return 0;
      if(CopyBuffer(h_trendMA, 0, 0, rates_total, TrendMABuffer) != rates_total)
         return 0;
   }

   // First valid calculated bar index
   int firstValid = InpRSIPeriod;

   // Cold-start initialization (prevents startup alerts)
   if(firstRun)
   {
      if(rates_total > 2)
      {
         lastAlertTime       = time[rates_total - 2];
         lastSignalAlertTime = time[rates_total - 2];
      }
      firstRun = false;
   }

   // Single calculation of liveFrac (sole pro-rata source across the file)
   double liveFrac = 1.0;
   if(InpRVOLProrata && rates_total > 0)
   {
      datetime barOpen  = time[rates_total - 1];
      datetime barClose = barOpen + (datetime)PeriodSeconds(_Period);
      long tradedSoFar  = TradingSecondsBetween(barOpen, TimeCurrent());
      long tradedTotal  = TradingSecondsBetween(barOpen, barClose);
      if(tradedTotal > 0)
         liveFrac = (double)tradedSoFar / (double)tradedTotal;
      else
         liveFrac = (double)(TimeCurrent() - barOpen) / (double)PeriodSeconds(_Period);
      liveFrac = MathMax(0.05, MathMin(1.0, liveFrac));
   }

   int start = (prev_calculated == 0) ? 0 : prev_calculated - 1;

   for(int i = start; i < rates_total; i++)
   {
      // Reset drawing buffers to empty before first valid RSI bar
      if(i < firstValid)
      {
         BufferNeutTop[i]    = EMPTY_VALUE;
         BufferNeutBot[i]    = EMPTY_VALUE;
         BufferBullRSI[i]    = EMPTY_VALUE;
         BufferBullMid[i]    = EMPTY_VALUE;
         BufferBearMid[i]    = EMPTY_VALUE;
         BufferBearRSI[i]    = EMPTY_VALUE;
         BufferOB_RSI[i]     = EMPTY_VALUE;
         BufferOB_Level[i]   = EMPTY_VALUE;
         BufferOS_Level[i]   = EMPTY_VALUE;
         BufferOS_RSI[i]     = EMPTY_VALUE;
         RSIBuffer[i]        = EMPTY_VALUE;
         BufferBuySignal[i]  = EMPTY_VALUE;
         BufferSellSignal[i] = EMPTY_VALUE;
         BufferRSIMA[i]      = EMPTY_VALUE;
         BufferRVOLCurve[i]  = EMPTY_VALUE;
         ColorBuffer[i]      = 2;
         BufferState[i]      = 0.0;
         continue;
      }

      double rsi = RSIBuffer[i];

      if(InpShowClouds)
      {
         BufferNeutTop[i] = InpLevelNeutralHigh;
         BufferNeutBot[i] = InpLevelNeutralLow;

         if(rsi > InpLevelMid)
         {
            BufferBullRSI[i] = rsi;
            BufferBullMid[i] = InpLevelMid;
         }
         else
         {
            BufferBullRSI[i] = InpLevelMid;
            BufferBullMid[i] = InpLevelMid;
         }

         if(rsi < InpLevelMid)
         {
            BufferBearMid[i] = InpLevelMid;
            BufferBearRSI[i] = rsi;
         }
         else
         {
            BufferBearMid[i] = InpLevelMid;
            BufferBearRSI[i] = InpLevelMid;
         }

         if(rsi > InpLevelOverbought)
         {
            BufferOB_RSI[i]   = rsi;
            BufferOB_Level[i] = InpLevelOverbought;
         }
         else
         {
            BufferOB_RSI[i]   = InpLevelOverbought;
            BufferOB_Level[i] = InpLevelOverbought;
         }

         if(rsi < InpLevelOversold)
         {
            BufferOS_Level[i] = InpLevelOversold;
            BufferOS_RSI[i]   = rsi;
         }
         else
         {
            BufferOS_Level[i] = InpLevelOversold;
            BufferOS_RSI[i]   = InpLevelOversold;
         }
      }
      else
      {
         BufferNeutTop[i]  = EMPTY_VALUE;
         BufferNeutBot[i]  = EMPTY_VALUE;
         BufferBullRSI[i]  = EMPTY_VALUE;
         BufferBullMid[i]  = EMPTY_VALUE;
         BufferBearMid[i]  = EMPTY_VALUE;
         BufferBearRSI[i]  = EMPTY_VALUE;
         BufferOB_RSI[i]   = EMPTY_VALUE;
         BufferOB_Level[i] = EMPTY_VALUE;
         BufferOS_Level[i] = EMPTY_VALUE;
         BufferOS_RSI[i]   = EMPTY_VALUE;
      }

      if(rsi >= InpLevelOverbought)
         ColorBuffer[i] = 0;
      else if(rsi <= InpLevelOversold)
         ColorBuffer[i] = 4;
      else if(rsi >= InpLevelNeutralLow && rsi <= InpLevelNeutralHigh)
         ColorBuffer[i] = 2;
      else if(rsi > InpLevelNeutralHigh && rsi < InpLevelOverbought)
         ColorBuffer[i] = 1;
      else
         ColorBuffer[i] = 3;

      // ==============================================================
      // STATE MACHINE & SIGNALS WITH InpSignalDirection FILTER
      // ==============================================================
      BufferBuySignal[i]  = EMPTY_VALUE;
      BufferSellSignal[i] = EMPTY_VALUE;

      int prevState = (i > 0) ? (int)BufferState[i - 1] : 0;
      int currState = prevState;

      if(rsi <= InpLevelOversold)
      {
         // Sell arrow: only if InpSignalDirection != DIR_BUY_ONLY
         if(prevState == 2 && InpShowSignals)
         {
            if(InpSignalDirection != DIR_BUY_ONLY)
            {
               if(!InpArrowsClosedOnly || i < rates_total - 1)
                  if(TrendFilterOK(i, -1, close))
                     BufferSellSignal[i] = InpSignalArrowLevel;
            }
         }
         currState = 1; // State machine ALWAYS tracked in both directions
      }
      else if(rsi >= InpLevelOverbought)
      {
         // Buy arrow: only if InpSignalDirection != DIR_SELL_ONLY
         if(prevState == 1 && InpShowSignals)
         {
            if(InpSignalDirection != DIR_SELL_ONLY)
            {
               if(!InpArrowsClosedOnly || i < rates_total - 1)
                  if(TrendFilterOK(i, +1, close))
                     BufferBuySignal[i] = InpSignalArrowLevel;
            }
         }
         currState = 2; // State machine ALWAYS tracked in both directions
      }

      BufferState[i] = (double)currState;
   }

   // Moving Average on RSI
   if(InpShowRSIMA)
   {
      switch(InpRSIMAMethod)
      {
         case MODE_EMA:
            ExponentialMAOnBuffer(rates_total, prev_calculated, InpRSIPeriod, InpRSIMAPeriod, RSIBuffer, BufferRSIMA);
            break;
         case MODE_SMMA:
            SmoothedMAOnBuffer(rates_total, prev_calculated, InpRSIPeriod, InpRSIMAPeriod, RSIBuffer, BufferRSIMA);
            break;
         case MODE_LWMA:
            LinearWeightedMAOnBuffer(rates_total, prev_calculated, InpRSIPeriod, InpRSIMAPeriod, RSIBuffer, BufferRSIMA);
            break;
         case MODE_SMA:
         default:
            SimpleMAOnBuffer(rates_total, prev_calculated, InpRSIPeriod, InpRSIMAPeriod, RSIBuffer, BufferRSIMA);
            break;
      }

      int maLimit = InpRSIPeriod + InpRSIMAPeriod - 1;
      for(int k = 0; k < maLimit && k < rates_total; k++)
         BufferRSIMA[k] = EMPTY_VALUE;
   }
   else
   {
      for(int i = start; i < rates_total; i++)
         BufferRSIMA[i] = EMPTY_VALUE;
   }

   // RVOL Curve calculation (4-parameter call with liveFrac)
   if(InpShowRVOLCurve)
   {
      int rvolStart = MathMax(firstValid, InpVolMAPeriod + 1);
      if(prev_calculated == 0)
      {
         for(int c = 0; c < rvolStart && c < rates_total; c++)
            BufferRVOLCurve[c] = EMPTY_VALUE;
      }

      int rvolLoopStart = MathMax(start, rvolStart);
      int smooth = MathMax(1, InpSmoothRVOL);

      for(int i = rvolLoopStart; i < rates_total; i++)
      {
         double sumR = 0.0;
         int rCount = 0;
         for(int s = 0; s < smooth && (i - s) >= 0; s++)
         {
            sumR += RVOLAt(i - s, tick_volume, rates_total, liveFrac);
            rCount++;
         }
         double rvol_i = (rCount > 0) ? (sumR / (double)rCount) : 1.0;
         double curveVal = rvol_i * InpLevelMid;
         if(curveVal > 100.0) curveVal = 100.0;
         if(curveVal < 0.0)   curveVal = 0.0;

         BufferRVOLCurve[i] = curveVal;
      }
   }
   else
   {
      for(int i = start; i < rates_total; i++)
         BufferRVOLCurve[i] = EMPTY_VALUE;
   }

   // 1. HUD Badge RVOL: Current bar prorated alone & previous closed bar alone (unsmoothed)
   double liveRVOL = (rates_total > 0) ? RVOLAt(rates_total - 1, tick_volume, rates_total, liveFrac) : 1.0;
   double prevRVOL = (rates_total > 1) ? RVOLAt(rates_total - 2, tick_volume, rates_total, 1.0) : 1.0;

   // 1. Format all 3 volume numbers with FormatVolumeProj for uniform thousands separators
   double currentRSI = RSIBuffer[rates_total - 1];
   long   currentVol = tick_volume[rates_total - 1];

   int c1 = 0; double sV1 = 0.0;
   for(int v = 1; v <= InpVolMAPeriod && (rates_total - 1 - v) >= 0; v++)
   {
      sV1 += (double)tick_volume[rates_total - 1 - v];
      c1++;
   }
   double avgVol1 = (c1 > 0) ? (sV1 / (double)c1) : (double)currentVol;

   string strCur = FormatVolumeProj(currentVol, isFrench);
   string strAvg = FormatVolumeProj((long)MathRound(avgVol1), isFrench);

   string volStr = "";
   if(InpRVOLProrata && liveFrac < 0.999)
   {
      long projVol = (long)MathRound((double)currentVol / liveFrac);
      string strProj = FormatVolumeProj(projVol, isFrench);
      if(isFrench)
         volStr = StringFormat("Vol: %s → %s proj. (Moy: %s)", strCur, strProj, strAvg);
      else
         volStr = StringFormat("Vol: %s → %s proj. (Avg: %s)", strCur, strProj, strAvg);
   }
   else
   {
      if(isFrench)
         volStr = StringFormat("Vol: %s (Moy: %s)", strCur, strAvg);
      else
         volStr = StringFormat("Vol: %s (Avg: %s)", strCur, strAvg);
   }

   // 3. Explicit percentage: [Δ RVOL +/-XX%]
   double rvolDiffPct = (prevRVOL > 0.0) ? (((liveRVOL - prevRVOL) / prevRVOL) * 100.0) : 0.0;
   int    diffInt     = (int)MathRound(rvolDiffPct);
   string signStr     = (diffInt > 0) ? "+" : "";
   string pctStr      = StringFormat("[Δ RVOL %s%d%%]", signStr, diffInt);

   // RVOL status tag logic
   bool isLiveProgression = (liveRVOL >= prevRVOL);
   string statusTag = "";
   if(isFrench)
   {
      statusTag = isLiveProgression ? ((liveRVOL >= 1.0) ? "▲ Fort" : "▲ Réveil")
                                   : ((liveRVOL >= 1.0) ? "▼ Essoufflement" : "▼ Repli");
   }
   else
   {
      statusTag = isLiveProgression ? ((liveRVOL >= 1.0) ? "▲ Strong" : "▲ Waking")
                                   : ((liveRVOL >= 1.0) ? "▼ Fading" : "▼ Drying");
   }

   // HUD Text formatting
   string block1 = "";
   string block2 = "";
   color  uniformColor = clrSilver;
   color  bgColor      = C'18,18,24';
   color  borderColor  = clrDimGray;

   string labelPrev = isFrench ? "Préc" : "Prev";

   if(currentRSI >= InpLevelOverbought)
   {
      uniformColor = clrLime;
      bgColor      = C'10,38,15';
      borderColor  = clrLimeGreen;
      string obTag = isFrench ? "⚡ SURACHAT" : "⚡ OVERBOUGHT";
      block1       = StringFormat("%s : %.2f  |  %s  |", obTag, currentRSI, volStr);
   }
   else if(currentRSI <= InpLevelOversold)
   {
      uniformColor = clrRed;
      bgColor      = C'42,10,14';
      borderColor  = clrCrimson;
      string osTag = isFrench ? "⚡ SURVENTE" : "⚡ OVERSOLD";
      block1       = StringFormat("%s : %.2f  |  %s  |", osTag, currentRSI, volStr);
   }
   else
   {
      if(!InpHUDOnlyExtreme)
      {
         if(currentRSI >= InpLevelNeutralHigh)      uniformColor = clrMediumSeaGreen;
         else if(currentRSI <= InpLevelNeutralLow) uniformColor = clrCoral;
         else                                      uniformColor = clrSilver;

         bgColor     = C'18,18,24';
         borderColor = clrDimGray;
         block1      = StringFormat("RSI (%d) : %.2f  |  %s  |", InpRSIPeriod, currentRSI, volStr);
      }
   }

   if(InpShowRVOLText && block1 != "")
   {
      block2 = StringFormat("RVOL: %.2fx (%s: %.2fx)  %s %s", 
                            liveRVOL, labelPrev, prevRVOL, statusTag, pctStr);
   }

   DrawHUD(block1, block2, uniformColor, bgColor, borderColor);

   // Closed Bar Alerts (Non-Repainting)
   if(rates_total > 2)
   {
      int lastClosedBar = rates_total - 2;
      datetime barTime = time[lastClosedBar];

      // Full-Cycle Breakout Signal Alerts with InpSignalDirection filter
      if(barTime != lastSignalAlertTime)
      {
         int stNow  = (int)BufferState[lastClosedBar];
         int stPrev = (lastClosedBar > 0) ? (int)BufferState[lastClosedBar - 1] : 0;
         bool rawBuy  = (stPrev == 1 && stNow == 2) && TrendFilterOK(lastClosedBar, +1, close);
         bool rawSell = (stPrev == 2 && stNow == 1) && TrendFilterOK(lastClosedBar, -1, close);

         bool signalFired = false;
         string signalMsg = "";

         if(rawBuy && InpSignalDirection != DIR_SELL_ONLY)
         {
            signalFired = true;
            signalMsg = isFrench
               ? StringFormat("🚀 SIGNAL ACHAT CONFIRMÉ - %s [%s] : Le RSI entre en Surachat (%.2f >= %.0f) après un cycle complet depuis la Survente !", _Symbol, EnumToString(_Period), RSIBuffer[lastClosedBar], InpLevelOverbought)
               : StringFormat("🚀 BUY BREAKOUT SIGNAL - %s [%s] : RSI entered Overbought (%.2f >= %.0f) after a full cycle from Oversold!", _Symbol, EnumToString(_Period), RSIBuffer[lastClosedBar], InpLevelOverbought);
         }
         else if(rawSell && InpSignalDirection != DIR_BUY_ONLY)
         {
            signalFired = true;
            signalMsg = isFrench
               ? StringFormat("🔻 SIGNAL VENTE CONFIRMÉ - %s [%s] : Le RSI entre en Survente (%.2f <= %.0f) après un cycle complet depuis le Surachat !", _Symbol, EnumToString(_Period), RSIBuffer[lastClosedBar], InpLevelOversold)
               : StringFormat("🔻 SELL BREAKDOWN SIGNAL - %s [%s] : RSI entered Oversold (%.2f <= %.0f) after a full cycle from Overbought!", _Symbol, EnumToString(_Period), RSIBuffer[lastClosedBar], InpLevelOversold);
         }

         if(signalFired)
         {
            lastSignalAlertTime = barTime;

            // Block zone alert ONLY if a signal alert was actually dispatched
            if(InpAlertOnSignal || InpEnablePush)
            {
               lastAlertTime = barTime;
               if(InpAlertOnSignal) Alert(signalMsg);
               if(InpEnablePush)    SendNotification(signalMsg);
            }
         }
      }

      // Standard Extreme Zone Alerts
      if(barTime != lastAlertTime)
      {
         double closedRSI = RSIBuffer[lastClosedBar];
         double prevRSI   = RSIBuffer[rates_total - 3];
         bool   zoneFired = false;
         string alertMsg  = "";

         if(prevRSI < InpLevelOverbought && closedRSI >= InpLevelOverbought)
         {
            zoneFired = true;
            alertMsg  = isFrench 
               ? StringFormat("%s [%s] - RSI (%d) EN SURACHAT (> %.0f) : %.2f", _Symbol, EnumToString(_Period), InpRSIPeriod, InpLevelOverbought, closedRSI)
               : StringFormat("%s [%s] - RSI (%d) OVERBOUGHT (> %.0f) : %.2f", _Symbol, EnumToString(_Period), InpRSIPeriod, InpLevelOverbought, closedRSI);
         }
         else if(prevRSI > InpLevelOversold && closedRSI <= InpLevelOversold)
         {
            zoneFired = true;
            alertMsg  = isFrench
               ? StringFormat("%s [%s] - RSI (%d) EN SURVENTE (< %.0f) : %.2f", _Symbol, EnumToString(_Period), InpRSIPeriod, InpLevelOversold, closedRSI)
               : StringFormat("%s [%s] - RSI (%d) OVERSOLD (< %.0f) : %.2f", _Symbol, EnumToString(_Period), InpRSIPeriod, InpLevelOversold, closedRSI);
         }

         if(zoneFired)
         {
            lastAlertTime = barTime;
            if(InpEnableAlerts) Alert(alertMsg);
            if(InpEnablePush)   SendNotification(alertMsg);
         }
      }
   }

   return rates_total;
}

//+------------------------------------------------------------------+
//| ChartEvent function for responsive HUD badge redraw on resize    |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   if(id == CHARTEVENT_CHART_CHANGE && InpShowHUD)
   {
      DrawHUD(g_lastBlock1, g_lastBlock2, g_lastTextColor, g_lastBgColor, g_lastBorderColor);
   }
}
//+------------------------------------------------------------------+
