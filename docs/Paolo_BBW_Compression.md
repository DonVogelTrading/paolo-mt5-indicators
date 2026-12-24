# ⚡ Paolo BBW Compression (MT5)

---

### 🌐 Navigation :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

`Paolo_BBW_Compression` measures the relative bandwidth of Bollinger Bands on a high-period setting (default: 5120) and identifies historical volatility bottlenecks using a sliding lookback compression floor (default: 500 bars).

### 📐 Quantitative Formula
$$\text{BBW (\%)} = \frac{\text{Upper Band} - \text{Lower Band}}{\text{Middle Band (SMA)}} \times 100$$
$$\text{Compression Floor} = \min_{j \in [i - \text{Lookback} + 1, i]} \text{BBW}_j$$

### 🌟 Key Features
- **Zero Freeze Engine**: Optimized linear incremental calculation ensuring instantaneous loading even on multi-million bar M1 histories.
- **Live Real-Time Tick Update**: The ongoing bar adapts tick-by-tick without repainting past bars.
- **Squeeze Detection**: When the blue BBW curve touches or hugs the red dotted line, volatility is at multi-cycle lows, signaling imminent explosive expansion.

### ⚙️ Parameters
| Parameter | Default | Role |
|---|---|---|
| `InpLanguage` | `LANG_AUTO` | User interface language (Auto / EN / FR) |
| `InpBandsPeriod` | `5120` | Base Bollinger Bands period |
| `InpBandsDev` | `2.0` | Standard deviation multiplier |
| `InpAppliedPrice` | `PRICE_CLOSE` | Applied price source |
| `InpLookbackPeriod` | `500` | Lookback period for lowest bandwidth floor |

---

## 🇫🇷 Français

`Paolo_BBW_Compression` mesure la largeur relative des bandes de Bollinger (Bollinger Band Width) sur une grande période macro (5120 par défaut) et trace le plancher de plus basse compression sur une fenêtre d'analyse glissante (500 barres par défaut).

### 📐 Formule Mathématique
$$\text{BBW (\%)} = \frac{\text{Bande Supérieure} - \text{Bande Inférieure}}{\text{Moyenne Mobile Centrale}} \times 100$$
$$\text{Plancher de Compression} = \min_{j \in [i - \text{Lookback} + 1, i]} \text{BBW}_j$$

### 🌟 Atouts Techniques
- **Calcul Linéaire sans Figeage** : Élimination des boucles quadratiques lentes pour un affichage instantané, même sur les graphiques M1 très profonds.
- **Actualisation Temps Réel** : La barre en cours oscille à chaque tick sans jamais modifier les valeurs des bougies clôturées.
- **Détection des Compressibles** : Dès que la courbe bleue atteint la ligne rouge en pointillés, la volatilité est au plus bas du cycle, présageant un breakout directionnel majeur.

---

📈 Étude / Study : [compression et expansion / squeeze and expansion](backtests/Backtest_Paolo_BBW_Compression.md)

---

## 👤 Author & Copyright
* **Author**: **DonVogel Trading**
* **YouTube**: [Don Vogel XRP Trading](https://www.youtube.com/channel/UCC_GEmgAdVLaDxKqHVY0m9A)
* **GitHub**: [@DonVogelTrading](https://github.com/DonVogelTrading)
* **Official Repository**: [paolo-mt5-indicators](https://github.com/DonVogelTrading/paolo-mt5-indicators)
* **Support**: open an [Issue](https://github.com/DonVogelTrading/paolo-mt5-indicators/issues) (no support by private message)
* **Legal Copyright**: © 2026 DonVogel Trading — MIT License
