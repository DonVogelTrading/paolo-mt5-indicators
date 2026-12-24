//+------------------------------------------------------------------+
//|                                       Paolo_Polarity_Triple.mq5 |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"
#property version   "1.00"
#property indicator_separate_window

#property indicator_minimum -1.5
#property indicator_maximum  1.5

#property indicator_buffers 2
#property indicator_plots   1

//--- Plot 1: Polarity Ribbon
#property indicator_label1  "Polarity State"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrCrimson, clrLimeGreen, clrGray
#property indicator_style1  STYLE_SOLID
#property indicator_width1  4

//+------------------------------------------------------------------+
//| Enums                                                            |
//+------------------------------------------------------------------+
enum ENUM_APP_LANG
{
   LANG_AUTO = 0, // Auto (Terminal Language)
   LANG_EN   = 1, // English
   LANG_FR   = 2  // Français
};

enum ENUM_TRADE_DIR
{
   DIR_BOTH      = 0, // Les 2 sens / Both
   DIR_BUY_ONLY  = 1, // Achat uniquement / Buy only
   DIR_SELL_ONLY = 2  // Vente uniquement / Sell only
};

enum ENUM_STOP_MODE
{
   STOP_POLARITY_EXTREME = 0, // Extrême de polarité précédente / Previous Polarity Extreme
   STOP_CLOUD_EDGE       = 1  // Bord opposé du nuage / Opposite Cloud Edge
};

enum ENUM_FILTER_MODE
{
   FILTER_AUTO = 0, // Auto (M1 uniquement / M1 only)
   FILTER_ON   = 1, // Toujours actif / Always on
   FILTER_OFF  = 2  // Désactivé / Disabled
};

enum ENUM_FILTER_SRC
{
   FILTSRC_MA4    = 0, // MM5120 vs MM81920
   FILTSRC_PRICE  = 1, // Prix de clôture vs MM81920 / Close vs MA81920
   FILTSRC_HYBRID = 2  // Hybride cloud 20480/81920 / Hybrid cloud 20480/81920
};

//+------------------------------------------------------------------+
//| Input Parameters                                                 |
//+------------------------------------------------------------------+
input group "=== 0. Langue / Language ==="
input ENUM_APP_LANG      InpLanguage         = LANG_AUTO;   // Langue / Language (Auto/EN/FR)

input group "=== 1. Moyennes Mobiles / Moving Averages ==="
input int                InpPeriodFast       = 5;           // Période MM Rapide / Fast MA (5)
input int                InpPeriodSlow       = 20;          // Période MM Lente / Slow MA (20)
input int                InpPeriodIntermediate = 320;        // Période MM Intermédiaire / Intermediate MA (320)
input int                InpPeriodCloud1     = 1280;        // Période Nuage 1 / Cloud 1 MA (1280)
input int                InpPeriodCloud2     = 5120;        // Période Nuage 2 / Cloud 2 MA (5120)
input ENUM_APPLIED_PRICE InpAppliedPrice     = PRICE_CLOSE; // Prix appliqué / Applied Price

input group "=== 2. Stratégie d'Entrée / Entry Strategy ==="
input ENUM_TRADE_DIR     InpDirectionMode    = DIR_BOTH;    // Direction autorisée / Allowed Direction
input bool               InpEnableEntry1     = true;        // Activer Entrée 1 (Polarité) / Enable Entry 1
input bool               InpEnableEntry2     = true;        // Activer Entrée 2 (Alignement Nuage) / Enable Entry 2
input double             InpMinSLPercent     = 0.15;        // Distance SL min (% du prix) / Min SL Dist (%)

