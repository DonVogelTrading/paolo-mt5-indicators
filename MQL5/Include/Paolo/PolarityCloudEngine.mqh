//+------------------------------------------------------------------+
//|                                       PolarityCloudEngine.mqh    |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"

#ifndef PAOLO_POLARITY_CLOUD_ENGINE_MQH
#define PAOLO_POLARITY_CLOUD_ENGINE_MQH

#define PC_ENGINE_VERSION "1.01"

// Moteur partagé par l'indicateur et l'EA. Aucun ordre n'est passé ici.
// PC_Step() doit recevoir uniquement des bougies clôturées, dans l'ordre.

enum ENUM_PC_EXIT
{
   PC_EXIT_CLOUD    = 0, // Retour de la MM1280 dans le cloud 5120/81920 (défaut)
   PC_EXIT_POLARITY = 1  // Changement de polarité
};

enum ENUM_PC_TYPE
{
   PC_TYPE_NONE    = 0, // MM81920 indisponible
   PC_TYPE_TREND   = 1, // Polarité dans le sens 5120/81920
   PC_TYPE_COUNTER = 2  // Polarité contre 5120/81920
};

enum ENUM_PC_IGNORE
{
   PC_IGN_NONE        = 0,
   PC_IGN_SLOT_BUSY   = 1, // Position déjà suivie
   PC_IGN_COUNTER_OFF = 2, // Polarité contre la tendance
   PC_IGN_DIRECTION   = 3, // Direction non autorisée
   PC_IGN_NO_TREND    = 4, // MM81920 indisponible
   PC_IGN_INVALID_SL  = 5, // Stop du mauvais côté de l'entrée
   PC_IGN_CLOUD_OUT   = 6  // Polarité apparue alors que la MM1280 était déjà sortie du cloud
};

enum ENUM_PC_REASON
{
   PC_REASON_NONE     = 0,
   PC_REASON_STOP     = 1, // Stop touché
   PC_REASON_CLOUD    = 2, // MM1280 revenue dans le cloud
   PC_REASON_TREND    = 3, // MM5120 a recroisé la MM81920
   PC_REASON_POLARITY = 4  // Polarité inverse
};

struct PC_Params
{
   bool         allowCounter;  // false = tendance uniquement
   int          allowedDir;    // 0 = les 2, 1 = achat seul, -1 = vente seule
   ENUM_PC_EXIT exitMode;
   double       minSLPercent;  // Distance minimale du stop (% du prix)
   bool         entryInCloud;  // true = refuser les polarités apparues après la sortie de la MM1280
};

struct PC_Bar
{
   datetime time;
   double   open;
   double   high;
   double   low;
   double   close;
   double   maFast;    // 5
   double   maSignal;  // 20
   double   ma1280;
   double   ma5120;
   double   ma81920;   // 0 ou EMPTY_VALUE si indisponible
};

struct PC_State
{
   // Polarité
   int      polarity;      // +1 acheteuse, -1 vendeuse, 0 inconnue
   datetime polSince;
   double   legLow;        // Extrêmes de la polarité en cours
   double   legHigh;
   double   prevLow;       // Extrêmes de la polarité précédente (stop)
   double   prevHigh;
   int      trend;         // Sens 5120/81920 : +1, -1, 0
   int      midSide;       // MM1280 au-dessus (+1) ou en dessous (-1) de la MM5120
   bool     polOut;        // La MM1280 était déjà sortie du cloud au changement de polarité

   // Attente d'entrée : une seule par polarité
   bool     waiting;
   bool     pullback;      // Pullback vu : niveau figé
   double   level;         // Sommet (achat) ou creux (vente) à casser

   // Position suivie
   bool     inPos;
   int      posDir;
   int      posType;
   datetime posTime;
   double   posEntry;
   double   posSL;
   double   posRisk;
   bool     posOut;        // La MM1280 est sortie du cloud
};

struct PC_Events
{
   bool     polChanged;    // Alerte de changement de polarité
   int      polDir;
   int      polType;

   bool     armed;         // Niveau figé, en attente de cassure
   int      armedDir;
   int      armedType;
   double   armedLevel;
   double   armedSL;
   bool     cancelArmed;   // Un ordre en attente doit être retiré

