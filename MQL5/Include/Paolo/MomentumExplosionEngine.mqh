//+------------------------------------------------------------------+
//|                                     MomentumExplosionEngine.mqh  |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"

#define ME_ENGINE_VERSION "1.10"
#define ME_MAX_POSITIONS  10

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
enum ENUM_ME_ENTRY
{
   ME_ENTRY_5MA = 0, // 5 MM : 20>80>320>1280>5120, pullback 5/20 (défaut)
   ME_ENTRY_4MA = 1  // 4 MM : 80>320>1280>5120, pullback 20/80
};

enum ENUM_ME_MODE
{
   ME_MODE_1280    = 0, // Mode 1280 (1 position, Stop MM1280, Trail 80/320, Sec 320/1280)
   ME_MODE_5120    = 1, // Mode 5120 (1 position, Stop MM5120, Trail 320/1280, Sec 1280/5120)
   ME_MODE_PYRAMID = 2  // Mode Pyramidage (Stop MM1280, Trail 320/1280, Sec 1280/5120, même sens, nouveau cycle)
};

enum ENUM_ME_SIGNAL_TYPE
{
   ME_SIG_NONE    = 0,
   ME_SIG_TREND   = 1, // Dans le sens de la tendance de fond
   ME_SIG_COUNTER = 2  // En contre-tendance ou fond neutre
};

enum ENUM_ME_IGNORE_REASON
{
   ME_IGN_NONE        = 0,
   ME_IGN_SLOT_BUSY   = 1, // Slot occupé (position déjà ouverte en mode stop 1280/MID)
   ME_IGN_CYCLE_USED  = 2, // Cycle d'alignement déjà tradé (mode stop 5120)
   ME_IGN_MAX_TRADES  = 3, // Nombre max de positions simultanées atteint
   ME_IGN_COUNTER_OFF = 4, // Signaux contre-tendance désactivés
   ME_IGN_SLOPE_FAIL  = 5, // Pente de la MM 5120 non conforme
   ME_IGN_INVALID_SL  = 6, // Stop du mauvais côté ou distance négative
   ME_IGN_DIRECTION   = 7  // Direction non autorisée (filtre directionnel)
};

//+------------------------------------------------------------------+
//| Parameters Structure                                             |
//+------------------------------------------------------------------+
struct ME_Params
{
   bool              use20480;
   bool              useSlope5120;
   int               slopeBars;
   bool              allowCounter;
   ENUM_ME_ENTRY     entryMode;
   ENUM_ME_MODE      mode;
   double            minSLPercent;
   bool              useTrailing;
   bool              useSecurity;
   bool              autoPairs;
   int               trailFast;
   int               trailSlow;
   int               secFast;
   int               secSlow;
   int               maxPyramid;
   double            pyramidRiskFactor; // Facteur de risque pour les ajouts en pyramidage (0.1 à 1.0)
   int               allowedDir;        // 0 = les 2, 1 = achat seul, -1 = vente seule
};

//+------------------------------------------------------------------+
//| Bar Data Structure                                               |
//+------------------------------------------------------------------+
struct ME_Bar
{
   datetime time;
   double   open;
   double   high;
   double   low;
   double   close;

   // Fast & MAs
   double   maFast;      // e.g. 5
   double   ma20;        // 20
   double   ma80;        // 80
   double   ma320;       // 320
   double   ma1280;      // 1280
   double   ma5120;      // 5120
   double   ma20480;     // 20480 (0 if unavailable or unused)
   double   ma81920;     // 81920

   // Previous bar values for initial stop anchor
   double   ma1280_prev;
   double   ma5120_prev;

   // Slope check reference (ma5120 at [i - slopeBars])
   double   ma5120_slopeRef;
   bool     hasSlopeRef;

   // Additional custom trailing & security MA values if autoPairs is false
   double   maTrailFast;
   double   maTrailSlow;
   double   maSecFast;
   double   maSecSlow;
};

//+------------------------------------------------------------------+
//| Managed Virtual Position                                         |
//+------------------------------------------------------------------+
struct ME_Position
{
   ulong    id;
   int      dir;           // +1 Buy, -1 Sell
   int      sigType;       // ME_SIG_TREND or ME_SIG_COUNTER
   long     cycleId;
   datetime entryTime;
   double   entryPrice;
   double   slPrice;
   double   initialRisk;
   bool     isAdd;

   // Trailing tracking
   double   tLevel;
   bool     tLevelSet;
   double   tTrough;
   double   tExt;
   int      slMoves;
   datetime slTime;

   bool     active;
};

