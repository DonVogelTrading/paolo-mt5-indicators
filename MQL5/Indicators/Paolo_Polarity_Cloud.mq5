//+------------------------------------------------------------------+
//|                                        Paolo_Polarity_Cloud.mq5  |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright   "DonVogel Trading"
#property link        "https://github.com/DonVogelTrading/paolo-mt5-indicators"
#property version     "1.00"
#property description "Polarité MM20 / MM1280 / MM5120, classée par le cloud MM5120 / MM81920."
#property description "Affichage et alertes uniquement : aucun ordre n'est passé."

#property indicator_chart_window
#property indicator_buffers 11
#property indicator_plots   9

#property indicator_label1  "Cloud 5120;Cloud 81920"
#property indicator_type1   DRAW_FILLING
#property indicator_color1  clrDarkGreen,clrMaroon
#property indicator_label2  "MM5120"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrDeepSkyBlue
#property indicator_width2  2
#property indicator_label3  "MM1280"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrWhite
#property indicator_width3  2
#property indicator_label4  "MM20"
#property indicator_type4   DRAW_LINE
#property indicator_color4  clrOrange
#property indicator_width4  1
#property indicator_label5  "Achat tendance"
#property indicator_type5   DRAW_ARROW
#property indicator_color5  clrLime
#property indicator_width5  3
#property indicator_label6  "Vente tendance"
#property indicator_type6   DRAW_ARROW
#property indicator_color6  clrRed
#property indicator_width6  3
#property indicator_label7  "Achat contre tendance"
#property indicator_type7   DRAW_ARROW
#property indicator_color7  clrGray
#property indicator_width7  1
#property indicator_label8  "Vente contre tendance"
#property indicator_type8   DRAW_ARROW
#property indicator_color8  clrGray
#property indicator_width8  1
#property indicator_label9  "Sortie"
#property indicator_type9   DRAW_ARROW
#property indicator_color9  clrGold
#property indicator_width9  2

#include <Paolo/PolarityCloudEngine.mqh>

input group "=== 1. Moyennes Mobiles / Moving Averages ==="
input int                InpFast          = 5;            // MM Rapide / Fast MA (5)
input int                InpSignal        = 20;           // MM Signal & Polarité / Signal MA (20)
input int                InpMid           = 1280;         // MM Polarité 1 / Polarity MA 1 (1280)
input int                InpSlow          = 5120;         // MM Polarité 2 / Polarity MA 2 (5120)
input int                InpTrend         = 81920;        // MM Tendance / Trend MA (81920)
input ENUM_MA_METHOD     InpMethod        = MODE_SMA;     // Méthode MM / MA Method
input ENUM_APPLIED_PRICE InpPrice         = PRICE_CLOSE;  // Prix appliqué / Applied Price

input group "=== 2. Signaux / Signals ==="
input bool               InpAllowCounter  = false;        // [ ] Suivre aussi les polarités contre la tendance
input ENUM_PC_EXIT       InpExitMode      = PC_EXIT_CLOUD;// Sortie / Exit (retour cloud ou polarité)
input double             InpMinSLPercent  = 0.15;         // Distance SL min (% prix) / Min SL Dist (%)

input group "=== 3. Affichage / Display ==="
input bool               InpShowFill      = true;         // [✔] Remplir le cloud 5120/81920 / Fill cloud
input bool               InpShowCounter   = true;         // [✔] Flèches grises contre tendance / Counter arrows
input bool               InpShowPolLines  = true;         // [✔] Lignes de changement de polarité / Polarity lines
input bool               InpShowTrades    = true;         // [✔] Stop et résultat en R / Stop and R result
input int                InpMaxObjects    = 40;           // Nombre d'éléments conservés / Objects kept
input color              InpBuyColor      = clrLime;      // Couleur achat / Buy color
input color              InpSellColor     = clrRed;       // Couleur vente / Sell color

