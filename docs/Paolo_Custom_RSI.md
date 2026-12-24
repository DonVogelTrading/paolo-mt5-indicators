# ⚡ Paolo Custom RSI & RVOL for MetaTrader 5 (MT5)

![Platform](https://img.shields.io/badge/Platform-MetaTrader%205-blue.svg)
![Language](https://img.shields.io/badge/Language-MQL5-orange.svg)
![Version](https://img.shields.io/badge/Version-1.10-green.svg)
![License](https://img.shields.io/badge/License-MIT-purple.svg)

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

An institutional-grade, multi-buffer Relative Strength Index (RSI) featuring **Full-Cycle Momentum Breakout Signals**, **Top-Zone Signal Banner**, **Dynamic Cloud Fills**, **Relative Volume (RVOL) Telemetry**, **Adaptive Zero-Overlap HUD**, and **Non-Repainting Bar-Close Alerts**.

### 🌟 Key Features

* **🚀 Full-Cycle Momentum Breakout Signals (Pullback Filtered)**:
  * 🟢 **Buy Signal (▲ Lime Arrow in Top Zone - Level 92)**: Triggered **the exact moment Overbought (>= 70) is confirmed**, but ONLY if the market previously came from a full cycle in **Oversold (<= 30)**. Pullbacks returning to overbought are strictly ignored!
  * 🔴 **Sell Signal (▼ Red Arrow in Top Zone - Level 92)**: Triggered **the exact moment Oversold (<= 30) is confirmed**, but ONLY if the market previously completed a full cycle from **Overbought (>= 70)**.
* **🌍 100% Native Bilingual Engine (EN / FR)**: Automatic detection of MetaTrader terminal language (`TerminalInfoString`). Switches parameter names, HUD telemetry, plot labels, and alerts between English and French.
* **☁️ Dynamic RSI Clouds (Drawing Fill)**:
  * 🟢 **Bullish Cloud**: Expands from 50 up to RSI level.
  * 🔴 **Bearish Cloud**: Compresses from 50 down to RSI level.
  * ⚪ **Neutral Corridor (45–55)**: Gray baseline area designed to filter out ranging market chop and false breakouts.
  * ⚡ **Extreme Zones**: Dedicated highlight fills for Overbought (> 70) and Oversold (< 30).
* **🎨 Multi-Color Dynamic Curve**: Smooth 5-color gradient transitioning according to momentum states (Overbought, Bullish, Neutral, Bearish, Oversold).
* **📊 Integrated RVOL Engine (Volume + Momentum)**:
  * Badge: current bar RVOL (pro-rated) vs last closed bar, with projected volume. Smoothing applies to the RVOL curve only.
  * Harmonized live telemetry status tags: `▲ Strong`, `▲ Waking`, `▼ Fading`, `▼ Drying`.
* **🔔 Non-Repainting Bar-Close Alerts**:
  * Evaluated strictly on closed bars (`rates_total - 2`) with independent control for audio/pop-up and mobile push notifications.

---

### 📥 Installation (MT5)

1. Open MetaTrader 5.
2. Go to **File** > **Open Data Folder**.
3. Navigate to `MQL5/Indicators/`.
4. Copy `Paolo_Custom_RSI.mq5` into this folder.
5. In MetaEditor, open the file and compile (**F7**). (*MovingAverages.mqh* is included by default in MT5.)
6. In MT5, open **Navigator** (`Ctrl+N`) > right-click on **Indicators** > **Refresh**.
7. Drag and drop **"Paolo Custom RSI"** onto a chart.

---

### ⚙️ Parameters (Français / English)

| Parameter | Default | Description |
| :--- | :--- | :--- |
| `InpLanguage` | `LANG_AUTO` | Langue / Language (Auto/EN/FR) |
| `InpRSIPeriod` | `21` | Période du RSI / RSI period |
| `InpRSIAppliedPrice` | `PRICE_CLOSE` | Prix appliqué / Applied price |
| `InpWidthRSILine` | `3` | Épaisseur ligne RSI / RSI line width |
| `InpShowSignals` | `true` | Afficher les signaux / Show signals |
| `InpSignalDirection` | `DIR_BOTH` | Sens des signaux / Signal direction (Both, Buy only, Sell only) |
| `InpArrowsClosedOnly` | `true` | Flèches sur bougie fermée uniquement / Arrows on closed bars only |
| `InpUseTrendFilter` | `false` | Filtrer les flèches avec une MM (facteur 16) / Filter arrows with an MA (factor 16) |
| `InpTrendMAPeriod` | `320` | Période de la MM du filtre / Filter MA period |
| `InpTrendMAMethod` | `MODE_SMA` | Méthode de la MM du filtre / Filter MA method |
| `InpColorSignalBuy` | `clrLime` | Couleur flèche achat / Buy arrow color |
| `InpColorSignalSell` | `clrRed` | Couleur flèche vente / Sell arrow color |
| `InpArrowCodeBuy` | `233` | Code flèche achat (Wingdings 233) / Buy arrow code |
| `InpArrowCodeSell` | `234` | Code flèche vente (Wingdings 234) / Sell arrow code |
| `InpSignalArrowSize` | `4` | Taille des flèches (1-5) / Arrow size (1-5) |
| `InpSignalArrowLevel` | `92.0` | Hauteur des flèches (80-98) / Arrow level (80-98) |
| `InpAlertOnSignal` | `true` | Alerte sur signal (même flèches masquées) / Signal alert (even if arrows hidden) |
| `InpShowRVOLText` | `true` | Vol & RVOL dans le badge / Vol & RVOL in badge |
| `InpRVOLProrata` | `true` | RVOL au prorata des heures de cotation / RVOL pro-rata (trading hours) |
| `InpVolMAPeriod` | `21` | Période de référence RVOL / Lookback period |
| `InpSmoothRVOL` | `2` | Lissage de la courbe RVOL / RVOL curve smoothing |
| `InpShowRVOLCurve` | `true` | Courbe RVOL dans la sous-fenêtre / RVOL curve in subwindow |
| `InpShowRSIMA` | `false` | Afficher la MM sur le RSI / Show MA on RSI |
| `InpRSIMAPeriod` | `50` | Période de la MM / MA period |
| `InpShowHUD` | `true` | Afficher le badge / Show badge |
| `InpHUDOnMainChart` | `false` | Badge sur le graphique principal / Badge on main chart |
| `InpHUDOnlyExtreme` | `false` | Badge en surachat/survente uniquement / Badge only in OB/OS |
| `InpBadgeLayout` | `BADGE_AUTO` | Format du badge (Auto / 1 ligne / 2 lignes) / Badge layout |

#### 📏 Adaptive Narrow-Window Layout (`InpBadgeLayout`)
- `BADGE_AUTO` (default): automatically measures available chart pixel width. If the single-line badge exceeds available width, it wraps cleanly onto two lines. If width is still constrained, it intelligently trims bracketed Delta RVOL details and previous-bar tags.
- `BADGE_ONE_LINE`: forces standard horizontal single-line format.
- `BADGE_TWO_LINES`: forces two-line layout (Line 1: RSI & Volume metrics; Line 2: RVOL, trend progression, and Delta %).

---

## 🇫🇷 Français

Un indicateur RSI de niveau institutionnel pour MetaTrader 5 combinant **Signaux de Breakout par Cycle Complet**, **Bandeau de Signaux en Zone Haute**, **Nuages Dynamiques**, **Volume Relatif (RVOL)**, **Télémétrie HUD Adaptative** et **Alertes Sans Repeinte**.

### 🌟 Fonctionnalités Principales

* **🚀 Signaux de Breakout par Cycle Complet (Filtre Anti-Pullback)** :
  * 🟢 **Signal d'Achat (▲ Flèche Verte en Zone Haute - Niveau 92)** : Se déclenche **au moment exact où le Surachat (>= 70) est confirmé**, à la condition expresse que le marché provienne d'un **cycle complet en Survente (<= 30)**. Les simples rebonds/pullbacks sont totalement filtrés !
  * 🔴 **Signal de Vente (▼ Flèche Rouge en Zone Haute - Niveau 92)** : Se déclenche **au moment exact où la Survente (<= 30) est confirmée**, à la condition expresse que le marché provienne d'un **cycle complet en Surachat (>= 70)**.
* **🌍 Moteur 100% Bilingue Natif (FR / EN)** : Détection automatique de la langue du terminal MT5 (`TerminalInfoString`). Bascule automatiquement les libellés de paramètres, le badge HUD, les étiquettes de tracés et les alertes.
* **☁️ Nuages RSI Dynamiques (Drawing Fill)** :
  * 🟢 **Nuage Haussier** : Expansion visuelle de 50 vers le niveau du RSI.
  * 🔴 **Nuage Baissier** : Compression visuelle de 50 vers le bas du RSI.
  * ⚪ **Corridor Neutre (45–55)** : Zone grise de fond conçue pour filtrer les faux départs en range.
  * ⚡ **Zones Extrêmes** : Surlignage contrasté du Surachat (> 70) et de la Survente (< 30).
* **🎨 Courbe Multi-Couleurs Dynamique** : Gradient de 5 couleurs qui change en direct selon l'état de momentum du marché.
* **📊 Moteur RVOL Intégré (Volume + Momentum)** :
  * Badge : RVOL de la bougie en cours (proratisée) comparé à la dernière bougie fermée, avec volume projeté. Le lissage s'applique uniquement à la courbe RVOL.
  * Étiquettes d'état harmonisées : `▲ Fort`, `▲ Réveil`, `▼ Essoufflement`, `▼ Repli`.
* **🔔 Alertes à la Clôture de Bougie (Anti-Repeinte)** :
  * Calculé strictement sur bougie fermée (`rates_total - 2`) avec alertes indépendantes de l'affichage des flèches.

---

### 📥 Guide d'Installation (MT5)

1. Ouvrir MetaTrader 5.
2. Aller dans **Fichier** > **Ouvrir le dossier des données**.
3. Aller dans `MQL5/Indicators/`.
4. Copier `Paolo_Custom_RSI.mq5` dans ce dossier.
5. Dans MetaEditor, ouvrir le fichier et compiler (**F7**). (*MovingAverages.mqh* est inclus en standard dans MT5.)
6. Dans MT5, ouvrir le **Navigateur** (`Ctrl+N`) > clic droit sur **Indicateurs** > **Actualiser**.
7. Glisser **"Paolo Custom RSI"** sur un graphique.

---

### ⚙️ Paramètres Clés

| Paramètre | Défaut | Description |
| :--- | :--- | :--- |
| `InpLanguage` | `LANG_AUTO` | Langue / Language (Auto/EN/FR) |
| `InpRSIPeriod` | `21` | Période du RSI / RSI period |
| `InpShowSignals` | `true` | Afficher les signaux / Show signals |
| `InpSignalDirection` | `DIR_BOTH` | Sens des signaux / Signal direction (Les 2 sens, Achat uniquement, Vente uniquement) |
| `InpArrowsClosedOnly` | `true` | Flèches sur bougie fermée uniquement / Arrows on closed bars only |
| `InpUseTrendFilter` | `false` | Filtrer les flèches avec une MM (facteur 16) / Filter arrows with an MA (factor 16) |
| `InpTrendMAPeriod` | `320` | Période de la MM du filtre / Filter MA period |
| `InpTrendMAMethod` | `MODE_SMA` | Méthode de la MM du filtre / Filter MA method |
| `InpSignalArrowLevel` | `92.0` | Hauteur des flèches (80-98) / Arrow level (80-98) |
| `InpColorSignalBuy` | `clrLime` | Couleur flèche achat / Buy arrow color |
| `InpColorSignalSell` | `clrRed` | Couleur flèche vente / Sell arrow color |
| `InpSignalArrowSize` | `4` | Taille des flèches (1-5) / Arrow size (1-5) |
| `InpAlertOnSignal` | `true` | Alerte sur signal (même flèches masquées) / Signal alert (even if arrows hidden) |
| `InpRVOLProrata` | `true` | RVOL au prorata des heures de cotation / RVOL pro-rata (trading hours) |
| `InpVolMAPeriod` | `21` | Période de référence RVOL / Lookback period |
| `InpSmoothRVOL` | `2` | Lissage de la courbe RVOL / RVOL curve smoothing |
| `InpShowRSIMA` | `false` | Afficher la MM sur le RSI / Show MA on RSI |
| `InpRSIMAPeriod` | `50` | Période de la MM / MA period |
| `InpShowHUD` | `true` | Afficher le badge / Show badge |
| `InpBadgeLayout` | `BADGE_AUTO` | Format du badge (Auto / 1 ligne / 2 lignes) / Badge layout |

#### 📏 Disposition Adaptative pour Fenêtres Étroites (`InpBadgeLayout`)
- `BADGE_AUTO` (défaut) : mesure en temps réel la largeur disponible du graphique principal (`CHART_WIDTH_IN_PIXELS`). Dès que le badge 1 ligne risque d'être tronqué (ex: fenêtres mosaïques côte à côte), il bascule automatiquement sur deux lignes. Si la place reste très limitée, il raccourcit en cascade le bloc 2 (suppression du détail `[Δ RVOL ...]` puis du rappel `(Préc: ...)`).
- `BADGE_ONE_LINE` : force l'affichage horizontal standard sur une seule ligne.
- `BADGE_TWO_LINES` : force la disposition compacte sur deux lignes (Ligne 1 : RSI, Volume & Moyenne ; Ligne 2 : RVOL, statut de progression & variation relative).

---

📈 Backtest : [résultats historiques / historical results](backtests/Backtest_Paolo_Custom_RSI.md)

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

This project is licensed under the [MIT License](LICENSE) - free for private and commercial quantitative trading.
