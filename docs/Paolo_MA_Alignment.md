# ⚡ Paolo MA Alignment System (MT5)

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

`Paolo_MA_Alignment` is a visual execution system for MetaTrader 5 that combines a **Strict-with-Hold Cascading Ribbon**, **Realignment Markers**, and an **Autonomous Virtual Trade Telemetry Engine**.

> **⚠️ Pure Display Indicator**: This indicator calculates and displays virtual trading setups, levels, and execution tracking on your chart. **It never places any real orders** (no `OrderSend` / automated trading).

### 🌟 System Architecture & Rules

1. **Strict-with-Hold Ribbon (`80` / `320` / `1280` / `5120`)**:
   * 🟢 **Green (+1)**: Enters on strict cascading alignment `MA80 > MA320 > MA1280 > MA5120`. Remains green through minor chop and pullbacks.
   * 🟠 **Orange (0)**: Triggered only on a **deep pullback** (both MA80 and MA320 crossing below MA1280) OR a **background trend cross** (MA1280 crossing below MA5120).
   * 🔴 **Red (-1)**: Exact bearish inverse (`MA80 < MA320 < MA320 < MA5120`). Exits when both MA80 and MA320 cross above MA1280, or MA1280 crosses above MA5120.
2. **Alignment & Realignment Markers**:
   * 🔷 **1280 Cross (Wingdings 117 Diamond, DodgerBlue)**: Triggered when the phase was completed by the MA1280 / MA5120 cross.
   * 🔘 **Continuation (Wingdings 159 Circle, Magenta)**: Triggered when MA1280 was already on the correct side of MA5120.
   * ⚪ **Small Realignment Circle**: Plotted on subsequent strict re-alignments within an ongoing phase, highlighting trade re-entry opportunities after a stop.
3. **Virtual Trade Lifecycle**:
   * **Mode Selection (`InpTradeMode`)**:
     * 🚀 **Strict Alignment + Trailing (`MAA_MODE_TRAIL`, Default)**:
       * **Alignment condition**: `MA320 > MA1280 > MA5120` (and `MA5120 > MA20480 > MA81920` if background trend filter is active).
       * **Trigger & Entry**: Follows the extreme high while `MA80 > MA320`. When MA80 crosses under MA320 (pullback), the extreme level is frozen. As soon as MA80 returns above MA320 and price breaks the frozen level (`high > level`), entry is triggered at `max(open, level)`.
       * **Initial Stop**: Placed at `MA5120` of the previous bar (widened to `InpMinSLPercent` if too close, never ignored).
       * **Step-by-Step Trailing**: On every subsequent pullback of `MA80` below `MA320`, the lowest low of the pullback is tracked. When `MA80` crosses back and price breaks above the previous local peak, the stop is moved to the pullback trough (if higher).
       * **Safety Exit**: Optional exit if `MA1280` crosses below `MA5120` (`InpUseSecurity`).
     * 📜 **Classic Mode (`MAA_MODE_CLASSIC`, Legacy)**:
       * 5/20 pullback breakout entry, midpoint SL at `(MA1280 + MA5120) / 2`, exit on ribbon turning orange/flipping.
   * **Scale Flexibility**: Moving average periods can be scaled freely (e.g. 20 / 80 / 320 / 1280 with factor 4) to trade higher timeframes with identical logic.
4. **🖥️ Status Line (Subwindow - Upper Right)**:
   * Color automatically follows the **ribbon state**: Green (`InpColorBull`), Red (`InpColorBear`), Orange (`InpColorNeutral`).
   * Rendered on a single line strictly kept **under 63 characters** to avoid MT5 text truncation:
     * **Waiting**: `Waiting for strict alignment | Orange`
     * **Armed**: `Armed buy: waiting 5/20 pullback | Bullish` (or `Armed sell... | Bearish`)
     * **Level Frozen**: `Buy on break 4120.50 | SL 4050.00 | Bullish` (or `Sell on break... | Bearish`)
     * **In Position**: `Buy 4120.50 | SL 4050.00 | +1.3R | Bullish` (or `Sell... | Bearish`)

