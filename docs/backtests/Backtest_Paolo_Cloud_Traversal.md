# Backtest — Paolo Cloud Traversal

> Simulated historical results, for information only — see [methodology & limitations](README.md#-english). / Résultats historiques simulés, à titre d'information — voir la [méthode et les limites](README.md#-français).

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

One trade per trend on the 1280 / 5120 cloud, with a stop below the cloud and staged take-profits. **With the default partial take-profits the system is weak (losing on gold M1); without partials it becomes clearly profitable.**

### Rules tested (identical to the indicator, commit 9f4cb35)

- **Trend**: green when MA20 > top of the cloud (MA1280, MA5120), red when MA20 < bottom of the cloud, otherwise unchanged. A colour change re-arms the system.
- **Entry (one trade per trend)**: MA5 and MA20 on the trend side of the cloud; MA5 crosses MA20 (the high of that bar starts the pivot), the pivot follows the highs until the price touches or closes below MA5 (pullback), then entry **at the close** of the first bar closing above the pivot (reverse for a sell).
- **Stop**: bottom of the cloud − 30 points (top + 30 points for a sell), fixed.
- **Take-profits (default)**: 50 % at 1 R, 35 % at 3 R, the remaining 15 % at the trend exit. The stop is **not** moved after TP1.
- **Final exit**: MA20 back below the bottom of the cloud (above the top for a sell), at the close.
- **Direction**: default `DIR_BUY_ONLY`; buy-only, sell-only and both directions were tested.
- Risk 50 $ per trade (100 $ on gold M15). Partial sizes are applied as fractions of the position (not rounded to 0.01 lot).

### Results — default settings (TP 50 % / 35 % / 15 %)

| Market | Direction | Trades | Winners | Total profit | Max drawdown | Losing years | Max losing streak | Best trade |
|---|---|---|---|---|---|---|---|---|
| Gold M1 2009-2026 | Buy only | 1,387 | 37 % | −231 $ | 2,654 $ | 12 / 18 | 14 | 6.3 R |
| Gold M1 | Both | 2,794 | 37 % | −4,770 $ | 6,822 $ | 11 / 18 | 14 | 7.7 R |
| Gold M15 2022-2026 (100 $) | Buy only | 18 | 50 % | +1,838 $ | 167 $ | 0 / 4 | 2 | 12.4 R |
| Bitcoin M15 2012-2026 | Buy only | 89 | 45 % | +4,003 $ | 294 $ | 3 / 15 | 6 | 19.0 R |
| Bitcoin M15 | Both | 175 | 46 % | +4,980 $ | 342 $ | 2 / 15 | 6 | 19.0 R |
| Bitcoin M1 2024-2026 | Both | 803 | 37 % | +1,772 $ | 1,154 $ | 0 / 3 | 13 | 7.6 R |

### Results — without partial take-profits (100 % held until the trend exit)

| Market | Direction | Trades | Winners | Total profit | Max drawdown | Losing years | Max losing streak | Best trade |
|---|---|---|---|---|---|---|---|---|
| Gold M1 2009-2026 | Buy only | 1,387 | 25 % | **+6,419 $** | 3,145 $ | 8 / 18 | 18 | 32.7 R |
| Gold M1 | Both | 2,794 | 23 % | +2,506 $ | 4,828 $ | 11 / 18 | 21 | 41.3 R |
| Gold M1 (MA81920 filter) | Both | 1,416 | 22 % | +4,048 $ | 3,165 $ | 10 / 18 | 26 | 29.9 R |
| Gold M15 (100 $) | Buy only | 18 | 39 % | +8,798 $ | 264 $ | 0 / 4 | 3 | 72.2 R |
| Bitcoin M15 | Buy only | 89 | 29 % | **+21,199 $** | 366 $ | 2 / 15 | 9 | 116.6 R |
| Bitcoin M15 | Both | 175 | 29 % | **+23,156 $** | 398 $ | 2 / 15 | 10 | 116.6 R |
| Bitcoin M1 | Both | 803 | 20 % | +6,896 $ | 1,800 $ | 0 / 3 | 19 | 40.6 R |

### Reading the results

- **The partial take-profits cost most of the profit**: the gains of this system come from a few trends worth 30 to 117 R. Closing 85 % of the position at 1 R and 3 R removes them, while the losing trades still lose a full 1 R (the stop is not moved). Same finding as for the TP1 of the Polarity indicators.
- **Gold M1**: sells were losing in every configuration tested; the default buy-only setting is the right one on gold. Even without partials, gold M1 stays clearly below the Polarity and Alignment systems (8 losing years out of 18).
- **Bitcoin M15**: without partials, comparable to the best systems of this repository (+21,199 $ with a 366 $ drawdown in buy-only mode).
- **Gold M15**: only 18 trades, too few to conclude.
- Compared with the Polarity Double indicator (same cloud), Cloud Traversal enters at the close instead of a stop order, takes only one trade per trend and places a closer stop (below the cloud instead of the previous polarity extreme).

---

## 🇫🇷 Français

Un seul trade par tendance sur le nuage 1280 / 5120, avec un stop sous le nuage et des prises de profit par paliers. **Avec les prises partielles par défaut, le système est faible (perdant sur l'or M1) ; sans prises partielles, il devient nettement gagnant.**

### Règles testées (identiques à l'indicateur, commit 9f4cb35)

- **Tendance** : verte quand la MM20 > haut du nuage (MM1280, MM5120), rouge quand la MM20 < bas du nuage, sinon inchangée. Un changement de couleur réarme le système.
- **Entrée (un seul trade par tendance)** : MM5 et MM20 du côté de la tendance par rapport au nuage ; la MM5 croise la MM20 (le plus haut de cette bougie démarre le pivot), le pivot suit les plus hauts jusqu'à ce que le prix touche ou clôture sous la MM5 (pullback), puis entrée **à la clôture** de la première bougie qui clôture au-dessus du pivot (inverse à la vente).
- **Stop** : bas du nuage − 30 points (haut + 30 points à la vente), fixe.
- **Prises de profit (par défaut)** : 50 % à 1 R, 35 % à 3 R, les 15 % restants à la sortie de tendance. Le stop n'est **pas** déplacé après le TP1.
- **Sortie finale** : retour de la MM20 sous le bas du nuage (au-dessus du haut à la vente), à la clôture.
- **Sens** : `DIR_BUY_ONLY` par défaut ; achat seul, vente seule et les deux sens ont été testés.
- Risque 50 $ par trade (100 $ sur l'or M15). Les parts partielles sont appliquées en fraction de la position (sans arrondi à 0,01 lot).

### Résultats — réglages par défaut (TP 50 % / 35 % / 15 %)

| Marché | Sens | Trades | Gagnants | Gain total | Baisse max | Années perdantes | Série de pertes max | Meilleur trade |
|---|---|---|---|---|---|---|---|---|
| Or M1 2009-2026 | Achat seul | 1 387 | 37 % | −231 $ | 2 654 $ | 12 / 18 | 14 | 6,3 R |
| Or M1 | Deux sens | 2 794 | 37 % | −4 770 $ | 6 822 $ | 11 / 18 | 14 | 7,7 R |
| Or M15 2022-2026 (100 $) | Achat seul | 18 | 50 % | +1 838 $ | 167 $ | 0 / 4 | 2 | 12,4 R |
| Bitcoin M15 2012-2026 | Achat seul | 89 | 45 % | +4 003 $ | 294 $ | 3 / 15 | 6 | 19,0 R |
| Bitcoin M15 | Deux sens | 175 | 46 % | +4 980 $ | 342 $ | 2 / 15 | 6 | 19,0 R |
| Bitcoin M1 2024-2026 | Deux sens | 803 | 37 % | +1 772 $ | 1 154 $ | 0 / 3 | 13 | 7,6 R |

### Résultats — sans prise partielle (100 % gardé jusqu'à la sortie de tendance)

| Marché | Sens | Trades | Gagnants | Gain total | Baisse max | Années perdantes | Série de pertes max | Meilleur trade |
|---|---|---|---|---|---|---|---|---|
| Or M1 2009-2026 | Achat seul | 1 387 | 25 % | **+6 419 $** | 3 145 $ | 8 / 18 | 18 | 32,7 R |
| Or M1 | Deux sens | 2 794 | 23 % | +2 506 $ | 4 828 $ | 11 / 18 | 21 | 41,3 R |
| Or M1 (filtre MM81920) | Deux sens | 1 416 | 22 % | +4 048 $ | 3 165 $ | 10 / 18 | 26 | 29,9 R |
| Or M15 (100 $) | Achat seul | 18 | 39 % | +8 798 $ | 264 $ | 0 / 4 | 3 | 72,2 R |
| Bitcoin M15 | Achat seul | 89 | 29 % | **+21 199 $** | 366 $ | 2 / 15 | 9 | 116,6 R |
| Bitcoin M15 | Deux sens | 175 | 29 % | **+23 156 $** | 398 $ | 2 / 15 | 10 | 116,6 R |
| Bitcoin M1 | Deux sens | 803 | 20 % | +6 896 $ | 1 800 $ | 0 / 3 | 19 | 40,6 R |

### Lecture

- **Les prises partielles coûtent l'essentiel du gain** : les gains de ce système viennent de quelques tendances de 30 à 117 R. Fermer 85 % de la position à 1 R et 3 R les supprime, alors que les trades perdants perdent toujours 1 R complet (le stop n'est pas déplacé). Même constat que pour le TP1 des indicateurs de polarité.
- **Or M1** : les ventes ont été perdantes dans toutes les configurations testées ; le réglage par défaut « achat seul » est le bon sur l'or. Même sans partiel, l'or M1 reste nettement en dessous des systèmes Polarité et Alignement (8 années perdantes sur 18).
- **Bitcoin M15** : sans partiel, comparable aux meilleurs systèmes de ce dépôt (+21 199 $ avec une baisse de 366 $ en achat seul).
- **Or M15** : seulement 18 trades, trop peu pour conclure.
- Par rapport à l'indicateur Polarity Double (même nuage), Cloud Traversal entre à la clôture au lieu d'un ordre stop, ne prend qu'un trade par tendance et place un stop plus proche (sous le nuage au lieu de l'extrême de la polarité précédente).