input group "=== 4. Panneau / Panel ==="
input bool               InpShowPanel     = true;         // [✔] Afficher le panneau / Show panel
input ENUM_BASE_CORNER   InpPanelCorner   = CORNER_RIGHT_UPPER; // Coin du panneau / Panel corner
input int                InpPanelX        = 10;           // Marge horizontale (px) / X margin
input int                InpPanelY        = 28;           // Marge verticale (px) / Y margin
input int                InpPanelFontSize = 9;            // Taille du texte / Font size
input color              InpPanelColor    = clrWhite;     // Couleur du texte / Text color

input group "=== 5. Alertes / Alerts ==="
input bool               InpAlerts        = true;         // [✔] Alertes sonores & pop-up / Sound & pop-up
input bool               InpPush          = false;        // [ ] Notifications push mobiles / Mobile push
input bool               InpAlertPolarity = true;         // [✔] Changement de polarité / Polarity change
input bool               InpAlertEntry    = true;         // [✔] Signal d'entrée tendance / Trend entry
input bool               InpAlertCounter  = true;         // [✔] Signal contre tendance (info) / Counter signal (info)
input bool               InpAlertCloudOut = true;         // [✔] MM1280 sortie du cloud / MA1280 left the cloud
input bool               InpAlertExit     = true;         // [✔] Sortie du trade / Trade exit

#define PC_PREFIX "PPC_"
#define PC_LINES  5

double BufCloudA[], BufCloudB[], BufSlow[], BufMid[], BufSignal[];
double BufBuy[], BufSell[], BufCBuy[], BufCSell[], BufExit[];
double BufFast[];

int       h_fast = INVALID_HANDLE, h_signal = INVALID_HANDLE, h_mid = INVALID_HANDLE;
int       h_slow = INVALID_HANDLE, h_trend = INVALID_HANDLE;
PC_Params g_params;
PC_State  g_state;
datetime  g_polTimes[];
datetime  g_tradeTimes[];

//+------------------------------------------------------------------+
string TfName()
{
   string s = EnumToString((ENUM_TIMEFRAMES)_Period);
   StringReplace(s, "PERIOD_", "");
   return s;
}

string DirText(const int dir)
{
   return (dir == 1) ? "ACHAT" : "VENTE";
}

string TypeText(const int type)
{
   if(type == PC_TYPE_TREND)
      return "TENDANCE";
   if(type == PC_TYPE_COUNTER)
      return "CONTRE";
   return "SANS TENDANCE";
}

string ReasonText(const int reason)
{
   if(reason == PC_REASON_STOP)
      return "stop touché";
   if(reason == PC_REASON_CLOUD)
      return "MM1280 revenue dans le cloud";
   if(reason == PC_REASON_TREND)
      return "la tendance de fond a changé";
   if(reason == PC_REASON_POLARITY)
      return "changement de polarité";
   return "";
}

string PriceText(const double price)
{
   return DoubleToString(price, _Digits);
}

void Notify(const string text)
{
   string msg = "[Polarity Cloud] " + _Symbol + " " + TfName() + " : " + text;
   if(InpAlerts)
      Alert(msg);
   if(InpPush)
      SendNotification(msg);
}

