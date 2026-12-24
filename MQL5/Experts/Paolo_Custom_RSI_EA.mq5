//+------------------------------------------------------------------+
//|                                        Paolo_Custom_RSI_EA.mq5   |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"
#property version   "1.01"

#include <Trade/Trade.mqh>
#include <Trade/PositionInfo.mqh>
#include <Trade/OrderInfo.mqh>
#include <Trade/HistoryOrderInfo.mqh>
#include <Paolo/RSICycleEngine.mqh>

//+------------------------------------------------------------------+
//| Risk Mode Enumeration                                            |
//+------------------------------------------------------------------+
enum ENUM_EA_RISK_MODE
{
   RISK_FIXED_AMOUNT = 0, // Montant fixe / Fixed amount (Devise compte / Account currency)
   RISK_PERCENT      = 1  // % du solde / % of balance
};

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "=== 1. Paramètres RSI / RSI Settings ==="
input int                  InpRSIPeriod        = 21;          // Période RSI / RSI Period
input ENUM_APPLIED_PRICE   InpRSIAppliedPrice  = PRICE_CLOSE; // Prix appliqué / Applied Price
input double               InpLevelOverbought  = 70.0;        // Niveau surachat / Overbought Level
input double               InpLevelOversold    = 30.0;        // Niveau survente / Oversold Level
input double               InpLevelMid         = 50.0;        // Niveau médian / Midline Level

input group "=== 2. Stratégie & Sorties / Strategy & Exits ==="
input ENUM_RSI_TRADE_DIR   InpDirection        = DIR_BUY_ONLY; // Sens autorisé / Allowed Direction (Achat par défaut)
input ENUM_TIMEFRAMES      InpMinTimeframe     = PERIOD_H4;    // Unité de temps minimale / Minimum timeframe
input bool                 InpAllowLowerTF     = false;        // [ ] Autoriser les petites unités de temps (tests) / Allow lower timeframes (testing)
input ENUM_RSI_EXIT_MODE   InpExitMode         = EXIT_OPPOSITE;// Mode de sortie / Exit Mode
input double               InpMinSLPercent     = 0.15;         // Distance SL min (% du prix) / Min SL Dist (%)

input group "=== 3. Filtres Optionnels / Optional Filters ==="
input bool                 InpUseTrendFilter   = false;        // [ ] Filtre de tendance MM / Trend MA Filter
input int                  InpTrendMAPeriod    = 320;          // Période MM tendance / Trend MA Period
input ENUM_MA_METHOD       InpTrendMAMethod    = MODE_SMA;     // Méthode MM tendance / Trend MA Method
input bool                 InpUseBackground    = false;        // [ ] Filtre de fond MM5120/MM81920 / Background Filter
input int                  InpBgFast           = 5120;         // MM Fond Rapide / Fast Background MA
input int                  InpBgSlow           = 81920;        // MM Fond Lente / Slow Background MA

input group "=== 4. Gestion du Risque & Lots / Risk Management ==="
input ulong                InpMagicNumber      = 20261223;     // Magic Number
input ENUM_EA_RISK_MODE    InpRiskMode         = RISK_FIXED_AMOUNT; // Mode de risque / Risk Mode
input double               InpRisk             = 50.0;         // Risque par trade (Devise ou %) / Risk per trade
input int                  InpMaxSlipPoints    = 0;            // Glissement max entrée, 0 = illimité / Max slippage, 0 = unlimited

input group "=== 5. Sécurités & Garde-fous / Safeguards ==="
input int                  InpMaxSpreadPoints  = 0;            // Spread max (points, 0 = désactivé) / Max spread
input double               InpMaxDailyLoss     = 0.0;          // Perte max par jour (0 = désactivé) / Max daily loss
input int                  InpMaxOpenTrades    = 1;            // Positions simultanées max / Max open positions

input group "=== 6. Affichage & Télémétrie / Display & HUD ==="
input bool                 InpShowPanel        = true;         // [✔] Afficher panneau Commentaire / Show Comment HUD
input bool                 InpShowOnChart      = false;        // [ ] Tracer objets sur le graphique / Draw chart objects

input group "=== 7. Alertes / Notifications ==="
input bool                 InpAlerts           = false;        // Alertes sonores & pop-up / Sound & pop-up alerts
input bool                 InpPush             = false;        // Notifications push mobiles / Push notifications

input group "=== 8. Debug & Export ==="
input bool                 InpDebugExport      = false;        // Exporter signaux vers RSI_EA_signals.csv / Export signals

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
CTrade            m_trade;
CPositionInfo     m_pos;
CHistoryOrderInfo m_histOrd;

