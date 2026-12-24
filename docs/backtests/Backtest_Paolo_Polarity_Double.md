# Backtest — Paolo Polarity Double

> Simulated historical results, for information only — see [methodology & limitations](README.md#-english). / Résultats historiques simulés, à titre d'information — voir la [méthode et les limites](README.md#-français).

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

2-MA polarity (MA20 vs the 1280 / 5120 cloud, with memory). Positive on all four data sets; zero losing years on Bitcoin M15 with Entry 1 only.

### Rules tested

- **Polarity**: bullish if MA20 > top of the cloud (MA1280, MA5120), bearish if MA20 < bottom of the cloud, otherwise unchanged.
- **Entry 1**: MA5 and MA20 on the right side of the cloud, MA5 / MA20 pullback, stop order at the breakout of the high before the pullback (low for a sell). Up to 2 entries per polarity (one at a time).
- **Entry 2**: same mechanics, only after the MA1280 / MA5120 cross in the direction of the polarity.
- **Stop**: extreme of the previous polarity (for a buy: low of the previous bearish polarity).
- **Exit**: polarity change.
- **MA81920 filter**: applied on M1 (buy only if close > MA81920, sell only if close < MA81920); not applied on M15.
- **Risk**: 50 $ per trade (100 $ on gold M15). No partial take-profit.

### Results — Entry 1 only

| Market | Period | Trades | Winners | Total profit | Max drawdown | Losing years | Max losing streak | Best trade |
|---|---|---|---|---|---|---|---|---|
| Bitcoin M15 | 2012 → 2026 | 152 | 35 % | +9,781 $ | 334 $ | **0 / 15** | 11 | 33.8 R |
| Bitcoin M1 (81920 filter) | 2024 → 2026 | 426 | 23 % | +3,705 $ | 748 $ | 0 / 3 | 22 | 21.9 R |
| Gold M1 (81920 filter) | 2009 → 2026 | 1,812 | 23 % | +10,268 $ | 1,543 $ | 5 / 18 | 23 | 49.2 R |
| Gold M15 (100 $ risk) | 2022 → 2026 | 33 | 18 % | +1,757 $ | 443 $ | 2 / 5 | 9 | 23.3 R |

### Results — Entry 1 + Entry 2

| Market | Trades | Winners | Total profit | Max drawdown | Losing years | Max losing streak |
|---|---|---|---|---|---|---|
| Bitcoin M15 | 208 | 38 % | +13,863 $ | 406 $ | 1 / 15 | 13 |
| Bitcoin M1 | 571 | 24 % | +5,006 $ | 752 $ | 0 / 3 | 27 |
| Gold M1 | 2,428 | 24 % | +11,897 $ | 2,026 $ | 5 / 18 | 29 |
| Gold M15 | 37 | 16 % | +1,674 $ | 523 $ | 2 / 5 | 11 |

The two entries are separate positions: they can be open at the same time (up to 2 × the risk per trade).

### Reading the results

- Trend system with a **low win rate** (16 to 38 %) offset by a few very large trades: the exit on polarity change lets trends run.
- The **distant stop** is rarely hit; in a range, the exit usually comes from the polarity change with a small loss (often between −0.3 and −0.5 R) rather than a full stop.
- Entry 2 increases profit by 10 to 40 % but also the drawdown and losing streaks.
- Compared with the 3-MA version ([Polarity Triple](Backtest_Paolo_Polarity_Triple.md)), results are very close; on gold M1 the 2-MA version even had fewer losing years with Entry 1 only (5 vs 7 out of 18).

---

## 🇫🇷 Français

### Règles testées

- **Polarité** : acheteuse si MM20 > haut du nuage (MM1280, MM5120), vendeuse si MM20 < bas du nuage, sinon inchangée.
- **Entrée 1** : MM5 et MM20 du bon côté du nuage, pullback MM5 / MM20, ordre stop à la cassure du plus haut d'avant le pullback (plus bas à la vente). Jusqu'à 2 entrées par polarité (une à la fois).
- **Entrée 2** : même mécanique, seulement après le croisement MM1280 / MM5120 dans le sens de la polarité.
- **Stop** : extrême de la polarité précédente (à l'achat : plus bas de la polarité vendeuse précédente).
- **Sortie** : changement de polarité.
- **Filtre MM81920** : appliqué en M1 (achat seulement si clôture > MM81920, vente si clôture < MM81920) ; non appliqué en M15.
- **Risque** : 50 $ par trade (100 $ sur l'or M15). Pas de prise partielle.

### Résultats — Entrée 1 seule

| Marché | Période | Trades | Gagnants | Gain total | Baisse max | Années perdantes | Série de pertes max | Meilleur trade |
|---|---|---|---|---|---|---|---|---|
| Bitcoin M15 | 2012 → 2026 | 152 | 35 % | +9 781 $ | 334 $ | **0 / 15** | 11 | 33,8 R |
| Bitcoin M1 (filtre 81920) | 2024 → 2026 | 426 | 23 % | +3 705 $ | 748 $ | 0 / 3 | 22 | 21,9 R |
| Or M1 (filtre 81920) | 2009 → 2026 | 1 812 | 23 % | +10 268 $ | 1 543 $ | 5 / 18 | 23 | 49,2 R |
| Or M15 (risque 100 $) | 2022 → 2026 | 33 | 18 % | +1 757 $ | 443 $ | 2 / 5 | 9 | 23,3 R |

### Résultats — Entrée 1 + Entrée 2

| Marché | Trades | Gagnants | Gain total | Baisse max | Années perdantes | Série de pertes max |
|---|---|---|---|---|---|---|
| Bitcoin M15 | 208 | 38 % | +13 863 $ | 406 $ | 1 / 15 | 13 |
| Bitcoin M1 | 571 | 24 % | +5 006 $ | 752 $ | 0 / 3 | 27 |
| Or M1 | 2 428 | 24 % | +11 897 $ | 2 026 $ | 5 / 18 | 29 |
| Or M15 | 37 | 16 % | +1 674 $ | 523 $ | 2 / 5 | 11 |

Les deux entrées sont des positions séparées : elles peuvent être ouvertes en même temps (jusqu'à 2 × le risque par trade).

### Lecture

- Système de tendance à **faible taux de réussite** (16 à 38 %) compensé par quelques très gros trades : la sortie au changement de polarité laisse courir les tendances.
- Le **stop lointain** est rarement touché ; en range, la sortie se fait le plus souvent au changement de polarité, avec une petite perte (souvent entre −0,3 et −0,5 R) plutôt qu'un stop complet.
- L'entrée 2 augmente le gain de 10 à 40 % mais aussi la baisse et les séries de pertes.
- Comparé à la version 3 moyennes ([Polarity Triple](Backtest_Paolo_Polarity_Triple.md)), les résultats sont très proches ; sur l'or M1, la version 2 moyennes a même eu moins d'années perdantes avec l'entrée 1 seule (5 contre 7 sur 18).
