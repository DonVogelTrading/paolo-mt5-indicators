# 🤖 Paolo MA Alignment EA

[🇬🇧 English](#-english) | [🇫🇷 Français](#-français)

---

## 🇬🇧 English

### 1. Presentation
**Paolo MA Alignment EA** is an automated Expert Advisor executing the **Strict Alignment + Trailing Stop** trend strategy powered by the shared quantitative calculation engine `MAAlignmentEngine.mqh`.

The EA strictly delegates all signal determination, pullback breakout detection, and trailing calculation to the engine. It handles broker-level order placements (`BUY_STOP` / `SELL_STOP`), automatic stop-loss tracking (`PositionModify`), risk-managed position sizing, and maximum daily loss protection.

---

### 2. Strategy Logic & Trade Lifecycle

1. **Alignment Verification**:
   - Requires alignment of `MA320 > MA1280 > MA5120` (and `MA5120 > MA20480 > MA81920` when background trend filter is active).
2. **Setup Arming**:
   - Follows extreme high while `MA80 > MA320`.
   - On the first pullback of `MA80` crossing below `MA320`, the peak level is frozen and an order is armed.
   - When `MA80` crosses back above `MA320`, a pending Stop Order is placed at the breakout level with initial SL on the previous bar's `MA5120` (enforcing a minimum 0.15% risk distance).
3. **Execution & Trailing**:
   - Order executes upon breakout (`high > level`).
   - On every subsequent pullback of `MA80` below `MA320`, the trough low is recorded.
   - When price breaks above the intermediate peak, the SL is automatically trailed to the pullback trough.
4. **Safety Exit**:
   - Closes market position immediately if `MA1280` recrosses against `MA5120`.

---

### 3. Parameters

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `InpMA1` | `int` | `80` | Moving Average 1 period |
| `InpMA2` | `int` | `320` | Moving Average 2 period |
| `InpMA3` | `int` | `1280` | Moving Average 3 period |
| `InpMA4` | `int` | `5120` | Moving Average 4 period |
| `InpCloudMA` | `int` | `20480` | Background MA 1 period |
| `InpFilterMA`| `int` | `81920` | Background MA 2 period |
| `InpUseBackground` | `bool` | `true` | Background filter: MA4 > MA20480 > MA81920 |
| `InpEngineMode` | `enum` | `MAA_MODE_TRAIL` | Engine execution mode (Strict Alignment with Trailing Stop) |
| `InpUseTrailing` | `bool` | `true` | Trailing stop on MA1/MA2 pullbacks |
| `InpUseSecurity` | `bool` | `true` | Safety exit on MA3/MA4 crossover |
| `InpMinSLPercent` | `double` | `0.15` | Minimum initial SL distance (% of entry price) |
| `InpDirection` | `enum` | `DIR_BOTH` | `Both`, `Buy only`, `Sell only` |
| `InpMaxSlipPoints`| `int` | `50` | Maximum slippage for missed market entry |
| `InpMagicNumber` | `ulong` | `20261222`| EA identifier |
| `InpRiskMode` | `enum` | `Fixed` | Risk calculation mode (Fixed currency or % of balance) |
| `InpRisk` | `double` | `50.0` | Monetary amount or percentage per trade |
| `InpMaxSpreadPoints` | `int` | `0` | Max spread allowed in points (0 = disabled) |
| `InpMaxDailyLoss`| `double` | `0.0` | Max daily loss in account currency (0 = disabled) |
| `InpMaxOpenTrades` | `int` | `1` | Max concurrent open positions (default 1) |

---

### 4. Recommendations & Best Practices

- **Recommended Market**: Gold (XAUUSD) M1 timeframe.
- **Testing**: Run comprehensive backtests in the MT5 Strategy Tester (`Every tick based on real ticks`) before live deployment.
- **Risk Management**: Keep risk per trade between 0.5% and 1% of balance.

---

## 🇫🇷 Français

### 1. Présentation
**Paolo MA Alignment EA** est un Expert Advisor automatisant la stratégie de tendance **Alignement strict + trailing stop**, s'appuyant sur le moteur de calcul quantitatif partagé `MAAlignmentEngine.mqh`.

L'EA délègue l'intégralité de la logique décisionnelle au moteur. Il se charge de la gestion des ordres (`BUY_STOP` / `SELL_STOP`), du déplacement automatique du stop loss (`PositionModify`), du dimensionnement du risque par position et de la protection contre les pertes journalières.

---

### 2. Logique & Cycle de Vie des Trades

1. **Vérification de l'alignement** :
   - Exige l'alignement `MM320 > MM1280 > MM5120` (et `MM5120 > MM20480 > MM81920` si le filtre de fond est activé).
2. **Armement du setup** :
   - Suit le sommet tant que `MM80 > MM320`.
   - Au premier pullback de la `MM80` sous la `MM320`, le niveau haut est figé et armé.
   - Dès que la `MM80` repasse au-dessus de la `MM320`, un ordre stop en attente est placé sur le niveau de cassure avec stop initial sur la `MM5120` précédente (élargi à 0,15 % minimum).
3. **Exécution & Trailing** :
   - Entrée déclenchée à la cassure du niveau (`high > level`).
   - À chaque pullback ultérieur de la `MM80` sous la `MM320`, le creux est enregistré.
   - Lorsque le cours dépasse le sommet intermédiaire, le stop est automatiquement avancé sur le creux du pullback.
4. **Sortie de sécurité** :
   - Clôture immédiate au marché si la `MM1280` recroise la `MM5120` en sens inverse.

---

### 3. Paramètres Principaux

| Paramètre | Type | Valeur par défaut | Description |
| :--- | :--- | :--- | :--- |
| `InpMA1`..`InpMA4` | `int` | `80`, `320`, `1280`, `5120` | Périodes des moyennes de l'alignement |
| `InpCloudMA` / `FilterMA` | `int` | `20480` / `81920` | Moyennes de tendance de fond |
| `InpUseBackground` | `bool` | `true` | Validation du fond MM4 > MM20480 > MM81920 |
| `InpEngineMode` | `enum` | `MAA_MODE_TRAIL` | Mode du moteur (Alignement strict avec trailing stop) |
| `InpUseTrailing` | `bool` | `true` | Trailing stop sur pullbacks MM1/MM2 |
| `InpUseSecurity` | `bool` | `true` | Clôture de sécurité sur croisement inverse MM3/MM4 |
| `InpMinSLPercent` | `double` | `0.15` | Distance minimale du SL initial (% du prix) |
| `InpDirection` | `enum` | `DIR_BOTH` | `Les 2 sens`, `Achat uniquement`, `Vente uniquement` |
| `InpRiskMode` | `enum` | `Montant fixe` | Calcul du risque (Montant fixe ou % du solde) |
| `InpRisk` | `double` | `50.0` | Risque par position (en devise ou en %) |
| `InpMaxOpenTrades` | `int` | `1` | Nombre maximal de positions simultanées (1 par défaut) |
| `InpMaxDailyLoss` | `double` | `0.0` | Seuil de perte max par jour (0 = désactivé) |

---

### 4. Conseils d'Utilisation

- **Actif & Unité de temps** : Conçu et optimisé pour l'Or (XAUUSD) en M1.
- **Validation** : Valider systématiquement dans le Testeur de stratégie MT5 en mode « Chaque tick basé sur des ticks réels ».
- **Gestion du capital** : Maintenir un risque par trade adapté (0,5 % à 1 % max par position).
