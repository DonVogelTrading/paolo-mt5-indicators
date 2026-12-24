//+------------------------------------------------------------------+
//|                               Paolo_LiveStream_ProfitHUD.mq5     |
//|                   Copyright 2026, DonVogel Trading               |
//|          https://github.com/DonVogelTrading/paolo-mt5-indicators |
//+------------------------------------------------------------------+
// Le 'jour' (profit du jour, score) commence à minuit heure du serveur du broker.
#property copyright "DonVogel Trading"
#property link      "https://github.com/DonVogelTrading/paolo-mt5-indicators"
#property version   "2.01"
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- Énumération pour la Langue d'Affichage
enum ENUM_HUD_LANG
{
   LANG_BILINGUAL = 0, // Bilingue (FR / EN) - Idéal Stream Mixte
   LANG_EN        = 1, // English Only
   LANG_FR        = 2  // Français Uniquement
};

//--- Énumération pour la Portée d'Affichage
enum ENUM_HUD_SCOPE
{
   SCOPE_BOTH    = 0, // Paire + Compte (Défaut / Default)
   SCOPE_SYMBOL  = 1, // Paire Uniquement / Symbol Only
   SCOPE_ACCOUNT = 2  // Compte Uniquement / Account Only
};

//+------------------------------------------------------------------+
//| Paramètres d'Entrée                                              |
//+------------------------------------------------------------------+
input group "=== 0. Langue du Live Stream ==="
input ENUM_HUD_LANG      InpLanguage         = LANG_BILINGUAL;    // Choix de la Langue

input group "=== 1. Position & Style du Widget ==="
input ENUM_BASE_CORNER   InpCorner           = CORNER_LEFT_UPPER; // Coin d'affichage (Haut à Gauche)
input int                InpXDistance        = 20;                // Marge Horizontale (pixels)
input int                InpYDistance        = 25;                // Marge Verticale (pixels)
input int                InpMainFontSize     = 18;                // Taille du P&L en direct (16 à 22)
input color              InpCardBgColor      = C'14,14,18';       // Fond du Widget (Sombre pro)
input color              InpCardBorderColor  = C'40,40,50';       // Bordure du Widget

input group "=== 2. Options Live Stream & Actif ==="
input ENUM_HUD_SCOPE     InpScope            = SCOPE_BOTH;        // Portée du P&L (Paire + Compte / Paire / Compte)
input long               InpMagicFilter      = 0;                 // Filtre Magic Number (0 = Tous / All)
input bool               InpShowSymbol       = true;              // [✔] Afficher la Paire & Timeframe dans l'en-tête ?
input bool               InpShowDailyProfit  = true;              // [✔] Afficher le profit déjà encaissé aujourd'hui ?
input bool               InpShowSessionStats = true;              // [✔] Afficher le score (Wins/Losses) ?
input bool               InpShowBalance      = false;             // [ ] Afficher le solde total ? (false = Masqué pour stream)

// Noms uniques des objets graphiques
string pfx = "PaoloLive_";
string objBG, objSymbol, objTitle, objFloating, objAccountFloating, objDailyProfit, objStats, objBalance;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   objBG              = pfx + "BG";
   objSymbol          = pfx + "Symbol";
   objTitle           = pfx + "Title";
   objFloating        = pfx + "Floating";
   objAccountFloating = pfx + "AccountFloating";
   objDailyProfit     = pfx + "DailyProfit";
   objStats           = pfx + "Stats";
   objBalance         = pfx + "Balance";

   CleanUp();
   EventSetTimer(1); // Rafraîchissement chaque seconde
   UpdateDashboard();

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   CleanUp();
   ChartRedraw();
}

//+------------------------------------------------------------------+
//| Nettoyer les objets                                              |
//+------------------------------------------------------------------+
void CleanUp()
{
   ObjectsDeleteAll(0, pfx);
}

