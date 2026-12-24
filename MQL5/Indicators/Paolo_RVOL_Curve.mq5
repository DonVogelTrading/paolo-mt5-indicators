//+------------------------------------------------------------------+
//|                                           Paolo_RVOL_Curve.mq5   |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"
#property version   "1.00"
#property description "Relative Volume (RVOL) smoothed curve with 4-state telemetry HUD"
#property indicator_separate_window

#property indicator_minimum 0.0

#property indicator_buffers 2
#property indicator_plots   1

//--- Plot 1 : Courbe RVOL Haute Visibilité sur Fond Noir
#property indicator_label1  "Courbe RVOL"
#property indicator_type1   DRAW_COLOR_LINE
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2
#property indicator_color1  clrLime, clrAqua, C'255,145,0', C'185,190,205'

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
input ENUM_APP_LANG      InpLanguage         = LANG_AUTO;          // Langue / Language

input group "=== 1. Paramètres de Référence du RVOL ==="
input int                InpVolMAPeriod      = 21;                 // Période référence / Volume MA Period (21)
input int                InpSmoothPeriod     = 2;                  // Lissage / Smooth Period (2)
input double             InpLevelHigh        = 1.5;                // Seuil Volume Fort / High Level (1.5x)
input double             InpLevelUltra       = 2.0;                // Seuil Volume Extrême / Ultra Level (2.0x)

input group "=== 2. Boîte HUD (Sous-Fenêtre) ==="
input bool               InpShowHUD          = true;               // [✔] Afficher HUD / Show HUD
input ENUM_BASE_CORNER   InpHUDCorner        = CORNER_LEFT_UPPER;  // Coin d'affichage / Corner
input int                InpHUDSize          = 11;                 // Taille police / Font Size
input int                InpHUDXOffset       = 15;                 // Marge Horizontale (px)
input int                InpHUDYOffset       = 25;                 // Marge Verticale (px)

input group "=== 3. Couleurs Haute Visibilité ==="
input color              InpColProgStrong    = clrLime;            // Progression >= 1.0x (Vert Laser)
input color              InpColProgWeak      = clrAqua;            // Progression < 1.0x (Cyan Électrique)
input color              InpColFailStrong    = C'255,145,0';       // Échec >= 1.0x (Orange Vif)
input color              InpColFailWeak      = C'185,190,205';     // Échec < 1.0x (Argent Lumineux)
input int                InpCurveWidth       = 2;                  // Épaisseur de la courbe

//--- Indicator Buffers
double BufferRVOLVal[];
double BufferRVOLColor[];

string objPrefix = "";
string objHudBG  = "";
string objHudTXT = "";
string lastHudText = "";
color  lastHudColor = clrNONE;
bool   isFrench = false;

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

   if(InpVolMAPeriod <= 0 || InpSmoothPeriod <= 0)
   {
      Print(isFrench ? "Erreur : Périodes RVOL invalides." : "Error: Invalid RVOL periods.");
      return INIT_PARAMETERS_INCORRECT;
   }

   objPrefix = StringFormat("PRVOL_%d_%d_", ChartID(), InpVolMAPeriod);
   objHudBG  = objPrefix + "HUD_BG";
   objHudTXT = objPrefix + "HUD_TXT";

   ObjectsDeleteAll(0, objPrefix);

   SetIndexBuffer(0, BufferRVOLVal,   INDICATOR_DATA);
   SetIndexBuffer(1, BufferRVOLColor, INDICATOR_COLOR_INDEX);

   ArraySetAsSeries(BufferRVOLVal, false);
   ArraySetAsSeries(BufferRVOLColor, false);

   PlotIndexSetInteger(0, PLOT_COLOR_INDEXES, 4);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, InpColProgStrong);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, InpColProgWeak);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 2, InpColFailStrong);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 3, InpColFailWeak);
   PlotIndexSetInteger(0, PLOT_LINE_WIDTH, InpCurveWidth);
   PlotIndexSetDouble(0,  PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, InpVolMAPeriod);

   IndicatorSetInteger(INDICATOR_LEVELS, 3);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, 1.0);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 1, InpLevelHigh);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 2, InpLevelUltra);

   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 0, clrWhite);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 1, clrAqua);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 2, clrMagenta);

   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 0, STYLE_DASH);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 1, STYLE_DOT);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 2, STYLE_SOLID);

   string shortName = StringFormat("Paolo RVOL Curve (%d)", InpVolMAPeriod);
   IndicatorSetString(INDICATOR_SHORTNAME, shortName);
   IndicatorSetInteger(INDICATOR_DIGITS, 2);

   lastHudText  = "";
   lastHudColor = clrNONE;

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   ObjectsDeleteAll(0, objPrefix);
}

