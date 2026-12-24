//+------------------------------------------------------------------+
//|                                    Paolo_MA_Alignment_EA.mq5     |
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
#include <Paolo/MAAlignmentEngine.mqh>

//+------------------------------------------------------------------+
//| Enums                                                            |
//+------------------------------------------------------------------+
enum ENUM_TRADE_DIR
{
   DIR_BOTH      = 0, // Les 2 sens / Both
   DIR_BUY_ONLY  = 1, // Achat uniquement / Buy only
   DIR_SELL_ONLY = 2  // Vente uniquement / Sell only
};

enum ENUM_EA_RISK_MODE
{
   RISK_FIXED_AMOUNT = 0, // Montant fixe / Fixed amount (Devise compte / Account currency)
   RISK_PERCENT      = 1  // % du solde / % of balance
};

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "=== 1. Moyennes Mobiles / Moving Averages ==="
input int                InpMA1                 = 80;           // Période MM 1 / MA 1 Period (80)
input int                InpMA2                 = 320;          // Période MM 2 / MA 2 Period (320)
input int                InpMA3                 = 1280;         // Période MM 3 / MA 3 Period (1280)
input int                InpMA4                 = 5120;         // Période MM 4 / MA 4 Period (5120)
input int                InpCloudMA             = 20480;        // MM Fond 1 / Background MA 1 (20480)
input int                InpFilterMA            = 81920;        // MM Fond 2 / Background MA 2 (81920)
input ENUM_MA_METHOD     InpMAMethod            = MODE_SMA;     // Méthode MM / MA Method
input ENUM_APPLIED_PRICE InpPrice               = PRICE_CLOSE;  // Prix appliqué / Applied Price

input group "=== 2. Stratégie & Alignement / Strategy & Alignment ==="
input bool               InpUseBackground       = true;         // [✔] Filtre de fond MM4 > MM20480 > MM81920 / Background trend filter
input bool               InpUseTrailing         = true;         // [✔] Trailing sur pullbacks MM1/MM2 / Trailing on MA1/MA2 pullbacks
input bool               InpUseSecurity         = true;         // [✔] Sécurité croisement MM3/MM4 / MM3/MM4 safety exit
input double             InpMinSLPercent        = 0.15;         // Distance SL min (% du prix) / Min SL Dist (%)
input ENUM_TRADE_DIR     InpDirection           = DIR_BOTH;     // Direction autorisée / Allowed Direction
input int                InpMaxSlipPoints       = 50;           // Glissement max entrée directe (points) / Max slip for market entry

input group "=== 3. Gestion du Risque & Lots / Risk & Money Management ==="
input ulong              InpMagicNumber         = 20261222;     // Magic Number
input ENUM_EA_RISK_MODE  InpRiskMode            = RISK_FIXED_AMOUNT; // Mode de risque / Risk Mode
input double             InpRisk                = 50.0;         // Risque par trade (Devise ou %) / Risk per trade

input group "=== 4. Sécurités & Filtres / Safeguards ==="
input int                InpMaxSpreadPoints     = 0;            // Spread max autorisé (points, 0 = illimité) / Max spread
input double             InpMaxDailyLoss        = 0.0;          // Perte max par jour (0 = désactivé) / Max daily loss
input int                InpMaxOpenTrades       = 1;            // Positions simultanées max / Max open positions

input group "=== 5. Affichage & Télémetrie / Telemetry & HUD ==="
input bool               InpShowPanel           = true;         // [✔] Afficher panneau Commentaire / Show Comment HUD
input bool               InpShowOnChart         = false;        // [ ] Tracer objets sur le graphique / Draw chart objects

input group "=== 6. Alertes / Notifications ==="
input bool               InpAlerts              = false;        // Alertes sonores & pop-up / Sound & pop-up alerts
input bool               InpPush                = false;        // Notifications push mobiles / Push notifications

input group "=== 7. Debug & Export ==="
input bool               InpDebugExport         = false;        // Exporter signaux dans MAA_EA_signals.csv / Export signals

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
CTrade            m_trade;
CPositionInfo     m_pos;
COrderInfo        m_ord;
CHistoryOrderInfo m_histOrd;

int               h_ma1 = INVALID_HANDLE;
int               h_ma2 = INVALID_HANDLE;
int               h_ma3 = INVALID_HANDLE;
int               h_ma4 = INVALID_HANDLE;
int               h_mid = INVALID_HANDLE;
int               h_filt = INVALID_HANDLE;