//+------------------------------------------------------------------+
//| Calcul du profit réalisé aujourd'hui (depuis 00:00)              |
//+------------------------------------------------------------------+
void GetTodayStats(double &symProfit, int &symWins, int &symLosses,
                   double &accProfit, int &accWins, int &accLosses)
{
   symProfit = 0.0; symWins = 0; symLosses = 0;
   accProfit = 0.0; accWins = 0; accLosses = 0;

   datetime now = TimeCurrent();
   MqlDateTime dt;
   TimeToStruct(now, dt);
   dt.hour = 0; dt.min = 0; dt.sec = 0;
   datetime startOfDay = StructToTime(dt);

   if(!HistorySelect(startOfDay, now))
      return;

   ulong  posIds[];
   double posNets[];
   bool   posIsSym[];
   int count = 0;

   int deals = HistoryDealsTotal();
   for(int i = 0; i < deals; i++)
   {
      ulong ticket = HistoryDealGetTicket(i);
      if(ticket > 0)
      {
         long entry = HistoryDealGetInteger(ticket, DEAL_ENTRY);
         if(entry == DEAL_ENTRY_OUT || entry == DEAL_ENTRY_INOUT)
         {
            ulong posId = (ulong)HistoryDealGetInteger(ticket, DEAL_POSITION_ID);
            double p = HistoryDealGetDouble(ticket, DEAL_PROFIT);
            double c = HistoryDealGetDouble(ticket, DEAL_COMMISSION);
            double s = HistoryDealGetDouble(ticket, DEAL_SWAP);
            double f = HistoryDealGetDouble(ticket, DEAL_FEE);
            double net = p + c + s + f;

            string dealSym = HistoryDealGetString(ticket, DEAL_SYMBOL);
            long   dealMagic = HistoryDealGetInteger(ticket, DEAL_MAGIC);
            bool isSym = (dealSym == _Symbol && (InpMagicFilter <= 0 || dealMagic == InpMagicFilter));

            int foundIdx = -1;
            for(int j = 0; j < count; j++)
            {
               if(posIds[j] == posId)
               {
                  foundIdx = j;
                  break;
               }
            }

            if(foundIdx >= 0)
            {
               posNets[foundIdx] += net;
               if(isSym)
                  posIsSym[foundIdx] = true;
            }
            else
            {
               ArrayResize(posIds, count + 1);
               ArrayResize(posNets, count + 1);
               ArrayResize(posIsSym, count + 1);
               posIds[count]   = posId;
               posNets[count]  = net;
               posIsSym[count] = isSym;
               count++;
            }
         }
      }
   }

   for(int k = 0; k < count; k++)
   {
      // Statistiques globales du compte
      accProfit += posNets[k];
      if(posNets[k] > 0.0)
         accWins++;
      else if(posNets[k] < 0.0)
         accLosses++;

      // Statistiques filtrées sur la paire (et magic optionnel)
      if(posIsSym[k])
      {
         symProfit += posNets[k];
         if(posNets[k] > 0.0)
            symWins++;
         else if(posNets[k] < 0.0)
            symLosses++;
      }
   }
}

//+------------------------------------------------------------------+
//| Création / Mise à jour d'un texte simple                         |
//+------------------------------------------------------------------+
void SetLabel(string name, string text, int x, int y, int size, color clr, bool bold = false)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetString(0, name, OBJPROP_FONT, bold ? "Segoe UI Bold" : "Segoe UI");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, size);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
}

