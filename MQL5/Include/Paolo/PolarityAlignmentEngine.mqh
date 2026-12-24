//+------------------------------------------------------------------+
//|                                    PolarityAlignmentEngine.mqh   |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"

#define PPA_ENGINE_VERSION "1.10"

//+------------------------------------------------------------------+
//| Strategy Enums                                                   |
//+------------------------------------------------------------------+
enum ENUM_FILTER_MODE
{
   FILTER_AUTO = 0, // Auto (M1 uniquement / M1 only)
   FILTER_ON   = 1, // Toujours actif / Always on
   FILTER_OFF  = 2  // Désactivé / Disabled
};

enum ENUM_TRADE_DIR
{
   DIR_BOTH      = 0, // Les 2 sens / Both
   DIR_BUY_ONLY  = 1, // Achat uniquement / Buy only
   DIR_SELL_ONLY = 2  // Vente uniquement / Sell only
};

enum ENUM_POL1B_EXIT
{
   POL1B_EXIT_POLARITY     = 0, // Polarité / Polarity
   POL1B_EXIT_MA3MA4_CROSS = 1  // Croisement MM1280/MM5120 / MA1280/MA5120 Cross
};

//+------------------------------------------------------------------+
//| State Structures                                                 |
//+------------------------------------------------------------------+
struct VirtualTrade
{
   bool     active;
   datetime entryTime;
   double   entryPrice;
   double   slPrice;
   double   initialRisk;
   int      tradeDir;   // +1 Buy, -1 Sell
   int      subType;    // 1=POL1-A, 2=POL1-B, 3=POL2, 4=ALI
   int      exitReason; // 0=None, 1=SL, 2=PolChange, 3=RibbonDeep, 4=RibbonCross, 5=MA3MA4Cross
   double   exitR;
};

struct PolSetup
{
   double   extPrice;
   double   freezeLevel;
   datetime freezeTime;
   int      nbEntrees;
};

struct FullState
{
   // Macro Lock State
   int           macroTrend;      // +1 Bullish (MA5120 > MA81920), -1 Bearish, 0 Unknown
   bool          macroUnlocked;   // true when MA1280 crosses MA5120 in macro trend direction
   int           unlockTrigger;   // +1 Bull unlocked on this bar, -1 Bear unlocked, 0 none

   // 1. Polarity State
   int           polState;        // +1 Bullish, -1 Bearish, 0 Initial
   double        curExt;          // Highest high (Bull) or Lowest low (Bear)
   double        prevExt;         // Inherited SL from prior regime extreme

   // D2 Flags
   bool          d2_vu;
   bool          d2_profond;      // MA80 alone under MA1280 (for buy)
   bool          d2_realigne;     // Strict alignment regained

   PolSetup      setupE1;
   PolSetup      setupD2;

   VirtualTrade  tradeE1;         // POL1-A
   VirtualTrade  tradeB1;         // POL1-B
   bool          tradeB1Crossed;  // true dès que MA3 est passée du bon côté de MA4 pendant le trade
   VirtualTrade  tradeD2;         // POL2

   // 2. Alignment State
   int           aliRibbonState;  // +1 Green, -1 Red, 0 Orange
   int           aliArmState;     // 0 None, +1 Armed Buy, -1 Armed Sell
   double        aliExtPrice;
   double        aliFreezeLevel;
   datetime      aliFreezeTime;
   VirtualTrade  tradeALI;
};

//+------------------------------------------------------------------+
//| Strategy Parameters Structure                                    |
//+------------------------------------------------------------------+
struct PPA_Params
{
   int                fast;
   int                signal;
   int                ma1;
   int                ma2;
   int                ma3;
   int                ma4;
   int                filterMA;
   int                cloudMA;
   int                hybridSlope;

   bool               showPOL;
   ENUM_TRADE_DIR     directionPOL;
   ENUM_FILTER_MODE   filterMode;
   bool               enablePOL1A;
   bool               enablePOL1B;
   bool               enablePOL2;
   ENUM_POL1B_EXIT    pol1bExit;
   double             minSLPercent;

   bool               showAliRibbon;
   bool               showAliSignals;
   ENUM_TRADE_DIR     directionALI;
};

//+------------------------------------------------------------------+
//| Bar Input Data Structure                                         |
//+------------------------------------------------------------------+
struct PPA_Bar
{
   datetime time;
   double   open;
   double   high;
   double   low;
   double   close;
   int      barIndex;

   // Moving averages at bar i
   double   maFast;
   double   maSig;
   double   ma1;
   double   ma2;
   double   ma3;
   double   ma4;
   double   maCloud;
   double   maFilt;
   double   ma4SlopePrior; // MA4 at (i - slope_bars)

   // Moving averages at bar i - 1
   double   ma1_p;
   double   ma2_p;
   double   ma3_p;
   double   ma4_p;

   bool     filterActive;
   bool     hasEnoughHistory;
   bool     cloudCopied;
   bool     slopeCopied;
};

