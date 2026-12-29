//+------------------------------------------------------------------+
//|                                  Paolo_Momentum_Explosion_EA.mq5 |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"
#property version   "1.24"
#property tester_indicator "Paolo_Momentum_Explosion.ex5"

#include <Trade/Trade.mqh>
#include <Trade/PositionInfo.mqh>
#include <Trade/OrderInfo.mqh>
#include <Trade/HistoryOrderInfo.mqh>
#include <Paolo/MomentumExplosionEngine.mqh>

//+------------------------------------------------------------------+
//| Enums                                                            |
//+------------------------------------------------------------------+
enum ENUM_ME_TRADE_DIR
{
   DIR_BOTH      = 0, // Les 2 sens / Both
   DIR_BUY_ONLY  = 1, // Achat uniquement / Buy only
   DIR_SELL_ONLY = 2  // Vente uniquement / Sell only
};

enum ENUM_ME_RISK_MODE
{
   RISK_FIXED_AMOUNT = 0, // Montant fixe / Fixed amount
   RISK_PERCENT      = 1  // % du solde / % of balance
};

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "=== 1. Moyennes Mobiles / Moving Averages ==="
input int                InpMAFast              = 5;            // MM Pullback Rapide / Fast Pullback MA (5)
input int                InpMA20                = 20;           // MM Pullback Lente / Signal 1 (20)
input int                InpMA80                = 80;           // MM 80 / MA 80
input int                InpMA320               = 320;          // MM 320 / MA 320
input int                InpMA1280              = 1280;         // MM 1280 / MA 1280
input int                InpMA5120              = 5120;         // MM 5120 / MA 5120
input int                InpMA20480             = 20480;        // MM Fond Optionnel / Background MA 1 (20480)
input int                InpMA81920             = 81920;        // MM Fond / Background MA 2 (81920)
input ENUM_MA_METHOD     InpMAMethod            = MODE_SMA;     // Méthode MM / MA Method
input ENUM_APPLIED_PRICE InpPrice               = PRICE_CLOSE;  // Prix appliqué / Applied Price
input ENUM_TIMEFRAMES    InpWorkTF              = PERIOD_M1;    // Unité de travail (calculs EA) / Working timeframe

input group "=== 2. Stratégie & Tendance / Strategy & Trend ==="
input ENUM_ME_ENTRY      InpEntryMode           = ME_ENTRY_5MA; // Mode d'entrée du signal / Signal Entry Mode
input bool               InpUse20480            = true;         // [✔] Tendance de fond avec MM 20480 / Background with 20480
input bool               InpUseSlope5120        = true;         // [✔] Filtre de pente MM 5120 / Slope filter on MA 5120
input int                InpSlopeBars           = 1440;         // Pente sur N bougies (1440 = 24h M1) / Slope lookback bars
input bool               InpAllowCounter        = false;        // [ ] Autoriser signaux Contre-Tendance / Allow Counter-trend
input ENUM_ME_TRADE_DIR  InpDirection           = DIR_BOTH;     // Direction autorisée / Allowed Direction
input double             InpMaxSlipRiskPct      = 25.0;         // Glissement max (% distance SL, 0 = illimité) / Max slip (% of SL dist)
input int                InpMaxSlipPoints       = 0;            // Glissement max entrée directe (0 = illimité) / Max slip

input group "=== 3. Stop & Gestion / Stop & Position Management ==="
input ENUM_ME_MODE       InpMode                = ME_MODE_1280; // Mode de gestion / Management Mode
input int                InpMaxPyramid          = 2;            // Positions max en pyramidage / Max pyramid positions
input double             InpPyramidRiskFactor   = 0.5;          // Facteur de risque des ajouts (0.1-1.0) / Pyramid risk factor
input double             InpMinSLPercent        = 0.15;         // Distance SL minimum (% prix) / Min SL Dist (%)
input bool               InpAutoPairs           = true;         // [✔] Paires Trailing/Sécurité automatiques / Auto pairs
input int                InpTrailFast           = 80;           // Trailing manuel Rapide / Manual Trail Fast
input int                InpTrailSlow           = 320;          // Trailing manuel Lent / Manual Trail Slow
input int                InpSecFast             = 320;          // Sécurité manuelle Rapide / Manual Security Fast
input int                InpSecSlow             = 1280;         // Sécurité manuelle Lente / Manual Security Slow
input bool               InpUseTrailing         = true;         // [✔] Trailing stop actif / Active Trailing Stop
input bool               InpUseSecurity         = true;         // [✔] Sortie sécurité active / Active Safety Exit

input datetime           InpManageFrom          = D'2026.12.29 11:40'; // Laisser les positions ouvertes avant (heure serveur) / Leave older positions alone

input group "=== 4. Gestion du Risque & Lots / Money Management ==="
input ulong              InpMagicNumber         = 20261224;     // Magic Number
input ENUM_ME_RISK_MODE  InpRiskMode            = RISK_FIXED_AMOUNT; // Mode de risque / Risk Mode
input double             InpRiskTrend           = 50.0;         // Risque trade Tendance (Devise ou %) / Trend Risk
input double             InpRiskCounter         = 25.0;         // Risque trade Contre-Tendance / Counter Risk

input group "=== 5. Sécurités & Garde-fous / Safeguards ==="
input int                InpMaxSpreadPoints     = 0;            // Spread max autorisé (points, 0 = désactivé) / Max spread
input double             InpMaxDailyLoss        = 0.0;          // Perte max par jour (0 = désactivé) / Max daily loss

input group "=== 6. Panneau & Affichage / Panel & Display ==="
input bool               InpShowPanel           = true;         // [✔] Afficher le panneau / Show panel
input ENUM_BASE_CORNER   InpPanelCorner         = CORNER_RIGHT_UPPER; // Coin du panneau / Panel corner
input int                InpPanelX              = 10;           // Marge horizontale du panneau (px) / Panel X margin
input int                InpPanelY              = 28;           // Marge verticale du panneau (px) / Panel Y margin
input int                InpPanelFontSize       = 9;            // Taille du texte du panneau / Panel font size
input bool               InpPanelBackground     = false;        // [ ] Fond sombre derrière le panneau / Panel background
input bool               InpShowIndicator       = true;         // [✔] Afficher indicateur dans le testeur / Show indicator in tester

input group "=== 7. Alertes & Export / Alerts & Export ==="
input bool               InpAlerts              = false;        // [ ] Alertes sonores & pop-up / Sound & popup alerts
input bool               InpPush                = false;        // [ ] Notifications push mobiles / Mobile push notifications
input bool               InpDebugExport         = false;        // [ ] Exporter signaux vers CSV / Export signals to CSV

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
CTrade            m_trade;
CPositionInfo     m_pos;
COrderInfo        m_ord;
CHistoryOrderInfo m_histOrd;

int               h_maFast  = INVALID_HANDLE;
int               h_ma20    = INVALID_HANDLE;
int               h_ma80    = INVALID_HANDLE;
int               h_ma320   = INVALID_HANDLE;
int               h_ma1280  = INVALID_HANDLE;
int               h_ma5120  = INVALID_HANDLE;
int               h_ma81920 = INVALID_HANDLE;
int               h_ma20480 = INVALID_HANDLE;

int               h_tFast   = INVALID_HANDLE;
int               h_tSlow   = INVALID_HANDLE;
int               h_sFast   = INVALID_HANDLE;
int               h_sSlow   = INVALID_HANDLE;
int               h_indicator = INVALID_HANDLE;

ME_Params         g_params;
ME_State          g_state;
double            g_effectiveRiskCounter = 25.0;
ENUM_TIMEFRAMES   g_tf                   = PERIOD_M1;

bool              g_stateReady           = false;
datetime          g_lastProcessedBarTime = 0;
datetime          g_lastDailyLossAlertDay = 0;
datetime          g_lastSpreadWarnBar    = 0;
datetime          g_lastOrderErrorBar    = 0;
datetime          g_lastSlipWarnBar      = 0;
datetime          g_lastArmDiagBar       = 0;
int               g_lastAlgoState        = -1;
int               g_debugFileHandle      = INVALID_HANDLE;

// Position tracking struct for EA
struct EATrackedPos
{
   ulong    ticket;
   ulong    enginePosId;
   int      dir;
   int      sigType;
   double   openPrice;
   double   initialSL;
   double   slPrice;
   double   volume;
   datetime openTime;
};
EATrackedPos      g_trackedPositions[ME_MAX_POSITIONS];
int               g_trackedCount = 0;
long              g_prevCycleTradedId = 0;

ulong             g_pendingCloseTickets[ME_MAX_POSITIONS];
int               g_pendingCloseCount = 0;
datetime          g_lastCloseRetryWarnBar = 0;

//+------------------------------------------------------------------+
//| Forward Declarations                                             |
//+------------------------------------------------------------------+
string   TfName(ENUM_TIMEFRAMES tf);
bool     IsAlgoTradingAllowed();
int      CountEAPositions();
bool     RebuildHistory();
void     InitStartupPositions();
void     CheckOpenPositionsClosures();
void     LinkTrackedToEngine();
bool     HasEnginePos(ulong engineId);
bool     IsLeftAlone(datetime openTime);
void     SyncEngineStop(ME_Position &pos, const EATrackedPos &real);
void     AdoptOrphanPositions();
void     RequestClose(ulong ticket, string reasonText);
void     ProcessBar(datetime barT, double bOpen, double bHigh, double bLow, double bClose,
                    double mf, double m20, double m80, double m320, double m1280, double m5120,
                    double m81920, double m20480, double m1280_p, double m5120_p,
                    double m5120_slope, bool hasSlope,
                    double tF, double tS, double sF, double sS, bool isLive);