input group "=== 3. Gestion du Risque / Risk & Exits ==="
input ENUM_STOP_MODE     InpStopMode         = STOP_POLARITY_EXTREME; // Mode de Stop / Stop Mode
input int                InpBufferSLPoints   = 0;           // Marge ajoutée au SL (points) / SL Buffer Points
input bool               InpUsePartial       = true;        // Activer TP1 Partiel / Enable Partial TP1
input double             InpTP1_Ratio        = 1.0;         // Ratio R/R du TP1 / TP1 Risk-Reward Ratio
input double             InpTP1_Percent      = 50.0;        // Pourcentage clôturé au TP1 / TP1 Closed %
input ENUM_FILTER_MODE   InpFilterMode       = FILTER_AUTO; // Filtre MM81920 / MA81920 filter (Auto = M1)
input ENUM_FILTER_SRC    InpFilterSource     = FILTSRC_HYBRID; // Filtre basé sur / Filter based on
input int                InpCloudMA          = 20480;       // MM du cloud hybride / Hybrid cloud MA
input int                InpHybridSlope      = 1280;        // Pente MM5120 sur N bougies / MA5120 slope bars

input group "=== 4. Alertes / Alerts ==="
input bool               InpEnableAlerts     = true;        // Alertes sonores & pop-up / Sound & pop-up alerts
input bool               InpEnablePush       = false;       // Notifications push mobiles / Mobile push notifications

//+------------------------------------------------------------------+
//| Buffers                                                          |
//+------------------------------------------------------------------+
double BufferPolarity[];
double BufferPolarityColor[];

int h_ma5, h_ma20, h_ma320, h_ma1280, h_ma5120, h_ma81920;
int h_ma20480 = INVALID_HANDLE;
bool g_useFilt = false;
bool g_hybrid  = false;
bool isFrench = false;
string shortName = "Paolo_PolTriple";

// State tracking structure
struct EngineState
{
   int      polarity;           // +1: Bullish, -1: Bearish, 0: Undefined
   double   currentExtreme;     // Lowest low (during sell) or Highest high (during buy)
   double   lockedSL;           // Fixed SL inherited from previous polarity extreme
   int      cloudAlignment;     // +1: 1280 > 5120, -1: 1280 < 5120, 0: Initial
   bool     cloudCrossOccurred; // Flag: Did 1280 cross 5120 during current polarity?
   
   // Entry 1 state
   bool     entry1Taken;
   int      setup1Step;         // 0: Idle, 1: Tracking High/Low, 2: Pulled Back (Level Frozen)
   double   level1;

   // Entry 2 state
   bool     entry2Taken;
   int      setup2Step;         // 0: Idle, 1: Tracking, 2: Pulled Back
   double   level2;
   
   // Trade lifecycle tracking for projection
   bool     t1_active;
   datetime t1_entryTime;
   double   t1_entryPrice;
   double   t1_slPrice;
   double   t1_tpPrice;
   bool     t1_tpReached;

   bool     t2_active;
   datetime t2_entryTime;
   double   t2_entryPrice;
   double   t2_slPrice;
   double   t2_tpPrice;
   bool     t2_tpReached;
};

EngineState g_stateHistory[];
datetime lastAlertBar = 0;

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
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   InitLanguage();
   shortName = "Paolo_PolTriple";
   IndicatorSetString(INDICATOR_SHORTNAME, shortName);

   SetIndexBuffer(0, BufferPolarity,      INDICATOR_DATA);
   SetIndexBuffer(1, BufferPolarityColor, INDICATOR_COLOR_INDEX);

   PlotIndexSetInteger(0, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, clrCrimson);   // -1 Bearish
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, clrLimeGreen); // +1 Bullish
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 2, clrDimGray);   // 0 Neutral
   PlotIndexSetDouble(0,  PLOT_EMPTY_VALUE, 0.0);

   h_ma5    = iMA(_Symbol, _Period, InpPeriodFast,   0, MODE_SMA, InpAppliedPrice);
   h_ma20   = iMA(_Symbol, _Period, InpPeriodSlow,   0, MODE_SMA, InpAppliedPrice);
   h_ma320  = iMA(_Symbol, _Period, InpPeriodIntermediate, 0, MODE_SMA, InpAppliedPrice);
   h_ma1280 = iMA(_Symbol, _Period, InpPeriodCloud1, 0, MODE_SMA, InpAppliedPrice);
   h_ma5120 = iMA(_Symbol, _Period, InpPeriodCloud2, 0, MODE_SMA, InpAppliedPrice);
   g_useFilt = (InpFilterMode == FILTER_ON || (InpFilterMode == FILTER_AUTO && _Period == PERIOD_M1));
   g_hybrid  = (g_useFilt && InpFilterSource == FILTSRC_HYBRID);
   if(g_useFilt)
      h_ma81920 = iMA(_Symbol, _Period, 81920, 0, MODE_SMA, InpAppliedPrice);
   if(g_hybrid)
      h_ma20480 = iMA(_Symbol, _Period, InpCloudMA, 0, MODE_SMA, InpAppliedPrice);

   if(h_ma5 == INVALID_HANDLE || h_ma20 == INVALID_HANDLE || h_ma320 == INVALID_HANDLE || h_ma1280 == INVALID_HANDLE || h_ma5120 == INVALID_HANDLE)
   {
      Print(isFrench ? "Erreur création indicateurs MA." : "Failed to initialize MA handles.");
      return INIT_FAILED;
   }

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   IndicatorRelease(h_ma5);
   IndicatorRelease(h_ma20);
   IndicatorRelease(h_ma1280);
   IndicatorRelease(h_ma5120);
   IndicatorRelease(h_ma320);
   if(g_useFilt && h_ma81920 != INVALID_HANDLE) IndicatorRelease(h_ma81920);
   if(h_ma20480 != INVALID_HANDLE) IndicatorRelease(h_ma20480);
   ObjectsDeleteAll(0, shortName + "_");
}

