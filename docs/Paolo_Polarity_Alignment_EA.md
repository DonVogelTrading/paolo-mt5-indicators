# 🤖 Paolo Polarity Alignment EA (MT5)

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

`Paolo_Polarity_Alignment_EA` is the automated execution Expert Advisor (EA) built on the common engine `PolarityAlignmentEngine.mqh`. It executes `POL1-A`, `POL1-B`, and `POL2` setups via stop pending orders or market orders with precise position sizing and risk controls.

### 📦 Installation

1. Verify that `MQL5/Include/Paolo/PolarityAlignmentEngine.mqh` is present in your MT5 `Include/Paolo/` directory.
2. Place `MQL5/Experts/Paolo_Polarity_Alignment_EA.mq5` into `MQL5/Experts/`.
3. Open MetaEditor (**F4**) and press **F7** on `Paolo_Polarity_Alignment_EA.mq5` to compile.
4. In MT5, enable **Algo Trading** (both in terminal toolbar and in the EA inputs common tab).
5. Attach the EA to your desired chart (e.g. Gold XAUUSD M1).

> **💡 Best Practice**: Chart drawing (`InpShowOnChart`) is disabled by default to prevent overlapping graphics if the indicator is already attached to the same chart. Always test first on a demo account and in the MT5 Strategy Tester.

### ⚙️ Main Parameters

| Parameter | Default | Description |
|---|---|---|
| `InpFast`, `InpSignal` | 5, 20 | Entry pullback and polarity MAs |
| `InpMA1` … `InpMA4` | 80, 320, 1280, 5120 | Alignment and polarity cloud MAs |
| `InpFilterMA`, `InpCloudMA` | 81920, 20480 | Macro trend filter and hybrid cloud |
| `InpFilterMode` | AUTO | Macro Lock: `AUTO` (M1 only), `ON`, `OFF` |
| `InpEnablePOL1A`, `InpEnablePOL1B`, `InpEnablePOL2` | true | Enable specific signal types |
| `InpPOL1BExit` | Polarity | POL1-B exit mode: `POLARITY` (default, on polarity flip) or `MA3MA4_CROSS` (on MA1280/MA5120 crossover; doubles performance, see [POL1-B backtest](backtests/Backtest_Paolo_Polarity_Alignment.md#pol1-b-exit-option-v110)) |
| `InpDirectionPOL` | Both | `Both`, `Buy only` (Investor mode), `Sell only` |
| `InpMinSLPercent` | 0.15 | Minimum SL distance (% of entry price) |
| `InpCloseOnPolarity` | false | System exits: close positions on polarity flip or POL1-B 1280/5120 crossover |
| `InpRiskMode` | Fixed Amount | Fixed amount in account currency or % of balance |
| `InpRiskPOL1A`, `InpRiskPOL1B`, `InpRiskPOL2` | 25, 12.5, 25 | Risk per setup type ($ or %) |
| `InpMaxSpreadPoints` | 0 | Max allowable spread in points (0 = disabled) |
| `InpMaxOpenTrades` | 2 | Max concurrent open positions |
| `InpMaxDailyLoss` | 0 | Daily loss threshold before trading halts (0 = disabled) |
| `InpDebugExport` | false | Export execution logs to `PPA_EA_signals.csv` |

---

## 🇫🇷 Français

`Paolo_Polarity_Alignment_EA` est l'Expert Advisor (EA) de trading automatique adossé au moteur commun `PolarityAlignmentEngine.mqh`. Il exécute les setups `POL1-A`, `POL1-B` et `POL2` par ordres stop en attente ou au marché avec gestion stricte du dimensionnement et du risque.

### 📦 Installation

1. Assurez-vous que `MQL5/Include/Paolo/PolarityAlignmentEngine.mqh` est présent dans le dossier `MQL5/Include/Paolo/` de MT5.
2. Copiez `MQL5/Experts/Paolo_Polarity_Alignment_EA.mq5` dans `MQL5/Experts/`.
3. Ouvrez MetaEditor (**F4**) et appuyez sur **F7** pour compiler l'EA.
4. Dans MT5, activez le bouton **Trading Algorithmique** (sur le ruban supérieur et dans l'onglet Commun de l'EA).
5. Glissez l'EA sur votre graphique (ex. Or XAUUSD M1).

> **💡 Conseil d'utilisation** : L'affichage graphique (`InpShowOnChart`) est désactivé par défaut pour éviter les doublons visuels avec l'indicateur. Testez toujours en compte démo et dans le testeur de stratégie MT5 au préalable. La clôture au changement de polarité (`InpCloseOnPolarity`) correspond à la gestion historique du backtest.

### ⚙️ Paramètres Principaux

| Paramètre | Défaut | Description |
|---|---|---|
| `InpFast`, `InpSignal` | 5, 20 | MM rapide et MM de polarité |
| `InpMA1` … `InpMA4` | 80, 320, 1280, 5120 | MM d'alignement et de polarité |
| `InpFilterMA`, `InpCloudMA` | 81920, 20480 | Filtre macro et cloud hybride |
| `InpFilterMode` | AUTO | Verrou macro : `AUTO` (M1 seul), `ON`, `OFF` |
| `InpEnablePOL1A`, `InpEnablePOL1B`, `InpEnablePOL2` | true | Activation des types de signaux |
| `InpPOL1BExit` | Polarité | Mode de sortie POL1-B : `POLARITY` (défaut, au flip de polarité) ou `MA3MA4_CROSS` (au croisement MM1280/MM5120 ; double le résultat, voir [backtest POL1-B](backtests/Backtest_Paolo_Polarity_Alignment.md#option-de-sortie-pol1-b-v110)) |
| `InpDirectionPOL` | Les 2 sens | `Les 2 sens`, `Achat uniquement`, `Vente uniquement` |
| `InpMinSLPercent` | 0.15 | Distance SL minimale (% du prix d'entrée) |
| `InpCloseOnPolarity` | false | Clôtures du système (polarité, croisement 1280/5120 POL1-B) |
| `InpRiskMode` | Montant fixe | Montant en devise du compte ou % du solde |
| `InpRiskPOL1A`, `InpRiskPOL1B`, `InpRiskPOL2` | 25, 12.5, 25 | Risque alloué par setup ($ ou %) |
| `InpMaxSpreadPoints` | 0 | Spread maximal autorisé en points (0 = désactivé) |
| `InpMaxOpenTrades` | 2 | Nombre maximum de positions ouvertes simultanées |
| `InpMaxDailyLoss` | 0 | Perte journalière maximale autorisée (0 = désactivé) |
| `InpDebugExport` | false | Export CSV des signaux dans `PPA_EA_signals.csv` |
