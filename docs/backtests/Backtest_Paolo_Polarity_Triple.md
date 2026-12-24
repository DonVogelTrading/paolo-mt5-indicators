# Backtest — Paolo Polarity Triple

> Simulated historical results, for information only — see [methodology & limitations](README.md#-english). / Résultats historiques simulés, à titre d'information — voir la [méthode et les limites](README.md#-français).

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

3-MA polarity (MA20 vs the 320 / 1280 / 5120 cloud, with memory). Zero losing years on Bitcoin M15 (15 years).

### Rules tested

- **Polarity**: bullish if MA20 > max(MA320, MA1280, MA5120), bearish if MA20 < min of the three, otherwise unchanged.
- **Entry 1**: MA5 and MA20 above the cloud (below for a sell), MA5 / MA20 pullback, stop order at the breakout. Up to 2 entries per polarity, one at a time.
- **Entry 2 (indicator setting)**: same mechanics after the MA1280 / MA5120 cross in the direction of the polarity.
- **Stop**: extreme of the previous polarity. **Exit**: polarity change.
- **MA81920 filter** on M1; no filter on M15.
- **Risk**: 50 $ per trade (100 $ on gold M15). **No partial take-profit** (see the effect of the partial below).

### Results — Entry 1 only

| Market | Period | Trades | Winners | Total profit | Max drawdown | Losing years | Max losing streak | Best trade |
|---|---|---|---|---|---|---|---|---|
| Bitcoin M15 | 2012 → 2026 | 147 | 35 % | +9,866 $ | 336 $ | **0 / 15** | 11 | 33.8 R |
| Bitcoin M1 (81920 filter) | 2024 → 2026 | 414 | 23 % | +3,976 $ | 786 $ | 0 / 3 | 21 | 21.9 R |
| Gold M1 (81920 filter) | 2009 → 2026 | 1,763 | 24 % | +9,979 $ | 1,404 $ | 7 / 18 | 20 | 39.4 R |
| Gold M15 (100 $ risk) | 2022 → 2026 | 34 | 21 % | +1,766 $ | 440 $ | 2 / 5 | 9 | 23.3 R |

### Results — Entry 1 + Entry 2 (1280 / 5120 cross)

| Market | Trades | Winners | Total profit | Max drawdown | Losing years | Max losing streak |
|---|---|---|---|---|---|---|
| Bitcoin M15 | 200 | 38 % | +13,927 $ | 408 $ | **0 / 15** | 12 |
| Bitcoin M1 | 546 | 25 % | +5,444 $ | 781 $ | 0 / 3 | 26 |
| Gold M1 | 2,330 | 25 % | +11,825 $ | 1,887 $ | 7 / 18 | 25 |
| Gold M15 | 38 | 18 % | +1,663 $ | 519 $ | 2 / 5 | 11 |

### Effect of the partial take-profit (TP1 50 % at 1 R)

The indicator offers a partial TP1 (`InpUsePartial`). On gold M1 (Entry 1 + Entry 2), it **halves the profit** (+5,438 $) without reducing the drawdown (1,793 $). On Bitcoin M1, it reduced the drawdown in earlier tests. Disabling it on gold is therefore recommended.

### Reading the results

- Results close to the [2-MA version](Backtest_Paolo_Polarity_Double.md); adding MA320 to the cloud makes the polarity slightly more demanding.
- Entry 2 helps mostly on Bitcoin (clear accelerations after the 1280 / 5120 cross). On gold M1 the 1280 / 5120 cross gives more false starts: a second entry after a **deep pullback and strict realignment**, with a stop at the MA1280 / MA5120 midpoint, did much better (gold M1: +17,682 $, drawdown 1,786 $, 4 losing years out of 18). This variant is built into the combined indicator ([Polarity + Alignment](Backtest_Paolo_Polarity_Alignment.md)).

---

## 🇫🇷 Français

### Règles testées

- **Polarité** : acheteuse si MM20 > max(MM320, MM1280, MM5120), vendeuse si MM20 < min des trois, sinon inchangée.
- **Entrée 1** : MM5 et MM20 au-dessus du nuage (en dessous à la vente), pullback MM5 / MM20, ordre stop à la cassure. Jusqu'à 2 entrées par polarité, une à la fois.
- **Entrée 2 (réglage de l'indicateur)** : même mécanique après le croisement MM1280 / MM5120 dans le sens de la polarité.
- **Stop** : extrême de la polarité précédente. **Sortie** : changement de polarité.
- **Filtre MM81920** en M1 ; pas de filtre en M15.
- **Risque** : 50 $ par trade (100 $ sur l'or M15). **Sans prise partielle** (voir plus bas l'effet du partiel).

### Résultats — Entrée 1 seule

| Marché | Période | Trades | Gagnants | Gain total | Baisse max | Années perdantes | Série de pertes max | Meilleur trade |
|---|---|---|---|---|---|---|---|---|
| Bitcoin M15 | 2012 → 2026 | 147 | 35 % | +9 866 $ | 336 $ | **0 / 15** | 11 | 33,8 R |
| Bitcoin M1 (filtre 81920) | 2024 → 2026 | 414 | 23 % | +3 976 $ | 786 $ | 0 / 3 | 21 | 21,9 R |
| Or M1 (filtre 81920) | 2009 → 2026 | 1 763 | 24 % | +9 979 $ | 1 404 $ | 7 / 18 | 20 | 39,4 R |
| Or M15 (risque 100 $) | 2022 → 2026 | 34 | 21 % | +1 766 $ | 440 $ | 2 / 5 | 9 | 23,3 R |

### Résultats — Entrée 1 + Entrée 2 (croisement 1280 / 5120)

| Marché | Trades | Gagnants | Gain total | Baisse max | Années perdantes | Série de pertes max |
|---|---|---|---|---|---|---|
| Bitcoin M15 | 200 | 38 % | +13 927 $ | 408 $ | **0 / 15** | 12 |
| Bitcoin M1 | 546 | 25 % | +5 444 $ | 781 $ | 0 / 3 | 26 |
| Or M1 | 2 330 | 25 % | +11 825 $ | 1 887 $ | 7 / 18 | 25 |
| Or M15 | 38 | 18 % | +1 663 $ | 519 $ | 2 / 5 | 11 |

### Effet de la prise partielle (TP1 50 % à 1 R)

L'indicateur propose un TP1 partiel (`InpUsePartial`). Sur l'or M1 (entrée 1 + entrée 2), il **divise le gain par deux** (+5 438 $) sans réduire la baisse (1 793 $). Sur Bitcoin M1, il réduisait la baisse dans des tests antérieurs. Il est donc conseillé de le désactiver sur l'or.

### Lecture

- Résultats proches de la [version 2 moyennes](Backtest_Paolo_Polarity_Double.md) ; la MM320 ajoutée au nuage rend la polarité un peu plus exigeante.
- L'entrée 2 apporte surtout sur Bitcoin (accélérations nettes après le croisement 1280 / 5120). Sur l'or M1, le croisement 1280 / 5120 donne davantage de faux départs : une deuxième entrée après **pullback profond et réalignement strict**, avec un stop au milieu MM1280 / MM5120, a donné nettement mieux (or M1 : +17 682 $, baisse 1 786 $, 4 années perdantes sur 18). Cette variante est intégrée dans l'indicateur combiné.