//+------------------------------------------------------------------+
//| Chart Object Helpers (Timestamp-based identifiers)               |
//+------------------------------------------------------------------+
void DrawMarker(string name, datetime t, double price, int arrowCode, color c, string tooltip)
{
   string objName = shortName + "_" + name;
   if(ObjectFind(0, objName) < 0)
   {
      ObjectCreate(0, objName, OBJ_ARROW, 0, t, price);
      ObjectSetInteger(0, objName, OBJPROP_ARROWCODE, arrowCode);
      ObjectSetInteger(0, objName, OBJPROP_COLOR, c);
      ObjectSetInteger(0, objName, OBJPROP_WIDTH, 2);
      ObjectSetString(0, objName, OBJPROP_TOOLTIP, tooltip);
      ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, false);
   }
}

void DrawHLine(string name, datetime t1, datetime t2, double price, color c, ENUM_LINE_STYLE style, int width, string tooltip)
{
   string objName = shortName + "_" + name;
   if(ObjectFind(0, objName) < 0)
   {
      ObjectCreate(0, objName, OBJ_TREND, 0, t1, price, t2, price);
      ObjectSetInteger(0, objName, OBJPROP_COLOR, c);
      ObjectSetInteger(0, objName, OBJPROP_STYLE, style);
      ObjectSetInteger(0, objName, OBJPROP_WIDTH, width);
      ObjectSetInteger(0, objName, OBJPROP_RAY_RIGHT, false);
      ObjectSetString(0, objName, OBJPROP_TOOLTIP, tooltip);
      ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, false);
   }
   else
   {
      ObjectSetInteger(0, objName, OBJPROP_TIME, 1, t2);
   }
}

