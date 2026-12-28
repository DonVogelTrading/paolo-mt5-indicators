//+------------------------------------------------------------------+
//|                                        Paolo_Polarity_Cloud.mq5  |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright   "DonVogel Trading"
#property link        "https://github.com/DonVogelTrading/paolo-mt5-indicators"
#property version     "1.12"
#property description "Polarité MM20 / MM1280 / MM5120, classée par le cloud MM5120 / MM81920."
#property description "Affichage et alertes uniquement : aucun ordre n'est passé."

#property indicator_separate_window
#property indicator_minimum 0.0
#property indicator_buffers 18
#property indicator_plots   7

// Bandes, de bas en haut : fond (cloud), position de la MM1280, polarité
#property indicator_label1  "Fond 5120/81920"
#property indicator_type1   DRAW_COLOR_HISTOGRAM2
#property indicator_color1  clrLime,clrCrimson,clrDimGray,clrOrange
#property indicator_width1  4
#property indicator_label2  "MM1280"
#property indicator_type2   DRAW_COLOR_HISTOGRAM2
#property indicator_color2  clrLime,clrCrimson,clrDimGray,clrOrange
#property indicator_width2  4
#property indicator_label3  "Polarité"
#property indicator_type3   DRAW_COLOR_HISTOGRAM2
#property indicator_color3  clrLime,clrCrimson,clrDimGray,clrOrange
#property indicator_width3  4
#property indicator_label4  "Achat tendance"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrLime
#property indicator_width4  3
#property indicator_label5  "Vente tendance"
#property indicator_type5   DRAW_ARROW
#property indicator_color5  clrRed
#property indicator_width5  3
#property indicator_label6  "Achat non pris"
#property indicator_type6   DRAW_ARROW
#property indicator_color6  clrGray
#property indicator_width6  1
#property indicator_label7  "Vente non prise"
#property indicator_type7   DRAW_ARROW
#property indicator_color7  clrGray
#property indicator_width7  1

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
input bool               InpEntryInCloud  = true;         // [✔] Ignorer les polarités apparues après la sortie de la 1280
input ENUM_PC_EXIT       InpExitMode      = PC_EXIT_CLOUD;// Sortie / Exit (retour cloud ou polarité)
input double             InpMinSLPercent  = 0.15;         // Distance SL min (% prix) / Min SL Dist (%)

input group "=== 3. Fenêtre de l'indicateur / Indicator window ==="
input bool               InpShowPanel     = true;         // [✔] Afficher les états / Show status lines
input int                InpPanelFontSize = 9;            // Taille du texte / Font size
input color              InpPanelColor    = clrWhite;     // Couleur du texte / Text color

input group "=== 4. Repères sur le graphique / Chart marks ==="
input bool               InpShowArrows    = true;         // [✔] Flèches des signaux tendance / Trend arrows
input bool               InpShowTrades    = true;         // [✔] Stop et résultat en R / Stop and R result
input bool               InpShowCounter   = false;        // [ ] Flèches grises contre tendance / Counter arrows
input bool               InpShowPolLines  = false;        // [ ] Lignes de changement de polarité / Polarity lines
input int                InpMaxObjects    = 40;           // Nombre d'éléments conservés / Objects kept
input color              InpBuyColor      = clrLime;      // Couleur achat / Buy color
input color              InpSellColor     = clrRed;       // Couleur vente / Sell color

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
#define PC_ARROW_Y 3.35

// Index des couleurs des bandes
#define PC_CLR_UP   0
#define PC_CLR_DOWN 1
#define PC_CLR_NONE 2
#define PC_CLR_IN   3

double BufBgLow[], BufBgHigh[], BufBgColor[];
double BufMidLow[], BufMidHigh[], BufMidColor[];
double BufPolLow[], BufPolHigh[], BufPolColor[];
double BufBuy[], BufSell[], BufCBuy[], BufCSell[];
double BufFast[], BufSignal[], BufMid[], BufSlow[], BufTrend[];

