//+------------------------------------------------------------------+
//|                                             RSICycleEngine.mqh   |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"

#define RSI_ENGINE_VERSION "1.00"

//+------------------------------------------------------------------+
//| Strategy Enums                                                   |
//+------------------------------------------------------------------+
enum ENUM_RSI_TRADE_DIR
{
   DIR_BOTH      = 0, // Les 2 sens / Both
   DIR_BUY_ONLY  = 1, // Achat uniquement / Buy only
   DIR_SELL_ONLY = 2  // Vente uniquement / Sell only
};

enum ENUM_RSI_EXIT_MODE
{
   EXIT_OPPOSITE = 0, // Signal inverse / Opposite signal
   EXIT_RSI_MID  = 1  // RSI repasse 50 / RSI crosses 50
};

//+------------------------------------------------------------------+
//| Parameters Structure                                             |
//+------------------------------------------------------------------+
struct RSI_CycleParams
{
   double               levelOB;       // e.g. 70.0
   double               levelOS;       // e.g. 30.0
   double               levelMid;      // e.g. 50.0
   ENUM_RSI_TRADE_DIR   direction;
   ENUM_RSI_EXIT_MODE   exitMode;
   double               minSLPercent;
   bool                 useTrendFilter;
   bool                 useBackground;
};

//+------------------------------------------------------------------+
//| Bar Data Structure                                               |
//+------------------------------------------------------------------+
struct RSI_CycleBar
{
   datetime time;
   double   open;
   double   high;
   double   low;
   double   close;
   double   rsi;
   double   trendMA; // 0 if filter disabled
   double   maBg1;   // e.g. MA 5120
   double   maBg2;   // e.g. MA 81920
};

//+------------------------------------------------------------------+
//| State Structure                                                  |
//+------------------------------------------------------------------+
struct RSI_CycleState
{
   int      cycleState;    // 0=Init, 1=In/From Oversold (waiting for Buy breakout), 2=In/From Overbought (waiting for Sell breakdown)
   int      polarity;      // +1 Bullish (after Buy breakout), -1 Bearish (after Sell breakdown), 0 None
   double   cycleExtreme;  // Lowest low while cycleState==1; Highest high while cycleState==2
   bool     extremeSet;

   bool     active;
   int      dir;           // +1 Buy, -1 Sell
   datetime entryTime;
   double   entryPrice;
   double   slPrice;
   double   initialRisk;

   int      exitReason;    // 0 None, 1 Stop, 2 Opposite Signal, 3 RSI 50
   double   exitPrice;
   double   exitR;
   datetime exitTime;
};

//+------------------------------------------------------------------+
//| Events Structure                                                 |
//+------------------------------------------------------------------+
struct RSI_CycleEvents
{
   bool     entry;
   int      entryDir;
   double   entryPrice;
   double   entrySL;
   datetime entrySignalTime;

   bool     exit;
   int      exitReason;
   double   exitPrice;
   double   exitR;
   datetime entryTime;
   datetime exitTime;
};

