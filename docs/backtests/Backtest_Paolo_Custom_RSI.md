# Backtest — Paolo Custom RSI

> Simulated historical results, for information only — see [methodology & limitations](README.md#-english). / Résultats historiques simulés, à titre d'information — voir la [méthode et les limites](README.md#-français).

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

Test of the **full-cycle arrows** of the indicator (RSI 21). The indicator displays the arrows but no stop or exit: the trade management below was added for the test. **Buy arrows are profitable on gold and Bitcoin from M15 to H4; sell arrows are not; M1 is losing.**

### Rules tested

- **Buy arrow (indicator)**: RSI 21 reaches 70 while its last extreme was ≤ 30 (full cycle from oversold to overbought). Sell arrow: the reverse (70 → 30).
- **Entry**: at the close of the arrow bar.
- **Stop**: lowest low of the cycle since the start of the last oversold run (highest high since the last overbought run for a sell), fixed.
- **Exit**: RSI reaches the opposite zone (≤ 30 for a buy, ≥ 70 for a sell), at the close. A second exit, RSI crossing back through 50, was also tested.
- RSI with Wilder smoothing on close (same as MT5). Timeframes above M1 are built from M1 data (gold) or M15 data (Bitcoin).
- **Results in R** (1 R = risk per trade, fractional size, costs included): at 50 $ per trade, +100 R ≈ +5,000 $.

### Results — exit in the opposite zone

| Market | Timeframe | Direction | Trades | Winners | Total | Max drawdown | Losing years | Max losing streak | Best trade |
|---|---|---|---|---|---|---|---|---|---|
| Gold 2009-2026 | M1 | Buy | 8,651 | 32 % | −707 R | 844 R | 14 / 18 | 24 | 14.0 R |
| Gold | M15 | Buy | 682 | 41 % | +52 R | 21 R | 5 / 18 | 15 | 11.3 R |
| Gold | H1 | Buy | 191 | 38 % | +50 R | 9.5 R | 5 / 18 | 6 | 8.8 R |
| Gold | H1 | Both | 381 | 37 % | +36 R | 7.4 R | 5 / 18 | 8 | 8.8 R |
| Gold | H4 | Buy | 43 | 60 % | +28 R | 2.3 R | 5 / 18 | 4 | 5.8 R |
| Bitcoin 2024-2026 | M1 | Buy | 2,495 | 33 % | −14 R | 59 R | 2 / 3 | 17 | 13.6 R |
| Bitcoin 2012-2026 | M15 | Buy | 774 | 39 % | +243 R | 47 R | 3 / 15 | 21 | 14.8 R |
| Bitcoin | H1 | Buy | 210 | 42 % | **+145 R** | **6.8 R** | 3 / 15 | 6 | 21.4 R |
| Bitcoin | H1 | Both | 420 | 40 % | +157 R | 16.6 R | 2 / 15 | 8 | 21.4 R |
| Bitcoin | H4 | Buy | 55 | 55 % | +113 R | 2.5 R | 5 / 15 | 4 | 34.1 R |

**Sell arrows alone** (opposite-zone exit): gold −46 R (M15), −14 R (H1), −3 R (H4); Bitcoin −29 R (M15), +12 R (H1), +3 R (H4). **D1**: too few signals (6 to 11 buys in 14-18 years) to conclude.

### Exit when the RSI crosses back through 50

Much worse everywhere: gold H1 buys −2 R (instead of +50 R), Bitcoin H1 buys +13 R (instead of +145 R), Bitcoin M15 buys −20 R (instead of +243 R). The cycle must be held until the opposite zone.

### Trend filter: price above MA320 (factor 16)

Optional filter (`InpUseTrendFilter`): a buy arrow is kept only if the close is above the MA320 (MA20 × 16), a sell arrow only if it is below. Buy arrows, exit in the opposite zone. Gold data: MetaTrader 5 export, 2004 → 2026 (H1 from 2009).

| Market | Timeframe | Filter | Trades | Winners | Total | Max drawdown | Losing years | Max losing streak |
|---|---|---|---|---|---|---|---|---|
| Gold | H4 | none | 56 | 57 % | +42.5 R | 2.3 R | 6 / 22 | 4 |
| Gold | H4 | **price > MA320** | 43 | **63 %** | **+42.9 R** | **1.4 R** | 6 / 21 | **2** |
| Gold | H1 | none | 180 | 38 % | +42.7 R | 9.5 R | 5 / 17 | 6 |
| Gold | H1 | price > MA320 | 135 | 39 % | +34.6 R | **4.3 R** | 4 / 17 | 5 |
| Bitcoin | H4 | none | 55 | 55 % | +113.0 R | 2.5 R | 5 / 15 | 4 |
| Bitcoin | H4 | price > MA320 | 31 | 65 % | +88.3 R | 1.6 R | 5 / 14 | 3 |
| Bitcoin | H1 | none | 209 | 43 % | +146.3 R | 6.8 R | 3 / 15 | 6 |
| Bitcoin | H1 | price > MA320 | 165 | 44 % | +123.3 R | 10.8 R | 4 / 15 | 7 |

- **Gold H4**: same profit with a drawdown almost halved and never more than 2 losses in a row — the best configuration tested.
- Gold H1 and Bitcoin H4: lower drawdown for a lower total. Bitcoin H1: the filter does not help.
- Two other factor-16 filters were tested and kept out: MA20 > MA320 (too restrictive) and RSI 336 > 50 (mixed).
- D1: almost every signal passes the filter, no change.

### Reading the results

- The full-cycle arrow works as a **trend-following signal on buys**: low win rate (38-42 % on M15 / H1) offset by large winners.
- **H1 is the best compromise** on both markets: profitable with a small drawdown and short losing streaks. H4 has a better win rate but few trades.
- **M1 is losing** on both markets (too much noise for a 21-period RSI). Avoid the arrows on M1.
- Sells are weak or losing on both markets over the periods tested (long-term uptrends of gold and Bitcoin): the `InpSignalDirection = DIR_BUY_ONLY` setting is the one supported by these tests.
- Only the indicator's arrow was tested. The full RSI 21 method (trade 1 after a pullback below 50 and an MA5 / MA20 cross, cascading stops) was not simulated here.

---

## 🇫🇷 Français

Test des **flèches de cycle complet** de l'indicateur (RSI 21). L'indicateur affiche les flèches mais aucun stop ni sortie : la gestion de trade ci-dessous a été ajoutée pour le test. **Les flèches d'achat sont gagnantes sur l'or et le Bitcoin de M15 à H4 ; les flèches de vente ne le sont pas ; le M1 est perdant.**

### Règles testées

- **Flèche d'achat (indicateur)** : le RSI 21 atteint 70 alors que son dernier extrême était ≤ 30 (cycle complet de la survente au surachat). Flèche de vente : l'inverse (70 → 30).
- **Entrée** : à la clôture de la bougie de la flèche.
- **Stop** : plus bas du cycle depuis le début de la dernière zone de survente (plus haut depuis la dernière zone de surachat à la vente), fixe.
- **Sortie** : le RSI atteint la zone opposée (≤ 30 pour un achat, ≥ 70 pour une vente), à la clôture. Une deuxième sortie, au retour du RSI à 50, a aussi été testée.
- RSI avec lissage de Wilder sur la clôture (comme MT5). Les unités de temps au-dessus du M1 sont construites à partir des données M1 (or) ou M15 (Bitcoin).
- **Résultats en R** (1 R = risque par trade, taille fractionnaire, frais inclus) : à 50 $ par trade, +100 R ≈ +5 000 $.

### Résultats — sortie dans la zone opposée

| Marché | Unité de temps | Sens | Trades | Gagnants | Total | Baisse max | Années perdantes | Série de pertes max | Meilleur trade |
|---|---|---|---|---|---|---|---|---|---|
| Or 2009-2026 | M1 | Achat | 8 651 | 32 % | −707 R | 844 R | 14 / 18 | 24 | 14,0 R |
| Or | M15 | Achat | 682 | 41 % | +52 R | 21 R | 5 / 18 | 15 | 11,3 R |
| Or | H1 | Achat | 191 | 38 % | +50 R | 9,5 R | 5 / 18 | 6 | 8,8 R |
| Or | H1 | Deux sens | 381 | 37 % | +36 R | 7,4 R | 5 / 18 | 8 | 8,8 R |
| Or | H4 | Achat | 43 | 60 % | +28 R | 2,3 R | 5 / 18 | 4 | 5,8 R |
| Bitcoin 2024-2026 | M1 | Achat | 2 495 | 33 % | −14 R | 59 R | 2 / 3 | 17 | 13,6 R |
| Bitcoin 2012-2026 | M15 | Achat | 774 | 39 % | +243 R | 47 R | 3 / 15 | 21 | 14,8 R |
| Bitcoin | H1 | Achat | 210 | 42 % | **+145 R** | **6,8 R** | 3 / 15 | 6 | 21,4 R |
| Bitcoin | H1 | Deux sens | 420 | 40 % | +157 R | 16,6 R | 2 / 15 | 8 | 21,4 R |
| Bitcoin | H4 | Achat | 55 | 55 % | +113 R | 2,5 R | 5 / 15 | 4 | 34,1 R |

**Flèches de vente seules** (sortie zone opposée) : or −46 R (M15), −14 R (H1), −3 R (H4) ; Bitcoin −29 R (M15), +12 R (H1), +3 R (H4). **D1** : trop peu de signaux (6 à 11 achats en 14 à 18 ans) pour conclure.

### Sortie au retour du RSI à 50

Nettement moins bon partout : achats or H1 −2 R (au lieu de +50 R), achats Bitcoin H1 +13 R (au lieu de +145 R), achats Bitcoin M15 −20 R (au lieu de +243 R). Il faut garder le cycle jusqu'à la zone opposée.

### Filtre de tendance : prix au-dessus de la MM320 (facteur 16)

Filtre optionnel (`InpUseTrendFilter`) : une flèche d'achat n'est gardée que si la clôture est au-dessus de la MM320 (MM20 × 16), une flèche de vente seulement si elle est en dessous. Flèches d'achat, sortie dans la zone opposée. Données or : export MetaTrader 5, 2004 → 2026 (H1 depuis 2009).

| Marché | Unité de temps | Filtre | Trades | Gagnants | Total | Baisse max | Années perdantes | Série de pertes max |
|---|---|---|---|---|---|---|---|---|
| Or | H4 | aucun | 56 | 57 % | +42,5 R | 2,3 R | 6 / 22 | 4 |
| Or | H4 | **prix > MM320** | 43 | **63 %** | **+42,9 R** | **1,4 R** | 6 / 21 | **2** |
| Or | H1 | aucun | 180 | 38 % | +42,7 R | 9,5 R | 5 / 17 | 6 |
| Or | H1 | prix > MM320 | 135 | 39 % | +34,6 R | **4,3 R** | 4 / 17 | 5 |
| Bitcoin | H4 | aucun | 55 | 55 % | +113,0 R | 2,5 R | 5 / 15 | 4 |
| Bitcoin | H4 | prix > MM320 | 31 | 65 % | +88,3 R | 1,6 R | 5 / 14 | 3 |
| Bitcoin | H1 | aucun | 209 | 43 % | +146,3 R | 6,8 R | 3 / 15 | 6 |
| Bitcoin | H1 | prix > MM320 | 165 | 44 % | +123,3 R | 10,8 R | 4 / 15 | 7 |

- **Or H4** : même gain avec une baisse presque divisée par deux et jamais plus de 2 pertes d'affilée — la meilleure configuration testée.
- Or H1 et Bitcoin H4 : baisse plus faible pour un total plus faible. Bitcoin H1 : le filtre n'aide pas.
- Deux autres filtres facteur 16 ont été testés et écartés : MM20 > MM320 (trop restrictif) et RSI 336 > 50 (mitigé).
- D1 : presque tous les signaux passent le filtre, aucun changement.

### Lecture

- La flèche de cycle complet fonctionne comme un **signal de suivi de tendance à l'achat** : taux de réussite faible (38-42 % en M15 / H1) compensé par de gros gains.
- **Le H1 est le meilleur compromis** sur les deux marchés : gagnant avec une baisse faible et des séries de pertes courtes. Le H4 a un meilleur taux de réussite mais peu de trades.
- **Le M1 est perdant** sur les deux marchés (trop de bruit pour un RSI 21). Éviter les flèches en M1.
- Les ventes sont faibles ou perdantes sur les deux marchés sur les périodes testées (tendances haussières de long terme de l'or et du Bitcoin) : le réglage `InpSignalDirection = DIR_BUY_ONLY` est celui que ces tests soutiennent.
- Seule la flèche de l'indicateur a été testée. La méthode RSI 21 complète (trade 1 après pullback sous 50 et croisement MM5 / MM20, stops en cascade) n'a pas été simulée ici.