int               h_rsi   = INVALID_HANDLE;
int               h_trend = INVALID_HANDLE;
int               h_bg1   = INVALID_HANDLE;
int               h_bg2   = INVALID_HANDLE;

RSI_CycleParams   g_params;
RSI_CycleState    g_state;

bool              g_stateReady           = false;
datetime          g_lastProcessedBarTime = 0;
datetime          g_lastDailyLossAlertDay = 0;
datetime          g_lastSpreadWarnBar    = 0;

int               g_debugFileHandle      = INVALID_HANDLE;
const string      OBJ_PREFIX             = "RSIEA_";

struct TrackedPosition
{
   ulong    ticket;
   int      dir;
   double   openPrice;
   double   slPrice;
   double   volume;
   datetime openTime;
};
TrackedPosition   g_trackedPos;
bool              g_hasTrackedPos        = false;

//+------------------------------------------------------------------+
//| Forward Declarations                                             |
//+------------------------------------------------------------------+
bool     IsTimeframeAllowed();
int      CountEAPositions();
bool     RebuildHistory();
void     InitStartupPosition();
void     CheckOpenPositionClosure();
void     ProcessBar(datetime barT, double bOpen, double bHigh, double bLow, double bClose,
                    double rsiVal, double trendVal, double bg1Val, double bg2Val, bool isLive);
void     CloseEAPosition(string reasonText);
double   ComputeLotSize(double entryPrice, double slPrice);
double   GetDailyLoss();
bool     IsDailyLossExceeded();
void     UpdateHUD();
void     ExportSignalEA(const string action, datetime t, int dir, double entryP, double slP, double exitP, double rVal, int reason);
void     SendEANotification(const string text);

void     ChartDrawEntry(datetime t, int dir, double price, double slPrice);
void     ChartDrawExit(datetime t, datetime openTime, int dir, double exitPrice, double rVal);

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   m_trade.SetExpertMagicNumber(InpMagicNumber);
   m_trade.SetTypeFillingBySymbol(_Symbol);

   g_params.levelOB        = InpLevelOverbought;
   g_params.levelOS        = InpLevelOversold;
   g_params.levelMid       = InpLevelMid;
   g_params.direction      = InpDirection;
   g_params.exitMode       = InpExitMode;
   g_params.minSLPercent   = InpMinSLPercent;
   g_params.useTrendFilter = InpUseTrendFilter;
   g_params.useBackground  = InpUseBackground;

   ZeroMemory(g_state);

   h_rsi = iRSI(_Symbol, _Period, InpRSIPeriod, InpRSIAppliedPrice);
   if(h_rsi == INVALID_HANDLE)
   {
      Print("[RSI EA] Erreur d'initialisation du handle RSI.");
      return INIT_FAILED;
   }

   if(InpUseTrendFilter)
   {
      h_trend = iMA(_Symbol, _Period, InpTrendMAPeriod, 0, InpTrendMAMethod, PRICE_CLOSE);
      if(h_trend == INVALID_HANDLE)
      {
         Print("[RSI EA] Erreur d'initialisation du filtre MM tendance.");
         return INIT_FAILED;
      }
   }

   if(InpUseBackground)
   {
      h_bg1 = iMA(_Symbol, _Period, InpBgFast, 0, MODE_SMA, PRICE_CLOSE);
      h_bg2 = iMA(_Symbol, _Period, InpBgSlow, 0, MODE_SMA, PRICE_CLOSE);
      if(h_bg1 == INVALID_HANDLE || h_bg2 == INVALID_HANDLE)
      {
         Print("[RSI EA] Erreur d'initialisation des MM de fond.");
         return INIT_FAILED;
      }
   }

   if(InpDebugExport)
   {
      g_debugFileHandle = FileOpen("RSI_EA_signals.csv", FILE_WRITE|FILE_CSV|FILE_ANSI, ',');
      if(g_debugFileHandle != INVALID_HANDLE)
         FileWrite(g_debugFileHandle, "Time", "Action", "Direction", "EntryPrice", "SLPrice", "ExitPrice", "R", "Reason");
   }

   if(!IsTimeframeAllowed())
   {
      PrintFormat("[RSI EA] ⚠️ Stratégie RSI conçue pour %s et plus : trading désactivé sur %s.",
                  EnumToString(InpMinTimeframe), EnumToString(_Period));
   }

   InitStartupPosition();
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Check if current timeframe is allowed for trading                |
//+------------------------------------------------------------------+
bool IsTimeframeAllowed()
{
   if(InpAllowLowerTF) return true;
   return (PeriodSeconds(_Period) >= PeriodSeconds(InpMinTimeframe));
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   if(g_debugFileHandle != INVALID_HANDLE)
   {
      FileClose(g_debugFileHandle);
      g_debugFileHandle = INVALID_HANDLE;
   }

   IndicatorRelease(h_rsi);
   if(h_trend != INVALID_HANDLE) IndicatorRelease(h_trend);
   if(h_bg1 != INVALID_HANDLE)   IndicatorRelease(h_bg1);
   if(h_bg2 != INVALID_HANDLE)   IndicatorRelease(h_bg2);

   Comment("");
   ObjectsDeleteAll(0, OBJ_PREFIX);
}