//+------------------------------------------------------------------+
//| Step Computation Function                                        |
//+------------------------------------------------------------------+
void RSI_CycleStep(const RSI_CycleParams &p, const RSI_CycleBar &b, RSI_CycleState &st, RSI_CycleEvents &ev)
{
   ZeroMemory(ev);

   // 1. Check open trade Stop Loss hit
   if(st.active)
   {
      st.exitReason = 0;
      bool slHit = (st.dir == 1) ? (b.low <= st.slPrice) : (b.high >= st.slPrice);
      if(slHit)
      {
         st.exitPrice  = (st.dir == 1) ? MathMin(b.open, st.slPrice) : MathMax(b.open, st.slPrice);
         st.exitReason = 1;
         st.exitTime   = b.time;
         st.exitR      = ((st.exitPrice - st.entryPrice) * (double)st.dir) / st.initialRisk;

         ev.exit       = true;
         ev.exitReason = 1;
         ev.exitPrice  = st.exitPrice;
         ev.exitR      = st.exitR;
         ev.entryTime  = st.entryTime;
         ev.exitTime   = b.time;

         st.active     = false;
      }
   }

   // 2. Identify full-cycle breakout signal
   int prevState = st.cycleState;
   bool rawBuy  = (prevState == 1 && b.rsi >= p.levelOB);
   bool rawSell = (prevState == 2 && b.rsi <= p.levelOS);

   // Save originating cycle extreme for stop placement
   double signalSL = st.cycleExtreme;

   // 3. Update cycle state machine and tracking extremes
   if(b.rsi <= p.levelOS)
   {
      if(st.cycleState != 1)
      {
         st.cycleState   = 1;
         st.cycleExtreme = b.low;
         st.extremeSet   = true;
      }
      else
      {
         st.cycleExtreme = MathMin(st.cycleExtreme, b.low);
      }
   }
   else if(b.rsi >= p.levelOB)
   {
      if(st.cycleState != 2)
      {
         st.cycleState   = 2;
         st.cycleExtreme = b.high;
         st.extremeSet   = true;
      }
      else
      {
         st.cycleExtreme = MathMax(st.cycleExtreme, b.high);
      }
   }
   else
   {
      // Intermediate zone: keep updating extreme of the active cycle
      if(st.cycleState == 1)
      {
         st.cycleExtreme = st.extremeSet ? MathMin(st.cycleExtreme, b.low) : b.low;
         st.extremeSet   = true;
      }
      else if(st.cycleState == 2)
      {
         st.cycleExtreme = st.extremeSet ? MathMax(st.cycleExtreme, b.high) : b.high;
         st.extremeSet   = true;
      }
   }

   // 4. Update polarity unconditionally when signal triggers
   if(rawBuy)  st.polarity = 1;
   if(rawSell) st.polarity = -1;

   // 5. Check active trade exits (Midline 50 or Opposite Signal)
   if(st.active)
   {
      bool closeMid = false;
      if(p.exitMode == EXIT_RSI_MID)
      {
         if(st.dir == 1  && b.rsi < p.levelMid) closeMid = true;
         if(st.dir == -1 && b.rsi > p.levelMid) closeMid = true;
      }

      bool closeOpposite = false;
      if(p.exitMode == EXIT_OPPOSITE)
      {
         if(st.dir == 1  && rawSell) closeOpposite = true;
         if(st.dir == -1 && rawBuy)  closeOpposite = true;
      }

      if(closeMid || closeOpposite)
      {
         st.exitPrice  = b.close;
         st.exitReason = closeOpposite ? 2 : 3;
         st.exitTime   = b.time;
         st.exitR      = ((st.exitPrice - st.entryPrice) * (double)st.dir) / st.initialRisk;

         ev.exit       = true;
         ev.exitReason = st.exitReason;
         ev.exitPrice  = st.exitPrice;
         ev.exitR      = st.exitR;
         ev.entryTime  = st.entryTime;
         ev.exitTime   = b.time;

         st.active     = false;
      }
   }

   // 6. Check filters for new entry
   if(!st.active && (rawBuy || rawSell))
   {
      int candidateDir = rawBuy ? 1 : -1;

      // Direction setting check
      bool dirAllowed = (p.direction == DIR_BOTH) ||
                        (p.direction == DIR_BUY_ONLY  && candidateDir == 1) ||
                        (p.direction == DIR_SELL_ONLY && candidateDir == -1);

      // Trend filter check
      bool trendOk = true;
      if(p.useTrendFilter)
      {
         if(b.trendMA <= 0.0 || b.trendMA == EMPTY_VALUE)
            trendOk = false;
         else
            trendOk = (candidateDir == 1) ? (b.close > b.trendMA) : (b.close < b.trendMA);
      }

      // Background trend filter check (MA5120 vs MA81920)
      bool bgOk = true;
      if(p.useBackground)
      {
         if(b.maBg1 <= 0.0 || b.maBg1 == EMPTY_VALUE || b.maBg2 <= 0.0 || b.maBg2 == EMPTY_VALUE)
            bgOk = false;
         else
            bgOk = (candidateDir == 1) ? (b.maBg1 > b.maBg2) : (b.maBg1 < b.maBg2);
      }

      if(dirAllowed && trendOk && bgOk)
      {
         double entryP = b.close;
         double slP    = signalSL;

         if(slP <= 0.0)
            slP = (candidateDir == 1) ? b.low : b.high;

         double dist    = MathAbs(entryP - slP);
         double minDist = entryP * (p.minSLPercent / 100.0);

         if(dist < minDist)
         {
            slP  = entryP - (double)candidateDir * minDist;
            dist = minDist;
         }

         st.active      = true;
         st.dir         = candidateDir;
         st.entryTime   = b.time;
         st.entryPrice  = entryP;
         st.slPrice     = slP;
         st.initialRisk = dist;

         ev.entry       = true;
         ev.entryDir    = candidateDir;
         ev.entryPrice  = entryP;
         ev.entrySL     = slP;
         ev.entrySignalTime = b.time;
      }
   }
}