MAA_Params        g_params;
MAA_State         g_state;

bool              g_stateReady           = false;
datetime          g_lastProcessedBarTime = 0;
datetime          g_lastDailyLossAlertDay = 0;
datetime          g_lastSpreadWarnBar    = 0;
datetime          g_lastOrderErrorBar    = 0;

int               g_debugFileHandle      = INVALID_HANDLE;
const string      OBJ_PREFIX             = "MAAEA_";

// Tracked open position
struct TrackedPosition
{
   ulong    ticket;
   int      dir;        // +1 Buy, -1 Sell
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
int      CountEAPositions();
bool     RebuildHistory();
void     InitStartupPosition();
void     CheckOpenPositionClosure();
void     ProcessBar(datetime barT, double bOpen, double bHigh, double bLow, double bClose,
                    double v1, double v2, double v3, double v4, double v4_p,
                    double cMid, double cFilt, bool isLive);
void     ManagePendingOrders(const MAA_Events &ev);
void     HandleArmedSignal(const MAA_Events &ev);
void     HandleMissedEntry(const MAA_Events &ev);
void     CancelPendingOrders();
void     CloseEAPosition(string reasonText);
double   ComputeLotSize(double entryPrice, double slPrice);
double   GetDailyLoss();
bool     IsDailyLossExceeded();
void     UpdateHUD();
void     ExportSignalEA(const string action, datetime t, int dir, double entryP, double slP, double exitP, double rVal, int reason);
void     SendEANotification(const string text);

// Chart Drawing
void     ChartDrawEntry(datetime t, int dir, double price, double slPrice);
void     ChartDrawExit(datetime t, datetime openTime, int dir, double exitPrice, double rVal);
void     ChartDrawPending(datetime t, double price, int dir);
void     ChartDeletePending();

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   m_trade.SetExpertMagicNumber(InpMagicNumber);
   m_trade.SetTypeFillingBySymbol(_Symbol);

   g_params.minSLPercent  = InpMinSLPercent;
   g_params.useBackground = InpUseBackground;
   g_params.useTrailing   = InpUseTrailing;
   g_params.useSecurity   = InpUseSecurity;

   ZeroMemory(g_state);

   h_ma1 = iMA(_Symbol, _Period, InpMA1,      0, InpMAMethod, InpPrice);
   h_ma2 = iMA(_Symbol, _Period, InpMA2,      0, InpMAMethod, InpPrice);
   h_ma3 = iMA(_Symbol, _Period, InpMA3,      0, InpMAMethod, InpPrice);
   h_ma4 = iMA(_Symbol, _Period, InpMA4,      0, InpMAMethod, InpPrice);

   if(InpUseBackground)
   {
      h_mid  = iMA(_Symbol, _Period, InpCloudMA,  0, InpMAMethod, InpPrice);
      h_filt = iMA(_Symbol, _Period, InpFilterMA, 0, InpMAMethod, InpPrice);
   }

   if(h_ma1 == INVALID_HANDLE || h_ma2 == INVALID_HANDLE || h_ma3 == INVALID_HANDLE || h_ma4 == INVALID_HANDLE ||
      (InpUseBackground && (h_mid == INVALID_HANDLE || h_filt == INVALID_HANDLE)))
   {
      Print("[MAA EA] Erreur d'initialisation des indicateurs MA.");
      return INIT_FAILED;
   }

   if(InpDebugExport)
   {
      g_debugFileHandle = FileOpen("MAA_EA_signals.csv", FILE_WRITE|FILE_CSV|FILE_ANSI, ',');
      if(g_debugFileHandle != INVALID_HANDLE)
         FileWrite(g_debugFileHandle, "Time", "Action", "Direction", "EntryPrice", "SLPrice", "ExitPrice", "R", "Reason");
   }

   InitStartupPosition();
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Count open positions belonging to this EA                        |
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
//| Expert deinitialization function                                 |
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
   if(h_mid != INVALID_HANDLE)  IndicatorRelease(h_mid);
   if(h_filt != INVALID_HANDLE) IndicatorRelease(h_filt);

   Comment("");
   ObjectsDeleteAll(0, OBJ_PREFIX);
}

