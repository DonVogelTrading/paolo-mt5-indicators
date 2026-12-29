//+------------------------------------------------------------------+
//|                                     Paolo_Polarity_Cloud_EA.mq5  |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright   "DonVogel Trading"
#property link        "https://github.com/DonVogelTrading/paolo-mt5-indicators"
#property version     "1.02"
#property description "EA Polarity Cloud : polarités MM20 / MM1280 / MM5120 dans le sens du cloud MM5120 / MM81920."
#property description "Une position à la fois, stop toujours posé chez le courtier. À tester en démo d'abord."

#include <Trade/Trade.mqh>
#include <Paolo/PolarityCloudEngine.mqh>

enum ENUM_PCEA_DIR
{
   PCEA_BOTH = 0, // Les 2 sens / Both
   PCEA_BUY  = 1, // Achat seul / Buy only
   PCEA_SELL = 2  // Vente seule / Sell only
};

enum ENUM_PCEA_RISK
{
   PCEA_RISK_MONEY   = 0, // Montant fixe / Fixed amount
   PCEA_RISK_PERCENT = 1  // % du solde / Balance %
};

input group "=== 1. Moyennes Mobiles / Moving Averages ==="
input int                InpFast          = 5;            // MM Rapide / Fast MA (5)
input int                InpSignal        = 20;           // MM Signal & Polarité / Signal MA (20)
input int                InpMid           = 1280;         // MM Polarité 1 / Polarity MA 1 (1280)
input int                InpSlow          = 5120;         // MM Polarité 2 / Polarity MA 2 (5120)
input int                InpTrend         = 81920;        // MM Tendance / Trend MA (81920)
input ENUM_MA_METHOD     InpMethod        = MODE_SMA;     // Méthode MM / MA Method
input ENUM_APPLIED_PRICE InpPrice         = PRICE_CLOSE;  // Prix appliqué / Applied Price
input ENUM_TIMEFRAMES    InpWorkTF        = PERIOD_M1;    // Unité de travail / Working timeframe

input group "=== 2. Stratégie / Strategy ==="
input ENUM_PCEA_DIR      InpDirection     = PCEA_BOTH;    // Direction autorisée / Allowed direction
input bool               InpEntryInCloud  = true;         // [✔] Ignorer les polarités apparues après la sortie de la 1280
input ENUM_PC_EXIT       InpExitMode      = PC_EXIT_CLOUD;// Sortie / Exit (retour cloud ou polarité)
input double             InpMinSLPercent  = 0.15;         // Distance SL min (% prix) / Min SL Dist (%)

input group "=== 3. Risque / Risk ==="
input long               InpMagic         = 20261228;     // Magic Number
input ENUM_PCEA_RISK     InpRiskMode      = PCEA_RISK_MONEY; // Mode de risque / Risk mode
input double             InpRisk          = 20.0;         // Risque par trade (devise ou %) / Risk per trade

input group "=== 4. Garde-fous / Safeguards ==="
input double             InpMaxDailyLoss  = 50.0;         // Perte max par jour de l'EA (0 = désactivé) / Max daily loss
input int                InpMaxSpread     = 0;            // Spread max en points (0 = désactivé) / Max spread
input double             InpMaxSlipPct    = 25.0;         // Retard max d'entrée (% du risque) / Max late entry (% of risk)

input group "=== 5. Panneau / Panel ==="
input bool               InpShowPanel     = true;         // [✔] Afficher le panneau / Show panel
input ENUM_BASE_CORNER   InpPanelCorner   = CORNER_RIGHT_UPPER; // Coin du panneau / Panel corner
input int                InpPanelX        = 10;           // Marge horizontale (px) / X margin
input int                InpPanelY        = 130;          // Marge verticale (px) / Y margin
input int                InpPanelFontSize = 9;            // Taille du texte / Font size
input color              InpPanelColor    = clrWhite;     // Couleur du texte / Text color

input group "=== 6. Alertes / Alerts ==="
input bool               InpAlerts        = false;        // [ ] Alertes sonores & pop-up / Sound & pop-up
input bool               InpPush          = true;         // [✔] Notifications push mobiles / Mobile push