//+------------------------------------------------------------------+
//| Event Detail Sub-structures                                      |
//+------------------------------------------------------------------+
struct PPA_ArmedSignal
{
   int      type;        // 1=POL1-A, 2=POL1-B, 3=POL2, 4=ALI
   int      dir;         // +1 Buy, -1 Sell
   double   level;       // Breakout level
   datetime freezeTime;
   double   slPrice;
};

struct PPA_TradeEntry
{
   int      type;        // 1=POL1-A, 2=POL1-B, 3=POL2, 4=ALI
   int      dir;         // +1 Buy, -1 Sell
   double   entryPrice;
   double   slPrice;
   double   initialRisk;
   datetime time;
};

struct PPA_TradeExit
{
   int      type;        // 1=POL1-A, 2=POL1-B, 3=POL2, 4=ALI
   int      dir;         // +1 Buy, -1 Sell
   double   exitPrice;
   double   slPrice;
   double   exitR;
   int      reason;      // 1=SL, 2=PolChange, 3=RibbonDeep, 4=RibbonCross, 5=MA3MA4Cross
   datetime entryTime;
   datetime time;
};

struct PPA_TradeIgnored
{
   int      type;        // 1=POL1, 3=POL2, 4=ALI
   int      dir;         // +1 Buy, -1 Sell
   bool     blocked;     // false = min SL rule, true = macro filter blocked
   datetime time;
};

//+------------------------------------------------------------------+
//| Bar Events Structure                                             |
//+------------------------------------------------------------------+
struct PPA_Events
{
   // Macro unlock
   int              macroUnlockDir;      // +1 Buy, -1 Sell, 0 None

   // Polarity flip
   bool             polarityFlip;
   int              newPolarity;         // +1 Bull, -1 Bear, 0 None
   int              prevPolarity;

   // Armed setups waiting breakout
   int              numArmed;
   PPA_ArmedSignal  armed[5];            // POL1-A, POL1-B, POL2, ALI
   bool             cancelWaitE1;
   bool             cancelWaitD2;
   bool             cancelWaitALI;

   // Triggered entries
   int              numEntries;
   PPA_TradeEntry   entries[5];

   // Ignored / Blocked setups
   int              numIgnored;
   PPA_TradeIgnored ignored[5];

   // Closed positions
   int              numExits;
   PPA_TradeExit    exits[5];

   // Alignment markers
   bool             isAliStart;
   bool             isAliCross1280;      // true: cross 1280, false: continuation
};

