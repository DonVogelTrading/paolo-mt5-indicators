# 🤖 Paolo Momentum Explosion EA

[🇬🇧 English](#english) | [🇫🇷 Français](#français)

---

<a name="français"></a>
## 🇫🇷 Français

### Vue d'ensemble
L'Expert Advisor **Paolo Momentum Explosion EA** automatise l'exécution des signaux de la stratégie Momentum Explosion via le moteur partagé `MomentumExplosionEngine.mqh`.

Il gère les ordres en attente Stop (`BUY_STOP` / `SELL_STOP`), le dimensionnement asymétrique du risque Tendance vs Contre-Tendance, le trailing stop dynamique par pullbacks, la clôture d'urgence de sécurité sur croisement inverse, ainsi que des garde-fous stricts (spread, perte journalière maximale, contrôle du lot minimum).

---

### Paramètres d'Entrée

| Paramètre | Défaut | Description |
|---|---|---|
| `InpMAFast` | 5 | MM du pullback rapide |
| `InpMA20` | 20 | MM du pullback lente et 1re MM de l'alignement |
| `InpMA80` | 80 | MM 80 |
| `InpMA320` | 320 | MM 320 |
| `InpMA1280` | 1280 | MM 1280 |
| `InpMA5120` | 5120 | MM 5120 |
| `InpMA20480` | 20480 | MM de fond intermédiaire |
| `InpMA81920` | 81920 | MM de fond macro |
| `InpEntryMode` | `ME_ENTRY_5MA` | Mode d'entrée (`ME_ENTRY_5MA` = 5 MM pullback 5/20, `ME_ENTRY_4MA` = 4 MM pullback 20/80) |
| `InpUse20480` | `true` | Filtre de fond à 3 moyennes (5120 / 20480 / 81920) |
| `InpUseSlope5120` | `true` | Filtre de pente 24h sur MM 5120 |
| `InpSlopeBars` | 1440 | Période de calcul de la pente (1440 bougies en M1 = 24h) |
| `InpAllowCounter` | `false` | Autoriser les signaux en contre-tendance (déconseillé au backtest) |
| `InpDirection` | `DIR_BOTH` | Sens de trading autorisé (`DIR_BOTH`, `DIR_BUY_ONLY`, `DIR_SELL_ONLY`) |
| `InpMaxSlipRiskPct` | 25.0 | Glissement maximal autorisé en % du risque SL (0 = illimité). Exemple : stop à 80 $ du niveau, 25 % → entrée marché refusée si le prix est à plus de 20 $ au-delà du niveau. Réglage conseillé à 25 % pour rester fidèle au backtest. |
| `InpMaxSlipPoints` | 0 | Glissement maximal en points pour entrée directe (0 = illimité) |
| `InpMode` | `ME_MODE_1280` | Mode de gestion (`ME_MODE_1280`, `ME_MODE_5120`, `ME_MODE_PYRAMID`). Pour activer le pyramidage : `InpMode` = `ME_MODE_PYRAMID` (2 positions max par défaut, ajouts à 0,5 du risque). |
| `InpMaxPyramid` | 2 | Nombre maximal de positions en mode pyramidage |
| `InpPyramidRiskFactor` | 0.5 | Facteur multiplicateur de risque pour les ajouts en pyramidage (0.1 à 1.0) |
| `InpMinSLPercent` | 0.15 | Élargissement de sécurité du stop minimum (% du cours) |
| `InpAutoPairs` | `true` | Sélection automatique des paires de trailing et de sécurité selon le mode |
| `InpUseTrailing` | `true` | Trailing stop dynamique sur pullbacks successifs |
| `InpUseSecurity` | `true` | Sortie de sécurité au marché lors du croisement inverse des MM |
| `InpMagicNumber` | 20261224 | Numéro magique propre à l'EA |
| `InpRiskMode` | `RISK_FIXED_AMOUNT` | Mode de calcul du risque (Montant fixe ou % du solde) |
| `InpRiskTrend` | 50.0 | Risque par trade en Tendance (devises ou %) |
| `InpRiskCounter` | 25.0 | Risque par trade en Contre-Tendance (plafonné à InpRiskTrend) |
| `InpMaxSpreadPoints` | 0 | Spread maximal autorisé (points, 0 = illimité) |
| `InpMaxDailyLoss` | 0.0 | Perte journalière maximale autorisée avant coupure du trading (0 = désactivé) |
| `InpShowPanel` | `true` | Panneau télémétrique en commentaire sur le graphique |
| `InpShowIndicator` | `true` | Afficher automatiquement l'indicateur dans le testeur de stratégie et sur le graphique |
| `InpDebugExport` | `false` | Export de tous les trades et signaux vers `MomentumExplosion_signals.csv` |

---

### Règles de Gestion & Exécution
1. **Dimensionnement du Risque** : Le volume en lots est calculé dynamiquement d'après la distance en points au Stop Loss initial et la valeur du tick. Si le lot minimum du courtier dépasse de plus de 20 % le risque demandé, l'ordre est rejeté pour protéger le compte.
2. **Ordres Stop & Rattrapage** : Dès qu'un niveau est armé, un ordre stop (`BUY_STOP` / `SELL_STOP`) est émis. Si une bougie franchit directement le niveau, une entrée au marché est exécutée sous réserve de tolérance de glissement (`InpMaxSlipPoints`). L'ordre est immédiatement annulé si le cours se trouve déjà au-delà du stop loss prévu.
3. **Protection des Modifications de Stop** : Le trailing stop ne déplace le stop loss que pour sécuriser les gains (dans le sens réducteur de risque) et vérifie la distance minimale (`SYMBOL_TRADE_STOPS_LEVEL`).

---

<a name="english"></a>
## 🇬🇧 English

### Overview
**Paolo Momentum Explosion EA** automates the execution of the Momentum Explosion strategy using the shared `MomentumExplosionEngine.mqh` architecture.

It manages pending stop orders, asymmetric risk sizing (Trend vs Counter-trend), multi-step pullback trailing stop adjustments, crossover safety market exits, and institutional safeguards (spread filter, daily loss cutoff, lot size sanity checks).

---

### Core Execution Features
- **Visual Strategy Tester Integration**: Automatic attachment of `Paolo_Momentum_Explosion` in a subwindow during visual backtesting (`InpShowIndicator = true`).
- **Asymmetric Risk Management**: Dedicated risk inputs for Trend setups (`InpRiskTrend`, default 50) and Counter setups (`InpRiskCounter`, default 25).
- **Multi-Position Capability**: Clean handling of single-position mode (`ME_STOP_1280` / `ME_STOP_MID`) and multi-position cycle mode (`ME_STOP_5120` up to `InpMaxOpenTrades`).
- **Safety Exits**: Immediate closure when the intermediate safety moving average crossover occurs against the open trade.
- **CSV Logging**: Real-time signal and trade telemetry exported to `MomentumExplosion_signals.csv`.