#define PCEA_PREFIX  "PCEA_"
#define PCEA_LINES   7
#define PCEA_REPLAY  30000

CTrade          g_trade;
PC_Params       g_params;
PC_State        g_state;
ENUM_TIMEFRAMES g_tf = PERIOD_M1;
int             g_handles[5];
bool            g_ready      = false;
datetime        g_lastBar    = 0;   // Dernière bougie clôturée traitée
ulong           g_posTicket  = 0;   // Position réelle suivie
int             g_algoState  = -1;
double          g_dayPnl     = 0.0;
datetime        g_dayStart   = 0;
string          g_lastRefusal = "";

//+------------------------------------------------------------------+
//| Textes et messages                                               |
//+------------------------------------------------------------------+
string TfName(const ENUM_TIMEFRAMES tf)
{
   string s = EnumToString(tf);
   StringReplace(s, "PERIOD_", "");
   return s;
}

string DirText(const int dir)
{
   return (dir == 1) ? "ACHAT" : "VENTE";
}

string PriceText(const double price)
{
   return DoubleToString(price, _Digits);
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

string IgnoreText(const int reason)
{
   if(reason == PC_IGN_SLOT_BUSY)
      return "un signal est déjà suivi";
   if(reason == PC_IGN_COUNTER_OFF)
      return "contre la tendance";
   if(reason == PC_IGN_DIRECTION)
      return "direction non autorisée";
   if(reason == PC_IGN_NO_TREND)
      return "MM81920 indisponible";
   if(reason == PC_IGN_INVALID_SL)
      return "stop du mauvais côté";
   if(reason == PC_IGN_CLOUD_OUT)
      return "polarité apparue après la sortie de la 1280";
   return "";
}

void Notify(const string text)
{
   string msg = "[PC EA] " + _Symbol + " : " + text;
   Print(msg);
   if(InpAlerts)
      Alert(msg);
   if(InpPush && !MQLInfoInteger(MQL_TESTER))
      SendNotification(msg);
}

// Un même refus n'est annoncé qu'une fois
void NotifyRefusal(const string text)
{
   if(text == g_lastRefusal)
      return;
   g_lastRefusal = text;
   Notify(text);
}

//+------------------------------------------------------------------+
//| Accès aux ordres et positions de l'EA                            |
//+------------------------------------------------------------------+
ulong FindPosition()
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0 && PositionGetString(POSITION_SYMBOL) == _Symbol && PositionGetInteger(POSITION_MAGIC) == InpMagic)
         return ticket;
   }
   return 0;
}

ulong FindOrder()
{
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      ulong ticket = OrderGetTicket(i);
      if(ticket > 0 && OrderGetString(ORDER_SYMBOL) == _Symbol && OrderGetInteger(ORDER_MAGIC) == InpMagic)
         return ticket;
   }
   return 0;
}

void DeleteOrders(const string why)
{
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      ulong ticket = OrderGetTicket(i);
      if(ticket == 0 || OrderGetString(ORDER_SYMBOL) != _Symbol || OrderGetInteger(ORDER_MAGIC) != InpMagic)
         continue;
      if(g_trade.OrderDelete(ticket))
         Print("[PC EA] Ordre en attente retiré : ", why);
      else
         Print("[PC EA] Retrait de l'ordre impossible : ", g_trade.ResultRetcodeDescription());
   }
}

// Une entrée de l'EA a-t-elle déjà eu lieu depuis t ? (évite une 2e entrée sur le même signal)
bool EnteredSince(const datetime t)
{
   if(!HistorySelect(t, TimeCurrent() + 60))
      return true;
   for(int i = HistoryDealsTotal() - 1; i >= 0; i--)
   {
      ulong deal = HistoryDealGetTicket(i);
      if(deal > 0 && HistoryDealGetString(deal, DEAL_SYMBOL) == _Symbol &&
         HistoryDealGetInteger(deal, DEAL_MAGIC) == InpMagic &&
         HistoryDealGetInteger(deal, DEAL_ENTRY) == DEAL_ENTRY_IN &&
         HistoryDealGetInteger(deal, DEAL_TIME) >= t)
         return true;
   }
   return false;
}

