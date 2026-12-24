# ⚡ Paolo MT5 Quantitative Indicators Suite

![Platform](https://img.shields.io/badge/Platform-MetaTrader%205-blue.svg)
![Language](https://img.shields.io/badge/Language-MQL5-orange.svg)
![License](https://img.shields.io/badge/License-MIT-purple.svg)
![Author](https://img.shields.io/badge/Author-DonVogel%20Trading-gold.svg)

> **⚠️ Disclaimer / Avertissement** — Educational tools only — not financial advice. Trading involves a high risk of loss. / Outils pédagogiques — pas un conseil en investissement. Le trading comporte un risque élevé de perte.

A professional suite of quantitative trading indicators for MetaTrader 5 (MT5), engineered for institutional momentum detection, multi-timeframe cloud polarity, and algorithmic execution.

---

### 🌐 Language / Langue : [🇬🇧 English](#-flagship-indicator-paolo-momentum-explosion) | [🇫🇷 Français](#-indicateur-phare--paolo-momentum-explosion)

## ⭐ Flagship Indicator: Paolo Momentum Explosion

A high-performance institutional trend-following momentum system designed to capture directional explosions and impulse resumptions with optimal risk-to-reward.

- 🌊 **Dual-tier subwindow ribbon**: Macro background trend (MA5120 / MA20480 / MA81920) on bottom strip + Structural alignment (MA320 / MA1280 / MA5120) on top strip.
- 🎯 **Signal engine**: 5-MA alignment (`20 > 80 > 320 > 1280 > 5120`) with 5/20 pullback breakout, or selectable 4-MA mode (`80 > 320 > 1280 > 5120`) with 20/80 pullback.
- ⚙️ **3 Management Modes**:
  - `ME_MODE_1280` (Default): Initial stop on MA1280, 80/320 pullback trailing, 320/1280 safety exit, single trade.
  - `ME_MODE_5120`: Initial stop on MA5120, 320/1280 trailing, 1280/5120 safety exit, swing horizon.
  - `ME_MODE_PYRAMID`: Initial stop on MA1280, pyramiding in trend direction on reformed structural cycles with scaled risk (`InpPyramidRiskFactor`).
- 🛡️ **Slope filter & Trend tags**: 24-hour slope filter on MA5120, clear differentiation between **TREND** and **COUNTER** signals.
- 🤖 **Automated EA companion**: `Paolo_Momentum_Explosion_EA.mq5` with pending stop breakout orders, asymmetric risk sizing, and robust broker/engine synchronization.

| Gold M1, 2009 → 2026 (Default Mode 1280) | Trades/year | Win rate | Total | Max Drawdown | Total / DD |
|---|---|---|---|---|---|
| **Trend only (Default)** | 56 | 32 % | **+401 R** | **23.5 R** | **17.1** |

👉 [Read the guide](docs/Paolo_Momentum_Explosion.md) · [EA Guide](docs/Paolo_Momentum_Explosion_EA.md)

> Simulated historical results. Past performance does not guarantee future results.

### ⭐ Polarity + Alignment

The multi-MA trend following and cycle locking system:

- 🔒 **Macro trend lock**: trades only in the long-trend direction (MA5120 vs MA81920), unlocked at the first MA1280 / MA5120 crossover — filters out false trend changes.
- 🌟 **3-MA polarity** (MA20 vs MA320 / MA1280 / MA5120) with three signal types: **POL1-A** (trend resumption), **POL1-B** (return after a deep pullback), **POL2** (confirmation after strict realignment).
- 📏 **Alignment ribbon** (MA80 / MA320 / MA1280 / MA5120) for observation.
- 💼 **Investor mode**: buys only, one setting.

| Gold M1, 2010 → 2026 (50 $ risk per position) | Profit | Max drawdown | Losing years |
|---|---|---|---|
| Both directions | +19,383 $ | 1,389 $ | **1 / 17** |
| Investor mode (buys only) | +11,499 $ | 914 $ | 2 / 17 |

👉 [Read the guide](docs/Paolo_Polarity_Alignment.md) · [Full backtest](docs/backtests/Backtest_Paolo_Polarity_Alignment.md)

---

## ⭐ Indicateur phare : Paolo Momentum Explosion

Le système de suivi de tendance de momentum le plus robuste et le plus performant de la suite : capte les accélérations de tendance et les reprises d'impulsion avec un ratio gain/drawdown inégalé.

- 🌊 **Double ruban en sous-fenêtre** : Tendance de fond macro (MM5120 / MM20480 / MM81920) sur la bande inférieure + Alignement de structure (MM320 / MM1280 / MM5120) sur la bande supérieure.
- 🎯 **Moteur de signal** : Alignement 5 MM (`20 > 80 > 320 > 1280 > 5120`) avec cassure de pullback 5/20, ou mode 4 MM optionnel (`80 > 320 > 1280 > 5120`) avec pullback 20/80.
- ⚙️ **3 Modes de gestion** :
  - `ME_MODE_1280` (Défaut) : Stop sur MM1280, trailing sur pullbacks 80/320, sécurité 320/1280, 1 position.
  - `ME_MODE_5120` : Stop sur MM5120, trailing 320/1280, sécurité 1280/5120, horizon swing.
  - `ME_MODE_PYRAMID` : Stop sur MM1280, ajouts dans le même sens sur reformation du cycle de structure avec risque réduit.
- 🛡️ **Filtre de pente & Typologie** : Pente 24h sur MM5120, distinction visuelle stricte entre signaux **TREND** et **COUNTER**.
- 🤖 **EA automatisé** : `Paolo_Momentum_Explosion_EA.mq5` avec ordres stop aux cassures, sizing de risque asymétrique et garde-fous stricts.

| Or M1, 2009 → 2026 (Mode 1280 par défaut) | Trades/an | Réussite | Total | Drawdown max | Total / DD |
|---|---|---|---|---|---|
| **Tendance seule (Défaut)** | 56 | 32 % | **+401 R** | **23,5 R** | **17,1** |

👉 [Lire le guide](docs/Paolo_Momentum_Explosion.md#-français) · [Guide EA](docs/Paolo_Momentum_Explosion_EA.md#-français)

> Résultats historiques simulés. Les performances passées ne préjugent pas des performances futures.

### ⭐ Polarity + Alignment

Le système de suivi de tendance macro avec verrouillage de polarité :

- 🔒 **Verrou de tendance longue** : ne trade que dans le sens de la tendance longue (MM5120 contre MM81920), déverrouillé au premier croisement MM1280 / MM5120 — écarte les faux changements de tendance.
- 🌟 **Polarité 3 moyennes** (MM20 contre MM320 / MM1280 / MM5120) avec trois types de signaux : **POL1-A** (reprise de la tendance), **POL1-B** (retour après un pullback profond), **POL2** (confirmation après le réalignement strict).
- 📏 **Ruban d'alignement** (MM80 / MM320 / MM1280 / MM5120) en observation.
- 💼 **Mode investisseur** : achats seulement, en un seul réglage.

| Or M1, 2010 → 2026 (risque de 50 $ par position) | Gain | Baisse max | Années perdantes |
|---|---|---|---|
| Les deux sens | +19 383 $ | 1 389 $ | **1 / 17** |
| Mode investisseur (achats seulement) | +11 499 $ | 914 $ | 2 / 17 |

👉 [Lire le guide](docs/Paolo_Polarity_Alignment.md#-français) · [Backtest complet](docs/backtests/Backtest_Paolo_Polarity_Alignment.md#-français)

---

## 📊 Indicators Hub

| Indicator | Role & Strategy | Documentation | Status |
| :--- | :--- | :---: | :---: |
| **Paolo Momentum Explosion** | Multi-MA trend momentum system: dual subwindow ribbon (background 5120/20480/81920 + structure 320/1280/5120), 5-MA or 4-MA entry mode, 3 management modes (1280 / 5120 / pyramiding), slope filter, TREND & COUNTER markers. | [Read Docs](docs/Paolo_Momentum_Explosion.md) | ⭐ Flagship |
| **Paolo Polarity + Alignment** | Trend system: macro trend lock (MA5120 / MA81920 + first MA1280 / MA5120 crossover), 3-MA polarity with POL1-A, POL1-B (dedicated slot & optional MA1280/MA5120 cross exit) and POL2 signals, alignment ribbon for observation, investor mode (buys only). | [Read Docs](docs/Paolo_Polarity_Alignment.md) · [Backtest](docs/backtests/Backtest_Paolo_Polarity_Alignment.md) | ⭐ Core |
| **Paolo Custom RSI** | Relative Strength Index with dynamic cloud fills, real-time trading hours RVOL telemetry, and full-cycle breakout signals. | [Read Docs](docs/Paolo_Custom_RSI.md) · [Backtest](docs/backtests/Backtest_Paolo_Custom_RSI.md) | [MQL5 CodeBase Pending](https://github.com/DonVogelTrading/paolo-mt5-indicators) |
| **Paolo Polarity Double** | Trend following & breakout engine on 2 long-term MAs (1280 / 5120 Cloud). Tracks polarity extremes, dynamic stop losses, and execution pullbacks. | [Read Docs](docs/Paolo_Polarity_Double.md) · [Backtest](docs/backtests/Backtest_Paolo_Polarity_Double.md) | Quantitative Core |
| **Paolo Polarity Triple** | 3-MA Polarity suite (320 intermediate filter + 1280 / 5120 Cloud). Multi-horizon momentum with strict pullback entries. | [Read Docs](docs/Paolo_Polarity_Triple.md) · [Backtest](docs/backtests/Backtest_Paolo_Polarity_Triple.md) | Quantitative Core |
| **Paolo MA Alignment** | 4-MA execution system: strict-with-hold ribbon, realignment markers, virtual trade engine with strict alignment + trailing stop mode (shared engine `MAAlignmentEngine.mqh`) and classic mode. | [Read Docs](docs/Paolo_MA_Alignment.md) · [Backtest](docs/backtests/Backtest_Paolo_MA_Alignment.md) | Quantitative Core |
| **Paolo BBW Compression** | Bollinger Band Width (%) on a long period with a lookback compression floor to spot extreme volatility squeezes. | [Read Docs](docs/Paolo_BBW_Compression.md) · [Study](docs/backtests/Backtest_Paolo_BBW_Compression.md) | Quantitative Core |
| **Paolo RVOL Curve** | Relative volume curve (tick volume / 21-bar average) with progression / exhaustion colors and live HUD. | [Read Docs](docs/Paolo_RVOL_Curve.md) · [Study](docs/backtests/Backtest_Paolo_RVOL_Curve.md) | Quantitative Core |
| **Paolo Cloud Traversal** | Binary trend ribbon (MA20 vs 1280 / 5120 cloud) with one trade per trend, far-cloud stop, TP1 1:1, TP2 1:3 and final exit on cloud re-crossing. | [Read Docs](docs/Paolo_Cloud_Traversal.md) · [Backtest](docs/backtests/Backtest_Paolo_Cloud_Traversal.md) | Quantitative Core |
| **Paolo LiveStream Profit HUD** | Clean streaming overlay HUD displaying live floating P&L, daily realized profit, win/loss score and winrate with balance privacy. | [Read Docs](docs/Paolo_LiveStream_ProfitHUD.md) | Quantitative Core |


## 🤖 Expert Advisors (EAs)

| Expert Advisor | Role & Execution Engine | Documentation |
| :--- | :--- | :---: |
| **Paolo Momentum Explosion EA** | Automated execution of the momentum explosion system: pending stop orders, asymmetric Trend/Counter risk sizing, 5-MA / 4-MA entry options, 3 modes, multi-step pullback trailing, safety exits, indicator displayed in the strategy tester, shared engine (`MomentumExplosionEngine.mqh`). | [Read Docs](docs/Paolo_Momentum_Explosion_EA.md) |
| **Paolo Polarity + Alignment EA** | Automated execution of the Polarity + Alignment system: stop pending orders, dynamic risk/lot sizing, optional polarity & MA1280/MA5120 cross exits, daily loss safeguards, shared calculation engine (`PolarityAlignmentEngine.mqh`). | [Read Docs](docs/Paolo_Polarity_Alignment_EA.md) |
| **Paolo MA Alignment EA** | Automated execution of the strict-alignment & trailing stop trend system: stop pending orders, multi-step pullback trailing, safety exits, shared calculation engine (`MAAlignmentEngine.mqh`). | [Read Docs](docs/Paolo_MA_Alignment_EA.md) |
| **Paolo Custom RSI EA** | Automated execution of full-cycle RSI breakout signals: buy-only default, H4+ timeframe guard, cycle extreme SL anchoring, reverse signal or midline exits, shared calculation engine (`RSICycleEngine.mqh`). | [Read Docs](docs/Paolo_Custom_RSI_EA.md) |

---

## 📈 Backtests

Historical backtests of the trading systems (methodology, data, limitations and results): [docs/backtests](docs/backtests/README.md). Past performance does not guarantee future results.

---

## 📥 Quick Installation (3 Steps)

1. **Copy Indicators**: Open MetaTrader 5, click **File** > **Open Data Folder** (`Fichier` > `Ouvrir le dossier des données`), and copy all `.mq5` files from `MQL5/Indicators/` into your terminal's `MQL5/Indicators/` folder.
2. **Compile**: Open MetaEditor (**F4**), open each indicator and press **F7** (`Compile`).
3. **Attach to Chart**: In MT5, open the Navigator panel (**Ctrl+N**), right-click **Indicators** > **Refresh**, then drag any indicator onto your chart.

---

## 👤 Author & Copyright

* **Author**: **DonVogel Trading**
* **YouTube**: [Don Vogel XRP Trading](https://www.youtube.com/channel/UCC_GEmgAdVLaDxKqHVY0m9A)
* **GitHub**: [@DonVogelTrading](https://github.com/DonVogelTrading)
* **Official Repository**: [paolo-mt5-indicators](https://github.com/DonVogelTrading/paolo-mt5-indicators)
* **Support**: open an [Issue](https://github.com/DonVogelTrading/paolo-mt5-indicators/issues) (no support by private message)
* **Legal Copyright**: © 2026 DonVogel Trading — MIT License

---

## 📄 License

This repository is licensed under the [MIT License](LICENSE) - free for private and commercial algorithmic trading.