   bool     entry;
   int      entryDir;
   int      entryType;
   double   entryPrice;
   double   entrySL;

   bool     ignored;
   int      ignoredDir;
   int      ignoredType;
   int      ignoredReason;
   double   ignoredPrice;

   bool     cloudOut;      // La MM1280 vient de sortir du cloud (confirmation)

   bool     exit;
   int      exitDir;
   int      exitType;
   int      exitReason;
   double   exitPrice;
   double   exitR;
   datetime exitEntryTime;
};

bool PC_Valid(const double v)
{
   return (v > 0.0 && v != EMPTY_VALUE);
}

// Type d'un signal de direction dir selon la tendance 5120/81920
int PC_Type(const int dir, const int trend)
{
   if(trend == 0)
      return PC_TYPE_NONE;
   return (dir == trend) ? PC_TYPE_TREND : PC_TYPE_COUNTER;
}

// Stop initial : extrême de la polarité précédente, avec distance minimale
double PC_InitialSL(const PC_Params &p, const PC_State &st, const int dir, const double entry)
{
   double sl      = (dir == 1) ? st.prevLow : st.prevHigh;
   double minDist = entry * p.minSLPercent / 100.0;
   double dist    = (entry - sl) * (double)dir;
   if(dist > 0.0 && dist < minDist)
      sl = entry - (double)dir * minDist;
   return sl;
}

// Raison pour laquelle un signal ne serait pas pris (PC_IGN_NONE = accepté)
int PC_CheckSignal(const PC_Params &p, const PC_State &st, const int dir, const int type, const double entry)
{
   if(p.allowedDir != 0 && dir != p.allowedDir)
      return PC_IGN_DIRECTION;
   if(type == PC_TYPE_NONE)
      return PC_IGN_NO_TREND;
   if(type == PC_TYPE_COUNTER && !p.allowCounter)
      return PC_IGN_COUNTER_OFF;
   if(st.inPos)
      return PC_IGN_SLOT_BUSY;
   if(p.entryInCloud && st.polOut)
      return PC_IGN_CLOUD_OUT;
   double sl = (dir == 1) ? st.prevLow : st.prevHigh;
   if((entry - sl) * (double)dir <= 0.0)
      return PC_IGN_INVALID_SL;
   return PC_IGN_NONE;
}

void PC_Reset(PC_State &st)
{
   ZeroMemory(st);
}