// Résultat réalisé aujourd'hui par l'EA sur ce symbole (jour du serveur)
void UpdateDayPnl()
{
   datetime now = TimeCurrent();
   g_dayStart = now - now % 86400;
   g_dayPnl   = 0.0;
   if(!HistorySelect(g_dayStart, now + 60))
      return;
   for(int i = HistoryDealsTotal() - 1; i >= 0; i--)
   {
      ulong deal = HistoryDealGetTicket(i);
      if(deal == 0 || HistoryDealGetString(deal, DEAL_SYMBOL) != _Symbol || HistoryDealGetInteger(deal, DEAL_MAGIC) != InpMagic)
         continue;
      g_dayPnl += HistoryDealGetDouble(deal, DEAL_PROFIT) + HistoryDealGetDouble(deal, DEAL_SWAP) +
                  HistoryDealGetDouble(deal, DEAL_COMMISSION);
   }
}

//+------------------------------------------------------------------+
//| Garde-fous et taille de position                                 |
//+------------------------------------------------------------------+
bool AlgoAllowed()
{
   return (TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) != 0 && MQLInfoInteger(MQL_TRADE_ALLOWED) != 0);
}

bool DailyLossReached()
{
   return (InpMaxDailyLoss > 0.0 && g_dayPnl <= -InpMaxDailyLoss);
}

// Texte vide si une entrée est autorisée
string EntryBlock()
{
   if(!AlgoAllowed())
      return "trading algo désactivé";
   if(DailyLossReached())
      return StringFormat("perte max du jour atteinte (%.2f)", g_dayPnl);
   long spread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   if(InpMaxSpread > 0 && spread > InpMaxSpread)
      return "spread trop élevé (" + IntegerToString(spread) + " points)";
   return "";
}

// Lots pour perdre au plus le risque prévu entre entry et sl. 0 si impossible (why rempli).
double ComputeLots(const int dir, const double entry, const double sl, string &why)
{
   double risk = InpRisk;
   if(InpRiskMode == PCEA_RISK_PERCENT)
      risk = AccountInfoDouble(ACCOUNT_BALANCE) * InpRisk / 100.0;

   double lossPerLot = 0.0;
   ENUM_ORDER_TYPE type = (dir == 1) ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   if(!OrderCalcProfit(type, _Symbol, 1.0, entry, sl, lossPerLot) || lossPerLot >= 0.0)
   {
      why = "calcul du risque impossible";
      return 0.0;
   }

   double step   = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   if(step <= 0.0 || risk <= 0.0)
   {
      why = "pas de lot ou risque invalide";
      return 0.0;
   }

   double lots = MathFloor(risk / MathAbs(lossPerLot) / step + 0.0000001) * step;
   if(lots < minLot)
   {
      why = StringFormat("lot minimum trop risqué (%.2f pour %.2f prévus)", minLot * MathAbs(lossPerLot), risk);
      return 0.0;
   }
   return NormalizeDouble(MathMin(lots, maxLot), 8);
}

double NormalizePrice(const double price)
{
   double tick = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tick <= 0.0)
      return NormalizeDouble(price, _Digits);
   return NormalizeDouble(MathRound(price / tick) * tick, _Digits);
}

//+------------------------------------------------------------------+
//| Ordres                                                           |
//+------------------------------------------------------------------+
void PlaceStopOrder(const int dir, const double rawLevel, const double rawSL)
{
   double level = NormalizePrice(rawLevel);
   double sl    = NormalizePrice(rawSL);
   string name  = DirText(dir) + " @ " + PriceText(level);

   string block = EntryBlock();
   if(block != "")
   {
      NotifyRefusal("signal " + name + " armé, ordre non posé : " + block);
      return;
   }

   double market  = (dir == 1) ? SymbolInfoDouble(_Symbol, SYMBOL_ASK) : SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double minDist = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
   if((level - market) * (double)dir <= minDist)
      return; // Trop près pour un ordre stop : l'entrée se fera à la clôture de la cassure

   string why  = "";
   double lots = ComputeLots(dir, level, sl, why);
   if(lots <= 0.0)
   {
      NotifyRefusal("signal " + name + " armé, ordre non posé : " + why);
      return;
   }

   bool ok = (dir == 1) ? g_trade.BuyStop(lots, level, _Symbol, sl, 0.0, ORDER_TIME_GTC, 0, "Polarity Cloud")
                        : g_trade.SellStop(lots, level, _Symbol, sl, 0.0, ORDER_TIME_GTC, 0, "Polarity Cloud");
   if(ok)
      Notify(StringFormat("ordre stop posé : %s | stop %s | %.2f lot", name, PriceText(sl), lots));
   else
      NotifyRefusal("signal " + name + " armé, ordre refusé : " + g_trade.ResultRetcodeDescription());
}