void     ManagePendingOrders(const ME_Events &ev, datetime barT);
void     HandleArmedSignal(const ME_Events &ev);
void     HandleMissedEntry(const ME_Events &ev, datetime barT);
void     CancelPendingOrders();
bool     CloseEAPositionByTicket(ulong ticket, string reasonText);
void     RetryPendingCloses();
void     AddPendingClose(ulong ticket);
double   ComputeLotSize(double entryPrice, double slPrice, int sigType, bool isAddPos = false);
double   GetDailyLoss();
bool     IsDailyLossExceeded();
void     UpdateHUD();
void     ExportSignalEA(const string action, datetime t, int dir, string sigType, double entryP, double slP, double exitP, double rVal, int reason);
void     SendEANotification(const string text);

//+------------------------------------------------------------------+
//| Return timeframe name without PERIOD_ prefix                     |
//+------------------------------------------------------------------+
string TfName(ENUM_TIMEFRAMES tf)
{
   string str = EnumToString(tf);
   if(StringFind(str, "PERIOD_") == 0)
      return StringSubstr(str, 7);
   return str;
}

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   g_tf = (InpWorkTF == PERIOD_CURRENT) ? (ENUM_TIMEFRAMES)_Period : InpWorkTF;

   m_trade.SetExpertMagicNumber(InpMagicNumber);
   m_trade.SetTypeFillingBySymbol(_Symbol);

   g_effectiveRiskCounter = InpRiskCounter;
   if(InpRiskCounter > InpRiskTrend)
   {
      PrintFormat("[ME EA] Avertissement: InpRiskCounter (%.2f) > InpRiskTrend (%.2f). Ramenée à InpRiskTrend.", InpRiskCounter, InpRiskTrend);
      g_effectiveRiskCounter = InpRiskTrend;
   }

   g_params.use20480      = InpUse20480;
   g_params.useSlope5120  = InpUseSlope5120;
   g_params.slopeBars     = InpSlopeBars;
   g_params.allowCounter  = InpAllowCounter;
   g_params.entryMode     = InpEntryMode;
   g_params.mode          = InpMode;
   g_params.minSLPercent  = InpMinSLPercent;
   g_params.useTrailing   = InpUseTrailing;
   g_params.useSecurity   = InpUseSecurity;
   g_params.autoPairs     = InpAutoPairs;
   g_params.trailFast     = InpTrailFast;
   g_params.trailSlow     = InpTrailSlow;
   g_params.secFast       = InpSecFast;
   g_params.secSlow       = InpSecSlow;
   g_params.maxPyramid    = InpMaxPyramid;
   double rFactor = InpPyramidRiskFactor;
   if(rFactor < 0.1) rFactor = 0.1;
   if(rFactor > 1.0) rFactor = 1.0;
   g_params.pyramidRiskFactor = rFactor;
   g_params.allowedDir = (InpDirection == DIR_BUY_ONLY) ? 1 : ((InpDirection == DIR_SELL_ONLY) ? -1 : 0);

   // MT5 conserve les variables globales après un changement de réglage ou d'unité de temps :
   // sans cette remise à zéro, l'historique n'est pas relu et les positions ouvertes ne sont plus suivies.
   ZeroMemory(g_state);
   g_stateReady           = false;
   g_lastProcessedBarTime = 0;
   g_pendingCloseCount    = 0;
   g_prevCycleTradedId    = 0;

   h_maFast  = iMA(_Symbol, g_tf, InpMAFast,  0, InpMAMethod, InpPrice);
   h_ma20    = iMA(_Symbol, g_tf, InpMA20,    0, InpMAMethod, InpPrice);
   h_ma80    = iMA(_Symbol, g_tf, InpMA80,    0, InpMAMethod, InpPrice);
   h_ma320   = iMA(_Symbol, g_tf, InpMA320,   0, InpMAMethod, InpPrice);
   h_ma1280  = iMA(_Symbol, g_tf, InpMA1280,  0, InpMAMethod, InpPrice);
   h_ma5120  = iMA(_Symbol, g_tf, InpMA5120,  0, InpMAMethod, InpPrice);
   h_ma81920 = iMA(_Symbol, g_tf, InpMA81920, 0, InpMAMethod, InpPrice);
   if(InpUse20480)
      h_ma20480 = iMA(_Symbol, g_tf, InpMA20480, 0, InpMAMethod, InpPrice);

   if(!InpAutoPairs)
   {
      h_tFast = iMA(_Symbol, g_tf, InpTrailFast, 0, InpMAMethod, InpPrice);
      h_tSlow = iMA(_Symbol, g_tf, InpTrailSlow, 0, InpMAMethod, InpPrice);
      h_sFast = iMA(_Symbol, g_tf, InpSecFast,   0, InpMAMethod, InpPrice);
      h_sSlow = iMA(_Symbol, g_tf, InpSecSlow,   0, InpMAMethod, InpPrice);
   }

   if(h_maFast == INVALID_HANDLE || h_ma20 == INVALID_HANDLE || h_ma80 == INVALID_HANDLE ||
      h_ma320 == INVALID_HANDLE || h_ma1280 == INVALID_HANDLE || h_ma5120 == INVALID_HANDLE ||
      h_ma81920 == INVALID_HANDLE || (InpUse20480 && h_ma20480 == INVALID_HANDLE))
   {
      Print("[ME EA] Erreur d'initialisation des indicateurs MA.");
      return INIT_FAILED;
   }

   if(InpDebugExport)
   {
      g_debugFileHandle = FileOpen("MomentumExplosion_signals.csv", FILE_WRITE|FILE_CSV|FILE_ANSI, ',');
      if(g_debugFileHandle != INVALID_HANDLE)
         FileWrite(g_debugFileHandle, "Time", "Action", "Direction", "Type", "EntryPrice", "SLPrice", "ExitPrice", "R", "Reason");
   }

   if(InpShowIndicator)
   {
      h_indicator = iCustom(_Symbol, g_tf, "Paolo_Momentum_Explosion",
                            // Group 1: Moyennes Mobiles
                            InpMAFast, InpMA20, InpMA80, InpMA320, InpMA1280, InpMA5120, InpMA20480, InpMA81920, InpMAMethod, InpPrice,
                            // Group 2: Filtres & Tendance
                            InpEntryMode, InpUse20480, InpUseSlope5120, InpSlopeBars, InpAllowCounter,
                            // Group 3: Stop & Gestion
                            InpMode, InpMaxPyramid, InpPyramidRiskFactor, InpMinSLPercent, InpAutoPairs,
                            InpTrailFast, InpTrailSlow, InpSecFast, InpSecSlow, InpUseTrailing, InpUseSecurity,
                            // Group 4: Affichage Graphique
                            true, true, true, true, 5, true, 8, true, clrLime, clrCrimson, clrMagenta, clrOrange, clrGray,
                            // Group 5: Alertes
                            false, false);

      if(h_indicator != INVALID_HANDLE)
      {
         int subwin = (int)ChartGetInteger(0, CHART_WINDOWS_TOTAL);
         if(!ChartIndicatorAdd(0, subwin, h_indicator))
            PrintFormat("[ME EA] Notice: impossible d'attacher la fenêtre de l'indicateur (code %d). Le trading continue normalement.", GetLastError());
      }
      else
      {
         PrintFormat("[ME EA] Notice: impossible de créer l'indicateur Paolo_Momentum_Explosion (code %d).", GetLastError());
      }
   }

   InitStartupPositions();

   if(g_tf != (ENUM_TIMEFRAMES)_Period)
      Print("[ME EA] Calculs en " + TfName(g_tf) + " (graphique affiché en " + TfName((ENUM_TIMEFRAMES)_Period) + ")");
   else
      Print("[ME EA] Unité de travail : " + TfName(g_tf));

   return INIT_SUCCEEDED;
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

   IndicatorRelease(h_maFast);
   IndicatorRelease(h_ma20);
   IndicatorRelease(h_ma80);
   IndicatorRelease(h_ma320);
   IndicatorRelease(h_ma1280);
   IndicatorRelease(h_ma5120);
   IndicatorRelease(h_ma81920);
   if(h_ma20480 != INVALID_HANDLE) IndicatorRelease(h_ma20480);
   if(h_tFast   != INVALID_HANDLE) IndicatorRelease(h_tFast);
   if(h_tSlow   != INVALID_HANDLE) IndicatorRelease(h_tSlow);
   if(h_sFast   != INVALID_HANDLE) IndicatorRelease(h_sFast);
   if(h_sSlow   != INVALID_HANDLE) IndicatorRelease(h_sSlow);
   if(h_indicator != INVALID_HANDLE) IndicatorRelease(h_indicator);

   ClearPanel();
}

//+------------------------------------------------------------------+
//| Check if automated trading is allowed by terminal and EA         |
//+------------------------------------------------------------------+
bool IsAlgoTradingAllowed()
{
   return (TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) != 0 && MQLInfoInteger(MQL_TRADE_ALLOWED) != 0);
}