//+------------------------------------------------------------------+
//| Detect existing open position on startup                         |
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
   int maxMA = MathMax(MathMax(InpMA1, InpMA2), MathMax(InpMA3, InpMA4));
   if(InpUseBackground)
      maxMA = MathMax(maxMA, MathMax(InpCloudMA, InpFilterMA));

   if(total < maxMA + 20) return false;

   int barsToProcess = total - 1; // All closed bars
   if(barsToProcess <= 0) return false;

   int req = barsToProcess + 1;
   MqlRates rates[];
   ArraySetAsSeries(rates, false);
   if(CopyRates(_Symbol, _Period, 0, req, rates) != req) return false;

   double a1[], a2[], a3[], a4[], mMid[], mFilt[];
   ArraySetAsSeries(a1, false);
   ArraySetAsSeries(a2, false);
   ArraySetAsSeries(a3, false);
   ArraySetAsSeries(a4, false);
   ArraySetAsSeries(mMid, false);
   ArraySetAsSeries(mFilt, false);

   if(CopyBuffer(h_ma1, 0, 0, req, a1) != req) return false;
   if(CopyBuffer(h_ma2, 0, 0, req, a2) != req) return false;
   if(CopyBuffer(h_ma3, 0, 0, req, a3) != req) return false;
   if(CopyBuffer(h_ma4, 0, 0, req, a4) != req) return false;

   bool bgOk = false;
   if(InpUseBackground && h_mid != INVALID_HANDLE && h_filt != INVALID_HANDLE)
   {
      if(CopyBuffer(h_mid, 0, 0, req, mMid) == req && CopyBuffer(h_filt, 0, 0, req, mFilt) == req)
         bgOk = true;
   }

   MAA_State tempState;
   ZeroMemory(tempState);

   for(int i = 0; i < barsToProcess; i++)
   {
      if(i < maxMA - 1) continue;

      int prev = (i > 0) ? (i - 1) : 0;
      MAA_Bar b;
      b.time     = rates[i].time;
      b.open     = rates[i].open;
      b.high     = rates[i].high;
      b.low      = rates[i].low;
      b.close    = rates[i].close;
      b.ma1      = a1[i];
      b.ma2      = a2[i];
      b.ma3      = a3[i];
      b.ma4      = a4[i];
      b.ma4_prev = a4[prev];
      b.maBg1    = (bgOk && ArraySize(mMid) > i) ? mMid[i] : 0.0;
      b.maBg2    = (bgOk && ArraySize(mFilt) > i) ? mFilt[i] : 0.0;

      MAA_Events ev;
      MAA_Step(g_params, b, tempState, ev);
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
      g_state.slTime      = g_trackedPos.openTime;
      g_state.slMoves     = 0;
      g_state.tLevelSet   = false;
      g_state.tExt        = g_state.entryPrice;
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
//| Check broker position closures & new position registration       |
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
               // New position detected
               g_trackedPos.ticket    = ticket;
               g_trackedPos.dir       = (m_pos.PositionType() == POSITION_TYPE_BUY) ? 1 : -1;
               g_trackedPos.openPrice = m_pos.PriceOpen();
               g_trackedPos.slPrice   = m_pos.StopLoss();
               g_trackedPos.volume    = m_pos.Volume();
               g_trackedPos.openTime  = (datetime)m_pos.Time();
               g_hasTrackedPos        = true;

               ChartDeletePending();
               ChartDrawEntry(g_trackedPos.openTime, g_trackedPos.dir, g_trackedPos.openPrice, g_trackedPos.slPrice);

               string msg = StringFormat("[MAA EA] Position #%I64d Déclenchée: %s @ %.5f, SL: %.5f",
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
      // Position closed!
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
                  exitP = HistoryDealGetDouble(dTicket, DEAL_PRICE);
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
      string msg = StringFormat("[MAA EA] Position #%I64d Clôturée @ %.5f | P&L: %.2f (%+.1fR)",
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
                double v1, double v2, double v3, double v4, double v4_p,
                double cMid, double cFilt, bool isLive)
{
   // Resynchronize engine state with real open position before step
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
      g_state.slTime      = g_trackedPos.openTime;
      g_state.slMoves     = 0;
      g_state.tLevelSet   = false;
      g_state.tExt        = g_state.entryPrice;
   }

   MAA_Bar b;
   b.time     = barT;
   b.open     = bOpen;
   b.high     = bHigh;
   b.low      = bLow;
   b.close    = bClose;
   b.ma1      = v1;
   b.ma2      = v2;
   b.ma3      = v3;
   b.ma4      = v4;
   b.ma4_prev = v4_p;
   b.maBg1    = cMid;
   b.maBg2    = cFilt;

   MAA_Events ev;
   MAA_Step(g_params, b, g_state, ev);

   if(!isLive) return;

   // 1. Safety Exit check (reason 2: MA3/MA4 crossover against trade)
   if(ev.exit && ev.exitReason == 2)
   {
      CloseEAPosition("Croisement sécurité MA3/MA4");
      return;
   }

   // 2. Trailing SL moved
   if(ev.slMoved && g_hasTrackedPos)
   {
      double newSL = NormalizeDouble(ev.newSL, _Digits);
      bool improves = (g_trackedPos.dir == 1) ? (newSL > g_trackedPos.slPrice) : (newSL < g_trackedPos.slPrice);
      if(improves)
      {
         long stopsLvl = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
         double minDist = stopsLvl * _Point;
         double curPrice = (g_trackedPos.dir == 1) ? SymbolInfoDouble(_Symbol, SYMBOL_BID) : SymbolInfoDouble(_Symbol, SYMBOL_ASK);
         bool distOk = (g_trackedPos.dir == 1) ? (curPrice - newSL >= minDist) : (newSL - curPrice >= minDist);

         if(distOk)
         {
            if(m_trade.PositionModify(g_trackedPos.ticket, newSL, 0.0))
            {
               g_trackedPos.slPrice = newSL;
               string msg = StringFormat("[MAA EA] Trailing SL déplacé -> %.5f (déplacement #%d)", newSL, g_state.slMoves);
               Print(msg);
               SendEANotification(msg);
               ExportSignalEA("SLMOVE", barT, g_trackedPos.dir, g_trackedPos.openPrice, newSL, 0.0, 0.0, 0);
            }
         }
      }
   }

   // 3. Ensure SL on open position aligns with engine initial SL (only risk-reducing or setting initial SL)
   if(g_hasTrackedPos && g_state.active && MathAbs(g_trackedPos.slPrice - g_state.slPrice) > _Point)
   {
      double targetSL = NormalizeDouble(g_state.slPrice, _Digits);
      bool isInitialSet = (g_trackedPos.slPrice <= 0.0);
      bool improves = (g_trackedPos.dir == 1) ? (targetSL > g_trackedPos.slPrice) : (targetSL < g_trackedPos.slPrice);

      if(isInitialSet || improves)
      {
         if(m_trade.PositionModify(g_trackedPos.ticket, targetSL, 0.0))
            g_trackedPos.slPrice = targetSL;
      }
   }

   ManagePendingOrders(ev);
}

//+------------------------------------------------------------------+
//| Manage pending stop orders                                       |
//+------------------------------------------------------------------+
void ManagePendingOrders(const MAA_Events &ev)
{
   if(ev.cancelArmed || g_state.dirAlign == 0)
   {
      CancelPendingOrders();
      ChartDeletePending();
   }

   if(g_hasTrackedPos || CountEAPositions() >= InpMaxOpenTrades)
   {
      CancelPendingOrders();
      return;
   }

   if(IsDailyLossExceeded())
   {
      CancelPendingOrders();
      return;
   }

   if(InpMaxSpreadPoints > 0)
   {
      long spread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
      if(spread > InpMaxSpreadPoints)
      {
         datetime curBar = iTime(_Symbol, _Period, 0);
         if(curBar != g_lastSpreadWarnBar)
         {
            PrintFormat("[MAA EA] Spread actuel (%d) dépasse le maximum autorisé (%d). Ordres suspendus.", spread, InpMaxSpreadPoints);
            g_lastSpreadWarnBar = curBar;
         }
         return;
      }
   }

   // Missed entry check
   if(ev.entry)
   {
      HandleMissedEntry(ev);
   }

   // Armed setup check
   if(ev.armed)
   {
      HandleArmedSignal(ev);
   }
}

//+------------------------------------------------------------------+
//| Handle armed breakout order                                      |
//+------------------------------------------------------------------+
void HandleArmedSignal(const MAA_Events &ev)
{
   if(ev.armedDir == 0) return;

   // Check direction setting
   if(InpDirection == DIR_BUY_ONLY  && ev.armedDir != 1)  return;
   if(InpDirection == DIR_SELL_ONLY && ev.armedDir != -1) return;

   string expectedComment = StringFormat("MAA %I64d", (long)ev.armedTime);

   // Check if order already exists
   for(int o = OrdersTotal() - 1; o >= 0; o--)
   {
      if(m_ord.SelectByIndex(o))
      {
         if(m_ord.Symbol() == _Symbol && m_ord.Magic() == InpMagicNumber)
         {
            if(m_ord.Comment() == expectedComment)
               return; // Already placed
         }
      }
   }

   double targetPrice = NormalizeDouble(ev.armedLevel, _Digits);
   double slPrice     = NormalizeDouble(ev.armedSL, _Digits);
   double ask         = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid         = SymbolInfoDouble(_Symbol, SYMBOL_BID);

   // Ensure min SL distance
   double dist = MathAbs(targetPrice - slPrice);
   double minDist = targetPrice * (InpMinSLPercent / 100.0);
   if(dist < minDist)
   {
      slPrice = NormalizeDouble(targetPrice - (double)ev.armedDir * minDist, _Digits);
   }

   double lotSize = ComputeLotSize(targetPrice, slPrice);
   if(lotSize <= 0.0) return;

   bool alreadyPassed = (ev.armedDir == 1) ? (ask >= targetPrice) : (bid <= targetPrice);
   if(alreadyPassed)
   {
      double diffPoints = (ev.armedDir == 1) ? ((ask - targetPrice) / _Point) : ((targetPrice - bid) / _Point);
      if(diffPoints <= InpMaxSlipPoints)
      {
         CancelPendingOrders();
         bool ok = (ev.armedDir == 1) ? m_trade.Buy(lotSize, _Symbol, ask, slPrice, 0.0, expectedComment)
                                      : m_trade.Sell(lotSize, _Symbol, bid, slPrice, 0.0, expectedComment);
         if(ok)
         {
            ChartDeletePending();
            string msg = StringFormat("[MAA EA] Entrée Marché %s @ %.5f, SL: %.5f, Lot: %.2f",
                                      (ev.armedDir == 1 ? "BUY" : "SELL"), (ev.armedDir == 1 ? ask : bid), slPrice, lotSize);
            Print(msg);
            SendEANotification(msg);
         }
         else
         {
            datetime curBar = iTime(_Symbol, _Period, 0);
            if(curBar != g_lastOrderErrorBar)
            {
               PrintFormat("[MAA EA] Échec entrée marché: %s, code: %d", m_trade.ResultRetcodeDescription(), m_trade.ResultRetcode());
               g_lastOrderErrorBar = curBar;
            }
         }
      }
      return;
   }

   ENUM_ORDER_TYPE ordType = (ev.armedDir == 1) ? ORDER_TYPE_BUY_STOP : ORDER_TYPE_SELL_STOP;
   bool res = m_trade.OrderOpen(_Symbol, ordType, lotSize, 0.0, targetPrice, slPrice, 0.0, ORDER_TIME_GTC, 0, expectedComment);
   if(res)
   {
      ChartDrawPending(ev.armedTime, targetPrice, ev.armedDir);
      string msg = StringFormat("[MAA EA] Ordre Stop Placé: %s @ %.5f, SL: %.5f, Lot: %.2f",
                                (ev.armedDir == 1 ? "BUY_STOP" : "SELL_STOP"), targetPrice, slPrice, lotSize);
      Print(msg);
      SendEANotification(msg);
   }
   else
   {
      datetime curBar = iTime(_Symbol, _Period, 0);
      if(curBar != g_lastOrderErrorBar)
      {
         PrintFormat("[MAA EA] Échec placement ordre stop: %s, code: %d", m_trade.ResultRetcodeDescription(), m_trade.ResultRetcode());
         g_lastOrderErrorBar = curBar;
      }
   }
}

//+------------------------------------------------------------------+
//| Handle missed entry triggered on closed bar                      |
//+------------------------------------------------------------------+
void HandleMissedEntry(const MAA_Events &ev)
{
   if(ev.entryDir == 0) return;

   if(InpDirection == DIR_BUY_ONLY  && ev.entryDir != 1)  return;
   if(InpDirection == DIR_SELL_ONLY && ev.entryDir != -1) return;

   if(g_hasTrackedPos) return;

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double curMarket = (ev.entryDir == 1 ? ask : bid);
   double diffPoints = MathAbs(curMarket - ev.entryPrice) / _Point;

   if(diffPoints <= InpMaxSlipPoints)
   {
      double lotSize = ComputeLotSize(curMarket, ev.entrySL);
      if(lotSize <= 0.0) return;

      CancelPendingOrders();
      string cmt = StringFormat("MAA %I64d", (long)TimeCurrent());
      bool ok = (ev.entryDir == 1) ? m_trade.Buy(lotSize, _Symbol, ask, ev.entrySL, 0.0, cmt)
                                   : m_trade.Sell(lotSize, _Symbol, bid, ev.entrySL, 0.0, cmt);
      if(ok)
      {
         ChartDeletePending();
         string msg = StringFormat("[MAA EA] Rattrapage Entrée Marché %s @ %.5f, SL: %.5f, Lot: %.2f",
                                   (ev.entryDir == 1 ? "BUY" : "SELL"), curMarket, ev.entrySL, lotSize);
         Print(msg);
         SendEANotification(msg);
      }
   }
   else
   {
      PrintFormat("[MAA EA] Signal manqué (%s) : glissement de %.1f points supérieur au seuil (%d).",
                  (ev.entryDir == 1 ? "BUY" : "SELL"), diffPoints, InpMaxSlipPoints);
   }
}

//+------------------------------------------------------------------+
//| Cancel pending orders for this EA                                |
//+------------------------------------------------------------------+
void CancelPendingOrders()
{
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      if(m_ord.SelectByIndex(i))
      {
         if(m_ord.Symbol() == _Symbol && m_ord.Magic() == InpMagicNumber)
         {
            ulong ticket = m_ord.Ticket();
            if(m_trade.OrderDelete(ticket))
            {
               string msg = StringFormat("[MAA EA] Ordre en attente #%I64d annulé.", ticket);
               Print(msg);
               SendEANotification(msg);
            }
         }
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
               string msg = StringFormat("[MAA EA] Position #%I64d clôturée (%s).", ticket, reasonText);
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
      PrintFormat("[MAA EA] Risque requis donne un volume de %.4f lot(s), inférieur au minimum permis (%.4f). Ordre ignoré.", rawLots, minLot);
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
         PrintFormat("[MAA EA] Perte journalière max atteinte: %.2f >= %.2f. Trading suspendu.", loss, InpMaxDailyLoss);
         SendEANotification(StringFormat("[MAA EA] Perte journalière max atteinte: %.2f / %.2f", loss, InpMaxDailyLoss));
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

      int maxMA = MathMax(MathMax(InpMA1, InpMA2), MathMax(InpMA3, InpMA4));
      if(InpUseBackground) maxMA = MathMax(maxMA, MathMax(InpCloudMA, InpFilterMA));

      if(BarsCalculated(h_ma1) < maxBarsReq || BarsCalculated(h_ma2) < maxBarsReq ||
         BarsCalculated(h_ma3) < maxBarsReq || BarsCalculated(h_ma4) < maxBarsReq)
         return;

      if(InpUseBackground && (BarsCalculated(h_mid) < maxBarsReq || BarsCalculated(h_filt) < maxBarsReq))
         return;

      if(!RebuildHistory())
         return;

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

      double a1[], a2[], a3[], a4[], mMid[], mFilt[];
      ArraySetAsSeries(a1, true);
      ArraySetAsSeries(a2, true);
      ArraySetAsSeries(a3, true);
      ArraySetAsSeries(a4, true);
      ArraySetAsSeries(mMid, true);
      ArraySetAsSeries(mFilt, true);

      if(CopyBuffer(h_ma1, 0, 1, 2, a1) != 2) return;
      if(CopyBuffer(h_ma2, 0, 1, 2, a2) != 2) return;
      if(CopyBuffer(h_ma3, 0, 1, 2, a3) != 2) return;
      if(CopyBuffer(h_ma4, 0, 1, 2, a4) != 2) return;

      double bg1 = 0.0, bg2 = 0.0;
      if(InpUseBackground && h_mid != INVALID_HANDLE && h_filt != INVALID_HANDLE)
      {
         if(CopyBuffer(h_mid, 0, 1, 2, mMid) == 2 && CopyBuffer(h_filt, 0, 1, 2, mFilt) == 2)
         {
            bg1 = mMid[0];
            bg2 = mFilt[0];
         }
      }

      ProcessBar(rates[0].time, rates[0].open, rates[0].high, rates[0].low, rates[0].close,
                 a1[0], a2[0], a3[0], a4[0], a4[1],
                 bg1, bg2, true);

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
      Comment("=== Paolo MA Alignment EA ===\nInitialisation de l'historique…");
      return;
   }

   string stateDesc = "";
   if(g_state.active)
   {
      string posRealTag = g_hasTrackedPos ? "" : " [trade virtuel, pas de position réelle]";
      double curClose = SymbolInfoDouble(_Symbol, (g_state.dir == 1 ? SYMBOL_BID : SYMBOL_ASK));
      double latentR = (curClose - g_state.entryPrice) * (double)g_state.dir / g_state.initialRisk;
      stateDesc = StringFormat("EN POSITION %s @ %s | SL: %s | %+.1fR (%d déplacements)%s",
                               (g_state.dir == 1 ? "ACHAT" : "VENTE"),
                               DoubleToString(g_state.entryPrice, _Digits),
                               DoubleToString(g_state.slPrice, _Digits),
                               latentR, g_state.slMoves, posRealTag);
   }
   else if(g_state.levelSet)
   {
      stateDesc = StringFormat("ARMÉ %s si cassure %s (SL prévu: %s)",
                               (g_state.dirAlign == 1 ? "ACHAT" : "VENTE"),
                               DoubleToString(g_state.level, _Digits),
                               DoubleToString(g_state.slPrice, _Digits));
   }
   else if(g_state.dirAlign != 0)
   {
      stateDesc = StringFormat("ALIGNEMENT STRICT %s (veille de pullback)", (g_state.dirAlign == 1 ? "HAUSSIER" : "BAISSIER"));
   }
   else
   {
      stateDesc = "Attente alignement strict";
   }

   int pendingCount = 0;
   for(int o = OrdersTotal() - 1; o >= 0; o--)
   {
      if(m_ord.SelectByIndex(o) && m_ord.Symbol() == _Symbol && m_ord.Magic() == InpMagicNumber)
         pendingCount++;
   }

   int openCount = 0;
   double openProfit = 0.0;
   for(int p = PositionsTotal() - 1; p >= 0; p--)
   {
      if(m_pos.SelectByIndex(p) && m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
      {
         openCount++;
         openProfit += m_pos.Profit();
      }
   }

   double dailyLoss = GetDailyLoss();
   double dailyPL   = -dailyLoss;

   int maxMA = MathMax(MathMax(InpMA1, InpMA2), MathMax(InpMA3, InpMA4));
   if(InpUseBackground) maxMA = MathMax(maxMA, MathMax(InpCloudMA, InpFilterMA));
   string historyWarn = "";
   if(iBars(_Symbol, _Period) < maxMA + 1000)
      historyWarn = "⚠️ Historique insuffisant : augmenter Max bars in chart\n";

   string panel = StringFormat(
      "=== Paolo MA Alignment EA (Moteur %s) ===\n"
      "%s"
      "État : %s\n"
      "Ordres en attente : %d | Positions : %d (P&L latente : %.2f)\n"
      "P&L du jour : %.2f %s\n",
      MAA_ENGINE_VERSION,
      historyWarn,
      stateDesc,
      pendingCount, openCount, openProfit,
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

void ChartDrawPending(datetime t, double price, int dir)
{
   if(!InpShowOnChart) return;
   string lName = OBJ_PREFIX + "PEND";
   color clr = (dir == 1 ? clrDodgerBlue : clrOrangeRed);
   ObjectDelete(0, lName);
   if(ObjectCreate(0, lName, OBJ_TREND, 0, t, price, TimeCurrent() + PeriodSeconds()*10, price))
   {
      ObjectSetInteger(0, lName, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, lName, OBJPROP_STYLE, STYLE_DOT);
      ObjectSetInteger(0, lName, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, lName, OBJPROP_RAY_RIGHT, true);
      ObjectSetInteger(0, lName, OBJPROP_HIDDEN, true);
   }
}

void ChartDeletePending()
{
   if(!InpShowOnChart) return;
   ObjectDelete(0, OBJ_PREFIX + "PEND");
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
      g_debugFileHandle = FileOpen("MAA_EA_signals.csv", FILE_WRITE|FILE_CSV|FILE_ANSI, ',');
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