//+------------------------------------------------------------------+
//| Mise à jour du Dashboard                                         |
//+------------------------------------------------------------------+
void UpdateDashboard()
{
   // 1. Calcul du P&L Flottant Compte
   double accFloating = AccountInfoDouble(ACCOUNT_PROFIT);

   // 2. Calcul du P&L Flottant Paire (avec filtre magic optionnel)
   double symFloating = 0.0;
   int symPosCount = 0;
   int totalPos = PositionsTotal();
   for(int i = 0; i < totalPos; i++)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0)
      {
         string posSym = PositionGetString(POSITION_SYMBOL);
         long   posMagic = PositionGetInteger(POSITION_MAGIC);
         if(posSym == _Symbol && (InpMagicFilter <= 0 || posMagic == InpMagicFilter))
         {
            symFloating += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
            symPosCount++;
         }
      }
   }

   // 3. Statistiques du Jour (Paire & Compte)
   double symTodayProfit = 0.0, accTodayProfit = 0.0;
   int symWins = 0, symLosses = 0;
   int accWins = 0, accLosses = 0;
   GetTodayStats(symTodayProfit, symWins, symLosses, accTodayProfit, accWins, accLosses);

   string currency = AccountInfoString(ACCOUNT_CURRENCY);
   if(currency == "USD") currency = "$";
   else if(currency == "EUR") currency = "€";

   // ==============================================================
   // TEXTES DYNAMIQUES SELON LA LANGUE
   // ==============================================================
   string txtHeader       = "";
   string txtAccLabel     = "";
   string txtDailyHeader  = "";
   string txtScoreHeader  = "";
   string txtPairTag      = "";
   string txtAccTag       = "";
   string txtBalance      = "";

   if(InpLanguage == LANG_BILINGUAL)
   {
      txtHeader      = "LIVE P&L";
      txtAccLabel    = "Compte | Account";
      txtDailyHeader = "Jour | Today";
      txtScoreHeader = "Score";
      txtPairTag     = "paire";
      txtAccTag      = "compte";
      txtBalance     = "Balance / Solde :";
   }
   else if(InpLanguage == LANG_EN)
   {
      txtHeader      = "LIVE P&L";
      txtAccLabel    = "Account";
      txtDailyHeader = "Daily Profit";
      txtScoreHeader = "Score";
      txtPairTag     = "pair";
      txtAccTag      = "account";
      txtBalance     = "Balance :";
   }
   else // LANG_FR
   {
      txtHeader      = "LIVE P&L";
      txtAccLabel    = "Compte";
      txtDailyHeader = "Profit du Jour";
      txtScoreHeader = "Score Session";
      txtPairTag     = "paire";
      txtAccTag      = "compte";
      txtBalance     = "Solde Total :";
   }

   // Formatage du Timeframe (ex: PERIOD_M1 -> M1)
   string tfStr = StringSubstr(EnumToString(_Period), 7);
   string symStr = StringFormat("%s • %s", _Symbol, tfStr);

   // ==============================================================
   // EN-TÊTE DU WIDGET
   // ==============================================================
   string headerText = "";
   if(InpScope == SCOPE_ACCOUNT)
   {
      if(InpLanguage == LANG_BILINGUAL)
         headerText = InpShowSymbol ? StringFormat("%s — COMPTE | ACCOUNT %s", symStr, txtHeader) : StringFormat("COMPTE | ACCOUNT %s", txtHeader);
      else if(InpLanguage == LANG_FR)
         headerText = InpShowSymbol ? StringFormat("%s — COMPTE %s", symStr, txtHeader) : StringFormat("COMPTE %s", txtHeader);
      else
         headerText = InpShowSymbol ? StringFormat("%s — ACCOUNT %s", symStr, txtHeader) : StringFormat("ACCOUNT %s", txtHeader);
   }
   else
   {
      headerText = InpShowSymbol ? StringFormat("%s — %s", symStr, txtHeader) : txtHeader;
   }

   // Nettoyer l'ancien label objSymbol s'il existait
   ObjectDelete(0, objSymbol);

   // Dimensions de la boîte
   int boxWidth = (InpScope == SCOPE_BOTH) ? ((InpLanguage == LANG_BILINGUAL) ? 335 : 295)
                                           : ((InpLanguage == LANG_BILINGUAL) ? 260 : 235);

   // 0. FOND DU WIDGET (Créé avant les labels pour garantir l'ordre d'affichage z-order)
   if(ObjectFind(0, objBG) < 0)
   {
      // Si le fond vient d'être créé alors que des textes existaient, les supprimer pour les recréer devant
      ObjectDelete(0, objTitle);
      ObjectDelete(0, objFloating);
      ObjectDelete(0, objAccountFloating);
      ObjectDelete(0, objDailyProfit);
      ObjectDelete(0, objStats);
      ObjectDelete(0, objBalance);

      ObjectCreate(0, objBG, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, objBG, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, objBG, OBJPROP_XDISTANCE, InpXDistance);
      ObjectSetInteger(0, objBG, OBJPROP_YDISTANCE, InpYDistance);
      ObjectSetInteger(0, objBG, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, objBG, OBJPROP_WIDTH, 2);
      ObjectSetInteger(0, objBG, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, objBG, OBJPROP_BACK, false);
   }

   int yOffset = InpYDistance + 10;
   int xOffset = InpXDistance + 14;

   // 1. Titre / En-tête
   SetLabel(objTitle, headerText, xOffset, yOffset, 9, clrGold, true);
   yOffset += 18;

   // 2. GROS CHIFFRE DU P&L FLOTTANT
   if(InpScope == SCOPE_ACCOUNT)
   {
      string fSign = (accFloating > 0.0001) ? "+" : "";
      string floatStr = StringFormat("%s%.2f %s", fSign, accFloating, currency);
      color floatColor = (accFloating > 0.0001) ? clrLime : ((accFloating < -0.0001) ? clrRed : clrSilver);
      SetLabel(objFloating, floatStr, xOffset, yOffset, InpMainFontSize, floatColor, true);
   }
   else // SCOPE_BOTH ou SCOPE_SYMBOL : le gros chiffre est le P&L de la paire
   {
      string floatStr = "";
      color floatColor = clrSilver;
      if(symPosCount == 0)
      {
         floatStr = StringFormat("0.00 %s", currency);
         floatColor = clrSilver;
      }
      else
      {
         string fSign = (symFloating > 0.0001) ? "+" : "";
         floatStr = StringFormat("%s%.2f %s", fSign, symFloating, currency);
         floatColor = (symFloating > 0.0001) ? clrLime : ((symFloating < -0.0001) ? clrRed : clrSilver);
      }
      SetLabel(objFloating, floatStr, xOffset, yOffset, InpMainFontSize, floatColor, true);
   }
   yOffset += (InpMainFontSize + 8);

   // 3. LIGNE P&L DU COMPTE (Uniquement en mode SCOPE_BOTH)
   if(InpScope == SCOPE_BOTH)
   {
      string accSign = (accFloating > 0.0001) ? "+" : "";
      string accFloatStr = StringFormat("%s : %s%.2f %s", txtAccLabel, accSign, accFloating, currency);
      color accFloatColor = (accFloating > 0.0001) ? clrLime : ((accFloating < -0.0001) ? clrRed : clrSilver);
      SetLabel(objAccountFloating, accFloatStr, xOffset, yOffset, 9, accFloatColor, true);
      yOffset += 18;
   }
   else
   {
      ObjectDelete(0, objAccountFloating);
   }

   // 4. PROFIT DU JOUR RÉALISÉ
   if(InpShowDailyProfit)
   {
      string profitStr = "";
      color profitColor = clrSilver;

      if(InpScope == SCOPE_BOTH)
      {
         string signSym = (symTodayProfit > 0.0001) ? "+" : "";
         string signAcc = (accTodayProfit > 0.0001) ? "+" : "";
         profitStr = StringFormat("%s : %s %s%.2f %s · %s %s%.2f %s",
                                  txtDailyHeader,
                                  txtPairTag, signSym, symTodayProfit, currency,
                                  txtAccTag, signAcc, accTodayProfit, currency);
         if(symTodayProfit > 0.0001 || accTodayProfit > 0.0001)
            profitColor = clrMediumSeaGreen;
         else if(symTodayProfit < -0.0001 || accTodayProfit < -0.0001)
            profitColor = clrCoral;
         else
            profitColor = clrSilver;
      }
      else if(InpScope == SCOPE_SYMBOL)
      {
         string signSym = (symTodayProfit > 0.0001) ? "+" : "";
         profitStr = StringFormat("%s (%s) : %s%.2f %s",
                                  txtDailyHeader, txtPairTag, signSym, symTodayProfit, currency);
         profitColor = (symTodayProfit > 0.0001) ? clrMediumSeaGreen : ((symTodayProfit < -0.0001) ? clrCoral : clrSilver);
      }
      else // SCOPE_ACCOUNT
      {
         string signAcc = (accTodayProfit > 0.0001) ? "+" : "";
         profitStr = StringFormat("%s (%s) : %s%.2f %s",
                                  txtDailyHeader, txtAccTag, signAcc, accTodayProfit, currency);
         profitColor = (accTodayProfit > 0.0001) ? clrMediumSeaGreen : ((accTodayProfit < -0.0001) ? clrCoral : clrSilver);
      }

      SetLabel(objDailyProfit, profitStr, xOffset, yOffset, 9, profitColor, true);
      yOffset += 20;
   }
   else ObjectDelete(0, objDailyProfit);

   // 5. STATISTIQUES DE SESSION (Score Wins/Losses & Winrate)
   if(InpShowSessionStats)
   {
      string statsStr = "";

      if(InpScope == SCOPE_BOTH)
      {
         int accTotal = accWins + accLosses;
         double accWinrate = (accTotal > 0) ? ((double)accWins / (double)accTotal) * 100.0 : 0.0;
         statsStr = StringFormat("%s : %s %dW-%dL · %s %dW-%dL (%.0f%%)",
                                 txtScoreHeader,
                                 txtPairTag, symWins, symLosses,
                                 txtAccTag, accWins, accLosses, accWinrate);
      }
      else if(InpScope == SCOPE_SYMBOL)
      {
         int symTotal = symWins + symLosses;
         double symWinrate = (symTotal > 0) ? ((double)symWins / (double)symTotal) * 100.0 : 0.0;
         statsStr = StringFormat("%s (%s) : %dW-%dL (%.0f%%)",
                                 txtScoreHeader, txtPairTag, symWins, symLosses, symWinrate);
      }
      else // SCOPE_ACCOUNT
      {
         int accTotal = accWins + accLosses;
         double accWinrate = (accTotal > 0) ? ((double)accWins / (double)accTotal) * 100.0 : 0.0;
         statsStr = StringFormat("%s (%s) : %dW-%dL (%.0f%%)",
                                 txtScoreHeader, txtAccTag, accWins, accLosses, accWinrate);
      }

      SetLabel(objStats, statsStr, xOffset, yOffset, 9, clrLightGray, false);
      yOffset += 20;
   }
   else ObjectDelete(0, objStats);

   // 6. Solde du compte (Optionnel)
   if(InpShowBalance)
   {
      double balance = AccountInfoDouble(ACCOUNT_BALANCE);
      string balStr = StringFormat("%s %.2f %s", txtBalance, balance, currency);
      SetLabel(objBalance, balStr, xOffset, yOffset, 9, clrDimGray, false);
      yOffset += 20;
   }
   else ObjectDelete(0, objBalance);

   // Mise à jour finale des dimensions et couleurs du fond
   int boxHeight = (yOffset - InpYDistance) + 8;
   ObjectSetInteger(0, objBG, OBJPROP_XSIZE, boxWidth);
   ObjectSetInteger(0, objBG, OBJPROP_YSIZE, boxHeight);
   ObjectSetInteger(0, objBG, OBJPROP_BGCOLOR, InpCardBgColor);
   ObjectSetInteger(0, objBG, OBJPROP_COLOR, InpCardBorderColor);

   ChartRedraw();
}

//+------------------------------------------------------------------+
//| Event Timer                                                      |
//+------------------------------------------------------------------+
void OnTimer()
{
   UpdateDashboard();
}

//+------------------------------------------------------------------+
//| OnCalculate                                                      |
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
   return rates_total;
}
//+------------------------------------------------------------------+
