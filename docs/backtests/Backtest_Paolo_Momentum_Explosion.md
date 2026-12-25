# Backtest — Paolo Momentum Explosion

> Simulated historical results, for information only — see [methodology & limitations](README.md#-english). / Résultats historiques simulés, à titre d'information — voir la [méthode et les limites](README.md#-français).

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

Paolo Momentum Explosion is a multi-tier trend-following system designed to capture impulse breakouts and sustained trending moves on gold M1. It combines background filters (MA 20480 + MA5120 slope), a 3-MA structure alignment (320 / 1280 / 5120), and fast pullback breakout triggers (5 MAs or 4 MAs).

### Tested rules (identical to the indicator)

- **Data**: Gold (XAUUSD) M1, 2009 → Dec 2026, costs 0.35 $ per ounce, 1 R = initial risk (50 $).
- **Background trend**: Bullish if MA5120 > MA20480 > MA81920 (Bearish if MA5120 < MA20480 < MA81920).
- **Structure**: 3-MA strict alignment MA320 > MA1280 > MA5120 (long) or inverse (short).
- **Trigger (5-MA mode)**: MA5 / MA20 pullback during alignment, pending stop order at the breakout of the frozen extreme.
- **Slope filter**: MA5120[0] > MA5120[1440] for buy, MA5120[0] < MA5120[1440] for sell.
- **Initial Stop**: Anchored to previous bar's MA1280 (mode 1280) or MA5120 (mode 5120), enforcing minimum 0.15% distance.
- **Trailing Stop**: Trailed on MA80 / MA320 pullbacks (mode 1280) or MA320 / MA1280 pullbacks (mode 5120).
- **Safety exit**: Emergency close on MA320 / MA1280 crossover (mode 1280) or MA1280 / MA5120 crossover (mode 5120).

### Reference Backtest Results

**Default settings (MA 20480 background, MA 5120 slope, trend only):**

| Mode | Trades/yr | Win Rate | Total | Max Drawdown | Losing Years | Total / DD | Win Duration |
|---|---|---|---|---|---|---|---|
| **ME_MODE_1280 (default)** | 56 | 32 % | +401 R | 23.5 R | 4/18 | 17.1 | 1.4 d |
| ME_MODE_5120 | 26 | 35 % | +227 R | 23.0 R | 7/18 | 9.9 | 6.5 d |
| ME_MODE_PYRAMID, max 1 position (benchmark) | 32 | 27 % | +433 R | 37.5 R | 5/18 | 11.6 | 6.3 d |
| ME_MODE_PYRAMID, max 2 | 44 | 26 % | +450 R | 38.4 R | 11.7 | 6.3 d |
| ME_MODE_PYRAMID, max 3 | 48 | 26 % | +429 R | 40.6 R | 10.6 | 6.2 d |
| **ME_MODE_PYRAMID, max 2, adds at 0.5 R (mode default)** | 44 | 26 % | +442 R | 34.3 R | 5/18 | 12.9 | 6.3 d |
| ME_MODE_PYRAMID, max 2, adds at 0.25 R | 44 | 26 % | +437 R | 35.9 R | 5/18 | 12.2 | 6.3 d |
| ME_MODE_PYRAMID, max 3, adds at 0.5 R | 48 | 26 % | +431 R | 38.4 R | 5/18 | 11.2 | 6.2 d |

**4-MA entry mode (20/80 pullback):**

| Mode | Trades/yr | Win Rate | Total | Max Drawdown | Losing Years | Total / DD | Win Duration |
|---|---|---|---|---|---|---|---|
| ME_MODE_1280 | 46 | 32 % | +241 R | 25.6 R | 5/18 | 9.4 | 1.3 d |
| ME_MODE_5120 | 23 | 34 % | +175 R | 20.1 R | 6/18 | 8.7 | 6.7 d |
| ME_MODE_PYRAMID, max 2, adds at 0.5 R | 38 | 25 % | +319 R | 32.5 R | 7/18 | 9.8 | 6.5 d |

**Filter impact (ME_MODE_1280, trend only):**

| Filters | Trades/yr | Total | Max Drawdown | Total / DD |
|---|---|---|---|---|
| Background 20480 + slope 5120 | 56 | +401 R | 23.5 R | 17.1 |
| Background 20480, without slope | 62 | +408 R | 31.0 R | 13.2 |
| Background 81920 alone | 95 | +410 R | 47.8 R | 8.6 |
| Counter-trend alone (81920 background) | 75 | +57 R | 74.3 R | 0.8 |

### Portfolio with Polarity + Alignment system (POL1-A + POL1-B exit 1280/5120, separate slots)

| Portfolio | Total | Max Drawdown | Losing Years | Total / DD |
|---|---|---|---|---|
| POL1 alone | +299 R | 19.0 R | 2/18 | 15.8 |
| POL1 + Momentum Explosion (mode 1280, default) | +700 R | 31.0 R | 3/18 | 22.6 |

### Key Findings

- **Counter-trend is near zero**: generates almost zero edge (0.02 to 0.05 R/trade) with severe drawdown; disabled by default (`InpAllowCounter = false`).
- **Protective filters**: MA 20480 background and MA 5120 slope divide the maximum drawdown by two without hurting total profit.
- **Top portfolio synergy**: Momentum Explosion combines exceptionally well with POL1, producing the best total-to-drawdown ratio across the entire repository (+700 R, 31.0 R DD, ratio 22.6).

### Limitations

- Bar-by-bar simulation on Gold M1; slippage and broker spreads beyond the fixed 0.35 $/oz cost are not modelled.
- Past performance does not guarantee future results.

---

## 🇫🇷 Français

Paolo Momentum Explosion est un système de suivi de tendance multi-niveaux conçu pour capter les accélérations et impulsions directionnelles sur l'or M1. Il combine des filtres de fond (MM 20480 + pente de la MM5120), un alignement de structure 3 MM (320 / 1280 / 5120) et des déclenchements rapides sur pullback et cassure (5 MM ou 4 MM).

### Règles testées (identiques à l'indicateur)

- **Données** : Or (XAUUSD) M1, 2009 → déc. 2026, frais 0,35 $ par once, 1 R = risque initial (50 $).
- **Tendance de fond** : Haussière si MM5120 > MM20480 > MM81920 (Baissière si MM5120 < MM20480 < MM81920).
- **Structure** : Alignement strict 3 MM MM320 > MM1280 > MM5120 (achat) ou inverse (vente).
- **Déclenchement (mode 5 MM)** : Pullback MM5 / MM20 pendant l'alignement, ordre stop en attente à la cassure de l'extrême figé.
- **Filtre de pente** : MM5120[0] > MM5120[1440] à l'achat, MM5120[0] < MM5120[1440] à la vente.
- **Stop initial** : Ancré sur la MM1280 précédente (mode 1280) ou MM5120 (mode 5120), avec respect du seuil minimal de 0,15 %.
- **Trailing Stop** : Suivi sur pullbacks MM80 / MM320 (mode 1280) ou pullbacks MM320 / MM1280 (mode 5120).
- **Sortie de sécurité** : Clôture d'urgence sur croisement inverse MM320 / MM1280 (mode 1280) ou MM1280 / MM5120 (mode 5120).

### Résultats du backtest de référence

**Réglages par défaut (fond 20480, pente 5120, tendance seule) :**

| Mode | Trades/an | Réussite | Total | Drawdown max | Années perdantes | Total / DD | Durée des gagnants |
|---|---|---|---|---|---|---|---|
| **ME_MODE_1280 (défaut)** | 56 | 32 % | +401 R | 23,5 R | 4/18 | 17,1 | 1,4 j |
| ME_MODE_5120 | 26 | 35 % | +227 R | 23,0 R | 7/18 | 9,9 | 6,5 j |
| ME_MODE_PYRAMID, max 1 position (comparaison) | 32 | 27 % | +433 R | 37,5 R | 5/18 | 11,6 | 6,3 j |
| ME_MODE_PYRAMID, max 2 | 44 | 26 % | +450 R | 38,4 R | 6/18 | 11,7 | 6,3 j |
| ME_MODE_PYRAMID, max 3 | 48 | 26 % | +429 R | 40,6 R | 6/18 | 10,6 | 6,2 j |
| **ME_MODE_PYRAMID, max 2, ajouts à 0,5 R (défaut du mode)** | 44 | 26 % | +442 R | 34,3 R | 5/18 | 12,9 | 6,3 j |
| ME_MODE_PYRAMID, max 2, ajouts à 0,25 R | 44 | 26 % | +437 R | 35,9 R | 5/18 | 12,2 | 6,3 j |
| ME_MODE_PYRAMID, max 3, ajouts à 0,5 R | 48 | 26 % | +431 R | 38,4 R | 5/18 | 11,2 | 6,2 j |

**Mode d'entrée 4 MM (pullback 20/80) :**

| Mode | Trades/an | Réussite | Total | Drawdown max | Années perdantes | Total / DD | Durée des gagnants |
|---|---|---|---|---|---|---|---|
| ME_MODE_1280 | 46 | 32 % | +241 R | 25,6 R | 5/18 | 9,4 | 1,3 j |
| ME_MODE_5120 | 23 | 34 % | +175 R | 20,1 R | 6/18 | 8,7 | 6,7 j |
| ME_MODE_PYRAMID, max 2, ajouts à 0,5 R | 38 | 25 % | +319 R | 32,5 R | 7/18 | 9,8 | 6,5 j |

**Effet des filtres (ME_MODE_1280, tendance seule) :**

| Filtres | Trades/an | Total | Drawdown max | Total / DD |
|---|---|---|---|---|
| Fond 20480 + pente 5120 | 56 | +401 R | 23,5 R | 17,1 |
| Fond 20480, sans pente | 62 | +408 R | 31,0 R | 13,2 |
| Fond 81920 seul | 95 | +410 R | 47,8 R | 8,6 |
| Contre-tendance seule (fond 81920) | 75 | +57 R | 74,3 R | 0,8 |

### Portefeuille avec le système Polarity + Alignment (POL1-A + POL1-B sortie 1280/5120, emplacements séparés)

| Portefeuille | Total | Drawdown max | Années perdantes | Total / DD |
|---|---|---|---|---|
| POL1 seul | +299 R | 19,0 R | 2/18 | 15,8 |
| POL1 + Momentum Explosion (mode 1280, défaut) | +700 R | 31,0 R | 3/18 | 22,6 |

### Conclusions

- **Contre-tendance inefficace** : Espérance quasi nulle (0,02 à 0,05 R par trade) avec un drawdown très élevé, d'où `InpAllowCounter = false` par défaut.
- **Impact protecteur des filtres** : La MM 20480 et la pente de la MM5120 divisent le drawdown par deux sans réduire le gain net.
- **Synergie de portefeuille remarquable** : Momentum Explosion se combine parfaitement avec POL1 pour former la combinaison la plus robuste et la plus rentable du dépôt (+700 R, drawdown 31,0 R, ratio 22,6).

### Limites

- Simulation bougie par bougie sur les cours M1 de l'or ; les glissements (slippage) et spreads variables au-delà du coût fixe de 0,35 $/once ne sont pas modélisés.
- Les performances passées ne préjugent pas des performances futures.