//+------------------------------------------------------------------+
//| Engine Step Function (Pure calculation, no GUI, no alerts)       |
//+------------------------------------------------------------------+
void PPA_Step(const PPA_Params &p, const PPA_Bar &b, FullState &st, PPA_Events &ev)
{
   ZeroMemory(ev);

   st.tradeE1.exitReason = 0;
   st.tradeB1.exitReason = 0;
   st.tradeD2.exitReason = 0;
   st.tradeALI.exitReason = 0;
   st.unlockTrigger = 0;

   // ==============================================================
   // 0. VERROU DE TENDANCE LONGUE (MA5120 vs MA81920 + MA1280/5120)
   // ==============================================================
   int curMacro = 0;
   bool hasFiltVal = (b.filterActive && b.hasEnoughHistory && b.maFilt > 0.0 && b.maFilt != EMPTY_VALUE && b.barIndex >= p.filterMA - 1);
   if(hasFiltVal)
   {
      if(b.ma4 > b.maFilt)      curMacro = 1;
      else if(b.ma4 < b.maFilt) curMacro = -1;
   }

   if(b.filterActive)
   {
      if(!b.hasEnoughHistory)
      {
         st.macroTrend    = 0;
         st.macroUnlocked = false;
      }
      else
      {
         if(curMacro != 0 && curMacro != st.macroTrend)
         {
            st.macroTrend    = curMacro;
            st.macroUnlocked = false;
         }

         if(st.macroTrend != 0 && !st.macroUnlocked)
         {
            if(st.macroTrend == 1 && b.ma3 > b.ma4 && b.ma3_p <= b.ma4_p)
            {
               st.macroUnlocked = true;
               st.unlockTrigger = 1;
               ev.macroUnlockDir = 1;
            }
            else if(st.macroTrend == -1 && b.ma3 < b.ma4 && b.ma3_p >= b.ma4_p)
            {
               st.macroUnlocked = true;
               st.unlockTrigger = -1;
               ev.macroUnlockDir = -1;
            }
         }
      }
   }
   else
   {
      st.macroTrend    = (b.ma4 > b.maFilt) ? 1 : -1;
      st.macroUnlocked = true;
   }

   // Règle du cloud 20480/81920
   bool inCloud = false;
   bool passCloud = true;
   if(b.filterActive && hasFiltVal && b.cloudCopied && b.barIndex >= p.cloudMA - 1)
   {
      double mid = b.maCloud;
      if(mid > 0.0 && mid != EMPTY_VALUE && b.slopeCopied)
      {
         double cLo = MathMin(mid, b.maFilt), cHi = MathMax(mid, b.maFilt);
         inCloud = (b.ma4 > cLo && b.ma4 < cHi);
         if(inCloud)
         {
            double slope = b.ma4 - b.ma4SlopePrior;
            if(st.macroTrend == 1)
               passCloud = (b.close > b.ma4 && b.ma3 > b.ma4 && slope > 0.0);
            else if(st.macroTrend == -1)
               passCloud = (b.close < b.ma4 && b.ma3 < b.ma4 && slope < 0.0);
         }
      }
   }

   // ==============================================================
   // 1. SYSTÈME POLARITÉ (3 MOYENNES : MA2, MA3, MA4)
   // ==============================================================
   double polTop = MathMax(b.ma2, MathMax(b.ma3, b.ma4));
   double polBot = MathMin(b.ma2, MathMin(b.ma3, b.ma4));

   int prevPol = st.polState;
   if(b.maSig > polTop)       st.polState = 1;
   else if(b.maSig < polBot)  st.polState = -1;

   if(prevPol == 0 && st.polState != 0)
   {
      st.curExt = (st.polState == 1) ? b.high : b.low;
      st.prevExt = 0.0;
      st.d2_vu = false; st.d2_profond = false; st.d2_realigne = false;
      ZeroMemory(st.setupE1); ZeroMemory(st.setupD2);
   }
   else if(st.polState != prevPol && prevPol != 0)
   {
      ev.polarityFlip = true;
      ev.newPolarity  = st.polState;
      ev.prevPolarity = prevPol;

      datetime exitT = b.time;
      if(st.tradeE1.active)
      {
         double rRes = (b.close - st.tradeE1.entryPrice) * (double)st.tradeE1.tradeDir / st.tradeE1.initialRisk;
         st.tradeE1.active = false;
         st.tradeE1.exitReason = 2;
         st.tradeE1.exitR = rRes;

         PPA_TradeExit ex;
         ex.type      = st.tradeE1.subType;
         ex.dir       = st.tradeE1.tradeDir;
         ex.exitPrice = b.close;
         ex.slPrice   = st.tradeE1.slPrice;
         ex.exitR     = rRes;
         ex.reason    = 2;
         ex.entryTime = st.tradeE1.entryTime;
         ex.time      = exitT;
         ev.exits[ev.numExits++] = ex;
      }
      if(st.tradeB1.active && p.pol1bExit == POL1B_EXIT_POLARITY)
      {
         double rRes = (b.close - st.tradeB1.entryPrice) * (double)st.tradeB1.tradeDir / st.tradeB1.initialRisk;
         st.tradeB1.active = false;
         st.tradeB1.exitReason = 2;
         st.tradeB1.exitR = rRes;

         PPA_TradeExit ex;
         ex.type      = 2; // POL1-B
         ex.dir       = st.tradeB1.tradeDir;
         ex.exitPrice = b.close;
         ex.slPrice   = st.tradeB1.slPrice;
         ex.exitR     = rRes;
         ex.reason    = 2;
         ex.entryTime = st.tradeB1.entryTime;
         ex.time      = exitT;
         ev.exits[ev.numExits++] = ex;
      }
      if(st.tradeD2.active)
      {
         double rRes = (b.close - st.tradeD2.entryPrice) * (double)st.tradeD2.tradeDir / st.tradeD2.initialRisk;
         st.tradeD2.active = false;
         st.tradeD2.exitReason = 2;
         st.tradeD2.exitR = rRes;

         PPA_TradeExit ex;
         ex.type      = 3; // POL2
         ex.dir       = st.tradeD2.tradeDir;
         ex.exitPrice = b.close;
         ex.slPrice   = st.tradeD2.slPrice;
         ex.exitR     = rRes;
         ex.reason    = 2;
         ex.entryTime = st.tradeD2.entryTime;
         ex.time      = exitT;
         ev.exits[ev.numExits++] = ex;
      }

      st.prevExt = st.curExt;
      st.curExt  = (st.polState == 1) ? b.high : b.low;

      ZeroMemory(st.setupE1);
      ZeroMemory(st.setupD2);
      st.setupE1.extPrice = (st.polState == 1) ? b.high : b.low;
      st.setupD2.extPrice = (st.polState == 1) ? b.high : b.low;
      st.d2_vu = false; st.d2_profond = false; st.d2_realigne = false;
   }
   else
   {
      if(st.polState == 1)      st.curExt = MathMax(st.curExt, b.high);
      else if(st.polState == -1) st.curExt = MathMin(st.curExt, b.low);
   }

   bool polFilterOK = true;
   if(b.filterActive)
   {
      if(!b.hasEnoughHistory) polFilterOK = false;
      else polFilterOK = st.macroUnlocked && (st.macroTrend == st.polState) && passCloud;
   }

   // D2 Flags Tracking
   bool strictAlign = (st.polState == 1) ? (b.ma1 > b.ma2 && b.ma2 > b.ma3 && b.ma3 > b.ma4)
                                         : (b.ma1 < b.ma2 && b.ma2 < b.ma3 && b.ma3 < b.ma4);
   bool deepPullback = (st.polState == 1) ? (b.ma1 < b.ma3)
                                          : (b.ma1 > b.ma3);

   if(strictAlign && !st.d2_profond) st.d2_vu = true;
   if(st.d2_vu && deepPullback)      { st.d2_profond = true; st.d2_realigne = false; }
   if(st.d2_profond && strictAlign)  st.d2_realigne = true;

   // Check SL Hits (E1, B1 & D2)
   if(st.tradeE1.active && b.time > st.tradeE1.entryTime)
   {
      bool slHit = (st.tradeE1.tradeDir == 1) ? (b.low <= st.tradeE1.slPrice) : (b.high >= st.tradeE1.slPrice);
      if(slHit)
      {
         double exitP = (st.tradeE1.tradeDir == 1) ? MathMin(b.open, st.tradeE1.slPrice) : MathMax(b.open, st.tradeE1.slPrice);
         st.tradeE1.active = false;
         st.tradeE1.exitReason = 1;
         st.tradeE1.exitR = -1.0;

         PPA_TradeExit ex;
         ex.type      = st.tradeE1.subType;
         ex.dir       = st.tradeE1.tradeDir;
         ex.exitPrice = exitP;
         ex.slPrice   = st.tradeE1.slPrice;
         ex.exitR     = -1.0;
         ex.reason    = 1;
         ex.entryTime = st.tradeE1.entryTime;
         ex.time      = b.time;
         ev.exits[ev.numExits++] = ex;
      }
   }

   if(st.tradeB1.active && b.time > st.tradeB1.entryTime)
   {
      bool slHit = (st.tradeB1.tradeDir == 1) ? (b.low <= st.tradeB1.slPrice) : (b.high >= st.tradeB1.slPrice);
      if(slHit)
      {
         double exitP = (st.tradeB1.tradeDir == 1) ? MathMin(b.open, st.tradeB1.slPrice) : MathMax(b.open, st.tradeB1.slPrice);
         st.tradeB1.active = false;
         st.tradeB1.exitReason = 1;
         st.tradeB1.exitR = -1.0;

         PPA_TradeExit ex;
         ex.type      = 2; // POL1-B
         ex.dir       = st.tradeB1.tradeDir;
         ex.exitPrice = exitP;
         ex.slPrice   = st.tradeB1.slPrice;
         ex.exitR     = -1.0;
         ex.reason    = 1;
         ex.entryTime = st.tradeB1.entryTime;
         ex.time      = b.time;
         ev.exits[ev.numExits++] = ex;
      }
      else if(p.pol1bExit == POL1B_EXIT_MA3MA4_CROSS)
      {
         double g = (b.ma3 - b.ma4) * (double)st.tradeB1.tradeDir;
         if(g > 0.0) st.tradeB1Crossed = true;
         if(st.tradeB1Crossed && g < 0.0)
         {
            double rRes = (b.close - st.tradeB1.entryPrice) * (double)st.tradeB1.tradeDir / st.tradeB1.initialRisk;
            st.tradeB1.active = false;
            st.tradeB1.exitReason = 5;
            st.tradeB1.exitR = rRes;

            PPA_TradeExit ex;
            ex.type      = 2; // POL1-B
            ex.dir       = st.tradeB1.tradeDir;
            ex.exitPrice = b.close;
            ex.slPrice   = st.tradeB1.slPrice;
            ex.exitR     = rRes;
            ex.reason    = 5;
            ex.entryTime = st.tradeB1.entryTime;
            ex.time      = b.time;
            ev.exits[ev.numExits++] = ex;
         }
      }
   }

   if(st.tradeD2.active && b.time > st.tradeD2.entryTime)
   {
      bool slHit = (st.tradeD2.tradeDir == 1) ? (b.low <= st.tradeD2.slPrice) : (b.high >= st.tradeD2.slPrice);
      if(slHit)
      {
         double exitP = (st.tradeD2.tradeDir == 1) ? MathMin(b.open, st.tradeD2.slPrice) : MathMax(b.open, st.tradeD2.slPrice);
         st.tradeD2.active = false;
         st.tradeD2.exitReason = 1;
         st.tradeD2.exitR = -1.0;

         PPA_TradeExit ex;
         ex.type      = 3; // POL2
         ex.dir       = st.tradeD2.tradeDir;
         ex.exitPrice = exitP;
         ex.slPrice   = st.tradeD2.slPrice;
         ex.exitR     = -1.0;
         ex.reason    = 1;
         ex.entryTime = st.tradeD2.entryTime;
         ex.time      = b.time;
         ev.exits[ev.numExits++] = ex;
      }
   }

   bool au_dessus = (st.polState == 1) ? (b.maFast > polTop && b.maSig > polTop)
                                       : (b.maFast < polBot && b.maSig < polBot);

   // --- Process E1 Pullback & Entry ---
   if(!au_dessus)
   {
      st.setupE1.freezeLevel = 0.0;
      st.setupE1.extPrice    = (st.polState == 1) ? b.high : b.low;
      ev.cancelWaitE1        = true;
   }
   else
   {
      if(st.polState == 1)
      {
         if(b.maFast > b.maSig && st.setupE1.freezeLevel == 0.0) st.setupE1.extPrice = MathMax(st.setupE1.extPrice, b.high);
         else if(b.maFast <= b.maSig && st.setupE1.freezeLevel == 0.0) { st.setupE1.freezeLevel = st.setupE1.extPrice; st.setupE1.freezeTime = b.time; }
      }
      else
      {
         if(b.maFast < b.maSig && st.setupE1.freezeLevel == 0.0) st.setupE1.extPrice = (st.setupE1.extPrice == 0.0) ? b.low : MathMin(st.setupE1.extPrice, b.low);
         else if(b.maFast >= b.maSig && st.setupE1.freezeLevel == 0.0) { st.setupE1.freezeLevel = st.setupE1.extPrice; st.setupE1.freezeTime = b.time; }
      }

      if(p.showPOL && st.setupE1.freezeLevel > 0.0 && st.setupE1.nbEntrees < 1 && polFilterOK && st.prevExt > 0.0)
      {
         int pol1Type = 0;
         if(b.filterActive && hasFiltVal)
         {
            if(st.polState == 1)
            {
               if(b.ma3 > b.ma4 && b.ma4 > b.maFilt)       pol1Type = 1;
               else if(b.ma4 > b.ma3 && b.ma3 > b.maFilt)  pol1Type = 2;
            }
            else if(st.polState == -1)
            {
               if(b.ma3 < b.ma4 && b.ma4 < b.maFilt)       pol1Type = 1;
               else if(b.ma4 < b.ma3 && b.ma3 < b.maFilt)  pol1Type = 2;
            }
         }
         else
         {
            if(st.polState == 1)
               pol1Type = (b.ma3 > b.ma4) ? 1 : 2;
            else if(st.polState == -1)
               pol1Type = (b.ma3 < b.ma4) ? 1 : 2;
         }

         bool slotFree    = (pol1Type == 1 && !st.tradeE1.active) || (pol1Type == 2 && !st.tradeB1.active);
         bool typeEnabled = (pol1Type == 1 && p.enablePOL1A) || (pol1Type == 2 && p.enablePOL1B);
         bool dirAllowed  = (p.directionPOL == DIR_BOTH) || (p.directionPOL == DIR_BUY_ONLY && st.polState == 1) || (p.directionPOL == DIR_SELL_ONLY && st.polState == -1);

         if(pol1Type > 0 && slotFree && typeEnabled && dirAllowed)
         {
            double stopSL = st.prevExt;
            bool trigger = (st.polState == 1) ? (b.high > st.setupE1.freezeLevel) : (b.low < st.setupE1.freezeLevel);

            if(trigger)
            {
               double entryP = (st.polState == 1) ? MathMax(b.open, st.setupE1.freezeLevel) : MathMin(b.open, st.setupE1.freezeLevel);
               double slDist = MathAbs(entryP - stopSL);

               if(slDist > 0 && (slDist / entryP) >= (p.minSLPercent / 100.0) && ((st.polState == 1 && stopSL < entryP) || (st.polState == -1 && stopSL > entryP)))
               {
                  if(pol1Type == 1)
                  {
                     st.tradeE1.active      = true;
                     st.tradeE1.tradeDir    = st.polState;
                     st.tradeE1.subType     = 1;
                     st.tradeE1.entryTime   = b.time;
                     st.tradeE1.entryPrice  = entryP;
                     st.tradeE1.slPrice     = stopSL;
                     st.tradeE1.initialRisk = slDist;
                  }
                  else
                  {
                     st.tradeB1.active      = true;
                     st.tradeB1.tradeDir    = st.polState;
                     st.tradeB1.subType     = 2;
                     st.tradeB1.entryTime   = b.time;
                     st.tradeB1.entryPrice  = entryP;
                     st.tradeB1.slPrice     = stopSL;
                     st.tradeB1.initialRisk = slDist;
                     st.tradeB1Crossed      = false;
                  }
                  st.setupE1.nbEntrees++;

                  PPA_TradeEntry en;
                  en.type        = pol1Type;
                  en.dir         = st.polState;
                  en.entryPrice  = entryP;
                  en.slPrice     = stopSL;
                  en.initialRisk = slDist;
                  en.time        = b.time;
                  ev.entries[ev.numEntries++] = en;
               }
               else
               {
                  PPA_TradeIgnored ign;
                  ign.type    = pol1Type;
                  ign.dir     = st.polState;
                  ign.blocked = false;
                  ign.time    = b.time;
                  ev.ignored[ev.numIgnored++] = ign;
               }
               st.setupE1.freezeLevel = 0.0;
               st.setupE1.extPrice    = (st.polState == 1) ? b.high : b.low;
            }
            else
            {
               PPA_ArmedSignal arm;
               arm.type       = pol1Type;
               arm.dir        = st.polState;
               arm.level      = st.setupE1.freezeLevel;
               arm.freezeTime = st.setupE1.freezeTime;
               arm.slPrice    = stopSL;
               ev.armed[ev.numArmed++] = arm;
            }
         }
      }
   }

   // --- Process D2 Pullback & Entry ---
   if(!au_dessus)
   {
      st.setupD2.freezeLevel = 0.0;
      st.setupD2.extPrice    = (st.polState == 1) ? b.high : b.low;
      ev.cancelWaitD2        = true;
   }
   else
   {
      if(st.polState == 1)
      {
         if(b.maFast > b.maSig && st.setupD2.freezeLevel == 0.0) st.setupD2.extPrice = MathMax(st.setupD2.extPrice, b.high);
         else if(b.maFast <= b.maSig && st.setupD2.freezeLevel == 0.0) { st.setupD2.freezeLevel = st.setupD2.extPrice; st.setupD2.freezeTime = b.time; }
      }
      else
      {
         if(b.maFast < b.maSig && st.setupD2.freezeLevel == 0.0) st.setupD2.extPrice = (st.setupD2.extPrice == 0.0) ? b.low : MathMin(st.setupD2.extPrice, b.low);
         else if(b.maFast >= b.maSig && st.setupD2.freezeLevel == 0.0) { st.setupD2.freezeLevel = st.setupD2.extPrice; st.setupD2.freezeTime = b.time; }
      }

      if(p.showPOL && p.enablePOL2 && st.setupD2.freezeLevel > 0.0 && !st.tradeD2.active && st.setupD2.nbEntrees < 1 && polFilterOK && st.d2_profond && st.d2_realigne)
      {
         bool dirAllowed = (p.directionPOL == DIR_BOTH) || (p.directionPOL == DIR_BUY_ONLY && st.polState == 1) || (p.directionPOL == DIR_SELL_ONLY && st.polState == -1);
         if(dirAllowed)
         {
            double stopSL = (b.ma3 + b.ma4) / 2.0;
            bool trigger = (st.polState == 1) ? (b.high > st.setupD2.freezeLevel) : (b.low < st.setupD2.freezeLevel);

            if(trigger)
            {
               double entryP = (st.polState == 1) ? MathMax(b.open, st.setupD2.freezeLevel) : MathMin(b.open, st.setupD2.freezeLevel);
               double slDist = MathAbs(entryP - stopSL);

               if(slDist > 0 && (slDist / entryP) >= (p.minSLPercent / 100.0) && ((st.polState == 1 && stopSL < entryP) || (st.polState == -1 && stopSL > entryP)))
               {
                  st.tradeD2.active      = true;
                  st.tradeD2.tradeDir    = st.polState;
                  st.tradeD2.subType     = 3; // POL2
                  st.tradeD2.entryTime   = b.time;
                  st.tradeD2.entryPrice  = entryP;
                  st.tradeD2.slPrice     = stopSL;
                  st.tradeD2.initialRisk = slDist;
                  st.setupD2.nbEntrees++;

                  st.d2_profond  = false;
                  st.d2_realigne = false;

                  PPA_TradeEntry en;
                  en.type        = 3;
                  en.dir         = st.polState;
                  en.entryPrice  = entryP;
                  en.slPrice     = stopSL;
                  en.initialRisk = slDist;
                  en.time        = b.time;
                  ev.entries[ev.numEntries++] = en;
               }
               else
               {
                  PPA_TradeIgnored ign;
                  ign.type    = 3;
                  ign.dir     = st.polState;
                  ign.blocked = false;
                  ign.time    = b.time;
                  ev.ignored[ev.numIgnored++] = ign;
               }
               st.setupD2.freezeLevel = 0.0;
               st.setupD2.extPrice    = (st.polState == 1) ? b.high : b.low;
            }
            else
            {
               PPA_ArmedSignal arm;
               arm.type       = 3;
               arm.dir        = st.polState;
               arm.level      = st.setupD2.freezeLevel;
               arm.freezeTime = st.setupD2.freezeTime;
               arm.slPrice    = stopSL;
               ev.armed[ev.numArmed++] = arm;
            }
         }
      }
   }

   // ==============================================================
   // 2. SYSTÈME ALIGNEMENT (4 MOYENNES : 80 / 320 / 1280 / 5120)
   // ==============================================================
   int prevAliHold = st.aliRibbonState;
   int aliHoldSt   = prevAliHold;

   if(aliHoldSt == 1 && ((b.ma1 < b.ma3 && b.ma2 < b.ma3) || b.ma3 < b.ma4)) aliHoldSt = 0;
   else if(aliHoldSt == -1 && ((b.ma1 > b.ma3 && b.ma2 > b.ma3) || b.ma3 > b.ma4)) aliHoldSt = 0;

   bool aliStrictBull = (b.ma1 > b.ma2 && b.ma2 > b.ma3 && b.ma3 > b.ma4);
   bool aliStrictBear = (b.ma1 < b.ma2 && b.ma2 < b.ma3 && b.ma3 < b.ma4);

   if(aliHoldSt == 0)
   {
      if(aliStrictBull) aliHoldSt = 1;
      else if(aliStrictBear) aliHoldSt = -1;
   }

   st.aliRibbonState = aliHoldSt;

   bool prevAliBull = (b.ma1_p > b.ma2_p && b.ma2_p > b.ma3_p && b.ma3_p > b.ma4_p);
   bool prevAliBear = (b.ma1_p < b.ma2_p && b.ma2_p < b.ma3_p && b.ma3_p < b.ma4_p);
   bool isNewAliBull = (aliStrictBull && !prevAliBull);
   bool isNewAliBear = (aliStrictBear && !prevAliBear);

   bool isAliStart = (aliHoldSt != prevAliHold && (aliHoldSt == 1 || aliHoldSt == -1));
   if(isAliStart)
   {
      ev.isAliStart = true;
      ev.isAliCross1280 = (aliHoldSt == 1) ? (b.ma3_p <= b.ma4_p) : (b.ma3_p >= b.ma4_p);
   }

   if(p.showAliSignals)
   {
      bool dirAllowed = (p.directionALI == DIR_BOTH) || (p.directionALI == DIR_BUY_ONLY && aliHoldSt == 1) || (p.directionALI == DIR_SELL_ONLY && aliHoldSt == -1);

      if(!st.tradeALI.active)
      {
         if(isNewAliBull && st.aliArmState == 0 && dirAllowed)
         {
            st.aliArmState    = 1;
            st.aliExtPrice    = b.high;
            st.aliFreezeLevel = 0.0;
         }
         else if(isNewAliBear && st.aliArmState == 0 && dirAllowed)
         {
            st.aliArmState    = -1;
            st.aliExtPrice    = b.low;
            st.aliFreezeLevel = 0.0;
         }

         if(st.aliArmState == 1 && !aliStrictBull)  { st.aliArmState = 0; st.aliFreezeLevel = 0.0; ev.cancelWaitALI = true; }
         if(st.aliArmState == -1 && !aliStrictBear) { st.aliArmState = 0; st.aliFreezeLevel = 0.0; ev.cancelWaitALI = true; }

         if(st.aliArmState == 1)
         {
            if(b.maFast > b.maSig && st.aliFreezeLevel == 0.0) st.aliExtPrice = MathMax(st.aliExtPrice, b.high);
            else if(b.maFast <= b.maSig && st.aliFreezeLevel == 0.0) { st.aliFreezeLevel = st.aliExtPrice; st.aliFreezeTime = b.time; }

            if(st.aliFreezeLevel > 0.0)
            {
               double plannedSL = (b.ma3 + b.ma4) / 2.0;
               if(b.high > st.aliFreezeLevel)
               {
                  bool passFilt = (!b.filterActive) ? true : (st.macroUnlocked && (st.macroTrend == 1) && passCloud);

                  if(!passFilt)
                  {
                     PPA_TradeIgnored ign;
                     ign.type    = 4;
                     ign.dir     = 1;
                     ign.blocked = true;
                     ign.time    = b.time;
                     ev.ignored[ev.numIgnored++] = ign;
                  }
                  else
                  {
                     double entryP = MathMax(b.open, st.aliFreezeLevel);
                     double slDist = entryP - plannedSL;
                     if(plannedSL < entryP && (slDist / entryP) >= (p.minSLPercent / 100.0))
                     {
                        st.tradeALI.active      = true;
                        st.tradeALI.tradeDir    = 1;
                        st.tradeALI.subType     = 4;
                        st.tradeALI.entryTime   = b.time;
                        st.tradeALI.entryPrice  = entryP;
                        st.tradeALI.slPrice     = plannedSL;
                        st.tradeALI.initialRisk = slDist;

                        PPA_TradeEntry en;
                        en.type        = 4;
                        en.dir         = 1;
                        en.entryPrice  = entryP;
                        en.slPrice     = plannedSL;
                        en.initialRisk = slDist;
                        en.time        = b.time;
                        ev.entries[ev.numEntries++] = en;
                     }
                     else
                     {
                        PPA_TradeIgnored ign;
                        ign.type    = 4;
                        ign.dir     = 1;
                        ign.blocked = false;
                        ign.time    = b.time;
                        ev.ignored[ev.numIgnored++] = ign;
                     }
                  }
                  st.aliArmState = 0; st.aliFreezeLevel = 0.0;
               }
               else
               {
                  PPA_ArmedSignal arm;
                  arm.type       = 4;
                  arm.dir        = 1;
                  arm.level      = st.aliFreezeLevel;
                  arm.freezeTime = st.aliFreezeTime;
                  arm.slPrice    = plannedSL;
                  ev.armed[ev.numArmed++] = arm;
               }
            }
         }
         else if(st.aliArmState == -1)
         {
            if(b.maFast < b.maSig && st.aliFreezeLevel == 0.0) st.aliExtPrice = (st.aliExtPrice == 0.0) ? b.low : MathMin(st.aliExtPrice, b.low);
            else if(b.maFast >= b.maSig && st.aliFreezeLevel == 0.0) { st.aliFreezeLevel = st.aliExtPrice; st.aliFreezeTime = b.time; }

            if(st.aliFreezeLevel > 0.0)
            {
               double plannedSL = (b.ma3 + b.ma4) / 2.0;
               if(b.low < st.aliFreezeLevel)
               {
                  bool passFilt = (!b.filterActive) ? true : (st.macroUnlocked && (st.macroTrend == -1) && passCloud);

                  if(!passFilt)
                  {
                     PPA_TradeIgnored ign;
                     ign.type    = 4;
                     ign.dir     = -1;
                     ign.blocked = true;
                     ign.time    = b.time;
                     ev.ignored[ev.numIgnored++] = ign;
                  }
                  else
                  {
                     double entryP = MathMin(b.open, st.aliFreezeLevel);
                     double slDist = plannedSL - entryP;
                     if(plannedSL > entryP && (slDist / entryP) >= (p.minSLPercent / 100.0))
                     {
                        st.tradeALI.active      = true;
                        st.tradeALI.tradeDir    = -1;
                        st.tradeALI.subType     = 4;
                        st.tradeALI.entryTime   = b.time;
                        st.tradeALI.entryPrice  = entryP;
                        st.tradeALI.slPrice     = plannedSL;
                        st.tradeALI.initialRisk = slDist;

                        PPA_TradeEntry en;
                        en.type        = 4;
                        en.dir         = -1;
                        en.entryPrice  = entryP;
                        en.slPrice     = plannedSL;
                        en.initialRisk = slDist;
                        en.time        = b.time;
                        ev.entries[ev.numEntries++] = en;
                     }
                     else
                     {
                        PPA_TradeIgnored ign;
                        ign.type    = 4;
                        ign.dir     = -1;
                        ign.blocked = false;
                        ign.time    = b.time;
                        ev.ignored[ev.numIgnored++] = ign;
                     }
                  }
                  st.aliArmState = 0; st.aliFreezeLevel = 0.0;
               }
               else
               {
                  PPA_ArmedSignal arm;
                  arm.type       = 4;
                  arm.dir        = -1;
                  arm.level      = st.aliFreezeLevel;
                  arm.freezeTime = st.aliFreezeTime;
                  arm.slPrice    = plannedSL;
                  ev.armed[ev.numArmed++] = arm;
               }
            }
         }
      }
      else // Trade ALI active
      {
         bool slHit = (b.time > st.tradeALI.entryTime) ? ((st.tradeALI.tradeDir == 1) ? (b.low <= st.tradeALI.slPrice) : (b.high >= st.tradeALI.slPrice)) : false;
         bool ribbonExit = (st.tradeALI.tradeDir == 1) ? (aliHoldSt <= 0) : (aliHoldSt >= 0);

         if(slHit)
         {
            double exitP = (st.tradeALI.tradeDir == 1) ? MathMin(b.open, st.tradeALI.slPrice) : MathMax(b.open, st.tradeALI.slPrice);
            st.tradeALI.active = false;
            st.tradeALI.exitReason = 1;
            st.tradeALI.exitR = -1.0;

            PPA_TradeExit ex;
            ex.type      = 4;
            ex.dir       = st.tradeALI.tradeDir;
            ex.exitPrice = exitP;
            ex.slPrice   = st.tradeALI.slPrice;
            ex.exitR     = -1.0;
            ex.reason    = 1;
            ex.entryTime = st.tradeALI.entryTime;
            ex.time      = b.time;
            ev.exits[ev.numExits++] = ex;
         }
         else if(ribbonExit)
         {
            double exitP = b.close;
            double rRes  = (exitP - st.tradeALI.entryPrice) * (double)st.tradeALI.tradeDir / st.tradeALI.initialRisk;
            bool deepCross = (b.ma3 < b.ma4 && st.tradeALI.tradeDir == 1) || (b.ma3 > b.ma4 && st.tradeALI.tradeDir == -1);

            st.tradeALI.active = false;
            st.tradeALI.exitReason = deepCross ? 4 : 3;
            st.tradeALI.exitR = rRes;

            PPA_TradeExit ex;
            ex.type      = 4;
            ex.dir       = st.tradeALI.tradeDir;
            ex.exitPrice = exitP;
            ex.slPrice   = st.tradeALI.slPrice;
            ex.exitR     = rRes;
            ex.reason    = deepCross ? 4 : 3;
            ex.entryTime = st.tradeALI.entryTime;
            ex.time      = b.time;
            ev.exits[ev.numExits++] = ex;
         }
      }
   }
}
//+------------------------------------------------------------------+