//+------------------------------------------------------------------+
//| Objets graphiques                                                |
//+------------------------------------------------------------------+
void CommonProps(const string name, const color clr)
{
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

void DeleteTrade(const datetime t)
{
   string id = IntegerToString((long)t);
   ObjectDelete(0, PC_PREFIX + "SL_" + id);
   ObjectDelete(0, PC_PREFIX + "TR_" + id);
   ObjectDelete(0, PC_PREFIX + "TX_" + id);
}

// Mémorise t et renvoie la date à supprimer si la limite est dépassée (0 sinon)
datetime PushTime(datetime &list[], const datetime t)
{
   int n = ArraySize(list);
   int limit = MathMax(1, InpMaxObjects);
   if(n < limit)
   {
      ArrayResize(list, n + 1);
      list[n] = t;
      return 0;
   }
   datetime old = list[0];
   for(int i = 1; i < n; i++)
      list[i - 1] = list[i];
   list[n - 1] = t;
   return old;
}

void DrawPolarity(const datetime t, const int dir)
{
   if(!InpShowPolLines)
      return;
   datetime old = PushTime(g_polTimes, t);
   if(old > 0)
      ObjectDelete(0, PC_PREFIX + "POL_" + IntegerToString((long)old));

   string name = PC_PREFIX + "POL_" + IntegerToString((long)t);
   ObjectCreate(0, name, OBJ_VLINE, 0, t, 0.0);
   CommonProps(name, (dir == 1) ? InpBuyColor : InpSellColor);
   ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DOT);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
}

// Segment du stop, prolongé jusqu'à t2
void DrawStop(const datetime t1, const datetime t2, const double sl, const int dir)
{
   if(!InpShowTrades)
      return;
   string name = PC_PREFIX + "SL_" + IntegerToString((long)t1);
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_TREND, 0, t1, sl, t2, sl);
      CommonProps(name, (dir == 1) ? InpBuyColor : InpSellColor);
      ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DASH);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
   }
   else
      ObjectMove(0, name, 1, t2, sl);
}

void DrawResult(const datetime t1, const double p1, const datetime t2, const double p2, const double r)
{
   if(!InpShowTrades)
      return;
   string id   = IntegerToString((long)t1);
   string line = PC_PREFIX + "TR_" + id;
   color  clr  = (r > 0.0) ? InpBuyColor : InpSellColor;
   ObjectCreate(0, line, OBJ_TREND, 0, t1, p1, t2, p2);
   CommonProps(line, clr);
   ObjectSetInteger(0, line, OBJPROP_WIDTH, 2);
   ObjectSetInteger(0, line, OBJPROP_RAY_RIGHT, false);

   string text = PC_PREFIX + "TX_" + id;
   ObjectCreate(0, text, OBJ_TEXT, 0, t2, p2);
   CommonProps(text, clr);
   ObjectSetString(0, text, OBJPROP_TEXT, StringFormat("%+.1fR", r));
   ObjectSetString(0, text, OBJPROP_FONT, "Arial Bold");
   ObjectSetInteger(0, text, OBJPROP_FONTSIZE, 10);
   ObjectSetInteger(0, text, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
}

//+------------------------------------------------------------------+
//| Panneau                                                          |
//+------------------------------------------------------------------+
void PanelLine(const int n, const string text, const color clr)
{
   string name = PC_PREFIX + "HUD_" + IntegerToString(n);
   bool   low  = (InpPanelCorner == CORNER_LEFT_LOWER || InpPanelCorner == CORNER_RIGHT_LOWER);
   bool   rgt  = (InpPanelCorner == CORNER_RIGHT_UPPER || InpPanelCorner == CORNER_RIGHT_LOWER);
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0.0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, InpPanelCorner);
      ENUM_ANCHOR_POINT anchor = ANCHOR_LEFT_UPPER;
      if(low)
         anchor = rgt ? ANCHOR_RIGHT_LOWER : ANCHOR_LEFT_LOWER;
      else if(rgt)
         anchor = ANCHOR_RIGHT_UPPER;
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      int row = low ? (PC_LINES - 1 - n) : n;
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpPanelX);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpPanelY + row * (InpPanelFontSize + 7));
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpPanelFontSize);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
   }
   CommonProps(name, clr);
   // Un label MT5 affiche 63 caractères au maximum
   ObjectSetString(0, name, OBJPROP_TEXT, StringSubstr(text, 0, 63));
}