### ⚙️ Parameters & Defaults

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `InpLanguage` | `ENUM_APP_LANG` | `LANG_AUTO` | Auto-detect, English, or Français |
| `InpMA1` | `int` | `80` | Moving Average 1 period (80) |
| `InpMA2` | `int` | `320` | Moving Average 2 period (320) |
| `InpMA3` | `int` | `1280` | Moving Average 3 period (1280) |
| `InpMA4` | `int` | `5120` | Moving Average 4 period (5120) |
| `InpFast` | `int` | `5` | Fast pullback MA period (5) |
| `InpSignal` | `int` | `20` | Signal pullback MA period (20) |
| `InpMAMethod` | `ENUM_MA_METHOD` | `MODE_SMA` | Moving Average calculation method |
| `InpPrice` | `ENUM_APPLIED_PRICE` | `PRICE_CLOSE` | Applied price for MAs |
| `InpColorBull` | `color` | `clrLimeGreen` | Bullish alignment ribbon color |
| `InpColorBear` | `color` | `clrCrimson` | Bearish alignment ribbon color |
| `InpColorNeutral`| `color` | `clrOrange` | Neutral state ribbon color |
| `InpRibbonWidth` | `int` | `4` | Ribbon bar thickness (1 to 5) |
| `InpShowStartMarks` | `bool` | `true` | Show alignment start markers |
| `InpShowOnPrice` | `bool` | `true` | Show markers on candle chart |
| `InpPriceMarkSize` | `int` | `5` | Marker size on candles |
| `InpPriceMarkOffsetATR`| `double`| `0.5` | Offset from candle in ATR(14) |
| `InpPriceLabel` | `bool` | `true` | Show text label (1280 / CONT) |
| `InpPriceLabelSize`| `int` | `9` | Label font size |
| `InpPriceVLine` | `bool` | `true` | Show dotted vertical line behind candle |
| `InpColorCross` | `color` | `clrDodgerBlue` | Color for 1280 cross marker |
| `InpColorCont` | `color` | `clrMagenta` | Color for continuation marker |
| `InpTradeMode` | `enum` | `MAA_MODE_TRAIL` | Virtual trade mode: `Strict alignment + trailing` or `Classic (legacy)` |
| `InpShowSignals` | `bool` | `true` | Enable virtual trade setup and visual tracking |
| `InpUseBackground` | `bool` | `true` | Background trend filter: MA4 > MA20480 > MA81920 |
| `InpUseTrailing` | `bool` | `true` | Trailing stop on MA1/MA2 pullbacks |
| `InpUseSecurity` | `bool` | `true` | Safety exit on MA3/MA4 cross |
| `InpMinSLPercent` | `double` | `0.15` | Minimum SL distance required (% of price) |
| `InpFilterMode` | `enum` | `FILTER_AUTO` | MA 81920 filter: Auto (M1 only), On, Off |
| `InpFilterSource` | `enum` | `FILTSRC_MA4` | Classic filter source: MA 5120, close, or hybrid 20480/81920 cloud |
| `InpFilterMA` / `InpCloudMA` / `InpHybridSlope` | `int` | `81920` / `20480` / `1280` | Filter MA, background cloud MA, MA 5120 slope lookback |
| `InpColorBuy` | `color` | `clrLime` | Buy level and entry arrow color |
| `InpColorSell` | `color` | `clrCrimson` | Sell level and entry arrow color |
| `InpColorSL` | `color` | `clrRed` | Stop loss line color |
| `InpShowStatus` | `bool` | `true` | Show status line in subwindow |
| `InpStatusFontSize`| `int` | `9` | Status line font size |
| `InpDebugExport` | `bool` | `false` | Export signals to CSV (`MAA_signals.csv`) |
| `InpAlerts` | `bool` | `false` | Enable event-driven closed-bar alerts |
| `InpEnablePush` | `bool` | `false` | Mobile push notifications |