// Entrée au marché si la cassure est clôturée sans que l'ordre stop ait été exécuté
void EnterAtMarket(const int dir, const double signalPrice, const double rawSL)
{
   double sl   = NormalizePrice(rawSL);
   string name = "signal " + DirText(dir) + " @ " + PriceText(signalPrice) + " non pris : ";

   string block = EntryBlock();
   if(block != "")
   {
      NotifyRefusal(name + block);
      return;
   }

   double price = (dir == 1) ? SymbolInfoDouble(_Symbol, SYMBOL_ASK) : SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double risk  = MathAbs(signalPrice - sl);
   if((price - sl) * (double)dir <= 0.0)
   {
      NotifyRefusal(name + "prix déjà au-delà du stop");
      return;
   }
   double late = (price - signalPrice) * (double)dir;
   if(InpMaxSlipPct > 0.0 && risk > 0.0 && late > risk * InpMaxSlipPct / 100.0)
   {
      NotifyRefusal(name + StringFormat("trop de retard (%.0f %% du risque)", late / risk * 100.0));
      return;
   }

   string why  = "";
   double lots = ComputeLots(dir, price, sl, why);
   if(lots <= 0.0)
   {
      NotifyRefusal(name + why);
      return;
   }

   bool ok = (dir == 1) ? g_trade.Buy(lots, _Symbol, 0.0, sl, 0.0, "Polarity Cloud")
                        : g_trade.Sell(lots, _Symbol, 0.0, sl, 0.0, "Polarity Cloud");
   if(!ok)
      NotifyRefusal(name + g_trade.ResultRetcodeDescription());
}

void CloseReal(const string why)
{
   ulong ticket = FindPosition();
   if(ticket == 0)
      return;
   if(g_trade.PositionClose(ticket))
      Print("[PC EA] Clôture demandée : ", why);
   else
      NotifyRefusal("clôture impossible (" + why + ") : " + g_trade.ResultRetcodeDescription());
}

//+------------------------------------------------------------------+
//| Lien entre la position réelle et le moteur                       |
//+------------------------------------------------------------------+
// La MM1280 est-elle sortie du cloud depuis l'ouverture ?
bool WasOutsideSince(const datetime t, const int dir)
{
   int count = iBarShift(_Symbol, g_tf, t);
   if(count < 1)
      return false;
   double mid[], slow[];
   if(CopyBuffer(g_handles[2], 0, 1, count, mid) != count || CopyBuffer(g_handles[3], 0, 1, count, slow) != count)
      return false;
   for(int i = 0; i < count; i++)
      if((mid[i] - slow[i]) * (double)dir > 0.0)
         return true;
   return false;
}

// Le moteur reprend une position réelle qu'il ne suivait pas (redémarrage, écart de spread)
void AdoptPosition(const ulong ticket)
{
   if(!PositionSelectByTicket(ticket))
      return;
   int dir = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : -1;
   if(g_state.inPos && g_state.posDir == dir)
      return;
   g_state.inPos    = true;
   g_state.posDir   = dir;
   g_state.posType  = PC_TYPE_TREND;
   g_state.posTime  = (datetime)PositionGetInteger(POSITION_TIME);
   g_state.posEntry = PositionGetDouble(POSITION_PRICE_OPEN);
   g_state.posSL    = PositionGetDouble(POSITION_SL);
   if(g_state.posSL <= 0.0) // Stop retiré à la main : le moteur ne doit pas simuler un stop à 0
      g_state.posSL = (dir == 1) ? 0.0 : DBL_MAX;
   g_state.posRisk  = (PositionGetDouble(POSITION_SL) > 0.0) ? MathAbs(g_state.posEntry - g_state.posSL) : 0.0;
   g_state.posOut   = WasOutsideSince(g_state.posTime, dir);
   if(g_state.polarity == dir)
   {
      g_state.waiting  = false; // Entrée de cette polarité consommée
      g_state.pullback = false;
   }
   Print("[PC EA] Position reprise en suivi : ", DirText(dir), " @ ", PriceText(g_state.posEntry));
}