void UpdatePanel(const double mid, const double slow, const double trendMA, const double price)
{
   if(!InpShowPanel)
      return;

   PanelLine(0, "=== Paolo Polarity Cloud ===", clrGold);

   string trendText = "indisponible (historique insuffisant)";
   string midText   = "-";
   if(g_state.trend != 0)
   {
      double d = (double)g_state.trend;
      trendText = (g_state.trend == 1) ? "HAUSSIER" : "BAISSIER";
      if((mid - slow) * d > 0.0)
         midText = "sortie du cloud (avance)";
      else if((mid - trendMA) * d > 0.0)
         midText = "dans le cloud";
      else
         midText = "au-delà de la MM81920";
   }
   PanelLine(1, "Cloud : " + trendText, InpPanelColor);
   PanelLine(2, "MM1280 : " + midText, InpPanelColor);

   if(g_state.polarity == 0)
      PanelLine(3, "Polarité : en attente", InpPanelColor);
   else
      PanelLine(3, StringFormat("Polarité : %s %s depuis %s",
                                (g_state.polarity == 1) ? "ACHETEUSE" : "VENDEUSE",
                                TypeText(PC_Type(g_state.polarity, g_state.trend)),
                                TimeToString(g_state.polSince, TIME_DATE | TIME_MINUTES)),
                (g_state.polarity == 1) ? InpBuyColor : InpSellColor);

   string status = "attente d'un changement de polarité";
   if(g_state.inPos)
   {
      double r = (g_state.posRisk > 0.0) ? (price - g_state.posEntry) * (double)g_state.posDir / g_state.posRisk : 0.0;
      status = StringFormat("%s en cours %+.1fR | stop %s", DirText(g_state.posDir), r, PriceText(g_state.posSL));
   }
   else if(g_state.waiting && g_state.pullback)
      status = StringFormat("%s si cassure %s", DirText(g_state.polarity), PriceText(g_state.level));
   else if(g_state.waiting)
      status = "attente du pullback 5/20";
   PanelLine(4, "État : " + status, InpPanelColor);
}

//+------------------------------------------------------------------+
//| Événements d'une bougie clôturée                                 |
//+------------------------------------------------------------------+
void HandleEvents(const PC_Events &ev, const int i, const datetime t, const double high, const double low, const bool live)
{
   if(ev.exit)
   {
      BufExit[i] = ev.exitPrice;
      if(live && InpAlertExit)
         Notify(StringFormat("SORTIE %s @ %s (%+.1fR) : %s", DirText(ev.exitDir), PriceText(ev.exitPrice),
                             ev.exitR, ReasonText(ev.exitReason)));
   }

   if(ev.cloudOut && live && InpAlertCloudOut)
      Notify("MM1280 sortie du cloud : mouvement confirmé, garder le trade");

   if(ev.entry)
   {
      if(ev.entryType == PC_TYPE_TREND)
      {
         if(ev.entryDir == 1)
            BufBuy[i] = low;
         else
            BufSell[i] = high;
      }
      else if(ev.entryDir == 1)
         BufCBuy[i] = low;
      else
         BufCSell[i] = high;

      if(InpShowTrades)
      {
         datetime old = PushTime(g_tradeTimes, t);
         if(old > 0)
            DeleteTrade(old);
      }
      DrawStop(t, t + PeriodSeconds(), ev.entrySL, ev.entryDir);

      if(live && InpAlertEntry)
         Notify(StringFormat("SIGNAL %s %s @ %s | stop %s", DirText(ev.entryDir), TypeText(ev.entryType),
                             PriceText(ev.entryPrice), PriceText(ev.entrySL)));
   }

   if(ev.ignored && ev.ignoredReason == PC_IGN_COUNTER_OFF)
   {
      if(InpShowCounter)
      {
         if(ev.ignoredDir == 1)
            BufCBuy[i] = low;
         else
            BufCSell[i] = high;
      }
      if(live && InpAlertCounter)
         Notify(StringFormat("signal %s CONTRE la tendance @ %s : info, non suivi",
                             DirText(ev.ignoredDir), PriceText(ev.ignoredPrice)));
   }

   if(ev.polChanged)
   {
      DrawPolarity(t, ev.polDir);
      if(live && InpAlertPolarity)
         Notify(StringFormat("polarité %s (%s) : attendre pullback 5/20 puis cassure",
                             (ev.polDir == 1) ? "ACHETEUSE" : "VENDEUSE", TypeText(ev.polType)));
   }
}