//+------------------------------------------------------------------+
void DrawHUD(string text, color txtColor, color bgColor, color borderColor)
{
   if(!InpShowHUD || text == "")
   {
      ObjectDelete(0, objHudBG);
      ObjectDelete(0, objHudTXT);
      return;
   }

   int targetWindow = ChartWindowFind();
   if(targetWindow < 0) targetWindow = 1;

   int boxWidth  = 420;
   int boxHeight = 36;

   bool changed = (text != lastHudText || txtColor != lastHudColor);

   if(ObjectFind(0, objHudBG) < 0)
   {
      ObjectCreate(0, objHudBG, OBJ_RECTANGLE_LABEL, targetWindow, 0, 0);
      ObjectSetInteger(0, objHudBG, OBJPROP_CORNER, InpHUDCorner);
      ObjectSetInteger(0, objHudBG, OBJPROP_XDISTANCE, InpHUDXOffset);
      ObjectSetInteger(0, objHudBG, OBJPROP_YDISTANCE, InpHUDYOffset);
      ObjectSetInteger(0, objHudBG, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, objHudBG, OBJPROP_WIDTH, 2);
      ObjectSetInteger(0, objHudBG, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, objHudBG, OBJPROP_HIDDEN, true);
      changed = true;
   }
   ObjectSetInteger(0, objHudBG, OBJPROP_XSIZE, boxWidth);
   ObjectSetInteger(0, objHudBG, OBJPROP_YSIZE, boxHeight);
   ObjectSetInteger(0, objHudBG, OBJPROP_BGCOLOR, bgColor);
   ObjectSetInteger(0, objHudBG, OBJPROP_COLOR, borderColor);

   if(ObjectFind(0, objHudTXT) < 0)
   {
      ObjectCreate(0, objHudTXT, OBJ_LABEL, targetWindow, 0, 0);
      ObjectSetInteger(0, objHudTXT, OBJPROP_CORNER, InpHUDCorner);
      ObjectSetInteger(0, objHudTXT, OBJPROP_XDISTANCE, InpHUDXOffset + 12);
      ObjectSetInteger(0, objHudTXT, OBJPROP_YDISTANCE, InpHUDYOffset + 8);
      ObjectSetString(0,  objHudTXT, OBJPROP_FONT, "Segoe UI");
      ObjectSetInteger(0, objHudTXT, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, objHudTXT, OBJPROP_HIDDEN, true);
      changed = true;
   }

   // Limiter <= 63 caractères
   string safeTxt = text;
   if(StringLen(safeTxt) > 63) safeTxt = StringSubstr(safeTxt, 0, 63);

   ObjectSetString(0,  objHudTXT, OBJPROP_TEXT, safeTxt);
   ObjectSetInteger(0, objHudTXT, OBJPROP_FONTSIZE, InpHUDSize);
   ObjectSetInteger(0, objHudTXT, OBJPROP_COLOR, txtColor);

   if(changed)
   {
      lastHudText  = text;
      lastHudColor = txtColor;
      ChartRedraw(0);
   }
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
   if(rates_total < InpVolMAPeriod + 5)
      return 0;

   int start = (prev_calculated == 0) ? 0 : prev_calculated - 1;

   for(int i = start; i < rates_total; i++)
   {
      if(i < InpVolMAPeriod)
      {
         BufferRVOLVal[i]   = EMPTY_VALUE;
         BufferRVOLColor[i] = 0;
         continue;
      }

      int count = 0;
      double sumVol = 0.0;
      for(int v = 1; v <= InpVolMAPeriod && (i - v) >= 0; v++)
      {
         sumVol += (double)tick_volume[i - v];
         count++;
      }

      double avgVol   = (count > 0) ? (sumVol / (double)count) : (double)tick_volume[i];
      double rvol_raw = (avgVol > 0.0) ? ((double)tick_volume[i] / avgVol) : 1.0;

      // Lissage glissant
      double rvol = rvol_raw;
      if(InpSmoothPeriod > 1 && i >= InpVolMAPeriod + InpSmoothPeriod)
      {
         double sSum = 0.0;
         for(int s = 0; s < InpSmoothPeriod; s++)
         {
            int c_s = 0; double v_s = 0.0;
            for(int k = 1; k <= InpVolMAPeriod && (i - s - k) >= 0; k++)
            {
               v_s += (double)tick_volume[i - s - k];
               c_s++;
            }
            double a_s = (c_s > 0) ? (v_s / (double)c_s) : (double)tick_volume[i - s];
            sSum += (a_s > 0.0) ? ((double)tick_volume[i - s] / a_s) : 1.0;
         }
         rvol = sSum / (double)InpSmoothPeriod;
      }

      BufferRVOLVal[i] = rvol;

      double prevVal = (i > 0 && BufferRVOLVal[i - 1] != EMPTY_VALUE) ? BufferRVOLVal[i - 1] : rvol;
      bool isProgression = (rvol >= prevVal);

      if(isProgression)
         BufferRVOLColor[i] = (rvol >= 1.0) ? 0 : 1; // Vert Laser ou Cyan
      else
         BufferRVOLColor[i] = (rvol >= 1.0) ? 2 : 3; // Orange Vif ou Argent
   }

   // Diagnostic HUD en direct
   double liveRVOL = BufferRVOLVal[rates_total - 1];
   double prevRVOL = (rates_total > 1 && BufferRVOLVal[rates_total - 2] != EMPTY_VALUE) ? BufferRVOLVal[rates_total - 2] : liveRVOL;

   double rvolDiffPct = (prevRVOL > 0.0) ? (((liveRVOL - prevRVOL) / prevRVOL) * 100.0) : 0.0;
   int    diffInt     = (int)MathRound(rvolDiffPct);
   string signStr     = (diffInt > 0) ? "+" : "";
   string pctStr      = signStr + IntegerToString(diffInt) + "%";

   bool isLiveProgression = (liveRVOL >= prevRVOL);

   string statusLabel = "";
   color  txtColor    = clrWhite;
   color  bgColor     = C'22,24,30';
   color  borderColor = C'80,85,100';

   if(isLiveProgression)
   {
      if(liveRVOL >= 1.0)
      {
         statusLabel = isFrench ? "▲ PROGRESSION FORTE : " : "▲ STRONG EXPANSION: ";
         txtColor    = clrLime;
         bgColor     = C'12,40,20';
         borderColor = clrLime;
      }
      else
      {
         statusLabel = isFrench ? "▲ RÉVEIL DU VOL : " : "▲ VOLUME AWAKENING: ";
         txtColor    = clrAqua;
         bgColor     = C'10,32,44';
         borderColor = clrAqua;
      }
   }
   else
   {
      if(liveRVOL >= 1.0)
      {
         statusLabel = isFrench ? "▼ ESSOUFFLEMENT : " : "▼ EXHAUSTION: ";
         txtColor    = C'255,145,0';
         bgColor     = C'42,22,10';
         borderColor = C'255,145,0';
      }
      else
      {
         statusLabel = isFrench ? "▼ CONTRACTION : " : "▼ CONTRACTION: ";
         txtColor    = C'195,200,215';
         bgColor     = C'24,26,32';
         borderColor = C'75,80,95';
      }
   }

   string hudText = StringFormat("%sRVOL: %.2fx (P: %.2fx) [%s]", statusLabel, liveRVOL, prevRVOL, pctStr);
   DrawHUD(hudText, txtColor, bgColor, borderColor);

   return rates_total;
}
//+------------------------------------------------------------------+
