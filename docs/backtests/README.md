# Backtests — Paolo MT5 Indicators

> **⚠️ Disclaimer / Avertissement** — Historical simulation results for information only. Past performance does not guarantee future results. Not investment advice. / Résultats de simulations historiques, fournis à titre d'information. Les performances passées ne préjugent pas des performances futures. Ce n'est pas un conseil en investissement.

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

These documents report historical backtests of the trading systems displayed by the indicators of this repository. Each system was simulated bar by bar in Python with the **same rules as the MQL5 code**. Read the methodology and limitations below before drawing conclusions.

### 1. Tested indicators

| Indicator | System tested | Report |
|---|---|---|
| Paolo Momentum Explosion | Multi-tier momentum trend system (modes 1280 / 5120 / pyramid, 20480 background & 5120 slope) | [Backtest_Paolo_Momentum_Explosion.md](Backtest_Paolo_Momentum_Explosion.md) |
| Paolo Polarity Double | 2-MA polarity (MA20 vs the 1280 / 5120 cloud) | [Backtest_Paolo_Polarity_Double.md](Backtest_Paolo_Polarity_Double.md) |
| Paolo Polarity Triple | 3-MA polarity (MA20 vs the 320 / 1280 / 5120 cloud), Entry 1 + Entry 2 | [Backtest_Paolo_Polarity_Triple.md](Backtest_Paolo_Polarity_Triple.md) |
| Paolo MA Alignment | Alignment system (strict 80 / 320 / 1280 / 5120 alignment, ribbon with hold) | [Backtest_Paolo_MA_Alignment.md](Backtest_Paolo_MA_Alignment.md) |
| Paolo Polarity + Alignment | POL1-A, POL1-B and POL2 with the macro trend lock, investor mode (gold M1, Bitcoin M1 / M15) | [Backtest_Paolo_Polarity_Alignment.md](Backtest_Paolo_Polarity_Alignment.md) |
| Paolo Cloud Traversal | One trade per 1280 / 5120 trend, stop below the cloud, TP 1 R / 3 R | [Backtest_Paolo_Cloud_Traversal.md](Backtest_Paolo_Cloud_Traversal.md) |
| Paolo Custom RSI | RSI 21 full-cycle arrows, M1 to D1 (results in R) | [Backtest_Paolo_Custom_RSI.md](Backtest_Paolo_Custom_RSI.md) |
| Paolo BBW Compression | Study: compression → expansion, and quality of the other systems' trades after a compression | [Backtest_Paolo_BBW_Compression.md](Backtest_Paolo_BBW_Compression.md) |
| Paolo RVOL Curve | Study: relative volume at entry of the other systems (Bitcoin) | [Backtest_Paolo_RVOL_Curve.md](Backtest_Paolo_RVOL_Curve.md) |

BBW Compression and RVOL Curve give no trade signal: their reports are statistical studies, not trade backtests. The Custom RSI arrows have no built-in stop or exit; the management used is described in its report.

### 2. Data

| Market | Timeframe | Period | Source |
|---|---|---|---|
| Gold (XAUUSD) | M1 | 2009 → Dec 2026 (≈ 6 million bars) | MetaTrader 5 export from a broker (2004-2026 history, used from 2009 because the first years are incomplete) |
| Gold (XAUUSD) | M15 | Jul 2022 → Dec 2026 | MetaTrader 5 export from the same broker |
| Bitcoin (BTCUSD) | M15 | 2012 → 2026 | Bitstamp |
| Bitcoin (BTCUSD) | M1 | 2024 → 2026 | Bitstamp |