int       h_fast = INVALID_HANDLE, h_signal = INVALID_HANDLE, h_mid = INVALID_HANDLE;
int       h_slow = INVALID_HANDLE, h_trend = INVALID_HANDLE;
PC_Params g_params;
PC_State  g_state;
double    g_scaleTop = 0.0;
datetime  g_polTimes[];
datetime  g_tradeTimes[];
datetime  g_counterTimes[];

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
   ObjectDelete(0, PC_PREFIX + "AR_" + id);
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

// Flèche sur le graphique principal
void DrawArrow(const datetime t, const double price, const int dir, const color clr, const int width)
{
   string name = PC_PREFIX + "AR_" + IntegerToString((long)t);
   ObjectCreate(0, name, OBJ_ARROW, 0, t, price);
   CommonProps(name, clr);
   ObjectSetInteger(0, name, OBJPROP_ARROWCODE, (dir == 1) ? 233 : 234);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, (dir == 1) ? ANCHOR_TOP : ANCHOR_BOTTOM);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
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
//| États dans la fenêtre de l'indicateur                            |
//+------------------------------------------------------------------+
void PanelLine(const int win, const int n, const string text, const color clr)
{
   string name = PC_PREFIX + "HUD_" + IntegerToString(n);
   int    at   = ObjectFind(0, name);
   if(at >= 0 && at != win) // La fenêtre a changé de place
   {
      ObjectDelete(0, name);
      at = -1;
   }
   if(at < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, win, 0, 0.0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 18 + n * (InpPanelFontSize + 5));
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpPanelFontSize);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
   }
   CommonProps(name, clr);
   // Un label MT5 affiche 63 caractères au maximum
   ObjectSetString(0, name, OBJPROP_TEXT, StringSubstr(text, 0, 63));
}

// Réserve la place du texte au-dessus des bandes, selon la hauteur de la fenêtre
void AdjustScale(const int win)
{
   double top    = 3.8;
   long   height = ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, win);
   if(InpShowPanel && height > 0)
   {
      double text = 22.0 + PC_LINES * (InpPanelFontSize + 5);
      double free = MathMax((double)height - text, (double)height * 0.25);
      top = top * (double)height / free;
   }
   if(MathAbs(top - g_scaleTop) < 0.05)
      return;
   g_scaleTop = top;
   IndicatorSetDouble(INDICATOR_MAXIMUM, top);
}

