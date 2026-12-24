//+------------------------------------------------------------------+
//|                                         MAAlignmentEngine.mqh    |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"

#define MAA_ENGINE_VERSION "1.00"

//+------------------------------------------------------------------+
//| Strategy Enumeration                                             |
//+------------------------------------------------------------------+
enum ENUM_MAA_TRADE_MODE
{
   MAA_MODE_TRAIL   = 0, // Alignement strict + trailing / Strict alignment + trailing
   MAA_MODE_CLASSIC = 1  // Classique (ancien) / Classic (legacy)
};

//+------------------------------------------------------------------+
//| Parameters Structure                                             |
//+------------------------------------------------------------------+
struct MAA_Params
{
   double minSLPercent;
   bool   useBackground;
   bool   useTrailing;
   bool   useSecurity;
};

//+------------------------------------------------------------------+
//| Bar Data Structure                                               |
//+------------------------------------------------------------------+
struct MAA_Bar
{
   datetime time;
   double   open;
   double   high;
   double   low;
   double   close;
   double   ma1;      // e.g. 80
   double   ma2;      // e.g. 320
   double   ma3;      // e.g. 1280
   double   ma4;      // e.g. 5120
   double   ma4_prev; // MA4 of previous bar
   double   maBg1;    // InpCloudMA (e.g. 20480); 0 if unavailable
   double   maBg2;    // InpFilterMA (e.g. 81920); 0 if unavailable
};

//+------------------------------------------------------------------+
//| State Structure                                                  |
//+------------------------------------------------------------------+
struct MAA_State
{
   int      dirAlign;      // +1 / -1 / 0: direction of valid alignment on previous bar
   double   ext;           // Extreme price tracked while MA1 is on right side of MA2
   bool     extSet;
   double   level;         // Frozen breakout level at start of MA1/MA2 pullback
   bool     levelSet;
   datetime levelTime;

   bool     active;
   int      dir;
   datetime entryTime;
   double   entryPrice;
   double   slPrice;
   double   initialRisk;

   double   tLevel;        // Trailing: peak before ongoing pullback
   bool     tLevelSet;
   double   tTrough;       // Trailing: trough of ongoing pullback
   double   tExt;          // Trailing: extreme since last SL move
   int      slMoves;
   datetime slTime;        // Time of entry or last SL move

   int      exitReason;    // 0 none, 1 stop (initial/trailing), 2 security MA3/MA4 cross
   double   exitR;
   double   exitPrice;
   datetime exitTime;
};

//+------------------------------------------------------------------+
//| Events Structure                                                 |
//+------------------------------------------------------------------+
struct MAA_Events
{
   bool     armed;
   int      armedDir;
   double   armedLevel;
   double   armedSL;
   datetime armedTime;
   bool     cancelArmed;

   bool     entry;
   int      entryDir;
   double   entryPrice;
   double   entrySL;

   bool     slMoved;
   double   newSL;

   bool     exit;
   int      exitReason;
   double   exitPrice;
   double   exitR;
   datetime entryTime;
};