---

## 🇫🇷 Français

`Paolo_MA_Alignment` est un système visuel complet pour MetaTrader 5 combinant un **Ruban Strict avec Maintien**, des **Marqueurs de Réalignement** et un **Moteur de Télémétrie de Trade Virtuel**.

> **⚠️ Indicateur d'Affichage Pur** : Cet indicateur calcule et affiche les configurations, niveaux et résultats de trades virtuels sur votre graphique. **Il ne passe aucun ordre sur le marché** (aucun `OrderSend` / pas de trading automatique).

### 🌟 Règles et Logique du Système

1. **Ruban Strict avec Maintien (`80` / `320` / `1280` / `5120`)** :
   * 🟢 **Vert (+1)** : S'enclenche sur alignement strict `MM80 > MM320 > MM1280 > MM5120`. Se maintient pendant les replis ordinaires.
   * 🟠 **Orange (0)** : Déclenché uniquement lors d'un **pullback profond** (MM80 et MM320 passant toutes deux sous MM1280) OU d'un **croisement de fond** (MM1280 croisant sous MM5120).
   * 🔴 **Rouge (-1)** : Inverse baissier strict. Sortie vers l'orange si MM80 et MM320 passent au-dessus de MM1280, ou MM1280 au-dessus de MM5120.
2. **Marqueurs d'Alignement & Réalignement** :
   * 🔷 **Croisement 1280 (Losange Wingdings 117, DodgerBlue)** : L'alignement a été complété sur cette barre par le croisement MM1280 / MM5120.
   * 🔘 **Continuation (Cercle Wingdings 159, Magenta)** : La MM1280 était déjà du bon côté de la MM5120.
   * ⚪ **Petit Cercle de Réalignement** : Affiché à chaque nouvel alignement strict au cours d'une même phase, identifiant les occasions de reprendre position après un stop.
3. **Cycle de Vie du Trade Virtuel** :
   * **Choix du mode (`InpTradeMode`)** :
     * 🚀 **Alignement strict + trailing (`MAA_MODE_TRAIL`, par défaut)** :
       * **Condition d'alignement** : `MM320 > MM1280 > MM5120` (et `MM5120 > MM20480 > MM81920` si filtre de fond actif).
       * **Déclenchement & Entrée** : L'extrême est suivi tant que `MM80 > MM320`. Dès que la MM80 passe sous la MM320 (pullback), le niveau est figé. Dès que la MM80 repasse au-dessus de la MM320 et que le prix casse le niveau (`high > level`), entrée à `max(open, level)`.
       * **Stop initial** : Placé sur la `MM5120` de la barre précédente (élargi à `InpMinSLPercent` si trop proche, jamais ignoré).
       * **Trailing stop pas à pas** : À chaque pullback ultérieur de `MM80` sous `MM320`, le creux est mémorisé. Dès que la MM80 repasse et que le prix casse le sommet intermédiaire, le stop avance sur le creux du pullback (si plus favorable).
       * **Sécurité croisement** : Sortie anticipée si `MM1280` croise sous `MM5120` (`InpUseSecurity`).
     * 📜 **Mode Classique (`MAA_MODE_CLASSIC`, historique)** :
       * Cassure de pullback 5/20, stop médian `(MM1280 + MM5120) / 2`, sortie au ruban orange.
   * **Adaptation d'échelle** : Les périodes de moyennes peuvent être changées librement (ex. 20 / 80 / 320 / 1280 avec facteur 4) pour transposer le système sur d'autres échelles de temps.
