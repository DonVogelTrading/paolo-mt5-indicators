//+------------------------------------------------------------------+
//|                                     Paolo_BBW_Compression.mq5    |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"
#property version   "1.00"
#property description "Bollinger Band Width (%) with sliding lookback compression floor"
#property indicator_separate_window
#property indicator_buffers 2
#property indicator_plots   2

//--- Plot 1 : BBW (Largeur des bandes en %)
#property indicator_label1  "Paolo BBW %"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- Plot 2 : Niveau Minimum (Compression Lookback)
#property indicator_label2  "Seuil Compression (Min Lookback)"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrRed
#property indicator_style2  STYLE_DOT
#property indicator_width2  1

//+------------------------------------------------------------------+
//| Enums                                                            |
//+------------------------------------------------------------------+
enum ENUM_APP_LANG
{
   LANG_AUTO = 0, // Auto (Terminal Language)
   LANG_EN   = 1, // English
   LANG_FR   = 2  // Français
};

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "=== 0. Langue / Language ==="
input ENUM_APP_LANG      InpLanguage       = LANG_AUTO;    // Langue / Language

input group "=== 1. Configuration Paolo BBW ==="
input int                InpBandsPeriod    = 5120;         // Période Bollinger / Bollinger Period
input double             InpBandsDev       = 2.0;          // Écart-type / StdDev
input ENUM_APPLIED_PRICE InpAppliedPrice   = PRICE_CLOSE;  // Prix appliqué / Applied Price

input group "=== 2. Configuration Compression ==="
input int                InpLookbackPeriod = 500;          // Fenêtre de plus bas / Lookback Period

//--- Indicator Buffers
double ExtBBWBuffer[];
double ExtMinLookbackBuffer[];

//--- Indicator Handle
int  handleBollinger;
bool isFrench = false;

//+------------------------------------------------------------------+
void InitLanguage()
{
   if(InpLanguage == LANG_FR) isFrench = true;
   else if(InpLanguage == LANG_EN) isFrench = false;
   else
   {
      string lang = TerminalInfoString(TERMINAL_LANGUAGE);
      isFrench = (StringFind(lang, "French") >= 0 || StringFind(lang, "Français") >= 0 || StringFind(lang, "french") >= 0);
   }
}

//+------------------------------------------------------------------+
int OnInit()
{
   InitLanguage();

   if(InpBandsPeriod <= 0 || InpLookbackPeriod <= 0)
   {
      Print(isFrench ? "Erreur : Les périodes doivent être strictement supérieures à 0."
                     : "Error: Periods must be strictly greater than 0.");
      return INIT_PARAMETERS_INCORRECT;
   }

   SetIndexBuffer(0, ExtBBWBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, ExtMinLookbackBuffer, INDICATOR_DATA);

   ArraySetAsSeries(ExtBBWBuffer, false);
   ArraySetAsSeries(ExtMinLookbackBuffer, false);

   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, InpBandsPeriod);
   PlotIndexSetInteger(1, PLOT_DRAW_BEGIN, InpBandsPeriod + InpLookbackPeriod);

   string shortName = StringFormat("Paolo BBW Compression (%d, Dev %.1f, Lookback %d)", 
                                   InpBandsPeriod, InpBandsDev, InpLookbackPeriod);
   IndicatorSetString(INDICATOR_SHORTNAME, shortName);
   IndicatorSetInteger(INDICATOR_DIGITS, 4);

   handleBollinger = iBands(_Symbol, _Period, InpBandsPeriod, 0, InpBandsDev, InpAppliedPrice);
   if(handleBollinger == INVALID_HANDLE)
   {
      Print(isFrench ? "Erreur lors de la création de iBands." : "Error initializing iBands handle.");
      return INIT_FAILED;
   }

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   IndicatorRelease(handleBollinger);
}

//+------------------------------------------------------------------+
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
   if(rates_total < InpBandsPeriod + 5)
      return 0;

   if(BarsCalculated(handleBollinger) < rates_total)
      return 0;

   // Indexation depuis la barre courante (0 = bougie en cours)
   int start   = (prev_calculated == 0) ? 0 : prev_calculated - 1;
   int to_copy = (prev_calculated == 0) ? rates_total : (rates_total - start);
   if(to_copy > rates_total) to_copy = rates_total;

   double upper[], lower[], middle[];
   ArraySetAsSeries(upper, false);
   ArraySetAsSeries(lower, false);
   ArraySetAsSeries(middle, false);

   if(CopyBuffer(handleBollinger, UPPER_BAND, 0, to_copy, upper) != to_copy ||
      CopyBuffer(handleBollinger, LOWER_BAND, 0, to_copy, lower) != to_copy ||
      CopyBuffer(handleBollinger, BASE_LINE,  0, to_copy, middle) != to_copy)
      return 0;

   int base_idx = rates_total - to_copy;

   // 1. Calcul incrémental du BBW (Gauche -> Droite)
   for(int i = start; i < rates_total; i++)
   {
      int k = i - base_idx;
      if(i < InpBandsPeriod - 1)
      {
         ExtBBWBuffer[i] = EMPTY_VALUE;
         ExtMinLookbackBuffer[i] = EMPTY_VALUE;
         continue;
      }

      if(middle[k] > 0.0)
         ExtBBWBuffer[i] = ((upper[k] - lower[k]) / middle[k]) * 100.0;
      else
         ExtBBWBuffer[i] = 0.0;
   }

   // 2. Calcul du Plancher de Compression
   if(prev_calculated == 0)
   {
      // File monotone (Monotonic Deque) en O(N) strict pour le premier chargement complet
      int deque[];
      ArrayResize(deque, rates_total);
      int head = 0;
      int tail = 0;

      for(int i = InpBandsPeriod - 1; i < rates_total; i++)
      {
         // Retirer les éléments sortis de la fenêtre lookback
         while(head < tail && deque[head] < i - InpLookbackPeriod + 1)
            head++;

         // Maintenir la monotonie croissante
         while(head < tail && ExtBBWBuffer[deque[tail - 1]] >= ExtBBWBuffer[i])
            tail--;

         deque[tail] = i;
         tail++;

         if(i >= InpBandsPeriod + InpLookbackPeriod - 1)
            ExtMinLookbackBuffer[i] = ExtBBWBuffer[deque[head]];
         else
            ExtMinLookbackBuffer[i] = EMPTY_VALUE;
      }
   }
   else
   {
      // Mise à jour rapide sur les 1 ou 2 dernières barres
      for(int i = start; i < rates_total; i++)
      {
         if(i < InpBandsPeriod + InpLookbackPeriod - 1)
         {
            ExtMinLookbackBuffer[i] = EMPTY_VALUE;
            continue;
         }

         double minVal = ExtBBWBuffer[i];
         int lookbackStart = i - InpLookbackPeriod + 1;
         if(lookbackStart < InpBandsPeriod - 1) lookbackStart = InpBandsPeriod - 1;

         for(int j = i - 1; j >= lookbackStart; j--)
         {
            if(ExtBBWBuffer[j] != EMPTY_VALUE && ExtBBWBuffer[j] < minVal)
               minVal = ExtBBWBuffer[j];
         }
         ExtMinLookbackBuffer[i] = minVal;
      }
   }

   return rates_total;
}
//+------------------------------------------------------------------+