// Le stop réel fait foi : s'il est déplacé ou retiré à la main, le moteur suit
void SyncStop()
{
   ulong ticket = FindPosition();
   if(ticket == 0 || !g_state.inPos || !PositionSelectByTicket(ticket))
      return;
   int dir = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : -1;
   if(dir != g_state.posDir)
      return;
   double sl = PositionGetDouble(POSITION_SL);
   if(sl <= 0.0)
      sl = (dir == 1) ? 0.0 : DBL_MAX; // Stop retiré : aucun stop simulé
   if(MathAbs(sl - g_state.posSL) <= _Point)
      return;
   g_state.posSL = sl;
   if(sl <= 0.0 || sl == DBL_MAX)
      Notify("ATTENTION : position sans stop, seule la sortie du système la protège");
   else
      Print("[PC EA] Stop réel suivi : ", PriceText(sl));
}

// Détecte les ouvertures et fermetures réelles
void WatchPosition()
{
   ulong now = FindPosition();
   if(now == g_posTicket)
      return;

   if(g_posTicket > 0) // Position fermée
   {
      double profit = 0.0;
      long   reason = -1;
      if(HistorySelectByPosition(g_posTicket))
      {
         for(int i = 0; i < HistoryDealsTotal(); i++)
         {
            ulong deal = HistoryDealGetTicket(i);
            profit += HistoryDealGetDouble(deal, DEAL_PROFIT) + HistoryDealGetDouble(deal, DEAL_SWAP) +
                      HistoryDealGetDouble(deal, DEAL_COMMISSION);
            if(HistoryDealGetInteger(deal, DEAL_ENTRY) == DEAL_ENTRY_OUT)
               reason = HistoryDealGetInteger(deal, DEAL_REASON);
         }
      }
      // Stop exécuté : la place est libre. Fermeture manuelle : le moteur suit le trade jusqu'à sa sortie.
      if(reason == DEAL_REASON_SL)
         g_state.inPos = false;
      string how = (reason == DEAL_REASON_SL) ? "stop" : ((reason == DEAL_REASON_EXPERT) ? "sortie du système" : "fermeture manuelle ou courtier");
      Notify(StringFormat("position fermée (%s) : %+.2f", how, profit));
      UpdateDayPnl();
      if(DailyLossReached())
      {
         Notify(StringFormat("perte max du jour atteinte (%.2f) : plus d'entrée aujourd'hui", g_dayPnl));
         DeleteOrders("perte max du jour");
      }
   }

   g_posTicket = now;
   if(now > 0 && PositionSelectByTicket(now))
   {
      int dir = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : -1;
      Notify(StringFormat("position ouverte : %s %.2f lot @ %s | stop %s", DirText(dir), PositionGetDouble(POSITION_VOLUME),
                          PriceText(PositionGetDouble(POSITION_PRICE_OPEN)), PriceText(PositionGetDouble(POSITION_SL))));
   }
}

//+------------------------------------------------------------------+
//| Moteur : reconstruction puis bougies en direct                   |
//+------------------------------------------------------------------+
void FillBar(PC_Bar &b, const MqlRates &r, const double fast, const double sig, const double mid, const double slow, const double trend)
{
   b.time     = r.time;
   b.open     = r.open;
   b.high     = r.high;
   b.low      = r.low;
   b.close    = r.close;
   b.maFast   = fast;
   b.maSignal = sig;
   b.ma1280   = mid;
   b.ma5120   = slow;
   b.ma81920  = trend;
}