void UpdateHLineEnd(string name, datetime t2)
{
   string objName = shortName + "_" + name;
   if(ObjectFind(0, objName) >= 0)
   {
      ObjectSetInteger(0, objName, OBJPROP_TIME, 1, t2);
   }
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
   int minRequired = MathMax(InpPeriodCloud2, InpPeriodCloud1) + 20;
   if(rates_total < minRequired) return 0;

   // 3. Clear existing chart objects when chart is recalculated from scratch
   if(prev_calculated == 0)
   {
      ObjectsDeleteAll(0, shortName + "_");
   }

   if(BarsCalculated(h_ma5) < rates_total || BarsCalculated(h_ma20) < rates_total ||
      BarsCalculated(h_ma320) < rates_total || BarsCalculated(h_ma1280) < rates_total || BarsCalculated(h_ma5120) < rates_total)
      return 0;

   if(g_useFilt && BarsCalculated(h_ma81920) < rates_total)
      return 0;
   if(g_hybrid && BarsCalculated(h_ma20480) < rates_total)
      return 0;

   double ma5[], ma20[], ma320[], ma1280[], ma5120[], ma81920[];
   ArraySetAsSeries(ma320, false);
   ArraySetAsSeries(ma5, false);
   ArraySetAsSeries(ma20, false);
   ArraySetAsSeries(ma1280, false);
   ArraySetAsSeries(ma5120, false);

   if(CopyBuffer(h_ma5, 0, 0, rates_total, ma5) <= 0) return 0;
   if(CopyBuffer(h_ma20, 0, 0, rates_total, ma20) <= 0) return 0;
   if(CopyBuffer(h_ma320, 0, 0, rates_total, ma320) <= 0) return 0;
   if(CopyBuffer(h_ma1280, 0, 0, rates_total, ma1280) <= 0) return 0;
   if(CopyBuffer(h_ma5120, 0, 0, rates_total, ma5120) <= 0) return 0;
   if(g_useFilt)
   {
      ArraySetAsSeries(ma81920, false);
      if(CopyBuffer(h_ma81920, 0, 0, rates_total, ma81920) <= 0) return 0;
   }
   double ma20480[];
   if(g_hybrid)
   {
      ArraySetAsSeries(ma20480, false);
      if(CopyBuffer(h_ma20480, 0, 0, rates_total, ma20480) <= 0) return 0;
   }

   if(ArraySize(g_stateHistory) < rates_total)
      ArrayResize(g_stateHistory, rates_total + 500);

   int start = (prev_calculated == 0) ? 0 : prev_calculated - 1;

   for(int i = start; i < rates_total; i++)
   {
      BufferPolarity[i] = 0.0;
      BufferPolarityColor[i] = 2;

      if(i < InpPeriodCloud2)
      {
         EngineState initS;
         ZeroMemory(initS);
         g_stateHistory[i] = initS;
         continue;
      }

      double top    = MathMax(ma320[i], MathMax(ma1280[i], ma5120[i]));
      double bot    = MathMin(ma320[i], MathMin(ma1280[i], ma5120[i]));
      double cClose = close[i];
      double cHigh  = high[i];
      double cLow   = low[i];
      double cOpen  = open[i];
      datetime cTime = time[i];

      EngineState st = (i > 0) ? g_stateHistory[i - 1] : g_stateHistory[0];

      // 1. Polarity Transition
      int prevPol = st.polarity;
      if(ma20[i] > top) st.polarity = 1;
      else if(ma20[i] < bot) st.polarity = -1;

      // 4. Initial polarity initialization from 0 to +/-1
      if(prevPol == 0 && st.polarity != 0)
      {
         st.currentExtreme = (st.polarity == 1) ? cHigh : cLow;
         st.cloudAlignment = (ma1280[i] > ma5120[i]) ? 1 : -1;
         st.cloudCrossOccurred = false;
      }
      // 2. Polarity Change & Stop Lock
      else if(st.polarity != prevPol && prevPol != 0)
      {
         if(st.t1_active)
         {
            UpdateHLineEnd(StringFormat("SL1_%I64d", (long)st.t1_entryTime), cTime);
            DrawMarker(StringFormat("Exit_T1_%I64d", (long)cTime), cTime, cClose, 251, clrDarkOrange, isFrench ? "Sortie T1 sur Inversion de Polarité" : "Exit T1 on Polarity Flip");
            st.t1_active = false;
         }
         if(st.t2_active)
         {
            UpdateHLineEnd(StringFormat("SL2_%I64d", (long)st.t2_entryTime), cTime);
            DrawMarker(StringFormat("Exit_T2_%I64d", (long)cTime), cTime, cClose, 251, clrDarkOrange, isFrench ? "Sortie T2 sur Inversion de Polarité" : "Exit T2 on Polarity Flip");
            st.t2_active = false;
         }

         st.lockedSL = st.currentExtreme;
         if(st.polarity == 1) st.currentExtreme = cHigh;
         else if(st.polarity == -1) st.currentExtreme = cLow;

         st.entry1Taken = false;
         st.setup1Step  = 0;
         st.level1      = 0.0;
         st.entry2Taken = false;
         st.setup2Step  = 0;
         st.level2      = 0.0;

         st.cloudAlignment = (ma1280[i] > ma5120[i]) ? 1 : -1;
         st.cloudCrossOccurred = false;
      }
      else
      {
         if(st.polarity == 1) st.currentExtreme = MathMax(st.currentExtreme, cHigh);
         else if(st.polarity == -1) st.currentExtreme = MathMin(st.currentExtreme, cLow);

         int currentAlign = (ma1280[i] > ma5120[i]) ? 1 : -1;
         if(currentAlign != st.cloudAlignment && st.cloudAlignment != 0)
         {
            if((st.polarity == 1 && currentAlign == 1) || (st.polarity == -1 && currentAlign == -1))
               st.cloudCrossOccurred = true;
         }
         st.cloudAlignment = currentAlign;
      }

      BufferPolarity[i] = (double)st.polarity;
      BufferPolarityColor[i] = (st.polarity == 1) ? 1 : (st.polarity == -1 ? 0 : 2);

      double tradeSL = st.lockedSL;
      if(InpStopMode == STOP_CLOUD_EDGE)
         tradeSL = (st.polarity == 1) ? bot : top;

      if(InpBufferSLPoints > 0)
      {
         double pVal = _Point * InpBufferSLPoints;
         tradeSL += (st.polarity == 1) ? -pVal : pVal;
      }

      // 2. Active Filter 81920 Check (Blocked in both directions before ready)
      bool filterAllowed = true;
      if(g_useFilt)
      {
         if(i < 81920 - 1 || ma81920[i] == EMPTY_VALUE || ma81920[i] <= 0.0)
         {
            filterAllowed = false;
         }
         else
         {
            double fV = ma81920[i];
            double v5120 = ma5120[i];
            bool okBuy, okSell;
            if(InpFilterSource == FILTSRC_HYBRID)
            {
               if(i < InpCloudMA - 1 || i < InpHybridSlope || ma20480[i] <= 0.0 || ma20480[i] == EMPTY_VALUE)
               { okBuy = false; okSell = false; }
               else
               {
                  double cLo = MathMin(ma20480[i], fV), cHi = MathMax(ma20480[i], fV);
                  bool inCloud = (v5120 > cLo && v5120 < cHi);
                  double slope = v5120 - ma5120[i - InpHybridSlope];
                  if(inCloud)
                  {
                     okBuy  = (cClose > v5120 && ma1280[i] > v5120 && slope > 0.0);
                     okSell = (cClose < v5120 && ma1280[i] < v5120 && slope < 0.0);
                  }
                  else { okBuy = (v5120 > fV); okSell = (v5120 < fV); }
               }
            }
            else
            {
               double s = (InpFilterSource == FILTSRC_PRICE) ? cClose : v5120;
               okBuy = (s > fV); okSell = (s < fV);
            }
            if(st.polarity == 1 && !okBuy) filterAllowed = false;
            if(st.polarity == -1 && !okSell) filterAllowed = false;
         }
      }

      if(InpDirectionMode == DIR_BUY_ONLY && st.polarity != 1) filterAllowed = false;
      if(InpDirectionMode == DIR_SELL_ONLY && st.polarity != -1) filterAllowed = false;

      // ==============================================================
      // ENTRY 1 MECHANISM (Polarity Entry)
      // ==============================================================
      if(InpEnableEntry1 && !st.entry1Taken && filterAllowed && tradeSL > 0.0)
      {
         if(st.polarity == 1) // Bullish
         {
            if(ma5[i] <= top || ma20[i] <= top) { st.setup1Step = 0; st.level1 = 0.0; }
            else
            {
               if(ma5[i] > ma20[i] && st.setup1Step != 2) { st.setup1Step = 1; st.level1 = MathMax(st.level1, cHigh); }
               else if(ma5[i] <= ma20[i] && st.setup1Step == 1) { st.setup1Step = 2; }
               else if(st.setup1Step == 2 && cHigh >= st.level1)
               {
                  double entryPrice = MathMax(cOpen, st.level1);
                  double slDist = MathAbs(entryPrice - tradeSL);
                  if(slDist / entryPrice >= (InpMinSLPercent / 100.0))
                  {
                     st.entry1Taken   = true;
                     st.t1_active     = true;
                     st.t1_entryTime  = cTime;
                     st.t1_entryPrice = entryPrice;
                     st.t1_slPrice    = tradeSL;
                     st.t1_tpPrice    = entryPrice + (entryPrice - tradeSL) * InpTP1_Ratio;
                     st.t1_tpReached  = false;

                     DrawMarker(StringFormat("E1_Buy_%I64d", (long)cTime), cTime, entryPrice, 233, clrLime, isFrench ? "Entrée 1 Achat" : "Entry 1 Buy");
                     DrawHLine(StringFormat("SL1_%I64d", (long)cTime), cTime, cTime, tradeSL, clrRed, STYLE_DASH, 1, isFrench ? "Ligne Stop Loss 1" : "Stop Loss Line 1");

                     // 1. Alerts only dispatched on live closed bar
                     if(InpEnableAlerts && i == rates_total - 1 && prev_calculated > 0 && cTime != lastAlertBar)
                     {
                        lastAlertBar = cTime;
                        string msg = isFrench
                           ? StringFormat("🚀 [%s] [%s] Triple Polarité Entrée 1 ACHAT @ %s | SL: %s", _Symbol, EnumToString(_Period), DoubleToString(entryPrice, _Digits), DoubleToString(tradeSL, _Digits))
                           : StringFormat("🚀 [%s] [%s] Triple Polarity Entry 1 BUY @ %s | SL: %s", _Symbol, EnumToString(_Period), DoubleToString(entryPrice, _Digits), DoubleToString(tradeSL, _Digits));
                        Alert(msg);
                        if(InpEnablePush) SendNotification(msg);
                     }
                  }
                  // 6. Reset level1 and step even if min SL distance was rejected
                  st.setup1Step = 0;
                  st.level1     = 0.0;
               }
            }
         }
         else if(st.polarity == -1) // Bearish
         {
            if(ma5[i] >= bot || ma20[i] >= bot) { st.setup1Step = 0; st.level1 = 0.0; }
            else
            {
               if(ma5[i] < ma20[i] && st.setup1Step != 2) { st.setup1Step = 1; st.level1 = (st.level1 == 0.0) ? cLow : MathMin(st.level1, cLow); }
               else if(ma5[i] >= ma20[i] && st.setup1Step == 1) { st.setup1Step = 2; }
               else if(st.setup1Step == 2 && cLow <= st.level1 && st.level1 > 0.0)
               {
                  double entryPrice = MathMin(cOpen, st.level1);
                  double slDist = MathAbs(entryPrice - tradeSL);
                  if(slDist / entryPrice >= (InpMinSLPercent / 100.0))
                  {
                     st.entry1Taken   = true;
                     st.t1_active     = true;
                     st.t1_entryTime  = cTime;
                     st.t1_entryPrice = entryPrice;
                     st.t1_slPrice    = tradeSL;
                     st.t1_tpPrice    = entryPrice - (tradeSL - entryPrice) * InpTP1_Ratio;
                     st.t1_tpReached  = false;

                     DrawMarker(StringFormat("E1_Sell_%I64d", (long)cTime), cTime, entryPrice, 234, clrCrimson, isFrench ? "Entrée 1 Vente" : "Entry 1 Sell");
                     DrawHLine(StringFormat("SL1_%I64d", (long)cTime), cTime, cTime, tradeSL, clrRed, STYLE_DASH, 1, isFrench ? "Ligne Stop Loss 1" : "Stop Loss Line 1");

                     if(InpEnableAlerts && i == rates_total - 1 && prev_calculated > 0 && cTime != lastAlertBar)
                     {
                        lastAlertBar = cTime;
                        string msg = isFrench
                           ? StringFormat("🔻 [%s] [%s] Triple Polarité Entrée 1 VENTE @ %s | SL: %s", _Symbol, EnumToString(_Period), DoubleToString(entryPrice, _Digits), DoubleToString(tradeSL, _Digits))
                           : StringFormat("🔻 [%s] [%s] Triple Polarity Entry 1 SELL @ %s | SL: %s", _Symbol, EnumToString(_Period), DoubleToString(entryPrice, _Digits), DoubleToString(tradeSL, _Digits));
                        Alert(msg);
                        if(InpEnablePush) SendNotification(msg);
                     }
                  }
                  st.setup1Step = 0;
                  st.level1     = 0.0;
               }
            }
         }
      }

      // ==============================================================
      // ENTRY 2 MECHANISM (Cloud Alignment Cross)
      // ==============================================================
      if(InpEnableEntry2 && !st.entry2Taken && st.cloudCrossOccurred && filterAllowed && tradeSL > 0.0)
      {
         if(st.polarity == 1)
         {
            if(ma5[i] <= top || ma20[i] <= top) { st.setup2Step = 0; st.level2 = 0.0; }
            else
            {
               if(ma5[i] > ma20[i] && st.setup2Step != 2) { st.setup2Step = 1; st.level2 = MathMax(st.level2, cHigh); }
               else if(ma5[i] <= ma20[i] && st.setup2Step == 1) { st.setup2Step = 2; }
               else if(st.setup2Step == 2 && cHigh >= st.level2)
               {
                  double entryPrice = MathMax(cOpen, st.level2);
                  double slDist = MathAbs(entryPrice - tradeSL);
                  // 5. Check min SL percent for Entry 2 as well
                  if(slDist / entryPrice >= (InpMinSLPercent / 100.0))
                  {
                     st.entry2Taken   = true;
                     st.t2_active     = true;
                     st.t2_entryTime  = cTime;
                     st.t2_entryPrice = entryPrice;
                     st.t2_slPrice    = tradeSL;
                     st.t2_tpPrice    = entryPrice + (entryPrice - tradeSL) * InpTP1_Ratio;
                     st.t2_tpReached  = false;

                     DrawMarker(StringFormat("E2_Buy_%I64d", (long)cTime), cTime, entryPrice, 221, clrAqua, isFrench ? "Entrée 2 Achat (Alignement Nuage)" : "Entry 2 Buy (Cloud Alignment)");
                     DrawHLine(StringFormat("SL2_%I64d", (long)cTime), cTime, cTime, tradeSL, clrRed, STYLE_DOT, 1, isFrench ? "Ligne Stop Loss 2" : "Stop Loss Line 2");

                     // 1. Alert for Entry 2 Buy added
                     if(InpEnableAlerts && i == rates_total - 1 && prev_calculated > 0 && cTime != lastAlertBar)
                     {
                        lastAlertBar = cTime;
                        string msg = isFrench
                           ? StringFormat("🚀 [%s] [%s] Triple Polarité Entrée 2 ACHAT (Alignement Nuage) @ %s | SL: %s", _Symbol, EnumToString(_Period), DoubleToString(entryPrice, _Digits), DoubleToString(tradeSL, _Digits))
                           : StringFormat("🚀 [%s] [%s] Triple Polarity Entry 2 BUY (Cloud Alignment) @ %s | SL: %s", _Symbol, EnumToString(_Period), DoubleToString(entryPrice, _Digits), DoubleToString(tradeSL, _Digits));
                        Alert(msg);
                        if(InpEnablePush) SendNotification(msg);
                     }
                  }
                  st.setup2Step = 0;
                  st.level2     = 0.0;
               }
            }
         }
         else if(st.polarity == -1)
         {
            if(ma5[i] >= bot || ma20[i] >= bot) { st.setup2Step = 0; st.level2 = 0.0; }
            else
            {
               if(ma5[i] < ma20[i] && st.setup2Step != 2) { st.setup2Step = 1; st.level2 = (st.level2 == 0.0) ? cLow : MathMin(st.level2, cLow); }
               else if(ma5[i] >= ma20[i] && st.setup2Step == 1) { st.setup2Step = 2; }
               else if(st.setup2Step == 2 && cLow <= st.level2 && st.level2 > 0.0)
               {
                  double entryPrice = MathMin(cOpen, st.level2);
                  double slDist = MathAbs(entryPrice - tradeSL);
                  if(slDist / entryPrice >= (InpMinSLPercent / 100.0))
                  {
                     st.entry2Taken   = true;
                     st.t2_active     = true;
                     st.t2_entryTime  = cTime;
                     st.t2_entryPrice = entryPrice;
                     st.t2_slPrice    = tradeSL;
                     st.t2_tpPrice    = entryPrice - (tradeSL - entryPrice) * InpTP1_Ratio;
                     st.t2_tpReached  = false;

                     DrawMarker(StringFormat("E2_Sell_%I64d", (long)cTime), cTime, entryPrice, 222, clrMagenta, isFrench ? "Entrée 2 Vente (Alignement Nuage)" : "Entry 2 Sell (Cloud Alignment)");
                     DrawHLine(StringFormat("SL2_%I64d", (long)cTime), cTime, cTime, tradeSL, clrRed, STYLE_DOT, 1, isFrench ? "Ligne Stop Loss 2" : "Stop Loss Line 2");

                     // 1. Alert for Entry 2 Sell added
                     if(InpEnableAlerts && i == rates_total - 1 && prev_calculated > 0 && cTime != lastAlertBar)
                     {
                        lastAlertBar = cTime;
                        string msg = isFrench
                           ? StringFormat("🔻 [%s] [%s] Triple Polarité Entrée 2 VENTE (Alignement Nuage) @ %s | SL: %s", _Symbol, EnumToString(_Period), DoubleToString(entryPrice, _Digits), DoubleToString(tradeSL, _Digits))
                           : StringFormat("🔻 [%s] [%s] Triple Polarity Entry 2 SELL (Cloud Alignment) @ %s | SL: %s", _Symbol, EnumToString(_Period), DoubleToString(entryPrice, _Digits), DoubleToString(tradeSL, _Digits));
                        Alert(msg);
                        if(InpEnablePush) SendNotification(msg);
                     }
                  }
                  st.setup2Step = 0;
                  st.level2     = 0.0;
               }
            }
         }
      }

      // Check Exits & Stops on Trade 1 (7. Update SL line end to current candle)
      if(st.t1_active)
      {
         UpdateHLineEnd(StringFormat("SL1_%I64d", (long)st.t1_entryTime), cTime);

         if((st.polarity == 1 && cLow <= st.t1_slPrice) || (st.polarity == -1 && cHigh >= st.t1_slPrice))
         {
            DrawMarker(StringFormat("HitSL_T1_%I64d", (long)cTime), cTime, st.t1_slPrice, 251, clrRed, isFrench ? "Stop Loss 1 Touché" : "Trade 1 Stop Loss Hit");
            st.t1_active = false;
         }
         else if(InpUsePartial && !st.t1_tpReached)
         {
            if((st.polarity == 1 && cHigh >= st.t1_tpPrice) || (st.polarity == -1 && cLow <= st.t1_tpPrice))
            {
               DrawMarker(StringFormat("TP1_T1_%I64d", (long)cTime), cTime, st.t1_tpPrice, 217, clrYellow, isFrench ? "Objectif Partiel TP1 Touché" : "TP1 Partial Hit");
               st.t1_tpReached = true;
            }
         }
      }

      // Check Exits & Stops on Trade 2 (7. Update SL line end to current candle)
      if(st.t2_active)
      {
         UpdateHLineEnd(StringFormat("SL2_%I64d", (long)st.t2_entryTime), cTime);

         if((st.polarity == 1 && cLow <= st.t2_slPrice) || (st.polarity == -1 && cHigh >= st.t2_slPrice))
         {
            DrawMarker(StringFormat("HitSL_T2_%I64d", (long)cTime), cTime, st.t2_slPrice, 251, clrRed, isFrench ? "Stop Loss 2 Touché" : "Trade 2 Stop Loss Hit");
            st.t2_active = false;
         }
         else if(InpUsePartial && !st.t2_tpReached)
         {
            if((st.polarity == 1 && cHigh >= st.t2_tpPrice) || (st.polarity == -1 && cLow <= st.t2_tpPrice))
            {
               DrawMarker(StringFormat("TP1_T2_%I64d", (long)cTime), cTime, st.t2_tpPrice, 217, clrYellow, isFrench ? "Objectif Partiel TP1 Touché" : "TP1 Partial Hit");
               st.t2_tpReached = true;
            }
         }
      }

      g_stateHistory[i] = st;
   }

   return rates_total;
}
//+------------------------------------------------------------------+
