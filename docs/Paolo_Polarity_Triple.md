# ⚡ Paolo Polarity Triple (MT5)

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

An institutional trend-following indicator based on a 3-Moving-Average suite (`320` intermediate + `1280` / `5120` cloud) and short-term execution MAs (`5` / `20`).

### ⚙️ Complete Parameters & Defaults

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `InpLanguage` | `ENUM_APP_LANG` | `LANG_AUTO` | Auto-detect, English, or Français |
| `InpPeriodFast` | `int` | `5` | Fast MA period (5) |
| `InpPeriodSlow` | `int` | `20` | Slow MA period (20) |
| `InpPeriodIntermediate` | `int` | `320` | Période MM Intermédiaire / Intermediate MA (320) |
| `InpPeriodCloud1` | `int` | `1280` | Cloud 1 MA period (1280) |
| `InpPeriodCloud2` | `int` | `5120` | Cloud 2 MA period (5120) |
| `InpAppliedPrice` | `ENUM_APPLIED_PRICE` | `PRICE_CLOSE` | Price applied to all moving averages |
| `InpDirectionMode`| `ENUM_TRADE_DIR` | `DIR_BOTH` | Allowed trade direction (`DIR_BOTH`, `DIR_BUY_ONLY`, `DIR_SELL_ONLY`) |
| `InpEnableEntry1` | `bool` | `true` | Enable Entry 1 (Polarity entry) |
| `InpEnableEntry2` | `bool` | `true` | Enable Entry 2 (In-trend cloud alignment cross) |
| `InpMinSLPercent` | `double` | `0.15` | Minimum SL distance required (% of price, default 0.15%) |
| `InpStopMode` | `ENUM_STOP_MODE` | `STOP_POLARITY_EXTREME` | Stop loss calculation mode |
| `InpBufferSLPoints`| `int` | `0` | Additional buffer points added to SL (default 0) |
| `InpUsePartial` | `bool` | `true` | Enable partial take profit (TP1) |
| `InpTP1_Ratio` | `double` | `1.0` | Risk/Reward ratio for TP1 (1:1 R/R) |
| `InpTP1_Percent` | `double` | `50.0` | Percentage of position closed at TP1 (50%) |
| `InpFilterMode` | `enum` | `FILTER_AUTO` | MA 81920 trend filter: Auto (M1 only), On, Off |
| `InpFilterSource` | `enum` | `FILTSRC_HYBRID` | Filter based on: MA 5120, close, or hybrid 20480/81920 cloud (inside the cloud: close, MA 1280 and MA 5120 slope must agree) |
| `InpCloudMA` | `int` | `20480` | Hybrid cloud MA |
| `InpHybridSlope` | `int` | `1280` | MA 5120 slope lookback (bars) |
| `InpEnableAlerts` | `bool` | `true` | Sound and pop-up alerts on closed bars |
| `InpEnablePush` | `bool` | `false` | Mobile push notifications |

### 📈 Complete Trading Rules

1. **Polarity**:
   * **Bullish (+1)**: `MM20 > max(MM320, max(MM1280, MM5120))`. Ribbon turns green.
   * **Bearish (-1)**: `MM20 < min(MM320, min(MM1280, MM5120))`. Ribbon turns red.
   * **Between boundaries**: Retains prior polarity state.
2. **Polarity Extreme & Fixed Stop Loss**:
   * During a bearish regime, the indicator records the lowest low reached. During a bullish regime, the highest high.
   * Upon polarity reversal, the extreme of the prior regime becomes the **fixed stop loss** for trades in the new polarity.
3. **Execution Mechanism**:
   * Active only when both `MM5 > top` and `MM20 > top` for buys (or `< bot` for sells).
   * Phase 1: While `MM5 > MM20`, the indicator tracks the highest high (`level`).
   * Phase 2: When `MM5` crosses back below `MM20` (pullback), `level` is locked.
   * Phase 3: A stop order breakout executes at `max(open, level)` when price breaks above `level`.
4. **Entry 1 & Entry 2**:
   * **Entry 1**: First valid breakout of the polarity regime (max 1 per cycle). Plotted as `▲` (buy) or `▼` (sell).
   * **Entry 2**: Authorized ONLY if MA 1280 crosses MA 5120 **during** the current polarity. Plotted as `◆`.
5. **Final Exit**:
   * Executed upon polarity flip when `MM20` crosses the opposite cloud boundary.
6. **Partial TP1**:
   * 50% partial exit at 1:1 R/R, remainder trails until polarity reversal or stop loss.
7. **Recommended Markets**:
   * **Recommended**: Cryptocurrencies (BTCUSD, ETHUSD) and Gold (XAUUSD).
   * **Not recommended**: Forex and ranging equity indices.
   * **Optimal Timeframes**: M15 and M1.

---

## 🇫🇷 Français

Indicateur institutionnel de suivi de tendance basé sur un système à 3 moyennes mobiles (`320` intermédiaire + nuage `1280` / `5120`) et des moyennes d'exécution courtes (`5` / `20`).

### ⚙️ Tableau Exhaustif des Paramètres