bool Rebuild()
{
   int bars = Bars(_Symbol, g_tf);
   if(bars < InpTrend + 2000)
   {
      NotifyRefusal(StringFormat("historique insuffisant : %d bougies %s, il en faut %d", bars, TfName(g_tf), InpTrend + 2000));
      return false;
   }
   for(int h = 0; h < 5; h++)
      if(BarsCalculated(g_handles[h]) < bars)
         return false;

   int      count = (int)MathMin(PCEA_REPLAY, bars - InpTrend - 1);
   MqlRates rates[];
   double   fast[], sig[], mid[], slow[], trend[];
   if(CopyRates(_Symbol, g_tf, 1, count, rates) != count ||
      CopyBuffer(g_handles[0], 0, 1, count, fast) != count ||
      CopyBuffer(g_handles[1], 0, 1, count, sig) != count ||
      CopyBuffer(g_handles[2], 0, 1, count, mid) != count ||
      CopyBuffer(g_handles[3], 0, 1, count, slow) != count ||
      CopyBuffer(g_handles[4], 0, 1, count, trend) != count)
      return false;

   PC_Reset(g_state);
   PC_Events ev;
   ZeroMemory(ev);
   for(int i = 0; i < count; i++)
   {
      PC_Bar b;
      FillBar(b, rates[i], fast[i], sig[i], mid[i], slow[i], trend[i]);
      PC_Step(g_params, b, g_state, ev);
   }
   g_lastBar = rates[count - 1].time;

   UpdateDayPnl();
   g_posTicket = FindPosition();
   if(g_posTicket > 0)
      AdoptPosition(g_posTicket);
   g_ready       = true;
   g_lastRefusal = "";
   Print("[PC EA] Prêt : ", count, " bougies ", TfName(g_tf), " relues, moteur ", PC_ENGINE_VERSION);
   ManageOrder(ev);
   return true;
}

// Pose, garde ou retire l'ordre stop selon l'état du moteur
void ManageOrder(const PC_Events &ev)
{
   bool want = ev.armed && FindPosition() == 0 && !DailyLossReached() &&
               PC_CheckSignal(g_params, g_state, ev.armedDir, ev.armedType, ev.armedLevel) == PC_IGN_NONE;

   ulong ticket = FindOrder();
   if(ticket > 0 && OrderSelect(ticket))
   {
      bool   isBuy = (OrderGetInteger(ORDER_TYPE) == ORDER_TYPE_BUY_STOP);
      bool   same  = want && isBuy == (ev.armedDir == 1) &&
                     MathAbs(OrderGetDouble(ORDER_PRICE_OPEN) - NormalizePrice(ev.armedLevel)) < _Point;
      if(same)
         return;
      DeleteOrders("signal annulé");
   }
   if(want)
      PlaceStopOrder(ev.armedDir, ev.armedLevel, ev.armedSL);
}

// Traite la bougie clôturée située à shift. false = données indisponibles, à réessayer
bool ProcessBar(const int shift)
{
   MqlRates r[];
   double   v[5];
   if(CopyRates(_Symbol, g_tf, shift, 1, r) != 1)
      return false;
   for(int h = 0; h < 5; h++)
   {
      double buf[];
      if(CopyBuffer(g_handles[h], 0, shift, 1, buf) != 1 || !PC_Valid(buf[0]))
         return false;
      v[h] = buf[0];
   }

   WatchPosition();
   SyncStop();

   PC_Bar b;
   FillBar(b, r[0], v[0], v[1], v[2], v[3], v[4]);
   PC_Events ev;
   PC_Step(g_params, b, g_state, ev);
   g_lastBar = b.time;

   if(ev.exit)
   {
      CloseReal(ReasonText(ev.exitReason));
      WatchPosition();
   }

   if(ev.polChanged)
      Notify(StringFormat("polarité %s (%s)", (ev.polDir == 1) ? "ACHETEUSE" : "VENDEUSE",
                          (ev.polType == PC_TYPE_TREND) ? "tendance" : "contre, ignorée"));

   if(ev.ignored)
      Print("[PC EA] Signal ", DirText(ev.ignoredDir), " @ ", PriceText(ev.ignoredPrice), " ignoré : ", IgnoreText(ev.ignoredReason));

   if(ev.cloudOut && FindPosition() > 0)
      Notify("MM1280 sortie du cloud : mouvement confirmé, position gardée");

   if(ev.entry && FindPosition() == 0 && !EnteredSince(b.time))
   {
      DeleteOrders("remplacé par une entrée au marché");
      if(shift == 1)
         EnterAtMarket(ev.entryDir, ev.entryPrice, ev.entrySL);
      else
         NotifyRefusal("signal " + DirText(ev.entryDir) + " @ " + PriceText(ev.entryPrice) + " manqué : EA ou connexion interrompus");
   }

   WatchPosition();
   if(g_posTicket > 0)
      AdoptPosition(g_posTicket);
   ManageOrder(ev);
   return true;
}

