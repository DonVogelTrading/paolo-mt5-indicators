# 🤖 Paolo Custom RSI EA

[🇬🇧 English](#-english) | [🇫🇷 Français](#-français)

---

## 🇬🇧 English

### 1. Presentation
**Paolo Custom RSI EA** is an automated Expert Advisor designed to trade the full-cycle breakout/breakdown signals from the **Paolo Custom RSI** indicator, powered by the modular quantitative calculation engine `RSICycleEngine.mqh`.

The EA executes market positions at the open of the bar immediately following a confirmed signal, managing protective stop losses based on cycle extremes, dynamic position sizing, and automated risk safeguards.

---

### 2. Strategy Rules & Execution Mechanics

1. **Cycle State Machine & Signal Generation**:
   - **Buy Breakout**: Triggered when RSI enters Overbought (`>= 70`) after completing a full cycle from Oversold (`<= 30`). Repeated visits to overbought without a prior visit to oversold are filtered out.
   - **Sell Breakdown**: Triggered when RSI enters Oversold (`<= 30`) after completing a full cycle from Overbought (`>= 70`).
2. **Cycle Extreme Stop Loss**:
   - For Buy trades, the initial stop loss is anchored to the lowest low tracked since the originating oversold cycle.
   - For Sell trades, the initial stop loss is anchored to the highest high tracked since the originating overbought cycle.
   - If the stop distance is less than `InpMinSLPercent` (0.15% by default), the stop is widened to the minimum distance.
3. **Exit Modes (`InpExitMode`)**:
   - `EXIT_OPPOSITE` (default): Closes the active position on an opposite full-cycle signal. If the opposite direction is enabled, an immediate reverse trade is opened with its own cycle stop.
   - `EXIT_RSI_MID`: Closes the trade at bar close when the RSI crosses back over the 50 midline (`RSI < 50` for Buy, `RSI > 50` for Sell).
4. **Filters**:
   - **Trend MA Filter**: When enabled, Buys require `Close > TrendMA` and Sells require `Close < TrendMA` (e.g. 320 SMA).
   - **Background Filter**: When enabled, Buys require `MA5120 > MA81920` and Sells require `MA5120 < MA81920`.

---

### 3. Parameters

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `InpRSIPeriod` | `int` | `21` | RSI calculation period |
| `InpRSIAppliedPrice` | `enum` | `PRICE_CLOSE` | Applied price for RSI |
| `InpLevelOverbought` | `double` | `70.0` | Overbought threshold |
| `InpLevelOversold` | `double` | `30.0` | Oversold threshold |
| `InpLevelMid` | `double` | `50.0` | Midline threshold |
| `InpDirection` | `enum` | `DIR_BUY_ONLY` | Allowed direction: `Buy only` (default), `Both`, `Sell only` |
| `InpMinTimeframe` | `enum` | `PERIOD_H4` | Minimum timeframe allowed for automated order execution |
| `InpAllowLowerTF` | `bool` | `false` | Allow execution on lower timeframes for backtesting/experimentation |
| `InpExitMode` | `enum` | `EXIT_OPPOSITE` | `Opposite signal` or `RSI crosses 50` |
| `InpMinSLPercent` | `double` | `0.15` | Minimum initial SL distance (% of entry price) |
| `InpUseTrendFilter` | `bool` | `false` | Enable Trend MA filter |
| `InpTrendMAPeriod` | `int` | `320` | Trend MA period |
| `InpTrendMAMethod` | `enum` | `MODE_SMA` | Trend MA calculation method |
| `InpUseBackground` | `bool` | `false` | Enable MA5120 / MA81920 background filter |
| `InpBgFast` / `InpBgSlow` | `int` | `5120` / `81920` | Background MA periods |
| `InpMagicNumber` | `ulong` | `20261223` | EA identifier |
| `InpRiskMode` | `enum` | `Fixed amount` | Fixed currency amount or % of balance |
| `InpRisk` | `double` | `50.0` | Risk amount or percentage per trade |
| `InpMaxSlipPoints` | `int` | `0` | Max allowed entry slippage in points (0 = unlimited) |
| `InpMaxSpreadPoints` | `int` | `0` | Max spread allowed (0 = disabled) |
| `InpMaxDailyLoss` | `double` | `0.0` | Maximum daily loss safeguard (0 = disabled) |
| `InpMaxOpenTrades` | `int` | `1` | Maximum concurrent positions |

---

### 4. Recommendations & Timeframe Suitability

- **Designed for H4, Daily, and Weekly**: Full-cycle RSI breakouts represent macro momentum shifts. The strategy is designed primarily for **H4, D1, and W1** charts in **Buy only** mode.
- **Lower Timeframes Discouraged**: Intraday timeframes (M1 through H1) experience frequent oscillatory swings, producing false breakouts and excessive noise. The EA includes a built-in timeframe guard (`InpMinTimeframe = PERIOD_H4`) that blocks order placement unless explicitly enabled via `InpAllowLowerTF`.
- **Validation First**: Always run thorough backtests in the MT5 Strategy Tester (`Every tick based on real ticks`) across representative historical periods before deploying live.
- **Risk Management**: Keep your risk per position between 0.5% and 1% of account balance.

---

## 🇫🇷 Français

### 1. Présentation
**Paolo Custom RSI EA** est un Expert Advisor automatisant les signaux de cassure en cycle complet issus de l'indicateur **Paolo Custom RSI**, s'appuyant sur le moteur quantitatif modulaire `RSICycleEngine.mqh`.

L'EA exécute les ordres au marché dès l'ouverture de la bougie suivant un signal confirmé, positionne un stop loss protecteur ancré sur les extrêmes du cycle, adapte la taille des lots au risque défini et applique des sécurités strictes.

---

### 2. Règles de la Stratégie & Exécution

1. **Machine d'état du cycle & Détection des signaux** :
   - **Signal d'achat** : Déclenché lorsque le RSI entre en Surachat (`>= 70`) après avoir accompli un cycle complet depuis la Survente (`<= 30`). Les retours consécutifs en surachat sans visite préalable de la survente sont ignorés.
   - **Signal de vente** : Déclenché lorsque le RSI entre en Survente (`<= 30`) après un cycle complet depuis le Surachat (`>= 70`).
2. **Stop Loss sur Extrême de Cycle** :
   - À l'achat, le stop loss initial est placé sur le plus bas atteint depuis l'entrée d'origine en survente.
   - À la vente, le stop loss initial est placé sur le plus haut atteint depuis l'entrée d'origine en surachat.
   - Si la distance du stop est inférieure à `InpMinSLPercent` (0,15 % par défaut), le stop est automatiquement élargi à cette distance minimale.
3. **Modes de Sortie (`InpExitMode`)** :
   - `EXIT_OPPOSITE` (défaut) : Clôture la position active au signal de cycle opposé. Si le sens inverse est autorisé, une nouvelle position inverse est immédiatement ouverte avec son propre stop.
   - `EXIT_RSI_MID` : Clôture à la fermeture de bougie dès que le RSI repasse la médiane 50 (`RSI < 50` à l'achat, `RSI > 50` à la vente).
4. **Filtres Optionnels** :
   - **Filtre de Tendance MM** : Clôture au-dessus de la MM pour acheter, au-dessous pour vendre (ex. SMA 320).
   - **Filtre de Fond** : `MM5120 > MM81920` pour acheter, `MM5120 < MM81920` pour vendre.

---

### 3. Paramètres Principaux

| Paramètre | Type | Valeur par défaut | Description |
| :--- | :--- | :--- | :--- |
| `InpRSIPeriod` | `int` | `21` | Période de calcul du RSI |
| `InpLevelOverbought` / `Oversold` | `double` | `70.0` / `30.0` | Seuils de surachat et survente |
| `InpLevelMid` | `double` | `50.0` | Seuil médian |
| `InpDirection` | `enum` | `Achat uniquement` | Sens autorisé : `Achat uniquement` (défaut), `Les 2 sens`, `Vente uniquement` |
| `InpMinTimeframe` | `enum` | `PERIOD_H4` | Unité de temps minimale autorisée pour passer des ordres |
| `InpAllowLowerTF` | `bool` | `false` | Autoriser l'exécution sur les petites UT (pour tests/recherche) |
| `InpExitMode` | `enum` | `Signal inverse` | `Signal inverse` ou `RSI repasse 50` |
| `InpMinSLPercent` | `double` | `0.15` | Distance minimale du SL (% du prix) |
| `InpUseTrendFilter` | `bool` | `false` | Activer le filtre de tendance MM |
| `InpTrendMAPeriod` | `int` | `320` | Période de la MM de tendance |
| `InpUseBackground` | `bool` | `false` | Activer le filtre de fond MM5120 / MM81920 |
| `InpMagicNumber` | `ulong` | `20261223` | Identifiant de l'EA |
| `InpRiskMode` | `enum` | `Montant fixe` | Montant fixe ou % du solde |
| `InpRisk` | `double` | `50.0` | Risque par position |
| `InpMaxSlipPoints` | `int` | `0` | Glissement max entrée en points (0 = illimité) |
| `InpMaxSpreadPoints` | `int` | `0` | Spread maximal autorisé (points, 0 = désactivé) |
| `InpMaxOpenTrades` | `int` | `1` | Nombre maximal de positions simultanées |
| `InpMaxDailyLoss` | `double` | `0.0` | Perte journalière maximale autorisée |

---

### 4. Conseils d'Utilisation & Unités de Temps

- **Conçu pour H4, Daily et Weekly** : Les signaux de cycle complet RSI traduisent des retournements de momentum de fond. La stratégie est optimisée pour les unités de temps **H4, Daily et Weekly** à l'**achat uniquement**.
- **Petites unités de temps déconseillées** : Sur les petites unités de temps (M1 à H1), les allers-retours rapides du RSI génèrent du bruit et des signaux trop fréquents. L'EA intègre un garde-fou (`InpMinTimeframe = PERIOD_H4`) bloquant la prise d'ordre sur les petites UT, sauf autorisation explicite via `InpAllowLowerTF`.
- **Testeur MT5 en priorité** : Valider les réglages dans le Testeur de stratégie MT5 en mode « Chaque tick basé sur des ticks réels » avant toute utilisation en réel.
- **Gestion du risque** : Conserver un risque adapté par position (0,5 % à 1 % max du capital).