//+------------------------------------------------------------------+
//| Count positions belonging to this EA                             |
//+------------------------------------------------------------------+
int CountEAPositions()
{
   int count = 0;
   int total = PositionsTotal();
   for(int p = 0; p < total; p++)
   {
      if(m_pos.SelectByIndex(p))
      {
         if(m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
            count++;
      }
   }
   return count;
}

//+------------------------------------------------------------------+
//| Detect existing position on startup                              |
//+------------------------------------------------------------------+
void InitStartupPosition()
{
   g_hasTrackedPos = false;
   int curTotal = PositionsTotal();
   for(int p = 0; p < curTotal; p++)
   {
      if(m_pos.SelectByIndex(p))
      {
         if(m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
         {
            g_trackedPos.ticket    = m_pos.Ticket();
            g_trackedPos.dir       = (m_pos.PositionType() == POSITION_TYPE_BUY) ? 1 : -1;
            g_trackedPos.openPrice = m_pos.PriceOpen();
            g_trackedPos.slPrice   = m_pos.StopLoss();
            g_trackedPos.volume    = m_pos.Volume();
            g_trackedPos.openTime  = (datetime)m_pos.Time();
            g_hasTrackedPos        = true;
            break;
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Rebuild state on closed bars history                             |
//+------------------------------------------------------------------+
bool RebuildHistory()
{
   int total = iBars(_Symbol, _Period);
   int maxLookback = InpRSIPeriod + 50;
   if(InpUseTrendFilter) maxLookback = MathMax(maxLookback, InpTrendMAPeriod + 10);
   if(InpUseBackground)  maxLookback = MathMax(maxLookback, InpBgSlow + 10);

   if(total < maxLookback) return false;

   int barsToProcess = total - 1;
   if(barsToProcess <= 0) return false;

   int req = barsToProcess + 1;
   MqlRates rates[];
   ArraySetAsSeries(rates, false);
   if(CopyRates(_Symbol, _Period, 0, req, rates) != req) return false;

   double rsiVals[], trendVals[], bg1Vals[], bg2Vals[];
   ArraySetAsSeries(rsiVals, false);
   ArraySetAsSeries(trendVals, false);
   ArraySetAsSeries(bg1Vals, false);
   ArraySetAsSeries(bg2Vals, false);

   if(CopyBuffer(h_rsi, 0, 0, req, rsiVals) != req) return false;

   bool trendOk = false;
   if(InpUseTrendFilter && h_trend != INVALID_HANDLE)
      if(CopyBuffer(h_trend, 0, 0, req, trendVals) == req) trendOk = true;

   bool bgOk = false;
   if(InpUseBackground && h_bg1 != INVALID_HANDLE && h_bg2 != INVALID_HANDLE)
      if(CopyBuffer(h_bg1, 0, 0, req, bg1Vals) == req && CopyBuffer(h_bg2, 0, 0, req, bg2Vals) == req) bgOk = true;

   RSI_CycleState tempState;
   ZeroMemory(tempState);

   for(int i = 0; i < barsToProcess; i++)
   {
      if(i < InpRSIPeriod) continue;

      RSI_CycleBar b;
      b.time    = rates[i].time;
      b.open    = rates[i].open;
      b.high    = rates[i].high;
      b.low     = rates[i].low;
      b.close   = rates[i].close;
      b.rsi     = rsiVals[i];
      b.trendMA = (trendOk && ArraySize(trendVals) > i) ? trendVals[i] : 0.0;
      b.maBg1   = (bgOk && ArraySize(bg1Vals) > i) ? bg1Vals[i] : 0.0;
      b.maBg2   = (bgOk && ArraySize(bg2Vals) > i) ? bg2Vals[i] : 0.0;

      RSI_CycleEvents ev;
      RSI_CycleStep(g_params, b, tempState, ev);
   }

   g_state = tempState;

   // Resynchronize state with real open position if present
   if(g_hasTrackedPos && !g_state.active)
   {
      g_state.active     = true;
      g_state.dir        = g_trackedPos.dir;
      g_state.entryTime  = g_trackedPos.openTime;
      g_state.entryPrice = g_trackedPos.openPrice;

      double sl = g_trackedPos.slPrice;
      if(sl <= 0.0)
      {
         sl = g_trackedPos.openPrice - (double)g_trackedPos.dir * g_trackedPos.openPrice * (InpMinSLPercent / 100.0);
         sl = NormalizeDouble(sl, _Digits);
         if(m_trade.PositionModify(g_trackedPos.ticket, sl, 0.0))
            g_trackedPos.slPrice = sl;
      }
      g_state.slPrice     = sl;
      g_state.initialRisk = MathAbs(g_state.entryPrice - g_state.slPrice);
   }
   else if(g_hasTrackedPos)
   {
      if(g_trackedPos.slPrice > 0.0)
         g_state.slPrice = g_trackedPos.slPrice;
      if(g_state.initialRisk <= 0.0)
         g_state.initialRisk = MathAbs(g_state.entryPrice - g_state.slPrice);
   }

   g_lastProcessedBarTime = rates[barsToProcess - 1].time;
   return true;
}

//+------------------------------------------------------------------+
//| Check broker position closure                                    |
//+------------------------------------------------------------------+
void CheckOpenPositionClosure()
{
   bool stillOpen = false;
   int curTotal = PositionsTotal();

   for(int p = 0; p < curTotal; p++)
   {
      if(m_pos.SelectByIndex(p))
      {
         if(m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
         {
            stillOpen = true;
            ulong ticket = m_pos.Ticket();

            if(!g_hasTrackedPos)
            {
               g_trackedPos.ticket    = ticket;
               g_trackedPos.dir       = (m_pos.PositionType() == POSITION_TYPE_BUY) ? 1 : -1;
               g_trackedPos.openPrice = m_pos.PriceOpen();
               g_trackedPos.slPrice   = m_pos.StopLoss();
               g_trackedPos.volume    = m_pos.Volume();
               g_trackedPos.openTime  = (datetime)m_pos.Time();
               g_hasTrackedPos        = true;

               ChartDrawEntry(g_trackedPos.openTime, g_trackedPos.dir, g_trackedPos.openPrice, g_trackedPos.slPrice);

               string msg = StringFormat("[RSI EA] Position #%I64d Déclenchée: %s @ %.5f, SL: %.5f",
                                         ticket, (g_trackedPos.dir == 1 ? "BUY" : "SELL"), g_trackedPos.openPrice, g_trackedPos.slPrice);
               Print(msg);
               SendEANotification(msg);
               ExportSignalEA("ENTRY", g_trackedPos.openTime, g_trackedPos.dir, g_trackedPos.openPrice, g_trackedPos.slPrice, 0.0, 0.0, 0);
            }
            else
            {
               g_trackedPos.slPrice = m_pos.StopLoss();
            }
            break;
         }
      }
   }

   if(g_hasTrackedPos && !stillOpen)
   {
      double exitP = 0.0;
      double profitCurr = 0.0;
      if(HistorySelect(g_trackedPos.openTime, TimeCurrent()))
      {
         int dCount = HistoryDealsTotal();
         for(int d = dCount - 1; d >= 0; d--)
         {
            ulong dTicket = HistoryDealGetTicket(d);
            if(dTicket > 0 && HistoryDealGetInteger(dTicket, DEAL_POSITION_ID) == g_trackedPos.ticket)
            {
               if(HistoryDealGetInteger(dTicket, DEAL_ENTRY) == DEAL_ENTRY_OUT)
               {
                  exitP      = HistoryDealGetDouble(dTicket, DEAL_PRICE);
                  profitCurr = HistoryDealGetDouble(dTicket, DEAL_PROFIT);
                  break;
               }
            }
         }
      }

      double initRisk = MathAbs(g_trackedPos.openPrice - g_trackedPos.slPrice);
      if(initRisk <= 0.0 && g_state.initialRisk > 0.0) initRisk = g_state.initialRisk;
      double rVal = 0.0;
      if(initRisk > 0.0 && exitP > 0.0)
         rVal = (exitP - g_trackedPos.openPrice) * (double)g_trackedPos.dir / initRisk;

      int reason = (g_state.exitReason != 0) ? g_state.exitReason : 1;
      string msg = StringFormat("[RSI EA] Position #%I64d Clôturée @ %.5f | P&L: %.2f (%+.1fR)",
                                g_trackedPos.ticket, exitP, profitCurr, rVal);
      Print(msg);
      SendEANotification(msg);
      ExportSignalEA("EXIT", TimeCurrent(), g_trackedPos.dir, g_trackedPos.openPrice, g_trackedPos.slPrice, exitP, rVal, reason);
      ChartDrawExit(TimeCurrent(), g_trackedPos.openTime, g_trackedPos.dir, exitP, rVal);

      g_hasTrackedPos = false;
      g_state.active = false;
   }
}

//+------------------------------------------------------------------+
//| Step computation for a bar                                       |
//+------------------------------------------------------------------+
void ProcessBar(datetime barT, double bOpen, double bHigh, double bLow, double bClose,
                double rsiVal, double trendVal, double bg1Val, double bg2Val, bool isLive)
{
   // Resynchronize engine state with real position if necessary
   if(g_hasTrackedPos && !g_state.active)
   {
      g_state.active     = true;
      g_state.dir        = g_trackedPos.dir;
      g_state.entryTime  = g_trackedPos.openTime;
      g_state.entryPrice = g_trackedPos.openPrice;

      double sl = g_trackedPos.slPrice;
      if(sl <= 0.0)
      {
         sl = g_trackedPos.openPrice - (double)g_trackedPos.dir * g_trackedPos.openPrice * (InpMinSLPercent / 100.0);
         sl = NormalizeDouble(sl, _Digits);
         if(m_trade.PositionModify(g_trackedPos.ticket, sl, 0.0))
            g_trackedPos.slPrice = sl;
      }
      g_state.slPrice     = sl;
      g_state.initialRisk = MathAbs(g_state.entryPrice - g_state.slPrice);
   }

   RSI_CycleBar b;
   b.time    = barT;
   b.open    = bOpen;
   b.high    = bHigh;
   b.low     = bLow;
   b.close   = bClose;
   b.rsi     = rsiVal;
   b.trendMA = trendVal;
   b.maBg1   = bg1Val;
   b.maBg2   = bg2Val;

   RSI_CycleEvents ev;
   RSI_CycleStep(g_params, b, g_state, ev);

   if(!isLive) return;

   // 1. Process market exit (reason 2: opposite signal / reason 3: RSI 50)
   if(ev.exit && (ev.exitReason == 2 || ev.exitReason == 3))
   {
      string exitLbl = (ev.exitReason == 2) ? "Signal inverse" : "Croisement RSI 50";
      CloseEAPosition(exitLbl);
   }

   // 2. Process new entry
   if(ev.entry)
   {
      if(!IsTimeframeAllowed()) return;
      if(CountEAPositions() >= InpMaxOpenTrades) return;
      if(IsDailyLossExceeded()) return;

      if(InpMaxSpreadPoints > 0)
      {
         long spread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
         if(spread > InpMaxSpreadPoints)
         {
            datetime curBar = iTime(_Symbol, _Period, 0);
            if(curBar != g_lastSpreadWarnBar)
            {
               PrintFormat("[RSI EA] Spread actuel (%d) dépasse le seuil (%d). Entrée différée.", spread, InpMaxSpreadPoints);
               g_lastSpreadWarnBar = curBar;
            }
            return;
         }
      }

      double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      double curMarket = (ev.entryDir == 1 ? ask : bid);
      double diffPoints = MathAbs(curMarket - ev.entryPrice) / _Point;

      if(InpMaxSlipPoints > 0 && diffPoints > InpMaxSlipPoints)
      {
         PrintFormat("[RSI EA] Glissement trop élevé (%.1f > %d points). Ordre ignoré.", diffPoints, InpMaxSlipPoints);
         return;
      }

      double sl = NormalizeDouble(ev.entrySL, _Digits);

      // Check if market price is already beyond the stop loss
      bool beyondSL = (ev.entryDir == 1) ? (curMarket <= sl) : (curMarket >= sl);
      if(beyondSL)
      {
         string warnMsg = StringFormat("[RSI EA] Prix actuel (%.5f) déjà au-delà du stop (%.5f). Entrée %s annulée.",
                                       curMarket, sl, (ev.entryDir == 1 ? "BUY" : "SELL"));
         Print(warnMsg);
         SendEANotification(warnMsg);
         return;
      }

      double lotSize = ComputeLotSize(curMarket, sl);
      if(lotSize <= 0.0) return;

      string cmt = StringFormat("RSI %I64d", (long)TimeCurrent());
      bool ok = (ev.entryDir == 1) ? m_trade.Buy(lotSize, _Symbol, ask, sl, 0.0, cmt)
                                   : m_trade.Sell(lotSize, _Symbol, bid, sl, 0.0, cmt);
      if(ok)
      {
         string msg = StringFormat("[RSI EA] Entrée Marché %s @ %.5f, SL: %.5f, Lot: %.2f",
                                   (ev.entryDir == 1 ? "BUY" : "SELL"), curMarket, sl, lotSize);
         Print(msg);
         SendEANotification(msg);
      }
   }
}

//+------------------------------------------------------------------+
//| Close open EA position at market                                 |
//+------------------------------------------------------------------+
void CloseEAPosition(string reasonText)
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      if(m_pos.SelectByIndex(i))
      {
         if(m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
         {
            ulong ticket = m_pos.Ticket();
            if(m_trade.PositionClose(ticket))
            {
               string msg = StringFormat("[RSI EA] Position #%I64d clôturée (%s).", ticket, reasonText);
               Print(msg);
               SendEANotification(msg);
            }
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Lot size computation                                             |
//+------------------------------------------------------------------+
double ComputeLotSize(double entryPrice, double slPrice)
{
   double dist = MathAbs(entryPrice - slPrice);
   if(dist <= 0.0) return 0.0;

   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   if(tickSize <= 0.0 || tickValue <= 0.0) return 0.0;

   double targetRisk = 0.0;
   if(InpRiskMode == RISK_FIXED_AMOUNT)
      targetRisk = InpRisk;
   else
      targetRisk = AccountInfoDouble(ACCOUNT_BALANCE) * (InpRisk / 100.0);

   if(targetRisk <= 0.0) return 0.0;

   double lossPerLot = (dist / tickSize) * tickValue;
   if(lossPerLot <= 0.0) return 0.0;

   double rawLots = targetRisk / lossPerLot;
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double minLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);

   if(lotStep <= 0.0) lotStep = 0.01;
   double lots = MathFloor(rawLots / lotStep) * lotStep;

   if(lots < minLot)
   {
      PrintFormat("[RSI EA] Risque requis donne un volume de %.4f lot(s), inférieur au minimum permis (%.4f). Ordre ignoré.", rawLots, minLot);
      return 0.0;
   }
   if(lots > maxLot) lots = maxLot;

   return NormalizeDouble(lots, 2);
}

//+------------------------------------------------------------------+
//| Daily loss calculations                                          |
//+------------------------------------------------------------------+
double GetDailyLoss()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   dt.hour = 0; dt.min = 0; dt.sec = 0;
   datetime startOfDay = StructToTime(dt);

   double dailyClosedPL = 0.0;
   if(HistorySelect(startOfDay, TimeCurrent()))
   {
      int deals = HistoryDealsTotal();
      for(int i = 0; i < deals; i++)
      {
         ulong dealTicket = HistoryDealGetTicket(i);
         if(dealTicket > 0)
         {
            if(HistoryDealGetString(dealTicket, DEAL_SYMBOL) == _Symbol &&
               HistoryDealGetInteger(dealTicket, DEAL_MAGIC) == InpMagicNumber)
            {
               dailyClosedPL += HistoryDealGetDouble(dealTicket, DEAL_PROFIT);
               dailyClosedPL += HistoryDealGetDouble(dealTicket, DEAL_SWAP);
               dailyClosedPL += HistoryDealGetDouble(dealTicket, DEAL_COMMISSION);
            }
         }
      }
   }

   double floatingPL = 0.0;
   for(int p = PositionsTotal() - 1; p >= 0; p--)
   {
      if(m_pos.SelectByIndex(p))
      {
         if(m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
            floatingPL += m_pos.Profit();
      }
   }

   return -(dailyClosedPL + floatingPL);
}

bool IsDailyLossExceeded()
{
   if(InpMaxDailyLoss <= 0.0) return false;
   double loss = GetDailyLoss();
   if(loss >= InpMaxDailyLoss)
   {
      MqlDateTime dt;
      TimeToStruct(TimeCurrent(), dt);
      dt.hour = 0; dt.min = 0; dt.sec = 0;
      datetime today = StructToTime(dt);

      if(g_lastDailyLossAlertDay != today)
      {
         g_lastDailyLossAlertDay = today;
         PrintFormat("[RSI EA] Perte journalière max atteinte: %.2f >= %.2f. Trading suspendu.", loss, InpMaxDailyLoss);
         SendEANotification(StringFormat("[RSI EA] Perte journalière max atteinte: %.2f / %.2f", loss, InpMaxDailyLoss));
      }
      return true;
   }
   return false;
}

//+------------------------------------------------------------------+
//| OnTick handling                                                  |
//+------------------------------------------------------------------+
void OnTick()
{
   CheckOpenPositionClosure();

   if(!g_stateReady)
   {
      int totalBars = iBars(_Symbol, _Period);
      int maxBarsReq = totalBars - 1;
      if(maxBarsReq <= 0) return;

      if(BarsCalculated(h_rsi) < maxBarsReq) return;
      if(InpUseTrendFilter && BarsCalculated(h_trend) < maxBarsReq) return;
      if(InpUseBackground && (BarsCalculated(h_bg1) < maxBarsReq || BarsCalculated(h_bg2) < maxBarsReq)) return;

      if(!RebuildHistory()) return;

      g_stateReady = true;
   }

   datetime barTimes[];
   ArraySetAsSeries(barTimes, true);
   if(CopyTime(_Symbol, _Period, 0, 2, barTimes) < 2) return;

   datetime closedBarTime = barTimes[1];

   if(closedBarTime > g_lastProcessedBarTime)
   {
      MqlRates rates[];
      ArraySetAsSeries(rates, true);
      if(CopyRates(_Symbol, _Period, 1, 2, rates) != 2) return;

      double rVals[], tVals[], bg1Vals[], bg2Vals[];
      ArraySetAsSeries(rVals, true);
      ArraySetAsSeries(tVals, true);
      ArraySetAsSeries(bg1Vals, true);
      ArraySetAsSeries(bg2Vals, true);

      if(CopyBuffer(h_rsi, 0, 1, 2, rVals) != 2) return;

      double trendVal = 0.0;
      if(InpUseTrendFilter && h_trend != INVALID_HANDLE)
         if(CopyBuffer(h_trend, 0, 1, 2, tVals) == 2) trendVal = tVals[0];

      double bg1 = 0.0, bg2 = 0.0;
      if(InpUseBackground && h_bg1 != INVALID_HANDLE && h_bg2 != INVALID_HANDLE)
      {
         if(CopyBuffer(h_bg1, 0, 1, 2, bg1Vals) == 2 && CopyBuffer(h_bg2, 0, 1, 2, bg2Vals) == 2)
         {
            bg1 = bg1Vals[0];
            bg2 = bg2Vals[0];
         }
      }

      ProcessBar(rates[0].time, rates[0].open, rates[0].high, rates[0].low, rates[0].close,
                 rVals[0], trendVal, bg1, bg2, true);

      g_lastProcessedBarTime = closedBarTime;
   }

   UpdateHUD();
}

//+------------------------------------------------------------------+
//| HUD Panel (Comment)                                              |
//+------------------------------------------------------------------+
void UpdateHUD()
{
   if(!InpShowPanel)
   {
      Comment("");
      return;
   }

   if(!g_stateReady)
   {
      Comment("=== Paolo Custom RSI EA ===\nInitialisation de l'historique…");
      return;
   }

   string polDesc = "Neutre";
   if(g_state.polarity == 1)  polDesc = "Achat (Bullish)";
   if(g_state.polarity == -1) polDesc = "Vente (Bearish)";

   string cycleDesc = "Attente cycle";
   if(g_state.cycleState == 1) cycleDesc = "En/Depuis Survente (attente breakout Achat)";
   if(g_state.cycleState == 2) cycleDesc = "En/Depuis Surachat (attente breakdown Vente)";

   string posDesc = "Aucune";
   if(g_state.active)
   {
      string posRealTag = g_hasTrackedPos ? "" : " [virtuel]";
      double curClose = SymbolInfoDouble(_Symbol, (g_state.dir == 1 ? SYMBOL_BID : SYMBOL_ASK));
      double latentR = (curClose - g_state.entryPrice) * (double)g_state.dir / g_state.initialRisk;
      posDesc = StringFormat("%s @ %s | SL: %s | %+.1fR%s",
                             (g_state.dir == 1 ? "ACHAT" : "VENTE"),
                             DoubleToString(g_state.entryPrice, _Digits),
                             DoubleToString(g_state.slPrice, _Digits),
                             latentR, posRealTag);
   }

   int openCount = CountEAPositions();
   double openProfit = 0.0;
   for(int p = PositionsTotal() - 1; p >= 0; p--)
   {
      if(m_pos.SelectByIndex(p))
      {
         if(m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
            openProfit += m_pos.Profit();
      }
   }

   double dailyLoss = GetDailyLoss();
   double dailyPL   = -dailyLoss;

   string tfWarn = "";
   if(!IsTimeframeAllowed())
   {
      tfWarn = StringFormat("⚠️ Stratégie RSI conçue pour %s et plus : trading désactivé sur %s\n",
                            EnumToString(InpMinTimeframe), EnumToString(_Period));
   }

   string panel = StringFormat(
      "=== Paolo Custom RSI EA (Moteur %s) ===\n"
      "%s"
      "Polarité : %s\n"
      "État du cycle : %s\n"
      "Position : %s\n"
      "Positions EA : %d (P&L latente : %.2f)\n"
      "P&L du jour : %.2f %s\n",
      RSI_ENGINE_VERSION,
      tfWarn,
      polDesc,
      cycleDesc,
      posDesc,
      openCount, openProfit,
      dailyPL, (InpMaxDailyLoss > 0.0 ? StringFormat("| Max perte: %.2f", InpMaxDailyLoss) : "")
   );

   Comment(panel);
}

//+------------------------------------------------------------------+
//| Chart Visuals                                                    |
//+------------------------------------------------------------------+
void ChartDrawEntry(datetime t, int dir, double price, double slPrice)
{
   if(!InpShowOnChart) return;
   string arrName = OBJ_PREFIX + "E_" + IntegerToString((long)t);
   string slName  = OBJ_PREFIX + "SL_" + IntegerToString((long)t);

   color clr = (dir == 1 ? clrLimeGreen : clrCrimson);
   int code  = (dir == 1 ? 233 : 234);

   if(ObjectCreate(0, arrName, OBJ_ARROW, 0, t, price))
   {
      ObjectSetInteger(0, arrName, OBJPROP_ARROWCODE, code);
      ObjectSetInteger(0, arrName, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, arrName, OBJPROP_WIDTH, 2);
      ObjectSetInteger(0, arrName, OBJPROP_HIDDEN, true);
   }

   if(ObjectCreate(0, slName, OBJ_TREND, 0, t, slPrice, TimeCurrent() + PeriodSeconds()*5, slPrice))
   {
      ObjectSetInteger(0, slName, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, slName, OBJPROP_STYLE, STYLE_SOLID);
      ObjectSetInteger(0, slName, OBJPROP_WIDTH, 2);
      ObjectSetInteger(0, slName, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, slName, OBJPROP_HIDDEN, true);
   }
}

void ChartDrawExit(datetime t, datetime openTime, int dir, double exitPrice, double rVal)
{
   if(!InpShowOnChart) return;
   string arrName = OBJ_PREFIX + "X_" + IntegerToString((long)t);
   string slName  = OBJ_PREFIX + "SL_" + IntegerToString((long)openTime);

   if(ObjectFind(0, slName) >= 0)
      ObjectSetInteger(0, slName, OBJPROP_TIME, 1, t);

   color clr = (rVal >= 0.0 ? clrDodgerBlue : clrRed);
   if(ObjectCreate(0, arrName, OBJ_ARROW, 0, t, exitPrice))
   {
      ObjectSetInteger(0, arrName, OBJPROP_ARROWCODE, 251);
      ObjectSetInteger(0, arrName, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, arrName, OBJPROP_WIDTH, 2);
      ObjectSetString(0,  arrName, OBJPROP_TOOLTIP, StringFormat("Sortie %+.1fR", rVal));
      ObjectSetInteger(0, arrName, OBJPROP_HIDDEN, true);
   }
}

//+------------------------------------------------------------------+
//| Notifications                                                    |
//+------------------------------------------------------------------+
void SendEANotification(const string text)
{
   if(InpAlerts) Alert(text);
   if(InpPush)   SendNotification(text);
}

//+------------------------------------------------------------------+
//| CSV Export for Debug                                             |
//+------------------------------------------------------------------+
void ExportSignalEA(const string action, datetime t, int dir, double entryP, double slP, double exitP, double rVal, int reason)
{
   if(!InpDebugExport) return;
   if(g_debugFileHandle == INVALID_HANDLE)
   {
      g_debugFileHandle = FileOpen("RSI_EA_signals.csv", FILE_WRITE|FILE_CSV|FILE_ANSI, ',');
      if(g_debugFileHandle != INVALID_HANDLE)
         FileWrite(g_debugFileHandle, "Time", "Action", "Direction", "EntryPrice", "SLPrice", "ExitPrice", "R", "Reason");
   }
   if(g_debugFileHandle != INVALID_HANDLE)
   {
      string sDir = (dir == 1 ? "BUY" : (dir == -1 ? "SELL" : "NONE"));
      FileWrite(g_debugFileHandle, TimeToString(t, TIME_DATE|TIME_MINUTES), action, sDir,
                DoubleToString(entryP, _Digits), DoubleToString(slP, _Digits),
                DoubleToString(exitP, _Digits), DoubleToString(rVal, 2), IntegerToString(reason));
      FileFlush(g_debugFileHandle);
   }
}
//+------------------------------------------------------------------+