//+------------------------------------------------------------------+
//| Count open positions for this EA                                 |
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
//| Discover existing broker positions on startup                    |
//+------------------------------------------------------------------+
void InitStartupPositions()
{
   g_trackedCount = 0;
   int total = PositionsTotal();
   for(int p = 0; p < total; p++)
   {
      if(m_pos.SelectByIndex(p))
      {
         if(m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
         {
            if(IsLeftAlone((datetime)m_pos.Time()))
            {
               PrintFormat("[ME EA] Position #%I64d ouverte avant %s : laissée à son stop, non gérée",
                           m_pos.Ticket(), TimeToString(InpManageFrom, TIME_DATE|TIME_MINUTES));
               continue;
            }
            if(g_trackedCount < ME_MAX_POSITIONS)
            {
               g_trackedPositions[g_trackedCount].ticket      = m_pos.Ticket();
               g_trackedPositions[g_trackedCount].enginePosId = 0;
               g_trackedPositions[g_trackedCount].dir         = (m_pos.PositionType() == POSITION_TYPE_BUY) ? 1 : -1;
               g_trackedPositions[g_trackedCount].openPrice   = m_pos.PriceOpen();
               g_trackedPositions[g_trackedCount].initialSL   = m_pos.StopLoss();
               g_trackedPositions[g_trackedCount].slPrice     = m_pos.StopLoss();
               g_trackedPositions[g_trackedCount].volume      = m_pos.Volume();
               g_trackedPositions[g_trackedCount].openTime    = (datetime)m_pos.Time();

               string cmt = m_pos.Comment();
               g_trackedPositions[g_trackedCount].sigType     = (StringFind(cmt, "COUNTER") >= 0) ? ME_SIG_COUNTER : ME_SIG_TREND;

               g_trackedCount++;
            }
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Rebuild history state across closed bars                         |
//+------------------------------------------------------------------+
bool RebuildHistory()
{
   int total = iBars(_Symbol, g_tf);
   int reqBars = MathMax(InpMA81920, InpMA5120 + InpSlopeBars) + 20;
   if(total < reqBars) return false;

   int barsToProcess = total - 1;
   if(barsToProcess <= 0) return false;

   int req = barsToProcess + 1;
   MqlRates rates[];
   ArraySetAsSeries(rates, false);
   if(CopyRates(_Symbol, g_tf, 0, req, rates) != req) return false;

   double maF[], ma20[], ma80[], ma320[], ma1280[], ma5120[], ma81920[], ma20480[];
   ArraySetAsSeries(maF, false); ArraySetAsSeries(ma20, false); ArraySetAsSeries(ma80, false);
   ArraySetAsSeries(ma320, false); ArraySetAsSeries(ma1280, false); ArraySetAsSeries(ma5120, false);
   ArraySetAsSeries(ma81920, false); ArraySetAsSeries(ma20480, false);

   if(CopyBuffer(h_maFast,  0, 0, req, maF)     != req) return false;
   if(CopyBuffer(h_ma20,    0, 0, req, ma20)    != req) return false;
   if(CopyBuffer(h_ma80,    0, 0, req, ma80)    != req) return false;
   if(CopyBuffer(h_ma320,   0, 0, req, ma320)   != req) return false;
   if(CopyBuffer(h_ma1280,  0, 0, req, ma1280)  != req) return false;
   if(CopyBuffer(h_ma5120,  0, 0, req, ma5120)  != req) return false;
   if(CopyBuffer(h_ma81920, 0, 0, req, ma81920) != req) return false;
   if(InpUse20480 && CopyBuffer(h_ma20480, 0, 0, req, ma20480) != req) return false;

   double tF[], tS[], sF[], sS[];
   ArraySetAsSeries(tF, false); ArraySetAsSeries(tS, false);
   ArraySetAsSeries(sF, false); ArraySetAsSeries(sS, false);
   if(!InpAutoPairs)
   {
      if(CopyBuffer(h_tFast, 0, 0, req, tF) != req) return false;
      if(CopyBuffer(h_tSlow, 0, 0, req, tS) != req) return false;
      if(CopyBuffer(h_sFast, 0, 0, req, sF) != req) return false;
      if(CopyBuffer(h_sSlow, 0, 0, req, sS) != req) return false;
   }

   ME_State tempState;
   ZeroMemory(tempState);

   for(int i = 0; i < barsToProcess; i++)
   {
      if(i < InpMA81920 - 1) continue;

      int prev = (i > 0) ? (i - 1) : 0;
      ME_Bar b;
      b.time    = rates[i].time;
      b.open    = rates[i].open;
      b.high    = rates[i].high;
      b.low     = rates[i].low;
      b.close   = rates[i].close;
      b.maFast  = maF[i];
      b.ma20    = ma20[i];
      b.ma80    = ma80[i];
      b.ma320   = ma320[i];
      b.ma1280  = ma1280[i];
      b.ma5120  = ma5120[i];
      b.ma81920 = ma81920[i];
      b.ma20480 = InpUse20480 ? ma20480[i] : 0.0;

      b.ma1280_prev = ma1280[prev];
      b.ma5120_prev = ma5120[prev];

      b.hasSlopeRef     = (i >= InpSlopeBars);
      b.ma5120_slopeRef = b.hasSlopeRef ? ma5120[i - InpSlopeBars] : 0.0;

      if(!InpAutoPairs)
      {
         b.maTrailFast = tF[i];
         b.maTrailSlow = tS[i];
         b.maSecFast   = sF[i];
         b.maSecSlow   = sS[i];
      }

      ME_Events ev;
      ME_Step(g_params, b, tempState, ev);
   }

   g_state = tempState;

   // Resynchronize engine positions with real broker positions (each engine pos linked at most once)
   bool enginePosUsed[ME_MAX_POSITIONS];
   ArrayInitialize(enginePosUsed, false);

   for(int r = 0; r < g_trackedCount; r++)
   {
      bool matched = false;
      for(int p = 0; p < g_state.posCount; p++)
      {
         if(g_state.positions[p].active && !enginePosUsed[p] && g_state.positions[p].dir == g_trackedPositions[r].dir)
         {
            g_trackedPositions[r].enginePosId = g_state.positions[p].id;
            enginePosUsed[p] = true;
            SyncEngineStop(g_state.positions[p], g_trackedPositions[r]);
            matched = true;
            break;
         }
      }
      if(!matched && g_state.posCount < ME_MAX_POSITIONS)
      {
         g_state.nextPosId++;
         int idx = g_state.posCount;
         g_state.positions[idx].id          = g_state.nextPosId;
         g_state.positions[idx].dir         = g_trackedPositions[r].dir;
         g_state.positions[idx].sigType     = g_trackedPositions[r].sigType;
         g_state.positions[idx].cycleId     = g_state.cycleId;
         g_state.positions[idx].entryTime   = g_trackedPositions[r].openTime;
         g_state.positions[idx].entryPrice  = g_trackedPositions[r].openPrice;
         g_state.positions[idx].slPrice     = g_trackedPositions[r].slPrice;
         g_state.positions[idx].initialRisk = MathAbs(g_trackedPositions[r].openPrice - g_trackedPositions[r].slPrice);
         g_state.positions[idx].tLevelSet   = false;
         g_state.positions[idx].tExt        = g_trackedPositions[r].openPrice;
         g_state.positions[idx].slMoves     = 0;
         g_state.positions[idx].slTime      = g_trackedPositions[r].openTime;
         g_state.positions[idx].active      = true;
         g_state.posCount++;
         g_trackedPositions[r].enginePosId  = g_state.nextPosId;
         enginePosUsed[idx] = true;
         SyncEngineStop(g_state.positions[idx], g_trackedPositions[r]);
      }
   }

   g_lastProcessedBarTime = rates[barsToProcess - 1].time;
   return true;
}

//+------------------------------------------------------------------+
//| Check broker position closures & detect new fills                |
//+------------------------------------------------------------------+
void CheckOpenPositionsClosures()
{
   // Check new fills
   int curTotal = PositionsTotal();
   for(int p = 0; p < curTotal; p++)
   {
      if(m_pos.SelectByIndex(p))
      {
         if(m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
         {
            ulong ticket = m_pos.Ticket();
            bool known = false;
            for(int k = 0; k < g_trackedCount; k++)
            {
               if(g_trackedPositions[k].ticket == ticket)
               {
                  known = true;
                  bool slChanged = (MathAbs(m_pos.StopLoss() - g_trackedPositions[k].slPrice) > _Point / 2.0);
                  g_trackedPositions[k].slPrice = m_pos.StopLoss();
                  if(slChanged) // Stop modifié à la main : le moteur suit le stop réel
                  {
                     for(int e = 0; e < g_state.posCount; e++)
                        if(g_state.positions[e].id == g_trackedPositions[k].enginePosId)
                           SyncEngineStop(g_state.positions[e], g_trackedPositions[k]);
                  }
                  break;
               }
            }
            if(!known && !IsLeftAlone((datetime)m_pos.Time()) && g_trackedCount < ME_MAX_POSITIONS)
            {
               g_trackedPositions[g_trackedCount].ticket      = ticket;
               g_trackedPositions[g_trackedCount].enginePosId = 0;
               g_trackedPositions[g_trackedCount].dir         = (m_pos.PositionType() == POSITION_TYPE_BUY) ? 1 : -1;
               g_trackedPositions[g_trackedCount].openPrice   = m_pos.PriceOpen();
               g_trackedPositions[g_trackedCount].initialSL   = m_pos.StopLoss();
               g_trackedPositions[g_trackedCount].slPrice     = m_pos.StopLoss();
               g_trackedPositions[g_trackedCount].volume      = m_pos.Volume();
               g_trackedPositions[g_trackedCount].openTime    = (datetime)m_pos.Time();

               string cmt = m_pos.Comment();
               g_trackedPositions[g_trackedCount].sigType     = (StringFind(cmt, "COUNTER") >= 0) ? ME_SIG_COUNTER : ME_SIG_TREND;

               string typeStr = (g_trackedPositions[g_trackedCount].sigType == ME_SIG_TREND) ? "TREND" : "COUNTER";
               string msg = StringFormat("[ME EA] Position #%I64d Déclenchée: %s %s @ %.5f, SL: %.5f",
                                         ticket, typeStr, (g_trackedPositions[g_trackedCount].dir == 1 ? "BUY" : "SELL"),
                                         g_trackedPositions[g_trackedCount].openPrice, g_trackedPositions[g_trackedCount].slPrice);
               Print(msg);
               SendEANotification(msg);
               ExportSignalEA("ENTRY", g_trackedPositions[g_trackedCount].openTime, g_trackedPositions[g_trackedCount].dir,
                              typeStr, g_trackedPositions[g_trackedCount].openPrice, g_trackedPositions[g_trackedCount].slPrice, 0.0, 0.0, 0);

               g_trackedCount++;
            }
         }
      }
   }

   // Check closed positions
   int remaining = 0;
   for(int k = 0; k < g_trackedCount; k++)
   {
      bool isStillOpen = false;
      for(int p = 0; p < curTotal; p++)
      {
         if(m_pos.SelectByIndex(p))
         {
            if(m_pos.Ticket() == g_trackedPositions[k].ticket)
            {
               isStillOpen = true;
               break;
            }
         }
      }

      if(!isStillOpen)
      {
         // Position closed
         double exitP = 0.0;
         double profitCurr = 0.0;
         if(HistorySelect(g_trackedPositions[k].openTime, TimeCurrent()))
         {
            int dCount = HistoryDealsTotal();
            for(int d = dCount - 1; d >= 0; d--)
            {
               ulong dTicket = HistoryDealGetTicket(d);
               if(dTicket > 0 && HistoryDealGetInteger(dTicket, DEAL_POSITION_ID) == g_trackedPositions[k].ticket)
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

         double initRisk = MathAbs(g_trackedPositions[k].openPrice - g_trackedPositions[k].initialSL);
         double rVal = 0.0;
         if(initRisk > 0.0 && exitP > 0.0)
            rVal = (exitP - g_trackedPositions[k].openPrice) * (double)g_trackedPositions[k].dir / initRisk;

         string typeStr = (g_trackedPositions[k].sigType == ME_SIG_TREND) ? "TREND" : "COUNTER";
         string msg = StringFormat("[ME EA] Position #%I64d Clôturée @ %.5f | P&L: %.2f (%+.1fR)",
                                   g_trackedPositions[k].ticket, exitP, profitCurr, rVal);
         Print(msg);
         SendEANotification(msg);
         ExportSignalEA("EXIT", TimeCurrent(), g_trackedPositions[k].dir, typeStr,
                        g_trackedPositions[k].openPrice, g_trackedPositions[k].slPrice, exitP, rVal, 1);
      }
      else
      {
         if(remaining != k)
            g_trackedPositions[remaining] = g_trackedPositions[k];
         remaining++;
      }
   }
   g_trackedCount = remaining;
   LinkTrackedToEngine();
}

//+------------------------------------------------------------------+
//| Link broker tracked positions to engine positions                |
//+------------------------------------------------------------------+
void LinkTrackedToEngine()
{
   for(int r = 0; r < g_trackedCount; r++)
   {
      if(g_trackedPositions[r].enginePosId != 0 && !HasEnginePos(g_trackedPositions[r].enginePosId))
         g_trackedPositions[r].enginePosId = 0; // Lien périmé
      if(g_trackedPositions[r].enginePosId != 0)
         continue;

      for(int p = 0; p < g_state.posCount; p++)
      {
         if(!g_state.positions[p].active) continue;
         if(g_state.positions[p].dir != g_trackedPositions[r].dir) continue;

         bool alreadyLinked = false;
         for(int k = 0; k < g_trackedCount; k++)
         {
            if(k != r && g_trackedPositions[k].enginePosId == g_state.positions[p].id)
            {
               alreadyLinked = true;
               break;
            }
         }

         if(!alreadyLinked)
         {
            g_trackedPositions[r].enginePosId = g_state.positions[p].id;
            SyncEngineStop(g_state.positions[p], g_trackedPositions[r]);
            break;
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Position opened before InpManageFrom: only its own stop applies  |
//+------------------------------------------------------------------+
bool IsLeftAlone(datetime openTime)
{
   return (InpManageFrom > 0 && openTime < InpManageFrom);
}

//+------------------------------------------------------------------+
//| Is this engine position still active                             |
//+------------------------------------------------------------------+
bool HasEnginePos(ulong engineId)
{
   for(int p = 0; p < g_state.posCount; p++)
      if(g_state.positions[p].active && g_state.positions[p].id == engineId)
         return true;
   return false;
}

//+------------------------------------------------------------------+
//| Engine must follow the real broker stop                          |
//+------------------------------------------------------------------+
void SyncEngineStop(ME_Position &pos, const EATrackedPos &real)
{
   if(real.slPrice > 0.0)
      pos.slPrice = real.slPrice;
   else // Sans stop réel : aucun stop simulé
      pos.slPrice = (real.dir == 1) ? 0.0 : DBL_MAX;
}

//+------------------------------------------------------------------+
//| Follow again any real position the engine no longer tracks       |
//+------------------------------------------------------------------+
void AdoptOrphanPositions()
{
   for(int r = 0; r < g_trackedCount; r++)
   {
      if(g_trackedPositions[r].enginePosId != 0 && HasEnginePos(g_trackedPositions[r].enginePosId))
         continue;
      if(g_state.posCount >= ME_MAX_POSITIONS)
         return;

      int    dir  = g_trackedPositions[r].dir;
      double sl   = g_trackedPositions[r].slPrice;
      int    idx  = g_state.posCount;

      g_state.nextPosId++;
      ZeroMemory(g_state.positions[idx]);
      g_state.positions[idx].id          = g_state.nextPosId;
      g_state.positions[idx].dir         = dir;
      g_state.positions[idx].sigType     = g_trackedPositions[r].sigType;
      g_state.positions[idx].cycleId     = g_state.cycleId;
      g_state.positions[idx].entryTime   = g_trackedPositions[r].openTime;
      g_state.positions[idx].entryPrice  = g_trackedPositions[r].openPrice;
      g_state.positions[idx].initialRisk = (sl > 0.0) ? MathAbs(g_trackedPositions[r].openPrice - sl) : 0.0;
      g_state.positions[idx].tExt        = g_trackedPositions[r].openPrice;
      g_state.positions[idx].slTime      = g_trackedPositions[r].openTime;
      g_state.positions[idx].active      = true;
      g_state.posCount++;
      g_trackedPositions[r].enginePosId  = g_state.nextPosId;
      SyncEngineStop(g_state.positions[idx], g_trackedPositions[r]);
      PrintFormat("[ME EA] Position #%I64d reprise en suivi (trailing et sécurité actifs)", g_trackedPositions[r].ticket);
   }
}

//+------------------------------------------------------------------+
//| Close now, or retry at each tick                                 |
//+------------------------------------------------------------------+
void RequestClose(ulong ticket, string reasonText)
{
   if(!CloseEAPositionByTicket(ticket, reasonText))
      AddPendingClose(ticket);
}

//+------------------------------------------------------------------+
//| Step computation for a bar                                       |
//+------------------------------------------------------------------+
void ProcessBar(datetime barT, double bOpen, double bHigh, double bLow, double bClose,
                double mf, double m20, double m80, double m320, double m1280, double m5120,
                double m81920, double m20480, double m1280_p, double m5120_p,
                double m5120_slope, bool hasSlope,
                double tF, double tS, double sF, double sS, bool isLive)
{
   ME_Bar b;
   b.time            = barT;
   b.open            = bOpen;
   b.high            = bHigh;
   b.low             = bLow;
   b.close           = bClose;
   b.maFast          = mf;
   b.ma20            = m20;
   b.ma80            = m80;
   b.ma320           = m320;
   b.ma1280          = m1280;
   b.ma5120          = m5120;
   b.ma81920         = m81920;
   b.ma20480         = m20480;
   b.ma1280_prev     = m1280_p;
   b.ma5120_prev     = m5120_p;
   b.hasSlopeRef     = hasSlope;
   b.ma5120_slopeRef = m5120_slope;

   if(!InpAutoPairs)
   {
      b.maTrailFast = tF;
      b.maTrailSlow = tS;
      b.maSecFast   = sF;
      b.maSecSlow   = sS;
   }

   ulong linkedBefore[ME_MAX_POSITIONS];
   ArrayInitialize(linkedBefore, 0);
   for(int r = 0; r < g_trackedCount; r++)
      linkedBefore[r] = g_trackedPositions[r].enginePosId;

   ME_Events ev;
   ME_Step(g_params, b, g_state, ev);

   LinkTrackedToEngine();

   // Clean up orphaned virtual engine positions created before this bar
   if(isLive)
   {
      int rem = 0;
      for(int p = 0; p < g_state.posCount; p++)
      {
         bool hasTicket = false;
         for(int r = 0; r < g_trackedCount; r++)
         {
            if(g_trackedPositions[r].enginePosId == g_state.positions[p].id)
            {
               hasTicket = true;
               break;
            }
         }

         if(!hasTicket && g_state.positions[p].entryTime < barT)
         {
            Print("[ME EA] Entrée non exécutée, position virtuelle retirée");
            continue;
         }

         if(rem != p)
            g_state.positions[rem] = g_state.positions[p];
         rem++;
      }
      g_state.posCount = rem;
      if(g_state.posCount == 0)
         g_state.cycleTradedId = g_prevCycleTradedId;
   }

   // 1. Security exit, checked on every real position, even while catching up missed bars
   if(InpUseSecurity)
   {
      double pTF = 0.0, pTS = 0.0, pSF = 0.0, pSS = 0.0;
      ME_GetPairValues(g_params, b, pTF, pTS, pSF, pSS);
      for(int r = 0; r < g_trackedCount; r++)
      {
         if(pSF <= 0.0 || pSS <= 0.0 || g_trackedPositions[r].openTime >= barT + PeriodSeconds(g_tf))
            continue;
         if((pSF - pSS) * (double)g_trackedPositions[r].dir < 0.0)
            RequestClose(g_trackedPositions[r].ticket, "Sécurité croisement MM");
      }
   }

   // 1b. Stop reached for the engine while the real position is still open (stop move refused)
   for(int x = 0; x < ev.exitCount; x++)
   {
      if(ev.exitReason[x] != 1) continue;
      for(int r = 0; r < g_trackedCount; r++)
         if(linkedBefore[r] == ev.exitPosId[x] && linkedBefore[r] != 0)
            RequestClose(g_trackedPositions[r].ticket, "Stop suivi atteint");
   }

   if(!isLive) return;

   CheckOpenPositionsClosures();
   AdoptOrphanPositions();

   // 2. Trailing SL Moves (only reduce risk upon successful PositionModify)
   for(int m = 0; m < ev.slMovedCount; m++)
   {
      double newSL = NormalizeDouble(ev.slMovedNewSL[m], _Digits);
      for(int r = 0; r < g_trackedCount; r++)
      {
         if(g_trackedPositions[r].enginePosId == ev.slMovedPosId[m])
         {
            bool improves = (g_trackedPositions[r].dir == 1) ? (newSL > g_trackedPositions[r].slPrice)
                                                             : (newSL < g_trackedPositions[r].slPrice);
            if(improves)
            {
               long stopsLvl = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
               double minDist = stopsLvl * _Point;
               double curP = (g_trackedPositions[r].dir == 1) ? SymbolInfoDouble(_Symbol, SYMBOL_BID)
                                                              : SymbolInfoDouble(_Symbol, SYMBOL_ASK);
               bool distOk = (g_trackedPositions[r].dir == 1) ? (curP - newSL >= minDist)
                                                              : (newSL - curP >= minDist);
               if(distOk)
               {
                  if(m_trade.PositionModify(g_trackedPositions[r].ticket, newSL, 0.0))
                  {
                     g_trackedPositions[r].slPrice = newSL;
                     string msg = StringFormat("[ME EA] Trailing SL déplacé -> %.5f (déplacement #%d)", newSL, ev.slMovedMoves[m]);
                     Print(msg);
                     SendEANotification(msg);
                     string typeStr = (g_trackedPositions[r].sigType == ME_SIG_TREND) ? "TREND" : "COUNTER";
                     ExportSignalEA("SLMOVE", barT, g_trackedPositions[r].dir, typeStr,
                                    g_trackedPositions[r].openPrice, newSL, 0.0, 0.0, 0);
                  }
               }
            }
            break;
         }
      }
   }

   ManagePendingOrders(ev, barT);
}

datetime g_lastIgnoreLogBar = 0;
long     g_lastArmSkipCycle = -1;

string IgnoreReasonText(const int r)
{
   switch(r)
   {
      case ME_IGN_SLOT_BUSY:   return "position déjà active (réelle ou suivie en interne)";
      case ME_IGN_CYCLE_USED:  return "cycle d'alignement déjà tradé";
      case ME_IGN_MAX_TRADES:  return "nombre max de positions atteint";
      case ME_IGN_COUNTER_OFF: return "contre-tendance désactivée (moteur)";
      case ME_IGN_SLOPE_FAIL:  return "pente de la MM 5120 non conforme";
      case ME_IGN_INVALID_SL:  return "stop invalide";
      case ME_IGN_DIRECTION:   return "direction non autorisée";
   }
   return "motif inconnu";
}

//+------------------------------------------------------------------+
//| Manage pending stop orders                                       |
//+------------------------------------------------------------------+
void ManagePendingOrders(const ME_Events &ev, datetime barT)
{
   if(ev.ignored && barT != g_lastIgnoreLogBar)
   {
      string ignMsg = StringFormat("[ME EA] Signal %s %s ignoré : %s",
                                   (ev.ignoredType == ME_SIG_TREND ? "TREND" : "COUNTER"),
                                   (ev.ignoredDir == 1 ? "BUY" : "SELL"),
                                   IgnoreReasonText(ev.ignoredReason));
      Print(ignMsg);
      SendEANotification(ignMsg);
      g_lastIgnoreLogBar = barT;
   }

   if(ev.cancelArmed || g_state.sigAlign == 0)
      CancelPendingOrders();

   int maxAllowed = (InpMode == ME_MODE_PYRAMID) ? InpMaxPyramid : 1;
   if(CountEAPositions() >= maxAllowed)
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
         datetime curBar = iTime(_Symbol, g_tf, 0);
         if(curBar != g_lastSpreadWarnBar)
         {
            PrintFormat("[ME EA] Spread actuel (%d) dépasse le maximum (%d). Ordres suspendus.", spread, InpMaxSpreadPoints);
            g_lastSpreadWarnBar = curBar;
         }
         return;
      }
   }

   if(ev.entry)
      HandleMissedEntry(ev, barT);
   else if(ev.armed)
      HandleArmedSignal(ev);
}

//+------------------------------------------------------------------+
//| Handle armed breakout order                                      |
//+------------------------------------------------------------------+
void HandleArmedSignal(const ME_Events &ev)
{
   if(ev.armedDir == 0) return;
   bool dirBlocked     = (InpDirection == DIR_BUY_ONLY && ev.armedDir != 1) || (InpDirection == DIR_SELL_ONLY && ev.armedDir != -1);
   bool counterBlocked = (ev.armedType == ME_SIG_COUNTER && !InpAllowCounter);
   if(dirBlocked || counterBlocked)
   {
      if((long)ev.armedCycleId != g_lastArmSkipCycle)
      {
         string skipMsg = StringFormat("[ME EA] Signal %s %s armé mais non posé : %s",
                                       (ev.armedType == ME_SIG_TREND ? "TREND" : "COUNTER"),
                                       (ev.armedDir == 1 ? "BUY" : "SELL"),
                                       dirBlocked ? "direction non autorisée (InpDirection)" : "contre-tendance désactivée dans l'EA (InpAllowCounter)");
         Print(skipMsg);
         SendEANotification(skipMsg);
         g_lastArmSkipCycle = (long)ev.armedCycleId;
      }
      return;
   }

   // Check multi-position rules
   if(InpMode == ME_MODE_1280 || InpMode == ME_MODE_5120)
   {
      if(CountEAPositions() >= 1) return;
   }
   else // ME_MODE_PYRAMID
   {
      int currentEAOpen = CountEAPositions();
      if(currentEAOpen >= InpMaxPyramid) return;
      if(currentEAOpen > 0)
      {
         // Verify same direction
         if(g_trackedCount > 0 && g_trackedPositions[0].dir != ev.armedDir) return;
         if(g_state.cycleTradedId == g_state.cycleId) return;
      }
   }

   bool isAddOrder = (InpMode == ME_MODE_PYRAMID && CountEAPositions() > 0);
   string expectedComment = StringFormat("ME %s %I64d%s",
                                         (ev.armedType == ME_SIG_TREND ? "TREND" : "COUNTER"),
                                         ev.armedCycleId,
                                         (isAddOrder ? " ADD" : ""));

   // Check if order already exists
   for(int o = OrdersTotal() - 1; o >= 0; o--)
   {
      if(m_ord.SelectByIndex(o))
      {
         if(m_ord.Symbol() == _Symbol && m_ord.Magic() == InpMagicNumber)
         {
            if(m_ord.Comment() == expectedComment)
               return; // Order already in place
         }
      }
   }

   double targetPrice = NormalizeDouble(ev.armedLevel, _Digits);
   double slPrice     = NormalizeDouble(ev.armedSL, _Digits);
   double ask         = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid         = SymbolInfoDouble(_Symbol, SYMBOL_BID);

   // Check minimum SL distance
   double dist = MathAbs(targetPrice - slPrice);
   double minDist = targetPrice * (InpMinSLPercent / 100.0);
   if(dist < minDist)
      slPrice = NormalizeDouble(targetPrice - (double)ev.armedDir * minDist, _Digits);

   double lotSize = ComputeLotSize(targetPrice, slPrice, ev.armedType, isAddOrder);
   if(lotSize <= 0.0)
   {
      datetime curBar = iTime(_Symbol, g_tf, 0);
      if(curBar != g_lastArmDiagBar)
      {
         string msg = "[ME EA] Signal armé mais ordre non posé : lot calculé = 0 (vérifier tick value / risque)";
         Print(msg);
         SendEANotification(msg);
         g_lastArmDiagBar = curBar;
      }
      return;
   }

   // Check if price already crossed stop loss
   bool beyondSL = (ev.armedDir == 1) ? (bid <= slPrice) : (ask >= slPrice);
   if(beyondSL)
   {
      PrintFormat("[ME EA] Annulation: le prix actuel a déjà dépassé le Stop Loss prévu (%.5f).", slPrice);
      return;
   }

   bool alreadyPassed = (ev.armedDir == 1) ? (ask >= targetPrice) : (bid <= targetPrice);
   if(alreadyPassed)
   {
      double curMarket = (ev.armedDir == 1 ? ask : bid);
      double slip = MathAbs(curMarket - targetPrice);
      double diffPoints = slip / _Point;
      double risk = MathAbs(targetPrice - slPrice);
      double slipPct = (risk > 0.0) ? (slip / risk * 100.0) : 0.0;

      bool slipExceeded = false;
      if(InpMaxSlipPoints > 0 && diffPoints > InpMaxSlipPoints)
         slipExceeded = true;
      if(InpMaxSlipRiskPct > 0.0 && risk > 0.0 && slip > (risk * InpMaxSlipRiskPct / 100.0))
         slipExceeded = true;

      if(slipExceeded)
      {
         datetime curBar = iTime(_Symbol, g_tf, 0);
         if(curBar != g_lastSlipWarnBar)
         {
            PrintFormat("[ME EA] Signal abandonné : glissement de %s (%.1f %% du risque) au-delà de la limite",
                        DoubleToString(slip, _Digits), slipPct);
            g_lastSlipWarnBar = curBar;
         }
         return;
      }

      // Recalculer le lot avec le vrai prix d'entrée marché pour respecter le risque cible
      lotSize = ComputeLotSize(curMarket, slPrice, ev.armedType, isAddOrder);
      if(lotSize <= 0.0)
      {
         datetime curBar = iTime(_Symbol, g_tf, 0);
         if(curBar != g_lastArmDiagBar)
         {
            string msg = "[ME EA] Signal armé mais ordre non posé : lot calculé = 0 (vérifier tick value / risque)";
            Print(msg);
            SendEANotification(msg);
            g_lastArmDiagBar = curBar;
         }
         return;
      }

      CancelPendingOrders();
      bool ok = (ev.armedDir == 1) ? m_trade.Buy(lotSize, _Symbol, ask, slPrice, 0.0, expectedComment)
                                   : m_trade.Sell(lotSize, _Symbol, bid, slPrice, 0.0, expectedComment);
      if(ok)
      {
         string msg = StringFormat("[ME EA] Entrée Marché %s %s @ %.5f, SL: %.5f, Lot: %.2f",
                                   (ev.armedType == ME_SIG_TREND ? "TREND" : "COUNTER"),
                                   (ev.armedDir == 1 ? "BUY" : "SELL"),
                                   curMarket, slPrice, lotSize);
         Print(msg);
         SendEANotification(msg);
      }
      else
      {
         datetime curBar = iTime(_Symbol, g_tf, 0);
         if(curBar != g_lastOrderErrorBar)
         {
            PrintFormat("[ME EA] Échec entrée marché: %s, code: %d", m_trade.ResultRetcodeDescription(), m_trade.ResultRetcode());
            g_lastOrderErrorBar = curBar;
         }
      }
      return;
   }

   ENUM_ORDER_TYPE ordType = (ev.armedDir == 1) ? ORDER_TYPE_BUY_STOP : ORDER_TYPE_SELL_STOP;
   bool res = m_trade.OrderOpen(_Symbol, ordType, lotSize, 0.0, targetPrice, slPrice, 0.0, ORDER_TIME_GTC, 0, expectedComment);
   if(res)
   {
      string msg = StringFormat("[ME EA] Ordre Stop Placé: %s %s @ %.5f, SL: %.5f, Lot: %.2f",
                                (ev.armedType == ME_SIG_TREND ? "TREND" : "COUNTER"),
                                (ev.armedDir == 1 ? "BUY_STOP" : "SELL_STOP"), targetPrice, slPrice, lotSize);
      Print(msg);
      SendEANotification(msg);
   }
   else
   {
      datetime curBar = iTime(_Symbol, g_tf, 0);
      if(curBar != g_lastOrderErrorBar)
      {
         PrintFormat("[ME EA] Échec placement ordre stop: %s, code: %d", m_trade.ResultRetcodeDescription(), m_trade.ResultRetcode());
         g_lastOrderErrorBar = curBar;
      }
   }
}

//+------------------------------------------------------------------+
//| Handle missed entry triggered on closed bar                      |
//+------------------------------------------------------------------+
void HandleMissedEntry(const ME_Events &ev, datetime barT)
{
   if(ev.entryDir == 0) return;
   if(InpDirection == DIR_BUY_ONLY  && ev.entryDir != 1)  return;
   if(InpDirection == DIR_SELL_ONLY && ev.entryDir != -1) return;
   if(ev.entryType == ME_SIG_COUNTER && !InpAllowCounter) return;

   // Prevent duplicate entry in pyramid mode if stop order was executed during the bar
   string cycleStr = IntegerToString(ev.entryCycleId);
   int totPos = PositionsTotal();
   for(int p = 0; p < totPos; p++)
   {
      if(m_pos.SelectByIndex(p))
      {
         if(m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
         {
            if((datetime)m_pos.Time() >= barT && StringFind(m_pos.Comment(), cycleStr) >= 0)
               return; // Already executed by pending stop order during this bar
         }
      }
   }

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double curMarket = (ev.entryDir == 1 ? ask : bid);

   // Check if already past stop loss
   bool beyondSL = (ev.entryDir == 1) ? (bid <= ev.entrySL) : (ask >= ev.entrySL);
   if(beyondSL)
   {
      PrintFormat("[ME EA] Rattrapage annulé: prix actuel au-delà du Stop Loss (%.5f).", ev.entrySL);
      return;
   }

   double slip = MathAbs(curMarket - ev.entryPrice);
   double diffPoints = slip / _Point;
   double risk = MathAbs(ev.entryPrice - ev.entrySL);
   double slipPct = (risk > 0.0) ? (slip / risk * 100.0) : 0.0;

   bool slipExceeded = false;
   if(InpMaxSlipPoints > 0 && diffPoints > InpMaxSlipPoints)
      slipExceeded = true;
   if(InpMaxSlipRiskPct > 0.0 && risk > 0.0 && slip > (risk * InpMaxSlipRiskPct / 100.0))
      slipExceeded = true;

   if(slipExceeded)
   {
      datetime curBar = iTime(_Symbol, g_tf, 0);
      if(curBar != g_lastSlipWarnBar)
      {
         PrintFormat("[ME EA] Signal abandonné : glissement de %s (%.1f %% du risque) au-delà de la limite",
                     DoubleToString(slip, _Digits), slipPct);
         g_lastSlipWarnBar = curBar;
      }
      return;
   }

   bool isAddMissed = (InpMode == ME_MODE_PYRAMID && CountEAPositions() > 0);
   double lotSize = ComputeLotSize(curMarket, ev.entrySL, ev.entryType, isAddMissed);
   if(lotSize <= 0.0) return;

   CancelPendingOrders();
   string cmt = StringFormat("ME %s %I64d%s",
                             (ev.entryType == ME_SIG_TREND ? "TREND" : "COUNTER"),
                             ev.entryCycleId,
                             (isAddMissed ? " ADD" : ""));

   bool ok = (ev.entryDir == 1) ? m_trade.Buy(lotSize, _Symbol, ask, ev.entrySL, 0.0, cmt)
                                : m_trade.Sell(lotSize, _Symbol, bid, ev.entrySL, 0.0, cmt);
   if(ok)
   {
      string msg = StringFormat("[ME EA] Rattrapage Marché %s %s @ %.5f, SL: %.5f, Lot: %.2f",
                                (ev.entryType == ME_SIG_TREND ? "TREND" : "COUNTER"),
                                (ev.entryDir == 1 ? "BUY" : "SELL"), curMarket, ev.entrySL, lotSize);
      Print(msg);
      SendEANotification(msg);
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
               string msg = StringFormat("[ME EA] Ordre en attente #%I64d annulé.", ticket);
               Print(msg);
               SendEANotification(msg);
            }
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Close specific EA position at market                             |
//+------------------------------------------------------------------+
bool CloseEAPositionByTicket(ulong ticket, string reasonText)
{
   if(m_pos.SelectByTicket(ticket))
   {
      if(m_pos.Magic() == InpMagicNumber && m_pos.Symbol() == _Symbol)
      {
         if(m_trade.PositionClose(ticket))
         {
            string msg = StringFormat("[ME EA] Position #%I64d clôturée (%s).", ticket, reasonText);
            Print(msg);
            SendEANotification(msg);
            return true;
         }
      }
   }
   return false;
}

//+------------------------------------------------------------------+
//| Add ticket to pending close list                                 |
//+------------------------------------------------------------------+
void AddPendingClose(ulong ticket)
{
   for(int i = 0; i < g_pendingCloseCount; i++)
   {
      if(g_pendingCloseTickets[i] == ticket)
         return;
   }
   if(g_pendingCloseCount < ME_MAX_POSITIONS)
   {
      g_pendingCloseTickets[g_pendingCloseCount] = ticket;
      g_pendingCloseCount++;
   }
}

//+------------------------------------------------------------------+
//| Retry closing pending tickets at each tick                       |
//+------------------------------------------------------------------+
void RetryPendingCloses()
{
   if(g_pendingCloseCount <= 0) return;

   int rem = 0;
   datetime curBar = iTime(_Symbol, g_tf, 0);

   for(int i = 0; i < g_pendingCloseCount; i++)
   {
      ulong ticket = g_pendingCloseTickets[i];
      if(!PositionSelectByTicket(ticket))
         continue; // Position is already gone

      if(CloseEAPositionByTicket(ticket, "Sécurité croisement MM (nouvel essai)"))
         continue;

      // Still failed
      if(curBar != g_lastCloseRetryWarnBar)
      {
         PrintFormat("[ME EA] Échec répétition clôture position #%I64d : %s, code: %d",
                     ticket, m_trade.ResultRetcodeDescription(), m_trade.ResultRetcode());
         g_lastCloseRetryWarnBar = curBar;
      }

      g_pendingCloseTickets[rem] = ticket;
      rem++;
   }
   g_pendingCloseCount = rem;
}

//+------------------------------------------------------------------+
//| Lot size computation with 20% max deviation check                |
//+------------------------------------------------------------------+
double ComputeLotSize(double entryPrice, double slPrice, int sigType, bool isAddPos = false)
{
   double dist = MathAbs(entryPrice - slPrice);
   if(dist <= 0.0) return 0.0;

   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   if(tickSize <= 0.0 || tickValue <= 0.0) return 0.0;

   double chosenRisk = (sigType == ME_SIG_TREND) ? InpRiskTrend : g_effectiveRiskCounter;
   if(isAddPos)
   {
      double rFactor = InpPyramidRiskFactor;
      if(rFactor < 0.1) rFactor = 0.1;
      if(rFactor > 1.0) rFactor = 1.0;
      chosenRisk *= rFactor;
   }

   double targetRisk = 0.0;
   if(InpRiskMode == RISK_FIXED_AMOUNT)
      targetRisk = chosenRisk;
   else
      targetRisk = AccountInfoDouble(ACCOUNT_BALANCE) * (chosenRisk / 100.0);

   if(targetRisk <= 0.0) return 0.0;

   double lossPerLot = (dist / tickSize) * tickValue;
   if(lossPerLot <= 0.0) return 0.0;

   double rawLots = targetRisk / lossPerLot;
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double minLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);

   if(lotStep <= 0.0) lotStep = 0.01;
   double lots = MathFloor(rawLots / lotStep) * lotStep;

   // Check if min lot exceeds risk by more than 20%
   double minLotRisk = minLot * lossPerLot;
   if(lots < minLot)
   {
      if(minLotRisk > targetRisk * 1.20)
      {
         PrintFormat("[ME EA] Risque min (%.2f) dépasse le risque cible (%.2f) de plus de 20%%. Ordre ignoré.", minLotRisk, targetRisk);
         return 0.0;
      }
      lots = minLot;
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
         PrintFormat("[ME EA] Perte journalière max atteinte: %.2f >= %.2f. Trading suspendu.", loss, InpMaxDailyLoss);
         SendEANotification(StringFormat("[ME EA] Perte journalière max atteinte: %.2f / %.2f", loss, InpMaxDailyLoss));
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
   CheckOpenPositionsClosures();

   bool algoAllowed = IsAlgoTradingAllowed();
   int curAlgoState = algoAllowed ? 1 : 0;
   if(curAlgoState != g_lastAlgoState)
   {
      if(!algoAllowed)
      {
         Print("[ME EA] ATTENTION : trading algo désactivé, aucun ordre ne peut être passé");
         SendEANotification("[ME EA] ATTENTION : trading algo désactivé, aucun ordre ne peut être passé");
      }
      else if(g_lastAlgoState != -1)
      {
         Print("[ME EA] Trading algo réactivé");
         SendEANotification("[ME EA] Trading algo réactivé");
      }
      g_lastAlgoState = curAlgoState;
   }

   if(!g_stateReady)
   {
      int totalBars = iBars(_Symbol, g_tf);
      int reqBars = MathMax(InpMA81920, InpMA5120 + InpSlopeBars) + 20;
      if(totalBars < reqBars) return;

      int maxBarsReq = totalBars - 1;
      if(BarsCalculated(h_maFast) < maxBarsReq || BarsCalculated(h_ma20) < maxBarsReq ||
         BarsCalculated(h_ma80) < maxBarsReq || BarsCalculated(h_ma320) < maxBarsReq ||
         BarsCalculated(h_ma1280) < maxBarsReq || BarsCalculated(h_ma5120) < maxBarsReq ||
         BarsCalculated(h_ma81920) < maxBarsReq ||
         (InpUse20480 && BarsCalculated(h_ma20480) < maxBarsReq))
         return;

      if(!InpAutoPairs)
      {
         if(BarsCalculated(h_tFast) < maxBarsReq || BarsCalculated(h_tSlow) < maxBarsReq ||
            BarsCalculated(h_sFast) < maxBarsReq || BarsCalculated(h_sSlow) < maxBarsReq)
            return;
      }

      if(!RebuildHistory())
         return;

      g_stateReady = true;
   }

   datetime barTimes[];
   ArraySetAsSeries(barTimes, true);
   if(CopyTime(_Symbol, g_tf, 0, 2, barTimes) < 2) return;

   datetime closedBarTime = barTimes[1];

   if(closedBarTime > g_lastProcessedBarTime)
   {
      int missedBars = iBarShift(_Symbol, g_tf, g_lastProcessedBarTime) - 1;
      if(missedBars < 1) missedBars = 1;

      for(int shift = missedBars; shift >= 1; shift--)
      {
         MqlRates rates[];
         ArraySetAsSeries(rates, true);
         if(CopyRates(_Symbol, g_tf, shift, 2, rates) != 2) continue;

         double aF[], a20[], a80[], a320[], a1280[], a5120[], a81920[], a20480[];
         ArraySetAsSeries(aF, true); ArraySetAsSeries(a20, true); ArraySetAsSeries(a80, true);
         ArraySetAsSeries(a320, true); ArraySetAsSeries(a1280, true); ArraySetAsSeries(a5120, true);
         ArraySetAsSeries(a81920, true); ArraySetAsSeries(a20480, true);

         if(CopyBuffer(h_maFast,  0, shift, 2, aF)     != 2) continue;
         if(CopyBuffer(h_ma20,    0, shift, 2, a20)    != 2) continue;
         if(CopyBuffer(h_ma80,    0, shift, 2, a80)    != 2) continue;
         if(CopyBuffer(h_ma320,   0, shift, 2, a320)   != 2) continue;
         if(CopyBuffer(h_ma1280,  0, shift, 2, a1280)  != 2) continue;
         if(CopyBuffer(h_ma5120,  0, shift, 2, a5120)  != 2) continue;
         if(CopyBuffer(h_ma81920, 0, shift, 2, a81920) != 2) continue;
         double val20480 = 0.0;
         if(InpUse20480 && CopyBuffer(h_ma20480, 0, shift, 2, a20480) == 2)
            val20480 = a20480[0];

         double slopeRef[1];
         bool hasSlope = (CopyBuffer(h_ma5120, 0, shift + InpSlopeBars, 1, slopeRef) == 1);
         double slopeVal = hasSlope ? slopeRef[0] : 0.0;

         double tF_val = 0.0, tS_val = 0.0, sF_val = 0.0, sS_val = 0.0;
         if(!InpAutoPairs)
         {
            double tf_b[1], ts_b[1], sf_b[1], ss_b[1];
            if(CopyBuffer(h_tFast, 0, shift, 1, tf_b) == 1) tF_val = tf_b[0];
            if(CopyBuffer(h_tSlow, 0, shift, 1, ts_b) == 1) tS_val = ts_b[0];
            if(CopyBuffer(h_sFast, 0, shift, 1, sf_b) == 1) sF_val = sf_b[0];
            if(CopyBuffer(h_sSlow, 0, shift, 1, ss_b) == 1) sS_val = ss_b[0];
         }

         g_prevCycleTradedId = g_state.cycleTradedId;
         bool isLive = (shift == 1);

         ProcessBar(rates[0].time, rates[0].open, rates[0].high, rates[0].low, rates[0].close,
                    aF[0], a20[0], a80[0], a320[0], a1280[0], a5120[0],
                    a81920[0], val20480, a1280[1], a5120[1],
                    slopeVal, hasSlope,
                    tF_val, tS_val, sF_val, sS_val, isLive);
      }

      g_lastProcessedBarTime = closedBarTime;
   }

   RetryPendingCloses();

   UpdateHUD();
}

//+------------------------------------------------------------------+
//| Panneau en objets graphiques (remplace Comment)                  |
//+------------------------------------------------------------------+
#define ME_PNL_PREFIX "ME_PNL_"
int g_panelLines = 0;

void ClearPanel()
{
   ObjectsDeleteAll(0, ME_PNL_PREFIX);
   g_panelLines = 0;
   Comment("");
}

void ShowPanel(const string text)
{
   string lines[];
   int n = StringSplit(text, '\n', lines);
   while(n > 0 && lines[n - 1] == "") n--;
   if(n <= 0) { ClearPanel(); return; }

   int fs = (InpPanelFontSize < 6) ? 6 : InpPanelFontSize;
   int lineH = (int)MathRound(fs * 1.8);
   int pad = 6;
   TextSetFont("Consolas", -fs * 10);
   int maxW = 0;
   for(int i = 0; i < n; i++)
   {
      uint w = 0, h = 0;
      TextGetSize(lines[i], w, h);
      if((int)w > maxW) maxW = (int)w;
   }
   int width  = (int)MathRound(maxW * 1.1) + 2 * pad;
   int height = n * lineH + 2 * pad;

   bool right = (InpPanelCorner == CORNER_RIGHT_UPPER || InpPanelCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpPanelCorner == CORNER_LEFT_LOWER  || InpPanelCorner == CORNER_RIGHT_LOWER);

   string bg = ME_PNL_PREFIX + "BG";
   if(InpPanelBackground)
   {
      if(ObjectFind(0, bg) < 0)
      {
         ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
         ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
         ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
         ObjectSetInteger(0, bg, OBJPROP_BACK, false);
      }
      ObjectSetInteger(0, bg, OBJPROP_CORNER, InpPanelCorner);
      ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, right ? InpPanelX + width : InpPanelX);
      ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, lower ? InpPanelY + height : InpPanelY);
      ObjectSetInteger(0, bg, OBJPROP_XSIZE, width);
      ObjectSetInteger(0, bg, OBJPROP_YSIZE, height);
      ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, C'14,14,18');
      ObjectSetInteger(0, bg, OBJPROP_COLOR, C'40,40,50');
   }
   else if(ObjectFind(0, bg) >= 0)
      ObjectDelete(0, bg);

   for(int i = 0; i < n; i++)
   {
      if(StringLen(lines[i]) > 63) lines[i] = StringSubstr(lines[i], 0, 63);
      string nm = ME_PNL_PREFIX + "L" + IntegerToString(i);
      if(ObjectFind(0, nm) < 0)
      {
         ObjectCreate(0, nm, OBJ_LABEL, 0, 0, 0);
         ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
         ObjectSetInteger(0, nm, OBJPROP_BACK, false);
         ObjectSetString(0, nm, OBJPROP_FONT, "Consolas");
      }
      ObjectSetInteger(0, nm, OBJPROP_CORNER, InpPanelCorner);
      ObjectSetInteger(0, nm, OBJPROP_ANCHOR, right ? ANCHOR_RIGHT_UPPER : ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, nm, OBJPROP_XDISTANCE, InpPanelX + pad);
      ObjectSetInteger(0, nm, OBJPROP_YDISTANCE, lower ? InpPanelY + height - pad - i * lineH : InpPanelY + pad + i * lineH);
      ObjectSetInteger(0, nm, OBJPROP_FONTSIZE, fs);
      ObjectSetInteger(0, nm, OBJPROP_COLOR, (i == 0) ? clrGold : clrWhite);
      ObjectSetString(0, nm, OBJPROP_TEXT, (lines[i] == "") ? " " : lines[i]);
   }
   for(int j = n; j < g_panelLines; j++)
      ObjectDelete(0, ME_PNL_PREFIX + "L" + IntegerToString(j));
   g_panelLines = n;
}

//+------------------------------------------------------------------+
//| Comment HUD Display                                              |
//+------------------------------------------------------------------+
void UpdateHUD()
{
   if(!InpShowPanel)
   {
      ClearPanel();
      return;
   }

   if(!g_stateReady)
   {
      ShowPanel("=== Paolo Momentum Explosion EA ===\nInitialisation de l'historique…");
      return;
   }

   string bgStr     = (g_state.bgTrend == 1) ? "HAUSSIER" : (g_state.bgTrend == -1 ? "BAISSIER" : "NEUTRE");
   string structStr = (g_state.structAlign == 1) ? "HAUSSIER" : (g_state.structAlign == -1 ? "BAISSIER" : "AUCUN");
   string entryLabel = (g_params.entryMode == ME_ENTRY_5MA) ? "5-MM (5/20)" : "4-MM (20/80)";

   string modeStr = (g_params.mode == ME_MODE_1280) ? "MODE_1280" : (g_params.mode == ME_MODE_5120 ? "MODE_5120" : "MODE_PYRAMID");

   string pairsStr = "";
   if(g_params.autoPairs)
   {
      if(g_params.mode == ME_MODE_1280)
         pairsStr = "Auto (Trail 80/320, Sec 320/1280)";
      else
         pairsStr = "Auto (Trail 320/1280, Sec 1280/5120)";
   }
   else
   {
      pairsStr = StringFormat("Manuel (Trail %d/%d, Sec %d/%d)", InpTrailFast, InpTrailSlow, InpSecFast, InpSecSlow);
   }

   string stateDesc = "";
   if(g_state.posCount > 0)
   {
      stateDesc = StringFormat("EN POSITION (%d active(s))", g_state.posCount);
   }
   else if(g_state.levelSet)
   {
      int sigType = (g_state.sigAlign == g_state.bgTrend && g_state.bgTrend != 0) ? ME_SIG_TREND : ME_SIG_COUNTER;
      bool isNextAdd = (InpMode == ME_MODE_PYRAMID && g_state.posCount > 0);
      double proposedLot = ComputeLotSize(g_state.level, g_state.level * 0.99, sigType, isNextAdd);

      bool hasPendingOrder = false;
      for(int o = OrdersTotal() - 1; o >= 0; o--)
      {
         if(m_ord.SelectByIndex(o))
         {
            if(m_ord.Symbol() == _Symbol && m_ord.Magic() == InpMagicNumber)
            {
               hasPendingOrder = true;
               break;
            }
         }
      }

      bool isPullback = false;
      if(InpEntryMode == ME_ENTRY_5MA)
      {
         double fBuf[1], sBuf[1];
         if(CopyBuffer(h_maFast, 0, 1, 1, fBuf) == 1 && CopyBuffer(h_ma20, 0, 1, 1, sBuf) == 1)
            isPullback = (((fBuf[0] - sBuf[0]) * (double)g_state.sigAlign) <= 0.0);
      }
      else
      {
         double fBuf[1], sBuf[1];
         if(CopyBuffer(h_ma20, 0, 1, 1, fBuf) == 1 && CopyBuffer(h_ma80, 0, 1, 1, sBuf) == 1)
            isPullback = (((fBuf[0] - sBuf[0]) * (double)g_state.sigAlign) <= 0.0);
      }

      string typeStr = (sigType == ME_SIG_TREND) ? "TREND" : "COUNTER";
      string dirStr  = (g_state.sigAlign == 1) ? "ACHAT" : "VENTE";
      string lvlStr  = DoubleToString(g_state.level, _Digits);

      if(hasPendingOrder)
         stateDesc = StringFormat("ARMÉ %s %s : STOP posé @ %s | Lot %.2f", typeStr, dirStr, lvlStr, proposedLot);
      else if(isPullback)
         stateDesc = StringFormat("PULLBACK %s %s | niveau %s (attente MM5)", typeStr, dirStr, lvlStr);
      else
         stateDesc = StringFormat("ARMÉ %s %s @ %s : ordre NON posé (voir Experts)", typeStr, dirStr, lvlStr);
   }
   else if(g_state.sigAlign != 0)
   {
      stateDesc = StringFormat("ALIGNEMENT %s %s (veille de pullback)", entryLabel, (g_state.sigAlign == 1 ? "HAUSSIER" : "BAISSIER"));
   }
   else
   {
      stateDesc = StringFormat("Attente alignement %s", entryLabel);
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

   string alertBanner = "";
   if(!IsAlgoTradingAllowed())
      alertBanner += "!! TRADING ALGO DESACTIVE (bouton Trading Algo) !!\n";
   if(g_tf != (ENUM_TIMEFRAMES)_Period)
      alertBanner += StringFormat("Calcul en %s (graphique en %s)\n", TfName(g_tf), TfName((ENUM_TIMEFRAMES)_Period));

   string panel = StringFormat(
      "=== Paolo Momentum Explosion EA ===\n"
      "%s | %s | Moteur %s\n"
      "%s"
      "Fond : %s | Structure : %s (Cycle #%d)\n"
      "Paires actives : %s\n"
      "État : %s\n"
      "Ordres en attente : %d | Positions : %d (P&L latente : %.2f)\n"
      "P&L du jour : %.2f %s\n",
      modeStr, entryLabel, ME_ENGINE_VERSION,
      alertBanner,
      bgStr, structStr, (int)g_state.cycleId,
      pairsStr,
      stateDesc,
      pendingCount, openCount, openProfit,
      dailyPL, (InpMaxDailyLoss > 0.0 ? StringFormat("| Max perte: %.2f", InpMaxDailyLoss) : "")
   );

   ShowPanel(panel);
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
//| CSV Export for Debug & Telemetry                                 |
//+------------------------------------------------------------------+
void ExportSignalEA(const string action, datetime t, int dir, string sigType, double entryP, double slP, double exitP, double rVal, int reason)
{
   if(!InpDebugExport) return;
   if(g_debugFileHandle == INVALID_HANDLE)
   {
      g_debugFileHandle = FileOpen("MomentumExplosion_signals.csv", FILE_WRITE|FILE_CSV|FILE_ANSI, ',');
      if(g_debugFileHandle != INVALID_HANDLE)
         FileWrite(g_debugFileHandle, "Time", "Action", "Direction", "Type", "EntryPrice", "SLPrice", "ExitPrice", "R", "Reason");
   }
   if(g_debugFileHandle != INVALID_HANDLE)
   {
      string sDir = (dir == 1 ? "BUY" : (dir == -1 ? "SELL" : "NONE"));
      FileWrite(g_debugFileHandle, TimeToString(t, TIME_DATE|TIME_MINUTES), action, sDir, sigType,
                DoubleToString(entryP, _Digits), DoubleToString(slP, _Digits),
                DoubleToString(exitP, _Digits), DoubleToString(rVal, 2), IntegerToString(reason));
      FileFlush(g_debugFileHandle);
   }
}
//+------------------------------------------------------------------+
