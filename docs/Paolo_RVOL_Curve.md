# ⚡ Paolo RVOL Curve (MT5)

---

### 🌐 Navigation :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

`Paolo_RVOL_Curve` calculates the smoothed Relative Volume ratio against an $N$-bar baseline (default: 21) and delivers a 4-color high-contrast telemetry curve with a dynamic live HUD.

*(Note: Official Version 1.00 in repository, refined from author's internal production version 4.80).*

### 📐 Mathematical Foundation
$$\text{RVOL}_{\text{raw}} = \frac{\text{Tick Volume}_i}{\frac{1}{N}\sum_{k=1}^N \text{Tick Volume}_{i-k}}$$
Smoothed using a 2-period moving average to eliminate tick noise while preserving momentum inflection points.

### 🎨 4-State Color Telemetry
1. **Neon Lime (`clrLime`)**: RVOL $\ge 1.0\times$ & Rising (Strong institutional volume breakout).
2. **Electric Cyan (`clrAqua`)**: RVOL $< 1.0\times$ & Rising (Volume awakening from contraction).
3. **Vivid Orange (`C'255,145,0'`)**: RVOL $\ge 1.0\times$ & Falling (Exhaustion / distribution warning).
4. **Bright Silver (`C'185,190,205'`)**: RVOL $< 1.0\times$ & Falling (Quiet consolidation / low liquidity).

---

## 🇫🇷 Français

`Paolo_RVOL_Curve` calcule le volume relatif (RVOL) lissé par rapport à une moyenne de référence sur $N$ barres (21 par défaut) et projette une télémétrie à 4 couleurs nettes accompagnée d'un badge HUD en sous-fenêtre.

*(Note : Version officielle 1.00 dans le dépôt, issue de la version 4.80 de production de Paolo).*

### 🎨 Les 4 États Visuels du RVOL
1. **Vert Laser** : RVOL $\ge 1.0\times$ croissant (Poussée institutionnelle majeure).
2. **Cyan Électrique** : RVOL $< 1.0\times$ croissant (Réveil de liquidité).
3. **Orange Vif** : RVOL $\ge 1.0\times$ décroissant (Essoufflement / risque de retournement).
4. **Argent Lumineux** : RVOL $< 1.0\times$ décroissant (Compression / léthargie).

---

📈 Étude / Study : [volume relatif à l'entrée / relative volume at entry](backtests/Backtest_Paolo_RVOL_Curve.md)

---

## 👤 Author & Copyright
* **Author**: **DonVogel Trading**
* **YouTube**: [Don Vogel XRP Trading](https://www.youtube.com/channel/UCC_GEmgAdVLaDxKqHVY0m9A)
* **GitHub**: [@DonVogelTrading](https://github.com/DonVogelTrading)
* **Official Repository**: [paolo-mt5-indicators](https://github.com/DonVogelTrading/paolo-mt5-indicators)
* **Support**: open an [Issue](https://github.com/DonVogelTrading/paolo-mt5-indicators/issues) (no support by private message)
* **Legal Copyright**: © 2026 DonVogel Trading — MIT License