void PC_Step(const PC_Params &p, const PC_Bar &b, PC_State &st, PC_Events &ev)
{
   ZeroMemory(ev);

   if(!PC_Valid(b.maFast) || !PC_Valid(b.maSignal) || !PC_Valid(b.ma1280) || !PC_Valid(b.ma5120))
      return;

   int prevTrend = st.trend; // Tendance connue avant la bougie : utilisée pour la cassure
   int trend     = 0;
   if(PC_Valid(b.ma81920))
   {
      if(b.ma5120 > b.ma81920)
         trend = 1;
      else if(b.ma5120 < b.ma81920)
         trend = -1;
   }

   double cloudTop = MathMax(b.ma1280, b.ma5120);
   double cloudBot = MathMin(b.ma1280, b.ma5120);
   int    newPol   = st.polarity;
   if(b.maSignal > cloudTop)
      newPol = 1;
   else if(b.maSignal < cloudBot)
      newPol = -1;

   // 1. Position suivie : stop, puis sorties du système
   if(st.inPos)
   {
      double d      = (double)st.posDir;
      int    reason = PC_REASON_NONE;
      double price  = 0.0;

      bool slHit = (st.posDir == 1) ? (b.low <= st.posSL) : (b.high >= st.posSL);
      if(slHit)
      {
         reason = PC_REASON_STOP;
         price  = (st.posDir == 1) ? MathMin(b.open, st.posSL) : MathMax(b.open, st.posSL);
      }
      else
      {
         bool outside = ((b.ma1280 - b.ma5120) * d > 0.0);
         if(outside && !st.posOut)
         {
            st.posOut   = true;
            ev.cloudOut = true;
         }

         if(p.exitMode == PC_EXIT_POLARITY)
         {
            if(newPol == -st.posDir)
               reason = PC_REASON_POLARITY;
         }
         else
         {
            if(st.posOut && !outside)
               reason = PC_REASON_CLOUD;
            else if(st.posType == PC_TYPE_TREND && trend == -st.posDir)
               reason = PC_REASON_TREND;
         }
         price = b.close;
      }

      if(reason != PC_REASON_NONE)
      {
         ev.exit          = true;
         ev.exitDir       = st.posDir;
         ev.exitType      = st.posType;
         ev.exitReason    = reason;
         ev.exitPrice     = price;
         ev.exitEntryTime = st.posTime;
         ev.exitR         = (st.posRisk > 0.0) ? (price - st.posEntry) * d / st.posRisk : 0.0;
         st.inPos         = false;
      }
   }

   // 2. Cassure du niveau figé sur une bougie précédente
   if(st.waiting && st.pullback)
   {
      int  dir    = st.polarity;
      bool broken = (dir == 1) ? (b.high > st.level) : (b.low < st.level);
      if(broken)
      {
         double entry  = (dir == 1) ? MathMax(b.open, st.level) : MathMin(b.open, st.level);
         int    type   = PC_Type(dir, prevTrend);
         int    reason = PC_CheckSignal(p, st, dir, type, entry);

         if(reason == PC_IGN_NONE)
         {
            st.inPos    = true;
            st.posDir   = dir;
            st.posType  = type;
            st.posTime  = b.time;
            st.posEntry = entry;
            st.posSL    = PC_InitialSL(p, st, dir, entry);
            st.posRisk  = MathAbs(entry - st.posSL);
            st.posOut   = ((b.ma1280 - b.ma5120) * (double)dir > 0.0);

            ev.entry      = true;
            ev.entryDir   = dir;
            ev.entryType  = type;
            ev.entryPrice = entry;
            ev.entrySL    = st.posSL;
         }
         else
         {
            ev.ignored       = true;
            ev.ignoredDir    = dir;
            ev.ignoredType   = type;
            ev.ignoredReason = reason;
            ev.ignoredPrice  = entry;
         }

         // Une seule cassure par polarité, prise ou non
         st.waiting     = false;
         st.pullback    = false;
         ev.cancelArmed = true;
      }
   }

   st.trend   = trend;
   st.midSide = (b.ma1280 > b.ma5120) ? 1 : ((b.ma1280 < b.ma5120) ? -1 : 0);

   // 3. Extrêmes de la polarité en cours
   if(st.legHigh <= 0.0)
   {
      st.legLow  = b.low;
      st.legHigh = b.high;
   }
   else
   {
      st.legLow  = MathMin(st.legLow, b.low);
      st.legHigh = MathMax(st.legHigh, b.high);
   }

   // 4. Changement de polarité
   if(newPol != st.polarity)
   {
      bool known = (st.polarity != 0); // Sans polarité précédente, pas de stop fiable
      if(st.waiting)
         ev.cancelArmed = true;

      st.prevLow  = st.legLow;
      st.prevHigh = st.legHigh;
      st.legLow   = b.low;
      st.legHigh  = b.high;
      st.polarity = newPol;
      st.polSince = b.time;
      st.polOut   = (st.midSide == newPol);
      st.waiting  = known;
      st.pullback = false;
      st.level    = (newPol == 1) ? b.high : b.low;

      if(known)
      {
         ev.polChanged = true;
         ev.polDir     = newPol;
         ev.polType    = PC_Type(newPol, trend);
      }
   }
   // 5. Pullback 5/20 : le niveau suit le prix, puis se fige
   else if(st.waiting && !st.pullback)
   {
      st.level = (st.polarity == 1) ? MathMax(st.level, b.high) : MathMin(st.level, b.low);
      if((b.maFast - b.maSignal) * (double)st.polarity < 0.0)
         st.pullback = true;
   }

   // 6. Niveau armé pour la bougie suivante
   if(st.waiting && st.pullback)
   {
      ev.armed      = true;
      ev.armedDir   = st.polarity;
      ev.armedType  = PC_Type(st.polarity, trend);
      ev.armedLevel = st.level;
      ev.armedSL    = PC_InitialSL(p, st, st.polarity, st.level);
   }
}

#endif