//+------------------------------------------------------------------+
//| Execution Step Function                                          |
//+------------------------------------------------------------------+
void MAA_Step(const MAA_Params &p, const MAA_Bar &b, MAA_State &st, MAA_Events &ev)
{
   ZeroMemory(ev);

   // A) Alignement de la barre
   bool up = (b.ma2 > b.ma3 && b.ma3 > b.ma4);
   bool down = (b.ma2 < b.ma3 && b.ma3 < b.ma4);

   if(p.useBackground)
   {
      bool bgValid = (b.maBg1 > 0.0 && b.maBg1 != EMPTY_VALUE && b.maBg2 > 0.0 && b.maBg2 != EMPTY_VALUE);
      if(!bgValid)
      {
         up   = false;
         down = false;
      }
      else
      {
         up   = up && (b.ma4 > b.maBg1 && b.maBg1 > b.maBg2);
         down = down && (b.ma4 < b.maBg1 && b.maBg1 < b.maBg2);
      }
   }

   int d = up ? 1 : (down ? -1 : 0);

   // B) SI une position est active
   if(st.active)
   {
      st.exitReason = 0;

      // 1. Stop
      bool slHit = (st.dir == 1) ? (b.low <= st.slPrice) : (b.high >= st.slPrice);
      if(slHit)
      {
         st.exitPrice  = (st.dir == 1) ? MathMin(b.open, st.slPrice) : MathMax(b.open, st.slPrice);
         st.exitReason = 1;
      }
      // 2. Sinon si sécurité MA3/MA4
      else if(p.useSecurity && ((b.ma3 - b.ma4) * (double)st.dir < 0.0))
      {
         st.exitPrice  = b.close;
         st.exitReason = 2;
      }

      // 3. Après une sortie
      if(st.exitReason != 0)
      {
         st.exitTime   = b.time;
         st.exitR      = ((st.exitPrice - st.entryPrice) * (double)st.dir) / st.initialRisk;

         ev.exit       = true;
         ev.exitReason = st.exitReason;
         ev.exitPrice  = st.exitPrice;
         ev.exitR      = st.exitR;
         ev.entryTime  = st.entryTime;

         st.active     = false;
         st.extSet     = false;
         st.levelSet   = false;
         return;
      }

      // 4. Si toujours active et trailing
      if(p.useTrailing)
      {
         double maDiff = (b.ma1 - b.ma2) * (double)st.dir;
         if(maDiff < 0.0) // Pullback MA1/MA2 en cours
         {
            if(!st.tLevelSet)
            {
               st.tLevel    = st.tExt;
               st.tLevelSet = true;
               st.tTrough   = (st.dir == 1) ? b.low : b.high;
            }
            else
            {
               st.tTrough   = (st.dir == 1) ? MathMin(st.tTrough, b.low) : MathMax(st.tTrough, b.high);
            }
         }
         else // MA1 revenue du bon côté
         {
            if(!st.tLevelSet)
            {
               st.tExt = (st.dir == 1) ? MathMax(st.tExt, b.high) : MathMin(st.tExt, b.low);
            }
            else
            {
               bool broken = (st.dir == 1) ? (b.high > st.tLevel) : (b.low < st.tLevel);
               if(broken)
               {
                  bool slBetter = (st.dir == 1) ? (st.tTrough > st.slPrice) : (st.tTrough < st.slPrice);
                  if(slBetter)
                  {
                     st.slPrice  = st.tTrough;
                     st.slTime   = b.time;
                     st.slMoves++;
                     ev.slMoved  = true;
                     ev.newSL    = st.slPrice;
                  }
                  st.tLevelSet = false;
                  st.tExt      = (st.dir == 1) ? b.high : b.low;
               }
            }
         }
      }

      // 5. Une seule position à la fois : return
      return;
   }

   // C) SI aucune position
   if(d != st.dirAlign)
   {
      st.dirAlign   = d;
      st.extSet     = false;
      st.levelSet   = false;
      ev.cancelArmed = true;
   }

   if(d == 0)
      return;

   double ma12Diff = (b.ma1 - b.ma2) * (double)d;
   if(ma12Diff > 0.0)
   {
      if(!st.levelSet)
      {
         if(st.extSet)
            st.ext = (d == 1) ? MathMax(st.ext, b.high) : MathMin(st.ext, b.low);
         else
         {
            st.ext    = (d == 1) ? b.high : b.low;
            st.extSet = true;
         }
      }
      else
      {
         // Pullback terminé, MA1 revenue du bon côté
         bool trigger = (d == 1) ? (b.high > st.level) : (b.low < st.level);
         if(trigger)
         {
            double entryP = (d == 1) ? MathMax(b.open, st.level) : MathMin(b.open, st.level);
            double sl     = b.ma4_prev;
            double dist   = (entryP - sl) * (double)d;
            double minDist = entryP * (p.minSLPercent / 100.0);

            if(dist < minDist)
            {
               sl   = entryP - (double)d * minDist;
               dist = minDist;
            }

            st.active      = true;
            st.dir         = d;
            st.entryTime   = b.time;
            st.entryPrice  = entryP;
            st.slPrice     = sl;
            st.initialRisk = dist;
            st.slMoves     = 0;
            st.slTime      = b.time;
            st.tLevelSet   = false;
            st.tExt        = (d == 1) ? b.high : b.low;
            st.levelSet    = false;
            st.ext         = (d == 1) ? b.high : b.low;
            st.extSet      = true;

            ev.entry       = true;
            ev.entryDir    = d;
            ev.entryPrice  = entryP;
            ev.entrySL     = sl;
         }
         else
         {
            ev.armed      = true;
            ev.armedLevel = st.level;
            ev.armedSL    = b.ma4;
            ev.armedDir   = d;
            ev.armedTime  = st.levelTime;
         }
      }
   }
   else // MA1 du mauvais côté = pullback
   {
      if(!st.levelSet && st.extSet)
      {
         st.level       = st.ext;
         st.levelSet    = true;
         st.levelTime   = b.time;
         ev.cancelArmed = true; // Pas d'ordre pendant le pullback
      }
   }
}