void Work()
{
   int algo = AlgoAllowed() ? 1 : 0;
   if(algo != g_algoState)
   {
      if(algo == 0)
         Notify("ATTENTION : trading algo désactivé, aucun ordre ne peut être passé");
      else if(g_algoState == 0)
         Notify("trading algo réactivé");
      g_algoState = algo;
   }

   if(!g_ready)
   {
      if(!Rebuild())
         return;
   }

   WatchPosition();

   datetime now = TimeCurrent();
   if(now - now % 86400 != g_dayStart)
      UpdateDayPnl();

   datetime current = iTime(_Symbol, g_tf, 0);
   if(current <= 0)
      return;
   int shift = iBarShift(_Symbol, g_tf, g_lastBar, true);
   if(shift < 0 || shift > PCEA_REPLAY / 2)
   {
      g_ready = false; // Historique modifié ou longue coupure : on reconstruit
      return;
   }
   for(int s = shift - 1; s >= 1; s--)
      if(!ProcessBar(s))
         return;
}

//+------------------------------------------------------------------+
//| Panneau                                                          |
//+------------------------------------------------------------------+
void PanelLine(const int n, const string text, const color clr)
{
   string name = PCEA_PREFIX + IntegerToString(n);
   if(ObjectFind(0, name) < 0)
   {
      bool low = (InpPanelCorner == CORNER_LEFT_LOWER || InpPanelCorner == CORNER_RIGHT_LOWER);
      bool rgt = (InpPanelCorner == CORNER_RIGHT_UPPER || InpPanelCorner == CORNER_RIGHT_LOWER);
      ENUM_ANCHOR_POINT anchor = ANCHOR_LEFT_UPPER;
      if(low)
         anchor = rgt ? ANCHOR_RIGHT_LOWER : ANCHOR_LEFT_LOWER;
      else if(rgt)
         anchor = ANCHOR_RIGHT_UPPER;
      int row = low ? (PCEA_LINES - 1 - n) : n;
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0.0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, InpPanelCorner);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpPanelX);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpPanelY + row * (InpPanelFontSize + 7));
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpPanelFontSize);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   // Un label MT5 affiche 63 caractères au maximum ; un texte vide afficherait « Label »
   ObjectSetString(0, name, OBJPROP_TEXT, (text == "") ? " " : StringSubstr(text, 0, 63));
}