//+------------------------------------------------------------------+
//| State Structure                                                  |
//+------------------------------------------------------------------+
struct ME_State
{
   // Background & Structure
   int      bgTrend;       // +1 Bull, -1 Bear, 0 Neutral
   int      structAlign;   // +1 Bull (320>1280>5120), -1 Bear, 0 None
   long     cycleId;       // Alignment cycle increment counter
   long     cycleTradedId; // Last cycle in which a trade was triggered (for ME_STOP_5120)

   // Signal 5-MA alignment & breakout level
   int      sigAlign;      // +1 Bull (20>80>320>1280>5120), -1 Bear, 0 None
   double   ext;           // Extreme while maFast > ma20 (buy) or maFast < ma20 (sell)
   bool     extSet;
   double   level;         // Frozen breakout level
   bool     levelSet;
   datetime levelTime;

   // Positions list
   ME_Position positions[ME_MAX_POSITIONS];
   int         posCount;
   ulong       nextPosId;
};

//+------------------------------------------------------------------+
//| Events Structure                                                 |
//+------------------------------------------------------------------+
struct ME_Events
{
   // Breakout level armed
   bool     armed;
   int      armedDir;
   int      armedType;     // ME_SIG_TREND or ME_SIG_COUNTER
   double   armedLevel;
   double   armedSL;
   datetime armedTime;
   long     armedCycleId;
   bool     cancelArmed;

   // Signal triggered
   bool     entry;
   ulong    posId;
   int      entryDir;
   int      entryType;
   double   entryPrice;
   double   entrySL;
   long     entryCycleId;
   bool     isAdd;

   // Ignored signal
   bool     ignored;
   int      ignoredDir;
   int      ignoredType;
   double   ignoredPrice;
   int      ignoredReason; // ENUM_ME_IGNORE_REASON

   // SL updates (single or multiple)
   int      slMovedCount;
   ulong    slMovedPosId[ME_MAX_POSITIONS];
   double   slMovedNewSL[ME_MAX_POSITIONS];
   int      slMovedMoves[ME_MAX_POSITIONS];

   // Exits (single or multiple)
   int      exitCount;
   ulong    exitPosId[ME_MAX_POSITIONS];
   int      exitReason[ME_MAX_POSITIONS]; // 1 Stop, 2 Security
   double   exitPrice[ME_MAX_POSITIONS];
   double   exitR[ME_MAX_POSITIONS];
   datetime exitEntryTime[ME_MAX_POSITIONS];
   int      exitDir[ME_MAX_POSITIONS];
   int      exitType[ME_MAX_POSITIONS];
};

//+------------------------------------------------------------------+
//| Helper: Get Effective Trailing and Security Values               |
//+------------------------------------------------------------------+
void ME_GetPairValues(const ME_Params &p, const ME_Bar &b,
                      double &tFast, double &tSlow,
                      double &sFast, double &sSlow)
{
   if(p.autoPairs)
   {
      if(p.mode == ME_MODE_1280)
      {
         tFast = b.ma80;   tSlow = b.ma320;
         sFast = b.ma320;  sSlow = b.ma1280;
      }
      else // ME_MODE_5120 or ME_MODE_PYRAMID
      {
         tFast = b.ma320;  tSlow = b.ma1280;
         sFast = b.ma1280; sSlow = b.ma5120;
      }
   }
   else
   {
      tFast = b.maTrailFast; tSlow = b.maTrailSlow;
      sFast = b.maSecFast;   sSlow = b.maSecSlow;
   }
}

//+------------------------------------------------------------------+
//| Helper: Calculate Initial Stop Loss                              |
//+------------------------------------------------------------------+
double ME_CalcInitialSL(const ME_Params &p, const ME_Bar &b)
{
   if(p.mode == ME_MODE_5120)
      return b.ma5120_prev;
   else // ME_MODE_1280 or ME_MODE_PYRAMID
      return b.ma1280_prev;
}

//+------------------------------------------------------------------+
//| Helper: Calculate Initial Stop Loss from current bar (projected) |
//+------------------------------------------------------------------+
double ME_CalcProjectedSL(const ME_Params &p, const ME_Bar &b)
{
   if(p.mode == ME_MODE_5120)
      return b.ma5120;
   else
      return b.ma1280;
}