| Paramètre | Type | Défaut | Description |
| :--- | :--- | :--- | :--- |
| `InpLanguage` | `ENUM_APP_LANG` | `LANG_AUTO` | Détection automatique, English ou Français |
| `InpPeriodFast` | `int` | `5` | Période de la moyenne rapide (5) |
| `InpPeriodSlow` | `int` | `20` | Période de la moyenne lente (20) |
| `InpPeriodIntermediate` | `int` | `320` | Période MM Intermédiaire / Intermediate MA (320) |
| `InpPeriodCloud1` | `int` | `1280` | Période de la première moyenne du nuage (1280) |
| `InpPeriodCloud2` | `int` | `5120` | Période de la deuxième moyenne du nuage (5120) |
| `InpAppliedPrice` | `ENUM_APPLIED_PRICE` | `PRICE_CLOSE` | Prix appliqué au calcul des moyennes |
| `InpDirectionMode`| `ENUM_TRADE_DIR` | `DIR_BOTH` | Sens autorisé (`DIR_BOTH`, `DIR_BUY_ONLY`, `DIR_SELL_ONLY`) |
| `InpEnableEntry1` | `bool` | `true` | Activer l'Entrée 1 (Polarité) |
| `InpEnableEntry2` | `bool` | `true` | Activer l'Entrée 2 (Alignement du nuage) |
| `InpMinSLPercent` | `double` | `0.15` | Distance minimale de SL requise (% du prix, défaut 0.15%) |
| `InpStopMode` | `ENUM_STOP_MODE` | `STOP_POLARITY_EXTREME` | Mode de calcul du stop loss |
| `InpBufferSLPoints`| `int` | `0` | Marge ajoutée au stop loss en points (défaut 0) |
| `InpUsePartial` | `bool` | `true` | Activer la prise de bénéfice partielle (TP1) |
| `InpTP1_Ratio` | `double` | `1.0` | Ratio Risque/Rendement du TP1 (1:1 R/R) |
| `InpTP1_Percent` | `double` | `50.0` | Pourcentage de position clôturé au TP1 (50%) |
| `InpFilterMode` | `enum` | `FILTER_AUTO` | Filtre de tendance MM81920 : Auto (M1 uniquement), Actif, Désactivé |
| `InpFilterSource` | `enum` | `FILTSRC_HYBRID` | Filtre basé sur : MM5120, clôture, ou cloud hybride 20480/81920 (dans le cloud : clôture, MM1280 et pente de la MM5120 doivent être d'accord) |
| `InpCloudMA` | `int` | `20480` | MM du cloud hybride |
| `InpHybridSlope` | `int` | `1280` | Pente de la MM5120 (bougies) |
| `InpEnableAlerts` | `bool` | `true` | Alertes sonores et pop-up sur bougie fermée |
| `InpEnablePush` | `bool` | `false` | Notifications push sur smartphone |

### 📈 Règles Complètes Validées par Backtest

1. **Polarité** :
   * **Acheteuse (+1)** : `MM20 > max(MM320, max(MM1280, MM5120))`. Ruban vert.
   * **Vendeuse (-1)** : `MM20 < min(MM320, min(MM1280, MM5120))`. Ruban rouge.
   * **Entre les bornes** : La polarité reste inchangée.
2. **Extrême de Polarité & Stop Loss Fixe** :
   * En polarité vendeuse, le plus bas absolu est mémorisé. En polarité acheteuse, le plus haut absolu.
   * À l'inversion de polarité, l'extrême du cycle précédent devient le **stop loss fixe** de tous les trades du nouveau cycle.
3. **Mécanisme d'Entrée par Pullback** :
   * Actif uniquement si `MM5 > top` et `MM20 > top` à l'achat (ou `< bot` à la vente).
   * Phase 1 : Tant que `MM5 > MM20`, le plus haut (`niveau`) est suivi.
   * Phase 2 : Quand `MM5 <= MM20` (pullback), `niveau` est figé.
   * Phase 3 : Entrée au marché au prix `max(open, niveau)` dès que `high >= niveau`.
4. **Entrée 1 & Entrée 2** :
   * **Entrée 1** : Première cassure validée du cycle. Flèches `▲` (vert) ou `▼` (rouge).
   * **Entrée 2** : Autorisée uniquement après croisement MM1280 / MM5120 survenu **pendant** la polarité. Flèches losanges `◆`.
5. **Sortie Finale** :
   * Clôture intégrale lors du retournement de polarité (`MM20` franchissant la borne opposée du nuage).
6. **Gestion des Sorties & Tracé Graphique** :
   * **Ligne de Stop** : S'étend dynamiquement de l'entrée jusqu'à la bougie de sortie (stop touché ou changement de polarité).
   * **Marqueurs** : Affichage clair des points d'entrée, des stop loss touchés et des TP1 atteints.
7. **Marchés Conseillés** :
   * **Recommandés** : Cryptos (BTCUSD, ETHUSD) et Or (XAUUSD).
   * **Déconseillés** : Forex et la majorité des indices boursiers.
   * **Unités de temps** : M15 et M1.

---

## ⚠️ Disclaimer / Avertissement Légal
Les règles et résultats présentés sont issus de backtests quantitatifs rigoureux. Les performances passées ne préjugent pas des performances futures. Cet indicateur est un outil d'aide à la décision technique et ne constitue en aucun cas un conseil en investissement.


---
📈 Backtest : [résultats historiques / historical results](backtests/Backtest_Paolo_Polarity_Triple.md)