void UpdatePanel(const double mid, const double slow, const double trendMA, const double price)
{
   int win = ChartWindowFind();
   if(win < 1)
      return;
   AdjustScale(win);
   if(!InpShowPanel)
      return;

   PanelLine(win, 0, "Paolo Polarity Cloud | " + ((InpExitMode == PC_EXIT_CLOUD) ? "sortie retour cloud" : "sortie polarité"), clrGold);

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
   PanelLine(win, 1, "Fond (cloud) : " + trendText, InpPanelColor);
   PanelLine(win, 2, "MM1280 : " + midText, InpPanelColor);

   if(g_state.polarity == 0)
      PanelLine(win, 3, "Polarité : en attente", InpPanelColor);
   else
      PanelLine(win, 3, StringFormat("Polarité : %s %s depuis %s",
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
   else if(InpEntryInCloud && g_state.trend != 0 && g_state.midSide == g_state.trend &&
           (!g_state.waiting || g_state.polOut || g_state.polarity != g_state.trend))
      status = "1280 déjà sortie, attente de son retour";
   else if(g_state.waiting && g_state.pullback)
      status = StringFormat("%s si cassure %s", DirText(g_state.polarity), PriceText(g_state.level));
   else if(g_state.waiting)
      status = "attente du pullback 5/20";
   PanelLine(win, 4, "État : " + status, InpPanelColor);
}

//+------------------------------------------------------------------+
//| Événements d'une bougie clôturée                                 |
//+------------------------------------------------------------------+
void HandleEvents(const PC_Events &ev, const int i, const datetime t, const double high, const double low, const bool live)
{
   if(ev.exit)
   {
      if(live && InpAlertExit)
         Notify(StringFormat("SORTIE %s @ %s (%+.1fR) : %s", DirText(ev.exitDir), PriceText(ev.exitPrice),
                             ev.exitR, ReasonText(ev.exitReason)));
   }

   if(ev.cloudOut && live && InpAlertCloudOut)
      Notify("MM1280 sortie du cloud : mouvement confirmé, garder le trade");

   if(ev.entry)
   {
      bool trendEntry = (ev.entryType == PC_TYPE_TREND);
      if(trendEntry && ev.entryDir == 1)
         BufBuy[i] = PC_ARROW_Y;
      else if(trendEntry)
         BufSell[i] = PC_ARROW_Y;
      else if(ev.entryDir == 1)
         BufCBuy[i] = PC_ARROW_Y;
      else
         BufCSell[i] = PC_ARROW_Y;

      if(InpShowTrades || InpShowArrows)
      {
         datetime old = PushTime(g_tradeTimes, t);
         if(old > 0)
            DeleteTrade(old);
      }
      if(InpShowArrows)
         DrawArrow(t, (ev.entryDir == 1) ? low : high, ev.entryDir, (ev.entryDir == 1) ? InpBuyColor : InpSellColor, 3);
      DrawStop(t, t + PeriodSeconds(), ev.entrySL, ev.entryDir);

      if(live && InpAlertEntry)
         Notify(StringFormat("SIGNAL %s %s @ %s | stop %s", DirText(ev.entryDir), TypeText(ev.entryType),
                             PriceText(ev.entryPrice), PriceText(ev.entrySL)));
   }

   if(ev.ignored && ev.ignoredReason == PC_IGN_COUNTER_OFF)
   {
      if(ev.ignoredDir == 1)
         BufCBuy[i] = PC_ARROW_Y;
      else
         BufCSell[i] = PC_ARROW_Y;
      if(InpShowCounter)
      {
         datetime old = PushTime(g_counterTimes, t);
         if(old > 0)
            ObjectDelete(0, PC_PREFIX + "AR_" + IntegerToString((long)old));
         DrawArrow(t, (ev.ignoredDir == 1) ? low : high, ev.ignoredDir, clrGray, 1);
      }
      if(live && InpAlertCounter)
         Notify(StringFormat("signal %s CONTRE la tendance @ %s : info, non suivi",
                             DirText(ev.ignoredDir), PriceText(ev.ignoredPrice)));
   }

   // Signal non pris (trade en cours ou MM1280 déjà sortie) : flèche grise et alerte
   if(ev.ignored && (ev.ignoredReason == PC_IGN_SLOT_BUSY || ev.ignoredReason == PC_IGN_CLOUD_OUT))
   {
      if(ev.ignoredDir == 1)
         BufCBuy[i] = PC_ARROW_Y;
      else
         BufCSell[i] = PC_ARROW_Y;
      if(live && InpAlertEntry)
         Notify(StringFormat("signal %s %s @ %s non pris : %s", DirText(ev.ignoredDir), TypeText(ev.ignoredType),
                             PriceText(ev.ignoredPrice),
                             (ev.ignoredReason == PC_IGN_SLOT_BUSY) ? "un trade est déjà en cours" : "polarité apparue après la sortie de la 1280"));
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
int BandColor(const int dir)
{
   if(dir == 1)
      return PC_CLR_UP;
   if(dir == -1)
      return PC_CLR_DOWN;
   return PC_CLR_NONE;
}

// Bandes de la bougie i, d'après l'état du moteur
void SetBands(const int i)
{
   BufBgLow[i]   = 0.0;
   BufBgHigh[i]  = 0.9;
   BufMidLow[i]  = 1.1;
   BufMidHigh[i] = 2.0;
   BufPolLow[i]  = 2.2;
   BufPolHigh[i] = 3.1;

   BufBgColor[i]  = BandColor(g_state.trend);
   BufPolColor[i] = BandColor(g_state.polarity);

   int mid = PC_CLR_NONE;
   if(g_state.trend != 0)
   {
      double d = (double)g_state.trend;
      if((BufMid[i] - BufSlow[i]) * d > 0.0)
         mid = BandColor(g_state.trend); // Sortie du cloud, côté tendance
      else if((BufMid[i] - BufTrend[i]) * d > 0.0)
         mid = PC_CLR_IN;                // Dans le cloud
   }
   BufMidColor[i] = mid;
}

int OnInit()
{
   if(!(InpFast > 0 && InpFast < InpSignal && InpSignal < InpMid && InpMid < InpSlow && InpSlow < InpTrend))
   {
      Print("[Polarity Cloud] Les périodes doivent être croissantes : 5 < 20 < 1280 < 5120 < 81920");
      return INIT_PARAMETERS_INCORRECT;
   }

   SetIndexBuffer(0,  BufBgLow,    INDICATOR_DATA);
   SetIndexBuffer(1,  BufBgHigh,   INDICATOR_DATA);
   SetIndexBuffer(2,  BufBgColor,  INDICATOR_COLOR_INDEX);
   SetIndexBuffer(3,  BufMidLow,   INDICATOR_DATA);
   SetIndexBuffer(4,  BufMidHigh,  INDICATOR_DATA);
   SetIndexBuffer(5,  BufMidColor, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(6,  BufPolLow,   INDICATOR_DATA);
   SetIndexBuffer(7,  BufPolHigh,  INDICATOR_DATA);
   SetIndexBuffer(8,  BufPolColor, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(9,  BufBuy,      INDICATOR_DATA);
   SetIndexBuffer(10, BufSell,     INDICATOR_DATA);
   SetIndexBuffer(11, BufCBuy,     INDICATOR_DATA);
   SetIndexBuffer(12, BufCSell,    INDICATOR_DATA);
   SetIndexBuffer(13, BufFast,     INDICATOR_CALCULATIONS);
   SetIndexBuffer(14, BufSignal,   INDICATOR_CALCULATIONS);
   SetIndexBuffer(15, BufMid,      INDICATOR_CALCULATIONS);
   SetIndexBuffer(16, BufSlow,     INDICATOR_CALCULATIONS);
   SetIndexBuffer(17, BufTrend,    INDICATOR_CALCULATIONS);

   for(int p = 0; p < 7; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, (p < 3) ? EMPTY_VALUE : 0.0);
   for(int p = 3; p < 7; p++)
      PlotIndexSetInteger(p, PLOT_ARROW, (p == 3 || p == 5) ? 233 : 234);
   g_scaleTop = 0.0;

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
   g_params.entryInCloud = InpEntryInCloud;
   PC_Reset(g_state);

   IndicatorSetString(INDICATOR_SHORTNAME, "Paolo Polarity Cloud");
   IndicatorSetInteger(INDICATOR_DIGITS, 1);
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
      !CopyMA(h_trend,  BufTrend, count, from, rates_total))
      return prev_calculated;

   if(full)
   {
      Comment("");
      ObjectsDeleteAll(0, PC_PREFIX);
      ArrayResize(g_polTimes, 0);
      ArrayResize(g_tradeTimes, 0);
      ArrayResize(g_counterTimes, 0);
      PC_Reset(g_state);
   }

   for(int i = from; i < rates_total; i++)
   {
      BufBuy[i]   = 0.0;
      BufSell[i]  = 0.0;
      BufCBuy[i]  = 0.0;
      BufCSell[i] = 0.0;
      SetBands(i); // Bougie en cours : dernier état connu
      if(i < InpSlow)
      {
         BufBgLow[i]  = EMPTY_VALUE;
         BufBgHigh[i] = EMPTY_VALUE;
         BufMidLow[i]  = EMPTY_VALUE;
         BufMidHigh[i] = EMPTY_VALUE;
         BufPolLow[i]  = EMPTY_VALUE;
         BufPolHigh[i] = EMPTY_VALUE;
      }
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
      b.ma81920  = BufTrend[i];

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
      SetBands(i);
   }

   int last = rates_total - 1;
   SetBands(last);
   if(g_state.inPos)
      DrawStop(g_state.posTime, time[last], g_state.posSL, g_state.posDir);
   UpdatePanel(BufMid[last], BufSlow[last], BufTrend[last], close[last]);
   return rates_total;
}

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   if(id != CHARTEVENT_CHART_CHANGE)
      return;
   int win = ChartWindowFind();
   if(win >= 1)
      AdjustScale(win);
}
//+------------------------------------------------------------------+