H1, H4 and D1 (Custom RSI) are built from the M1 (gold) and M15 (Bitcoin) data. Raw data is **not** published in this repository (data providers' terms of use).

### 3. Methodology

- **Moving averages**: simple moving averages (SMA) on close, same periods as the indicators (5, 20, 80, 320, 1280, 5120, 81920).
- **Entries**: stop order at the breakout of the level frozen after the MA5 / MA20 pullback, filled at `max(open, level)` for a buy (`min` for a sell).
- **Stops**: fixed at entry, tested from the next bar, filled at `min(open, stop)` for a buy (adverse gaps included).
- **Signal exits**: at the close of the signal bar.
- **Position size**: fixed risk per trade (50 $ unless stated otherwise; 100 $ on gold M15), lot rounded **down** to the 0.01 step, minimum lot 0.01; a signal whose computed lot is below 0.01 is **skipped**.
- **Minimum stop distance**: 0.15 % of price (signal skipped below).
- **Costs**: gold 0.35 $ per ounce (100-ounce contract); Bitcoin M1 20 $ per BTC; Bitcoin M15 0.03 % of the traded value.
- **One position at a time per entry type** (E1, D2 and ALI are independent), unless stated otherwise.
- **Reported metrics**: number of trades, % of winning trades, total profit, maximum drawdown (on the closed-trade equity curve), losing years, longest losing streak, best trade as a multiple of risk (R).

### 4. Limitations

- **No slippage** or requotes: orders are assumed filled at the planned price. No swaps / financing costs.
- **Selection bias**: many variants were tested before these were kept. The best results are probably somewhat optimistic for the future.
- **Concentration**: a large share of the profit comes from a few very large trades (up to 30-200 R) and from certain periods (for example 2025-2026 on gold). Missing these trades changes the result a lot.
- **Drawdown measured on closed trades**: the open drawdown during a trade can be larger.
- **Minimum lot**: on gold (≈ 4,000 $) with a 10,000 $ account and 50 $ risk, many signals with a distant stop cannot be taken; results therefore depend on account size and chosen risk.
- **Markets tested**: mainly gold and Bitcoin. On forex and most indices, the trend systems tested during this work were mostly losing.

---

## 🇫🇷 Français

Ces documents présentent les backtests historiques des systèmes de trading affichés par les indicateurs de ce dépôt. Chaque système a été simulé bougie par bougie en Python avec **les mêmes règles que le code MQL5**. Lisez la méthode et les limites ci-dessous avant de tirer des conclusions.

### 1. Indicateurs testés

| Indicateur | Système testé | Document |
|---|---|---|
| Paolo Momentum Explosion | Système de momentum multi-niveaux (modes 1280 / 5120 / pyramide, fond 20480 & pente 5120) | [Backtest_Paolo_Momentum_Explosion.md](Backtest_Paolo_Momentum_Explosion.md) |
| Paolo Polarity Double | Polarité 2 moyennes (MM20 vs nuage 1280 / 5120) | [Backtest_Paolo_Polarity_Double.md](Backtest_Paolo_Polarity_Double.md) |
| Paolo Polarity Triple | Polarité 3 moyennes (MM20 vs nuage 320 / 1280 / 5120), entrée 1 + entrée 2 | [Backtest_Paolo_Polarity_Triple.md](Backtest_Paolo_Polarity_Triple.md) |
| Paolo MA Alignment | Système Alignement (alignement strict 80 / 320 / 1280 / 5120, ruban avec maintien) | [Backtest_Paolo_MA_Alignment.md](Backtest_Paolo_MA_Alignment.md) |
| Paolo Polarity + Alignment | POL1-A, POL1-B et POL2 avec le verrou de tendance longue, mode investisseur (or M1, Bitcoin M1 / M15) | [Backtest_Paolo_Polarity_Alignment.md](Backtest_Paolo_Polarity_Alignment.md) |
| Paolo Cloud Traversal | Un trade par tendance 1280 / 5120, stop sous le nuage, TP 1 R / 3 R | [Backtest_Paolo_Cloud_Traversal.md](Backtest_Paolo_Cloud_Traversal.md) |
| Paolo Custom RSI | Flèches de cycle complet RSI 21, du M1 au D1 (résultats en R) | [Backtest_Paolo_Custom_RSI.md](Backtest_Paolo_Custom_RSI.md) |
| Paolo BBW Compression | Étude : compression → expansion, et qualité des trades des autres systèmes après une compression | [Backtest_Paolo_BBW_Compression.md](Backtest_Paolo_BBW_Compression.md) |
| Paolo RVOL Curve | Étude : volume relatif à l'entrée des autres systèmes (Bitcoin) | [Backtest_Paolo_RVOL_Curve.md](Backtest_Paolo_RVOL_Curve.md) |

BBW Compression et RVOL Curve ne donnent aucun signal de trade : leurs documents sont des études statistiques, pas des backtests de trades. Les flèches du Custom RSI n'ont ni stop ni sortie intégrés ; la gestion utilisée est décrite dans son document.

### 2. Données

| Marché | Unité de temps | Période | Source |
|---|---|---|---|
| Or (XAUUSD) | M1 | 2009 → déc. 2026 (≈ 6 millions de bougies) | Export MetaTrader 5 d'un courtier (historique 2004-2026, utilisé à partir de 2009, premières années incomplètes) |
| Or (XAUUSD) | M15 | juil. 2022 → déc. 2026 | Export MetaTrader 5 du même courtier |
| Bitcoin (BTCUSD) | M15 | 2012 → 2026 | Bitstamp |
| Bitcoin (BTCUSD) | M1 | 2024 → 2026 | Bitstamp |

Les unités H1, H4 et D1 (Custom RSI) sont construites à partir des données M1 (or) et M15 (Bitcoin). Les données brutes ne sont **pas** publiées dans ce dépôt (conditions d'utilisation des fournisseurs).

### 3. Méthode

- **Moyennes** : moyennes mobiles simples (SMA) sur la clôture, mêmes périodes que les indicateurs (5, 20, 80, 320, 1280, 5120, 81920).
- **Entrées** : ordre stop à la cassure du niveau figé après le pullback MM5 / MM20, exécuté au prix `max(ouverture, niveau)` à l'achat (`min` à la vente).
- **Stops** : fixés à l'entrée, testés à partir de la bougie suivante, exécutés au prix `min(ouverture, stop)` à l'achat (gap défavorable pris en compte).
- **Sorties sur signal** : à la clôture de la bougie du signal.
- **Taille de position** : risque fixe par trade (50 $ sauf mention contraire ; 100 $ sur l'or M15), lot arrondi **vers le bas** au pas de 0,01, lot minimum 0,01 ; un signal dont le lot calculé est inférieur à 0,01 est **sauté**.
- **Distance de stop minimale** : 0,15 % du prix (signal sauté en dessous).
- **Frais** : or 0,35 $ par once (contrat de 100 onces) ; Bitcoin M1 20 $ par BTC ; Bitcoin M15 0,03 % de la valeur.
- **Une position à la fois par entrée** (E1, D2, ALI indépendantes), sauf mention contraire.
- **Indicateurs de résultat** : nombre de trades, % de trades gagnants, gain total, baisse maximale (drawdown sur la courbe des trades clôturés), années perdantes, plus longue série de pertes, meilleur trade en multiple du risque (R).

### 4. Limites

- **Pas de glissement** (slippage) ni de requote : les ordres sont supposés exécutés au prix prévu. Pas de swaps / frais de financement.
- **Biais de sélection** : de nombreuses variantes ont été testées avant de retenir celles-ci. Les meilleurs résultats sont probablement un peu optimistes pour le futur.
- **Concentration** : une grande partie du gain vient de quelques très gros trades (jusqu'à 30-200 R) et de certaines périodes (par exemple 2025-2026 sur l'or). Rater ces trades change fortement le résultat.
- **Baisse calculée sur trades clôturés** : la baisse latente pendant un trade peut être plus forte.
- **Lot minimum** : sur l'or (≈ 4 000 $) avec un compte de 10 000 $ et 50 $ de risque, beaucoup de signaux à stop lointain sont impossibles ; les résultats dépendent donc de la taille du compte et du risque choisi.
- **Marchés testés** : or et Bitcoin principalement. Sur le forex et la plupart des indices, les systèmes de tendance testés au cours de ce travail étaient le plus souvent perdants.