4. **🖥️ Ligne d'État (Sous-fenêtre - Coin supérieur droit)** :
   * La couleur suit fidèlement celle du **ruban** : Vert (`InpColorBull`), Rouge (`InpColorBear`), Orange (`InpColorNeutral`).
   * Texte sur une seule ligne strictement maintenu **sous les 63 caractères** pour éliminer toute troncature d'affichage MT5 :
     * **Attente** : `Attente alignement strict | Orange`
     * **Armé** : `Armé achat : attente pullback 5/20 | Haussier` (ou `Armé vente... | Baissier`)
     * **Niveau figé** : `Achat si cassure 4120.50 | SL 4050.00 | Haussier` (ou `Vente si cassure... | Baissier`)
     * **En position** : `Achat 4120.50 | SL 4050.00 | +1.3R | Haussier` (ou `Vente... | Baissier`)

### ⚙️ Paramètres Clés

| Paramètre | Type | Défaut | Description |
| :--- | :--- | :--- | :--- |
| `InpLanguage` | `ENUM_APP_LANG` | `LANG_AUTO` | Détection automatique, English ou Français |
| `InpMA1` | `int` | `80` | Période de la moyenne 1 (80) |
| `InpMA2` | `int` | `320` | Période de la moyenne 2 (320) |
| `InpMA3` | `int` | `1280` | Période de la moyenne 3 (1280) |
| `InpMA4` | `int` | `5120` | Période de la moyenne 4 (5120) |
| `InpFast` | `int` | `5` | Période moyenne rapide d'entrée (5) |
| `InpSignal` | `int` | `20` | Période moyenne signal d'entrée (20) |
| `InpTradeMode` | `enum` | `MAA_MODE_TRAIL` | Mode du trade virtuel : `Alignement strict + trailing` ou `Classique (ancien)` |
| `InpUseBackground` | `bool` | `true` | Tendance de fond : MA4 > MM20480 > MM81920 |
| `InpUseTrailing` | `bool` | `true` | Trailing stop sur pullbacks MA1/MA2 |
| `InpUseSecurity` | `bool` | `true` | Sécurité croisement MA3/MA4 |
| `InpMinSLPercent` | `double` | `0.15` | Distance SL minimale requise (% du prix) |
| `InpFilterMode` | `enum` | `FILTER_AUTO` | Filtre MM81920 : Auto (M1 uniquement), Actif, Désactivé |
| `InpFilterSource` | `enum` | `FILTSRC_MA4` | Source du filtre classique : MM5120, clôture, cloud hybride |
| `InpFilterMA` / `InpCloudMA` / `InpHybridSlope` | `int` | `81920` / `20480` / `1280` | MM du filtre, MM du cloud hybride & fond, pente MM5120 |
| `InpShowStatus` | `bool` | `true` | Afficher la ligne d'état dans la sous-fenêtre |
| `InpStatusFontSize`| `int` | `9` | Taille de la police de la ligne d'état |
| `InpDebugExport` | `bool` | `false` | Exporter les signaux en CSV (`MAA_signals.csv`) |
| `InpAlerts` | `bool` | `false` | Activer les alertes sur bougie fermée |

---

## 👤 Author & Copyright

* **Author**: **DonVogel Trading**
* **YouTube**: [Don Vogel XRP Trading](https://www.youtube.com/channel/UCC_GEmgAdVLaDxKqHVY0m9A)
* **GitHub**: [@DonVogelTrading](https://github.com/DonVogelTrading)
* **Official Repository**: [paolo-mt5-indicators](https://github.com/DonVogelTrading/paolo-mt5-indicators)
* **Support**: open an [Issue](https://github.com/DonVogelTrading/paolo-mt5-indicators/issues) (no support by private message)
* **Legal Copyright**: © 2026 DonVogel Trading — MIT License

---

## ⚠️ Disclaimer / Avertissement Légal
Cet indicateur est un outil visuel d'analyse quantitative et de backtest visuel. Il ne constitue en aucun cas un conseil en investissement.


---
📈 Backtest : [résultats historiques / historical results](backtests/Backtest_Paolo_MA_Alignment.md)
