//+------------------------------------------------------------------+
//|                                       Paolo_Cloud_Traversal.mq5   |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"
#property version   "1.00"
#property description "Binary cloud trend ribbon with single-trade sequence, far-cloud SL & scaling TP"
#property indicator_separate_window

#property indicator_minimum 0.0
#property indicator_maximum 1.5

#property indicator_buffers 7
#property indicator_plots   6

//--- Plot 1 : Ruban Binaire (Vert ou Rouge)
#property indicator_label1  "Tendance Cloud"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrLimeGreen, clrCrimson
#property indicator_style1  STYLE_SOLID
#property indicator_width1  4

//--- Plot 2 : Entrée Achat
#property indicator_label2  "Entrée Achat"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrLime
#property indicator_width2  4

//--- Plot 3 : Entrée Vente
#property indicator_label3  "Entrée Vente"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrRed
#property indicator_width2  4

//--- Plot 4 : TP1 (50% à 1:1)
#property indicator_label4  "TP1 Atteint"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrGold
#property indicator_width4  3

//--- Plot 5 : TP2 (35% à 1:3)
#property indicator_label5  "TP2 Atteint"
#property indicator_type5   DRAW_ARROW
#property indicator_color5  clrDarkOrange
#property indicator_width5  3

//--- Plot 6 : Sortie Finale Fin de Tendance
#property indicator_label6  "Sortie Fin Tendance"
#property indicator_type6   DRAW_ARROW
#property indicator_color6  clrAqua
#property indicator_width6  3

//+------------------------------------------------------------------+
//| Enums                                                            |
//+------------------------------------------------------------------+
enum ENUM_APP_LANG
{
   LANG_AUTO = 0, // Auto (Terminal Language)
   LANG_EN   = 1, // English
   LANG_FR   = 2  // Français
};

enum ENUM_DIRECTION_MODE
{
   DIR_BOTH      = 0, // Les Deux / Both
   DIR_BUY_ONLY  = 1, // Achat Uniquement / Buy Only
   DIR_SELL_ONLY = 2  // Vente Uniquement / Sell Only
};

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "=== 0. Langue / Language ==="
input ENUM_APP_LANG       InpLanguage         = LANG_AUTO;    // Langue / Language

input group "=== 1. Filtre de Direction ==="
input ENUM_DIRECTION_MODE InpDirectionMode    = DIR_BUY_ONLY; // Direction autorisée / Direction Mode

input group "=== 2. Périodes des 4 Moyennes Mobiles ==="
input int                 InpPeriodMicro      = 5;            // MM Micro (Trigger 5)
input int                 InpPeriodTraverse   = 20;           // MM Traversée (Pilote 20)
input int                 InpPeriodMacro1     = 1280;         // MM Macro A (1280)
input int                 InpPeriodMacro2     = 5120;         // MM Macro B (5120)
input ENUM_MA_METHOD      InpMAMethod         = MODE_SMA;     // Méthode MA
input ENUM_APPLIED_PRICE  InpAppliedPrice     = PRICE_CLOSE;  // Prix appliqué

input group "=== 3. Paliers TP (1:1 & 1:3) ==="
input double              InpTP1_Ratio        = 1.0;          // Ratio TP1 (1:1 -> 50%)
input double              InpTP2_Ratio        = 3.0;          // Ratio TP2 (1:3 -> 35%)
input double              InpBufferSLPoints   = 30.0;         // Marge de SL (Points)

input group "=== 4. Affichage & Alertes ==="
input bool                InpDrawOnChart      = true;         // Afficher flèches & textes sur bougies
input bool                InpEnableAlerts     = true;         // Alertes sonores / pop-up
input bool                InpEnablePush       = false;        // Notifications push mobiles

//--- Indicator Buffers
double BufferRibbonVal[];
double BufferRibbonColor[];
double BufferBuyArrow[];
double BufferSellArrow[];
double BufferTP1[];
double BufferTP2[];
double BufferExit[];

// Handles
int h_ma5, h_ma20, h_ma1280, h_ma5120;
int maxRequiredBars = 0;
bool isFrench = false;
string objPrefix = "";
datetime lastAlertTime = 0;

// Structures d'état
struct CloudTrade
{
   bool     active;
   int      tradeDir;   // +1 Buy, -1 Sell
   datetime entryTime;
   double   entryPrice;
   double   slPrice;
   double   tp1Price;
   double   tp2Price;
   bool     tp1Hit;
   bool     tp2Hit;
   int      exitEvent;  // 0=None, 1=SL, 2=TP1, 3=TP2, 4=ExitCloud
};