void UpdatePanel()
{
   if(!InpShowPanel)
      return;

   string warn = "";
   if(!AlgoAllowed())
      warn = "!! TRADING ALGO DÉSACTIVÉ !!";
   else if(g_ready && DailyLossReached())
      warn = "!! PERTE MAX DU JOUR ATTEINTE !!";
   else if(g_tf != (ENUM_TIMEFRAMES)_Period)
      warn = "Calcul en " + TfName(g_tf) + " (graphique en " + TfName((ENUM_TIMEFRAMES)_Period) + ")";

   PanelLine(0, "=== Paolo Polarity Cloud EA ===", clrGold);
   PanelLine(1, warn, clrOrangeRed);
   if(!g_ready)
   {
      PanelLine(2, "Chargement de l'historique...", InpPanelColor);
      for(int i = 3; i < PCEA_LINES; i++)
         PanelLine(i, "", InpPanelColor);
      return;
   }

   PanelLine(2, StringFormat("Cloud : %s | Polarité : %s",
                             (g_state.trend == 1) ? "HAUSSIER" : ((g_state.trend == -1) ? "BAISSIER" : "-"),
                             (g_state.polarity == 1) ? "ACHETEUSE" : ((g_state.polarity == -1) ? "VENDEUSE" : "-")), InpPanelColor);

   string status = "attente d'un changement de polarité";
   bool   trendPol = (g_state.polarity != 0 && g_state.polarity == g_state.trend);
   if(g_posTicket > 0 && PositionSelectByTicket(g_posTicket))
      status = StringFormat("%s en cours %s", DirText(g_state.posDir), g_state.posOut ? "| 1280 hors du cloud" : "| 1280 dans le cloud");
   else if(g_state.inPos)
      status = "suit un signal passé, sans position réelle";
   else if(g_state.waiting && !trendPol)
      status = "polarité contre la tendance, ignorée";
   else if(InpEntryInCloud && g_state.trend != 0 && g_state.midSide == g_state.trend &&
           (!g_state.waiting || g_state.polOut || g_state.polarity != g_state.trend))
      status = "1280 déjà sortie, attente de son retour";
   else if(g_state.waiting && g_state.pullback)
      status = (FindOrder() > 0 ? "ordre stop posé @ " : "cassure attendue @ ") + PriceText(g_state.level);
   else if(g_state.waiting)
      status = "attente du pullback 5/20";
   PanelLine(3, "État : " + status, InpPanelColor);

   double open = 0.0;
   if(g_posTicket > 0 && PositionSelectByTicket(g_posTicket))
      open = PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
   PanelLine(4, StringFormat("Position : %+.2f | Jour : %+.2f", open, g_dayPnl), InpPanelColor);
   PanelLine(5, StringFormat("Risque : %.2f%s | Perte max/jour : %.2f", InpRisk, (InpRiskMode == PCEA_RISK_PERCENT) ? " %" : "", InpMaxDailyLoss), InpPanelColor);
   PanelLine(6, (InpExitMode == PC_EXIT_CLOUD) ? "Sortie : retour de la 1280 dans le cloud" : "Sortie : changement de polarité", InpPanelColor);
}

//+------------------------------------------------------------------+
int OnInit()
{
   if(!(InpFast > 0 && InpFast < InpSignal && InpSignal < InpMid && InpMid < InpSlow && InpSlow < InpTrend) || InpRisk <= 0.0)
   {
      Print("[PC EA] Paramètres invalides : périodes croissantes et risque positif exigés");
      return INIT_PARAMETERS_INCORRECT;
   }

   g_tf = (InpWorkTF == PERIOD_CURRENT) ? (ENUM_TIMEFRAMES)_Period : InpWorkTF;
   int periods[5];
   periods[0] = InpFast;
   periods[1] = InpSignal;
   periods[2] = InpMid;
   periods[3] = InpSlow;
   periods[4] = InpTrend;
   for(int h = 0; h < 5; h++)
   {
      g_handles[h] = iMA(_Symbol, g_tf, periods[h], 0, InpMethod, InpPrice);
      if(g_handles[h] == INVALID_HANDLE)
      {
         Print("[PC EA] Création d'une moyenne mobile impossible, erreur ", GetLastError());
         return INIT_FAILED;
      }
   }

   g_params.allowCounter = false; // Règle de base : tendance uniquement
   g_params.allowedDir   = (InpDirection == PCEA_BUY) ? 1 : ((InpDirection == PCEA_SELL) ? -1 : 0);
   g_params.exitMode     = InpExitMode;
   g_params.minSLPercent = InpMinSLPercent;
   g_params.entryInCloud = InpEntryInCloud;

   g_trade.SetExpertMagicNumber(InpMagic);
   g_trade.SetTypeFillingBySymbol(_Symbol);
   g_ready     = false;
   g_algoState = -1;
   g_posTicket = 0;
   EventSetTimer(5);
   UpdatePanel();
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   // L'EA retiré ou MT5 fermé ne surveille plus rien : pas d'ordre orphelin
   if(reason != REASON_CHARTCHANGE && reason != REASON_PARAMETERS && reason != REASON_RECOMPILE)
      DeleteOrders("EA arrêté");
   ObjectsDeleteAll(0, PCEA_PREFIX);
   for(int h = 0; h < 5; h++)
      IndicatorRelease(g_handles[h]);
}

void OnTick()
{
   Work();
   UpdatePanel();
}

void OnTimer()
{
   Work();
   UpdatePanel();
}
//+------------------------------------------------------------------+