//+------------------------------------------------------------------+
void SetArrow(const int plot, const int code, const int shift)
{
   PlotIndexSetInteger(plot, PLOT_ARROW, code);
   PlotIndexSetInteger(plot, PLOT_ARROW_SHIFT, shift);
}

int OnInit()
{
   if(!(InpFast > 0 && InpFast < InpSignal && InpSignal < InpMid && InpMid < InpSlow && InpSlow < InpTrend))
   {
      Print("[Polarity Cloud] Les périodes doivent être croissantes : 5 < 20 < 1280 < 5120 < 81920");
      return INIT_PARAMETERS_INCORRECT;
   }

   SetIndexBuffer(0,  BufCloudA, INDICATOR_DATA);
   SetIndexBuffer(1,  BufCloudB, INDICATOR_DATA);
   SetIndexBuffer(2,  BufSlow,   INDICATOR_DATA);
   SetIndexBuffer(3,  BufMid,    INDICATOR_DATA);
   SetIndexBuffer(4,  BufSignal, INDICATOR_DATA);
   SetIndexBuffer(5,  BufBuy,    INDICATOR_DATA);
   SetIndexBuffer(6,  BufSell,   INDICATOR_DATA);
   SetIndexBuffer(7,  BufCBuy,   INDICATOR_DATA);
   SetIndexBuffer(8,  BufCSell,  INDICATOR_DATA);
   SetIndexBuffer(9,  BufExit,   INDICATOR_DATA);
   SetIndexBuffer(10, BufFast,   INDICATOR_CALCULATIONS);

   for(int p = 0; p < 9; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, InpTrend - 1);
   PlotIndexSetInteger(1, PLOT_DRAW_BEGIN, InpSlow - 1);
   PlotIndexSetInteger(2, PLOT_DRAW_BEGIN, InpMid - 1);
   PlotIndexSetInteger(3, PLOT_DRAW_BEGIN, InpSignal - 1);
   if(!InpShowFill)
      PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_NONE);
   SetArrow(4, 233, 14);
   SetArrow(5, 234, -14);
   SetArrow(6, 233, 14);
   SetArrow(7, 234, -14);
   SetArrow(8, 251, 0);

   h_fast   = iMA(_Symbol, _Period, InpFast,   0, InpMethod, InpPrice);
   h_signal = iMA(_Symbol, _Period, InpSignal, 0, InpMethod, InpPrice);
   h_mid    = iMA(_Symbol, _Period, InpMid,    0, InpMethod, InpPrice);
   h_slow   = iMA(_Symbol, _Period, InpSlow,   0, InpMethod, InpPrice);
   h_trend  = iMA(_Symbol, _Period, InpTrend,  0, InpMethod, InpPrice);
   if(h_fast == INVALID_HANDLE || h_signal == INVALID_HANDLE || h_mid == INVALID_HANDLE ||
      h_slow == INVALID_HANDLE || h_trend == INVALID_HANDLE)
   {
      Print("[Polarity Cloud] Création des moyennes mobiles impossible, erreur ", GetLastError());
      return INIT_FAILED;
   }

   g_params.allowCounter = InpAllowCounter;
   g_params.allowedDir   = 0;
   g_params.exitMode     = InpExitMode;
   g_params.minSLPercent = InpMinSLPercent;
   PC_Reset(g_state);

   IndicatorSetString(INDICATOR_SHORTNAME, "Paolo Polarity Cloud");
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   ObjectsDeleteAll(0, PC_PREFIX);
   IndicatorRelease(h_fast);
   IndicatorRelease(h_signal);
   IndicatorRelease(h_mid);
   IndicatorRelease(h_slow);
   IndicatorRelease(h_trend);
   ChartRedraw(0);
}