//+------------------------------------------------------------------+
//| Step Computation Function                                        |
//+------------------------------------------------------------------+
void ME_Step(const ME_Params &p, const ME_Bar &b, ME_State &st, ME_Events &ev)
{
   ZeroMemory(ev);

   // 1. Background Trend
   int bg = 0;
   bool bgValid = (b.ma5120 > 0.0 && b.ma81920 > 0.0 && b.ma5120 != EMPTY_VALUE && b.ma81920 != EMPTY_VALUE);
   if(p.use20480)
      bgValid = bgValid && (b.ma20480 > 0.0 && b.ma20480 != EMPTY_VALUE);

   if(bgValid)
   {
      if(p.use20480)
      {
         if(b.ma5120 > b.ma20480 && b.ma20480 > b.ma81920)
            bg = 1;
         else if(b.ma5120 < b.ma20480 && b.ma20480 < b.ma81920)
            bg = -1;
         else
            bg = 0;
      }
      else
      {
         if(b.ma5120 > b.ma81920)
            bg = 1;
         else if(b.ma5120 < b.ma81920)
            bg = -1;
         else
            bg = 0;
      }
   }
   st.bgTrend = bg;

   // 2. Structure Alignment & Cycle ID Tracking (320 / 1280 / 5120)
   int structD = 0;
   bool structValid = (b.ma320 > 0.0 && b.ma1280 > 0.0 && b.ma5120 > 0.0 &&
                       b.ma320 != EMPTY_VALUE && b.ma1280 != EMPTY_VALUE && b.ma5120 != EMPTY_VALUE);
   if(structValid)
   {
      if(b.ma320 > b.ma1280 && b.ma1280 > b.ma5120)
         structD = 1;
      else if(b.ma320 < b.ma1280 && b.ma1280 < b.ma5120)
         structD = -1;
   }

   if(structD != 0 && structD != st.structAlign)
   {
      st.cycleId++;
   }
   st.structAlign = structD;

   // 3. Process Active Positions: Stop Loss Hit, Security Cross, and Trailing
   double tFast = 0.0, tSlow = 0.0, sFast = 0.0, sSlow = 0.0;
   ME_GetPairValues(p, b, tFast, tSlow, sFast, sSlow);

   int remainingPos = 0;
   for(int i = 0; i < st.posCount; i++)
   {
      if(!st.positions[i].active)
         continue;

      int exitReason = 0;
      double exitPrice = 0.0;

      // Stop hit check
      bool slHit = (st.positions[i].dir == 1) ? (b.low <= st.positions[i].slPrice)
                                              : (b.high >= st.positions[i].slPrice);
      if(slHit)
      {
         exitPrice  = (st.positions[i].dir == 1) ? MathMin(b.open, st.positions[i].slPrice)
                                                 : MathMax(b.open, st.positions[i].slPrice);
         exitReason = 1; // Stop hit
      }
      // Security exit check
      else if(p.useSecurity && sFast > 0.0 && sSlow > 0.0)
      {
         bool secCross = (st.positions[i].dir == 1) ? (sFast < sSlow) : (sFast > sSlow);
         if(secCross)
         {
            exitPrice  = b.close;
            exitReason = 2; // Security cross
         }
      }

      if(exitReason != 0)
      {
         int eIdx = ev.exitCount;
         ev.exitPosId[eIdx]     = st.positions[i].id;
         ev.exitReason[eIdx]    = exitReason;
         ev.exitPrice[eIdx]     = exitPrice;
         ev.exitEntryTime[eIdx] = st.positions[i].entryTime;
         ev.exitDir[eIdx]       = st.positions[i].dir;
         ev.exitType[eIdx]      = st.positions[i].sigType;

         double r = 0.0;
         if(st.positions[i].initialRisk > 0.0)
            r = ((exitPrice - st.positions[i].entryPrice) * (double)st.positions[i].dir) / st.positions[i].initialRisk;
         ev.exitR[eIdx] = r;
         ev.exitCount++;

         st.positions[i].active = false;
         continue;
      }

      // Trailing SL logic
      if(p.useTrailing && tFast > 0.0 && tSlow > 0.0)
      {
         double maDiff = (tFast - tSlow) * (double)st.positions[i].dir;
         if(maDiff < 0.0) // Pullback in progress
         {
            if(!st.positions[i].tLevelSet)
            {
               st.positions[i].tLevel    = st.positions[i].tExt;
               st.positions[i].tLevelSet = true;
               st.positions[i].tTrough   = (st.positions[i].dir == 1) ? b.low : b.high;
            }
            else
            {
               st.positions[i].tTrough   = (st.positions[i].dir == 1) ? MathMin(st.positions[i].tTrough, b.low)
                                                                      : MathMax(st.positions[i].tTrough, b.high);
            }
         }
         else // Fast returned to right side
         {
            if(!st.positions[i].tLevelSet)
            {
               st.positions[i].tExt = (st.positions[i].dir == 1) ? MathMax(st.positions[i].tExt, b.high)
                                                                 : MathMin(st.positions[i].tExt, b.low);
            }
            else
            {
               bool broken = (st.positions[i].dir == 1) ? (b.high > st.positions[i].tLevel)
                                                        : (b.low < st.positions[i].tLevel);
               if(broken)
               {
                  bool slBetter = (st.positions[i].dir == 1) ? (st.positions[i].tTrough > st.positions[i].slPrice)
                                                             : (st.positions[i].tTrough < st.positions[i].slPrice);
                  if(slBetter)
                  {
                     st.positions[i].slPrice = st.positions[i].tTrough;
                     st.positions[i].slTime  = b.time;
                     st.positions[i].slMoves++;

                     int mIdx = ev.slMovedCount;
                     ev.slMovedPosId[mIdx] = st.positions[i].id;
                     ev.slMovedNewSL[mIdx] = st.positions[i].slPrice;
                     ev.slMovedMoves[mIdx] = st.positions[i].slMoves;
                     ev.slMovedCount++;
                  }
                  st.positions[i].tLevelSet = false;
                  st.positions[i].tExt      = (st.positions[i].dir == 1) ? b.high : b.low;
               }
            }
         }
      }

      // Compact active positions array
      if(remainingPos != i)
         st.positions[remainingPos] = st.positions[i];
      remainingPos++;
   }
   st.posCount = remainingPos;

   // 4. Signal Alignment Check (5 MAs or 4 MAs)
   int sigD = 0;
   bool sigMAsValid = (b.ma80 > 0.0 && b.ma320 > 0.0 && b.ma1280 > 0.0 && b.ma5120 > 0.0 &&
                       b.ma80 != EMPTY_VALUE && b.ma320 != EMPTY_VALUE &&
                       b.ma1280 != EMPTY_VALUE && b.ma5120 != EMPTY_VALUE);

   if(p.entryMode == ME_ENTRY_5MA)
      sigMAsValid = sigMAsValid && (b.ma20 > 0.0 && b.ma20 != EMPTY_VALUE);

   if(sigMAsValid)
   {
      if(p.entryMode == ME_ENTRY_5MA)
      {
         if(b.ma20 > b.ma80 && b.ma80 > b.ma320 && b.ma320 > b.ma1280 && b.ma1280 > b.ma5120)
            sigD = 1;
         else if(b.ma20 < b.ma80 && b.ma80 < b.ma320 && b.ma320 < b.ma1280 && b.ma1280 < b.ma5120)
            sigD = -1;
      }
      else // ME_ENTRY_4MA
      {
         if(b.ma80 > b.ma320 && b.ma320 > b.ma1280 && b.ma1280 > b.ma5120)
            sigD = 1;
         else if(b.ma80 < b.ma320 && b.ma320 < b.ma1280 && b.ma1280 < b.ma5120)
            sigD = -1;
      }
   }

   // Reset pullbacks/levels if signal alignment changed or vanished
   if(sigD != st.sigAlign)
   {
      st.sigAlign    = sigD;
      st.extSet      = false;
      st.levelSet    = false;
      ev.cancelArmed = true;
   }

   if(sigD == 0)
      return;

   // Determine Signal Type (TREND vs COUNTER)
   int sigType = (sigD == st.bgTrend && st.bgTrend != 0) ? ME_SIG_TREND : ME_SIG_COUNTER;

   // 5. Track Pullback and Breakout Level
   double fastDiff = (p.entryMode == ME_ENTRY_5MA)
                     ? ((b.maFast - b.ma20) * (double)sigD)
                     : ((b.ma20 - b.ma80) * (double)sigD);

   if(fastDiff > 0.0) // Fast MA on the right side
   {
      if(!st.levelSet)
      {
         if(st.extSet)
            st.ext = (sigD == 1) ? MathMax(st.ext, b.high) : MathMin(st.ext, b.low);
         else
         {
            st.ext    = (sigD == 1) ? b.high : b.low;
            st.extSet = true;
         }
      }
      else
      {
         // Pullback finished, breakout check
         bool triggered = (sigD == 1) ? (b.high > st.level) : (b.low < st.level);
         if(triggered)
         {
            double entryP = (sigD == 1) ? MathMax(b.open, st.level) : MathMin(b.open, st.level);
            double sl     = ME_CalcInitialSL(p, b);

            double dist   = (entryP - sl) * (double)sigD;
            int ignoreReason = ME_IGN_NONE;

            // 1. Direction validity check
            if(p.allowedDir != 0 && sigD != p.allowedDir)
               ignoreReason = ME_IGN_DIRECTION;

            // 2. Stop side validity check (before min distance)
            if(ignoreReason == ME_IGN_NONE && dist <= 0.0)
               ignoreReason = ME_IGN_INVALID_SL;

            // 3. Minimum SL distance enforcement only if valid side
            if(ignoreReason == ME_IGN_NONE)
            {
               double minDist = entryP * (p.minSLPercent / 100.0);
               if(dist < minDist)
               {
                  sl   = entryP - (double)sigD * minDist;
                  dist = minDist;
               }
            }

            // 4. Counter-trend enabled check
            if(ignoreReason == ME_IGN_NONE && sigType == ME_SIG_COUNTER && !p.allowCounter)
               ignoreReason = ME_IGN_COUNTER_OFF;

            // Slope 5120 check
            if(ignoreReason == ME_IGN_NONE && p.useSlope5120)
            {
               if(!b.hasSlopeRef)
                  ignoreReason = ME_IGN_SLOPE_FAIL;
               else
               {
                  bool slopeOk = (sigD == 1) ? (b.ma5120 > b.ma5120_slopeRef) : (b.ma5120 < b.ma5120_slopeRef);
                  if(!slopeOk)
                     ignoreReason = ME_IGN_SLOPE_FAIL;
               }
            }

            // Multi-position & pyramiding rules
            if(ignoreReason == ME_IGN_NONE)
            {
               if(p.mode == ME_MODE_1280 || p.mode == ME_MODE_5120)
               {
                  if(st.posCount >= 1)
                     ignoreReason = ME_IGN_SLOT_BUSY;
               }
               else // ME_MODE_PYRAMID
               {
                  if(st.posCount >= 1)
                  {
                     // Must be same direction as current open position(s)
                     if(st.positions[0].dir != sigD)
                        ignoreReason = ME_IGN_SLOT_BUSY;
                     // Must have reformed cycle since last entry
                     else if(st.cycleTradedId == st.cycleId)
                        ignoreReason = ME_IGN_CYCLE_USED;
                     // Must not exceed max pyramid limit
                     else if(st.posCount >= p.maxPyramid || st.posCount >= ME_MAX_POSITIONS)
                        ignoreReason = ME_IGN_MAX_TRADES;
                  }
               }
            }

            if(ignoreReason == ME_IGN_NONE && st.posCount < ME_MAX_POSITIONS)
            {
               // Create and register new position
               st.nextPosId++;
               int newIdx = st.posCount;
               bool isAddPos = (p.mode == ME_MODE_PYRAMID && st.posCount > 0);

               st.positions[newIdx].id          = st.nextPosId;
               st.positions[newIdx].dir         = sigD;
               st.positions[newIdx].sigType     = sigType;
               st.positions[newIdx].cycleId     = st.cycleId;
               st.positions[newIdx].isAdd       = isAddPos;
               st.positions[newIdx].entryTime   = b.time;
               st.positions[newIdx].entryPrice  = entryP;
               st.positions[newIdx].slPrice     = sl;
               st.positions[newIdx].initialRisk = dist;
               st.positions[newIdx].tLevelSet   = false;
               st.positions[newIdx].tExt        = (sigD == 1) ? b.high : b.low;
               st.positions[newIdx].slMoves     = 0;
               st.positions[newIdx].slTime      = b.time;
               st.positions[newIdx].active      = true;
               st.posCount++;

               st.cycleTradedId = st.cycleId;

               ev.entry        = true;
               ev.posId        = st.nextPosId;
               ev.entryDir     = sigD;
               ev.entryType    = sigType;
               ev.entryPrice   = entryP;
               ev.entrySL      = sl;
               ev.entryCycleId = st.cycleId;
               ev.isAdd        = isAddPos;
            }
            else
            {
               ev.ignored       = true;
               ev.ignoredDir    = sigD;
               ev.ignoredType   = sigType;
               ev.ignoredPrice  = entryP;
               ev.ignoredReason = ignoreReason;
            }

            // Reset level and continue tracking from current bar
            st.levelSet = false;
            st.ext      = (sigD == 1) ? b.high : b.low;
            st.extSet   = true;
         }
         else
         {
            // Level is still armed and waiting for breakout
            ev.armed        = true;
            ev.armedDir     = sigD;
            ev.armedType    = sigType;
            ev.armedLevel   = st.level;
            ev.armedSL      = ME_CalcProjectedSL(p, b);
            ev.armedTime    = st.levelTime;
            ev.armedCycleId = st.cycleId;
         }
      }
   }
   else // Fast MA on wrong side = pullback in progress
   {
      if(!st.levelSet && st.extSet)
      {
         st.level       = st.ext;
         st.levelSet    = true;
         st.levelTime   = b.time;
         ev.cancelArmed = true; // No pending order during ongoing pullback
      }
   }
}