struct CloudBarState
{
   int        activeTrendColor; // 0=Green, 1=Red, -1=None
   bool       tradeTakenInTrend;
   int        setupStep;
   double     peakPivot;
   CloudTrade trade;
};

CloudBarState g_stateHistory[];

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
int OnInit()
{
   InitLanguage();

   maxRequiredBars = MathMax(MathMax(InpPeriodMicro, InpPeriodTraverse), 
                             MathMax(InpPeriodMacro1, InpPeriodMacro2));

   if(maxRequiredBars <= 0) return INIT_PARAMETERS_INCORRECT;

   objPrefix = StringFormat("PaoloCloud_%d_%d_%d_%d_", InpPeriodMicro, InpPeriodTraverse, InpPeriodMacro1, InpPeriodMacro2);
   ObjectsDeleteAll(0, objPrefix);

   SetIndexBuffer(0, BufferRibbonVal,   INDICATOR_DATA);
   SetIndexBuffer(1, BufferRibbonColor, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, BufferBuyArrow,    INDICATOR_DATA);
   SetIndexBuffer(3, BufferSellArrow,   INDICATOR_DATA);
   SetIndexBuffer(4, BufferTP1,         INDICATOR_DATA);
   SetIndexBuffer(5, BufferTP2,         INDICATOR_DATA);
   SetIndexBuffer(6, BufferExit,        INDICATOR_DATA);

   ArraySetAsSeries(BufferRibbonVal,   false);
   ArraySetAsSeries(BufferRibbonColor, false);
   ArraySetAsSeries(BufferBuyArrow,    false);
   ArraySetAsSeries(BufferSellArrow,   false);
   ArraySetAsSeries(BufferTP1,         false);
   ArraySetAsSeries(BufferTP2,         false);
   ArraySetAsSeries(BufferExit,        false);

   // Wingdings
   PlotIndexSetInteger(1, PLOT_ARROW, 233); // Flèche Haut
   PlotIndexSetInteger(2, PLOT_ARROW, 234); // Flèche Bas
   PlotIndexSetInteger(3, PLOT_ARROW, 252); // Checkmark (TP1)
   PlotIndexSetInteger(4, PLOT_ARROW, 167); // Losange (TP2)
   PlotIndexSetInteger(5, PLOT_ARROW, 251); // Croix (Sortie)

   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(3, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(4, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(5, PLOT_EMPTY_VALUE, EMPTY_VALUE);

   string modeStr = (InpDirectionMode == DIR_BUY_ONLY)  ? "ACHAT ONLY" :
                    (InpDirectionMode == DIR_SELL_ONLY) ? "VENTE ONLY" : "TOUS";

   string shortName = StringFormat("Paolo Cloud Traversal [%d|%d|%d|%d] (%s)", 
                                   InpPeriodMicro, InpPeriodTraverse, InpPeriodMacro1, InpPeriodMacro2, modeStr);
   IndicatorSetString(INDICATOR_SHORTNAME, shortName);

   h_ma5    = iMA(_Symbol, _Period, InpPeriodMicro,    0, InpMAMethod, InpAppliedPrice);
   h_ma20   = iMA(_Symbol, _Period, InpPeriodTraverse, 0, InpMAMethod, InpAppliedPrice);
   h_ma1280 = iMA(_Symbol, _Period, InpPeriodMacro1,   0, InpMAMethod, InpAppliedPrice);
   h_ma5120 = iMA(_Symbol, _Period, InpPeriodMacro2,   0, InpMAMethod, InpAppliedPrice);

   if(h_ma5 == INVALID_HANDLE || h_ma20 == INVALID_HANDLE ||
      h_ma1280 == INVALID_HANDLE || h_ma5120 == INVALID_HANDLE)
      return INIT_FAILED;

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   IndicatorRelease(h_ma5);
   IndicatorRelease(h_ma20);
   IndicatorRelease(h_ma1280);
   IndicatorRelease(h_ma5120);
   ObjectsDeleteAll(0, objPrefix);
}

//+------------------------------------------------------------------+
void DrawChartText(string id, datetime t, double price, string txt, color clr)
{
   if(!InpDrawOnChart) return;
   string objName = objPrefix + id + "_" + IntegerToString((long)t);
   if(ObjectFind(0, objName) >= 0) return;

   ObjectCreate(0, objName, OBJ_TEXT, 0, t, price);
   ObjectSetString(0,  objName, OBJPROP_TEXT, txt);
   ObjectSetInteger(0, objName, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, objName, OBJPROP_FONTSIZE, 9);
   ObjectSetString(0,  objName, OBJPROP_FONT, "Arial Bold");
   ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, objName, OBJPROP_HIDDEN, true);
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
   if(rates_total < maxRequiredBars + 25)
      return 0;

   if(BarsCalculated(h_ma5) < rates_total || BarsCalculated(h_ma20) < rates_total ||
      BarsCalculated(h_ma1280) < rates_total || BarsCalculated(h_ma5120) < rates_total)
      return 0;

   if(prev_calculated == 0)
   {
      ObjectsDeleteAll(0, objPrefix);
      lastAlertTime = (rates_total > 2) ? time[rates_total - 2] : 0;
   }

   int start   = (prev_calculated == 0) ? 0 : prev_calculated - 1;
   int to_copy = (prev_calculated == 0) ? rates_total : (rates_total - start + 2);
   if(to_copy > rates_total) to_copy = rates_total;

   double ma5[], ma20[], ma1280[], ma5120[];
   ArraySetAsSeries(ma5, false);
   ArraySetAsSeries(ma20, false);
   ArraySetAsSeries(ma1280, false);
   ArraySetAsSeries(ma5120, false);

   if(CopyBuffer(h_ma5,    0, 0, to_copy, ma5) != to_copy ||
      CopyBuffer(h_ma20,   0, 0, to_copy, ma20) != to_copy ||
      CopyBuffer(h_ma1280, 0, 0, to_copy, ma1280) != to_copy ||
      CopyBuffer(h_ma5120, 0, 0, to_copy, ma5120) != to_copy)
      return 0;

   int base_idx = rates_total - to_copy;

   if(ArraySize(g_stateHistory) < rates_total)
      ArrayResize(g_stateHistory, rates_total + 500);

   for(int i = start; i < rates_total; i++)
   {
      BufferBuyArrow[i]  = EMPTY_VALUE;
      BufferSellArrow[i] = EMPTY_VALUE;
      BufferTP1[i]       = EMPTY_VALUE;
      BufferTP2[i]       = EMPTY_VALUE;
      BufferExit[i]      = EMPTY_VALUE;

      // Nettoyage intrabar de la bougie en cours pour éviter les signaux fantômes
      if(prev_calculated > 0)
      {
         string tStr = IntegerToString((long)time[i]);
         ObjectDelete(0, objPrefix + "BUY_" + tStr);
         ObjectDelete(0, objPrefix + "SELL_" + tStr);
         ObjectDelete(0, objPrefix + "TP1_" + tStr);
         ObjectDelete(0, objPrefix + "TP2_" + tStr);
         ObjectDelete(0, objPrefix + "SL_" + tStr);
         ObjectDelete(0, objPrefix + "EXIT_" + tStr);
      }

      if(i < maxRequiredBars - 1)
      {
         BufferRibbonVal[i]   = 0.0;
         BufferRibbonColor[i] = 0;
         CloudBarState emp; ZeroMemory(emp); emp.activeTrendColor = -1;
         g_stateHistory[i] = emp;
         continue;
      }

      int k = i - base_idx;
      datetime cTime = time[i];
      double cOpen   = open[i];
      double cHigh   = high[i];
      double cLow    = low[i];
      double cClose  = close[i];

      double m5Val    = ma5[k];
      double m20Val   = ma20[k];
      double m1280Val = ma1280[k];
      double m5120Val = ma5120[k];

      double cloudTop = MathMax(m1280Val, m5120Val);
      double cloudBot = MathMin(m1280Val, m5120Val);

      // Récupération de l'état de la bougie précédente
      CloudBarState st = (i > 0) ? g_stateHistory[i - 1] : g_stateHistory[0];
      st.trade.exitEvent = 0;

      // 1. Tendance Binaire
      int prevColor = st.activeTrendColor;
      if(m20Val > cloudTop)      st.activeTrendColor = 0; // Vert
      else if(m20Val < cloudBot) st.activeTrendColor = 1; // Rouge

      BufferRibbonVal[i]   = 1.0;
      BufferRibbonColor[i] = (st.activeTrendColor == 1) ? 1 : 0;

      // 2. Inversion de Tendance : Réarmement du trade unique
      if(st.activeTrendColor != prevColor && prevColor != -1)
      {
         st.tradeTakenInTrend = false;
         st.setupStep         = 0;
         st.peakPivot         = -1.0;
      }

      // 3. Suivi du Trade Virtuel Actif (TP1, TP2, Stop, Sortie finale)
      if(st.trade.active && cTime > st.trade.entryTime)
      {
         if(st.trade.tradeDir == 1) // Trade Achat
         {
            // Stop Loss
            if(cLow <= st.trade.slPrice)
            {
               st.trade.active    = false;
               st.trade.exitEvent = 1; // SL
               BufferExit[i]      = 1.25;
               DrawChartText("SL", cTime, cLow, "✖ STOP ACHAT", clrRed);
            }
            // TP1 (1:1 - 50%)
            else if(!st.trade.tp1Hit && cHigh >= st.trade.tp1Price)
            {
               st.trade.tp1Hit    = true;
               st.trade.exitEvent = 2; // TP1
               BufferTP1[i]       = 1.25;
               DrawChartText("TP1", cTime, cHigh, "★ TP1 (1:1)", clrGold);
            }
            // TP2 (1:3 - 35%)
            else if(st.trade.tp1Hit && !st.trade.tp2Hit && cHigh >= st.trade.tp2Price)
            {
               st.trade.tp2Hit    = true;
               st.trade.exitEvent = 3; // TP2
               BufferTP2[i]       = 1.25;
               DrawChartText("TP2", cTime, cHigh, "★ TP2 (1:3)", clrDarkOrange);
            }

            // Sortie Finale Fin de Tendance (indépendante des TP, testée après)
            if(st.trade.active && m20Val < cloudBot)
            {
               st.trade.active    = false;
               st.trade.exitEvent = 4; // Sortie finale
               BufferExit[i]      = 1.25;
               DrawChartText("EXIT", cTime, cLow, "✖ SORTIE TENDANCE", clrAqua);
            }
         }
         else if(st.trade.tradeDir == -1) // Trade Vente
         {
            // Stop Loss
            if(cHigh >= st.trade.slPrice)
            {
               st.trade.active    = false;
               st.trade.exitEvent = 1; // SL
               BufferExit[i]      = 1.25;
               DrawChartText("SL", cTime, cHigh, "✖ STOP VENTE", clrRed);
            }
            // TP1
            else if(!st.trade.tp1Hit && cLow <= st.trade.tp1Price)
            {
               st.trade.tp1Hit    = true;
               st.trade.exitEvent = 2;
               BufferTP1[i]       = 1.25;
               DrawChartText("TP1", cTime, cLow, "★ TP1 (1:1)", clrGold);
            }
            // TP2
            else if(st.trade.tp1Hit && !st.trade.tp2Hit && cLow <= st.trade.tp2Price)
            {
               st.trade.tp2Hit    = true;
               st.trade.exitEvent = 3;
               BufferTP2[i]       = 1.25;
               DrawChartText("TP2", cTime, cLow, "★ TP2 (1:3)", clrDarkOrange);
            }

            // Sortie Finale Fin de Tendance (indépendante des TP, testée après)
            if(st.trade.active && m20Val > cloudTop)
            {
               st.trade.active    = false;
               st.trade.exitEvent = 4;
               BufferExit[i]      = 1.25;
               DrawChartText("EXIT", cTime, cHigh, "✖ SORTIE TENDANCE", clrAqua);
            }
         }
      }

      // 4. Séquence d'Entrée (1 seul trade par tendance)
      if(!st.tradeTakenInTrend && !st.trade.active)
      {
         // Achat (Tendance Verte)
         if(st.activeTrendColor == 0 && (InpDirectionMode == DIR_BOTH || InpDirectionMode == DIR_BUY_ONLY))
         {
            if(m20Val > cloudTop && m5Val > cloudTop)
            {
               int k_p = (k > 0) ? k - 1 : 0;
               bool cross5_20 = (m5Val > m20Val && ma5[k_p] <= ma20[k_p]);

               if(st.setupStep == 0 && cross5_20)
               {
                  st.setupStep = 1;
                  st.peakPivot = cHigh;
               }
               else if(st.setupStep == 1)
               {
                  if(cHigh > st.peakPivot) st.peakPivot = cHigh;
                  if(cLow <= m5Val || cClose < m5Val) st.setupStep = 2;
               }
               else if(st.setupStep == 2)
               {
                  if(cClose > st.peakPivot && st.peakPivot > 0.0)
                  {
                     st.tradeTakenInTrend = true;
                     st.setupStep         = 0;

                     double entryP = cClose;
                     double slP    = cloudBot - (InpBufferSLPoints * _Point);
                     double slDist = entryP - slP;

                     if(slDist > 0.0)
                     {
                        st.trade.active     = true;
                        st.trade.tradeDir   = 1;
                        st.trade.entryTime  = cTime;
                        st.trade.entryPrice = entryP;
                        st.trade.slPrice    = slP;
                        st.trade.tp1Price   = entryP + (slDist * InpTP1_Ratio);
                        st.trade.tp2Price   = entryP + (slDist * InpTP2_Ratio);
                        st.trade.tp1Hit     = false;
                        st.trade.tp2Hit     = false;

                        BufferBuyArrow[i] = 1.25;
                        DrawChartText("BUY", cTime, cLow, "▲ ACHAT", clrLime);
                     }
                  }
               }
            }
         }
         // Vente (Tendance Rouge)
         else if(st.activeTrendColor == 1 && (InpDirectionMode == DIR_BOTH || InpDirectionMode == DIR_SELL_ONLY))
         {
            if(m20Val < cloudBot && m5Val < cloudBot)
            {
               int k_p = (k > 0) ? k - 1 : 0;
               bool cross5_20 = (m5Val < m20Val && ma5[k_p] >= ma20[k_p]);

               if(st.setupStep == 0 && cross5_20)
               {
                  st.setupStep = 1;
                  st.peakPivot = cLow;
               }
               else if(st.setupStep == 1)
               {
                  if(cLow < st.peakPivot) st.peakPivot = cLow;
                  if(cHigh >= m5Val || cClose > m5Val) st.setupStep = 2;
               }
               else if(st.setupStep == 2)
               {
                  if(cClose < st.peakPivot && st.peakPivot < 9000000.0)
                  {
                     st.tradeTakenInTrend = true;
                     st.setupStep         = 0;

                     double entryP = cClose;
                     double slP    = cloudTop + (InpBufferSLPoints * _Point);
                     double slDist = slP - entryP;

                     if(slDist > 0.0)
                     {
                        st.trade.active     = true;
                        st.trade.tradeDir   = -1;
                        st.trade.entryTime  = cTime;
                        st.trade.entryPrice = entryP;
                        st.trade.slPrice    = slP;
                        st.trade.tp1Price   = entryP - (slDist * InpTP1_Ratio);
                        st.trade.tp2Price   = entryP - (slDist * InpTP2_Ratio);
                        st.trade.tp1Hit     = false;
                        st.trade.tp2Hit     = false;

                        BufferSellArrow[i] = 1.25;
                        DrawChartText("SELL", cTime, cHigh, "▼ VENTE", clrRed);
                     }
                  }
               }
            }
         }
      }

      g_stateHistory[i] = st;
   }

   // 5. Alertes sur barre clôturée
   if(InpEnableAlerts && rates_total > 2 && prev_calculated > 0)
   {
      int lastClosedBar = rates_total - 2;
      datetime barTime  = time[lastClosedBar];

      if(barTime != lastAlertTime)
      {
         CloudBarState stPrior  = g_stateHistory[lastClosedBar - 1];
         CloudBarState stClosed = g_stateHistory[lastClosedBar];

         // Entrée
         if(!stPrior.trade.active && stClosed.trade.active)
         {
            string act = (stClosed.trade.tradeDir == 1) ? (isFrench ? "ACHAT" : "BUY") : (isFrench ? "VENTE" : "SELL");
            string msg = StringFormat("[CLOUD] %s %s @ %.2f | SL: %.2f [%s]", act, _Symbol, stClosed.trade.entryPrice, stClosed.trade.slPrice, EnumToString(_Period));
            Alert(msg);
            if(InpEnablePush) SendNotification(msg);
         }

         // Événements de sortie
         if(stClosed.trade.exitEvent > 0)
         {
            string ev = "";
            if(stClosed.trade.exitEvent == 1)      ev = isFrench ? "STOP TOUCHÉ" : "STOP HIT";
            else if(stClosed.trade.exitEvent == 2) ev = isFrench ? "TP1 ATTEINT (1:1)" : "TP1 HIT (1:1)";
            else if(stClosed.trade.exitEvent == 3) ev = isFrench ? "TP2 ATTEINT (1:3)" : "TP2 HIT (1:3)";
            else if(stClosed.trade.exitEvent == 4) ev = isFrench ? "SORTIE FIN DE TENDANCE" : "END OF TREND EXIT";

            string msg = isFrench ? StringFormat("[CLOUD] %s sur %s [%s]", ev, _Symbol, EnumToString(_Period))
                                      : StringFormat("[CLOUD] %s on %s [%s]", ev, _Symbol, EnumToString(_Period));
            Alert(msg);
            if(InpEnablePush) SendNotification(msg);
         }

         lastAlertTime = barTime;
      }
   }

   return rates_total;
}
//+------------------------------------------------------------------+