bool CopyMA(const int handle, double &buffer[], const int count, const int from, const int total)
{
   if(CopyBuffer(handle, 0, 0, count, buffer) != count)
      return false;
   for(int i = from; i < total; i++)
      if(buffer[i] == EMPTY_VALUE)
         buffer[i] = 0.0;
   return true;
}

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
   if(rates_total <= InpSlow + 2)
   {
      if(prev_calculated == 0)
         Comment("Paolo Polarity Cloud : historique insuffisant (" + IntegerToString(rates_total) + " bougies)");
      return 0;
   }

   if(BarsCalculated(h_fast) < rates_total || BarsCalculated(h_signal) < rates_total ||
      BarsCalculated(h_mid) < rates_total || BarsCalculated(h_slow) < rates_total ||
      BarsCalculated(h_trend) < rates_total)
      return prev_calculated;

   bool full  = (prev_calculated <= 0 || prev_calculated > rates_total);
   int  from  = full ? 0 : prev_calculated - 1; // Bougie qui était en cours au dernier passage
   int  count = rates_total - from;

   if(!CopyMA(h_fast,   BufFast,   count, from, rates_total) ||
      !CopyMA(h_signal, BufSignal, count, from, rates_total) ||
      !CopyMA(h_mid,    BufMid,    count, from, rates_total) ||
      !CopyMA(h_slow,   BufSlow,   count, from, rates_total) ||
      !CopyMA(h_trend,  BufCloudB, count, from, rates_total))
      return prev_calculated;

   if(full)
   {
      Comment("");
      ObjectsDeleteAll(0, PC_PREFIX);
      ArrayResize(g_polTimes, 0);
      ArrayResize(g_tradeTimes, 0);
      PC_Reset(g_state);
   }

   for(int i = from; i < rates_total; i++)
   {
      BufCloudA[i] = (BufCloudB[i] > 0.0) ? BufSlow[i] : 0.0;
      BufBuy[i]    = 0.0;
      BufSell[i]   = 0.0;
      BufCBuy[i]   = 0.0;
      BufCSell[i]  = 0.0;
      BufExit[i]   = 0.0;
   }

   // Le moteur ne reçoit que des bougies clôturées
   for(int i = from; i < rates_total - 1 && !IsStopped(); i++)
   {
      if(i < InpSlow)
         continue;

      PC_Bar b;
      b.time     = time[i];
      b.open     = open[i];
      b.high     = high[i];
      b.low      = low[i];
      b.close    = close[i];
      b.maFast   = BufFast[i];
      b.maSignal = BufSignal[i];
      b.ma1280   = BufMid[i];
      b.ma5120   = BufSlow[i];
      b.ma81920  = BufCloudB[i];

      double    entryPrice = g_state.posEntry;
      double    entrySL    = g_state.posSL;
      PC_Events ev;
      PC_Step(g_params, b, g_state, ev);

      bool live = (!full && time[i] >= TimeCurrent() - 3 * PeriodSeconds());
      if(ev.exit)
      {
         DrawStop(ev.exitEntryTime, time[i], entrySL, ev.exitDir);
         DrawResult(ev.exitEntryTime, entryPrice, time[i], ev.exitPrice, ev.exitR);
      }
      HandleEvents(ev, i, time[i], high[i], low[i], live);
   }

   int last = rates_total - 1;
   if(g_state.inPos)
      DrawStop(g_state.posTime, time[last], g_state.posSL, g_state.posDir);
   UpdatePanel(BufMid[last], BufSlow[last], BufCloudB[last], close[last]);
   return rates_total;
}
//+------------------------------------------------------------------+
