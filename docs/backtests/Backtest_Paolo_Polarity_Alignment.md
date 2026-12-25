# Backtest — Paolo Polarity + Alignment

> Simulated historical results, for information only — see [methodology & limitations](README.md#-english). / Résultats historiques simulés, à titre d'information — voir la [méthode et les limites](README.md#-français).

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

This report covers the trading system displayed by the indicator: **POL1-A**, **POL1-B** and **POL2**, filtered by the **macro trend lock** (MA5120 / MA81920 + first MA1280 / MA5120 crossover). The ALI (alignment) system is shown for observation only; its results are in the [MA Alignment backtest](Backtest_Paolo_MA_Alignment.md).

### Rules tested (identical to the indicator)

- **Polarity**: bullish when MA20 is above MA320, MA1280 and MA5120; bearish when below all three. Exit of every position on polarity change.
- **Macro trend lock** (M1): long trend = MA5120 vs MA81920. At each MA5120 / MA81920 crossover all signals are locked; they unlock at the first MA1280 / MA5120 crossover in the long-trend direction that happens after it, and stay unlocked until the next MA5120 / MA81920 crossover. Only signals in the long-trend direction are taken.
- **Hybrid cloud rule**: when the MA5120 is between MA20480 and MA81920, the close, the MA1280 and the slope of the MA5120 over 1,280 bars must all agree with the trade.
- **POL1** (one per polarity): MA5 / MA20 pullback beyond the 3-MA cloud, entry on the breakout of the frozen extreme; stop at the extreme of the previous polarity. **POL1-A**: MA1280 on the right side of MA5120. **POL1-B**: MA1280 on the wrong side of MA5120 but on the right side of MA81920. No POL1 if the MA1280 is on the wrong side of the MA81920.
- **POL2** (one per polarity): strict alignment MA80 > MA320 > MA1280 > MA5120, then deep pullback (MA80 alone back below MA1280), then strict realignment, then MA5 / MA20 pullback and breakout; stop at the MA1280 / MA5120 midpoint (minimum 0.15 %).
- 50 $ risk per position, costs included (gold: 0.35 $ per ounce). POL1 and POL2 can be open at the same time.

### Gold M1, 2010 → 2026 (50 $ per position)

| Configuration | System | Trades | Winners | Profit | Max drawdown | Losing years | Max losing streak | R / trade |
|---|---|---|---|---|---|---|---|---|
| No filter | POL1 + POL2 | 3,658 | 24 % | +13,356 $ | 2,892 $ | 6 / 17 | 38 | 0.08 |
| Hybrid filter only | POL1 + POL2 | 1,684 | 25 % | +19,692 $ | 1,613 $ | 2 / 17 | 36 | 0.25 |
| **Hybrid filter + macro lock (indicator)** | **POL1 + POL2** | **1,362** | **26 %** | **+19,383 $** | **1,389 $** | **1 / 17** | 38 | **0.31** |
| Hybrid filter + macro lock | POL1 | 1,038 | 24 % | +11,075 $ | 930 $ | 6 / 17 | 30 | 0.23 |
| Hybrid filter + macro lock | POL2 | 324 | 33 % | +8,308 $ | 1,085 $ | 2 / 17 | 12 | 0.56 |

- The lock keeps the same profit as the hybrid filter alone, with a smaller drawdown, a better worst year and a single losing year (2018).
- At **25 $ per position** (50 $ maximum at stake): +9,691 $, drawdown 695 $, 1 losing year out of 17.
- Time in position: one position 62 % of the time, two positions (POL1 + POL2) 38 %.

**Year by year (POL1 + POL2, 50 $ per position)**

| Year | Hybrid only | Hybrid + lock | Year | Hybrid only | Hybrid + lock |
|---|---|---|---|---|---|
| 2010 | +28 $ | +283 $ | 2019 | −57 $ | +29 $ |
| 2011 | +2,068 $ | +2,020 $ | 2020 | +1,399 $ | +1,622 $ |
| 2012 | +834 $ | +869 $ | 2021 | +918 $ | +871 $ |
| 2013 | +3,040 $ | +3,184 $ | 2022 | +812 $ | +316 $ |
| 2014 | +2,855 $ | +3,184 $ | 2023 | +987 $ | +1,087 $ |
| 2015 | +190 $ | +395 $ | 2024 | +1,025 $ | +1,264 $ |
| 2016 | +1,955 $ | +1,170 $ | 2025 | +2,480 $ | +1,908 $ |
| 2017 | +575 $ | +275 $ | 2026 | +1,344 $ | +1,407 $ |
| 2018 | −760 $ | −501 $ | | | |

### POL1-A vs POL1-B (gold M1, with lock)

| POL1 type | Trades | Profit | R / trade |
|---|---|---|---|
| POL1-A (MA1280 > MA5120 > MA81920 for a buy) | 601 | +8,168 $ | 0.29 |
| POL1-B (MA5120 > MA1280 > MA81920 for a buy) | 437 | +2,907 $ | 0.15 |

POL1-A is the resumption of the long trend after a failed reversal; POL1-B is the return after a deep pullback once the long trend has been confirmed. Both are profitable; POL1-A earns about twice as much per trade. Only 6 POL1 trades in 16 years occurred with the MA1280 beyond the MA81920 (no statistical weight), hence the rule "no POL1 if the MA1280 is on the wrong side of the MA81920".

### POL1-B exit option (v1.10)

| Version | Total | Max drawdown | Losing years | R / trade |
|---|---|---|---|---|
| POL1-B, exit on polarity change | +64 R | 14.7 R | 8/18 | 0.14 |
| POL1-B, exit on 1280/5120 crossover (`InpPOL1BExit = MA3MA4_CROSS`) | +122 R | 13.2 R | 3/18 | 0.34 |
| POL1 (A + B on same slot, polarity exit) | +241 R | 19.3 R | 5/18 | — |
| **POL1-A + POL1-B exit 1280/5120, separate slots** | **+299 R** | **19.0 R** | **2/18** | — |
| Same setup with a single total position limit | +229 R | — | — | — |

Exiting on the MA1280 / MA5120 crossover doubles POL1-B performance and stabilizes its return distribution; to enable it in the EA, set `InpPOL1BExit` to `MA3MA4_CROSS` (or `MA1280/MA5120 Cross`) and set `InpMaxOpenTrades` ≥ 2.

### Why the macro lock (gold M1, POL1 + POL2 with hybrid filter)

**Results by age of the long trend at entry**

| Age of the long trend | Trades | Result | R / trade |
|---|---|---|---|
| 0 – 5 days | 262 | +24 R | 0.09 |
| 5 – 15 days | 295 | +89 R | 0.30 |
| 15 – 30 days | 277 | +43 R | 0.16 |
| 30 – 60 days | 362 | +146 R | 0.40 |
| > 60 days | 451 | +127 R | 0.28 |

| Long trend | Trades | Result | R / trade |
|---|---|---|---|
| Fails within 15 days | 157 | −52 R | −0.33 |
| Lasts 15 days or more | 1,541 | +473 R | +0.31 |

The losses come from false long-trend changes (MA5120 crossing MA81920 and crossing back within days). The trades removed by the lock (387 trades taken before the first MA1280 / MA5120 crossover of the long trend) made **0 R** in total, with 12 losing years out of 17; POL1 anticipations at the very start of a long trend lost money (−12 R).

**Counter-trend trades (no filter)**

| | With the long trend (MA5120 vs MA81920) | Against the long trend |
|---|---|---|
| POL1 | +191 R · 0.13 R / trade · 5 / 17 losing years | −37 R · −0.02 R / trade · 11 / 17 |
| POL2 | +175 R · 0.45 R / trade · 5 / 17 | −37 R · −0.10 R / trade · 9 / 17 |

Neither entry works against the long trend.

### Rule checks (gold M1, with lock)

| Check | Result | Decision |
|---|---|---|
| POL2 deep pullback: MA80 alone below MA1280 vs MA80 below MA1280 **and** MA320 still above | 324 trades +182 R (0.56) vs 320 trades +199 R (0.62); the gap comes from a single +20 R trade (other differing trades: +0.9 R vs −2.3 R) | MA80 alone (simpler, equivalent) |
| Second POL1 per polarity | 10 trades in 16 years, −3 R | One POL1 per polarity |
| Lock applied in the engine vs filter applied afterwards | Same profit; real drawdown 28 R (vs 24 R with the after-the-fact filter) | Engine figures retained |

### Bitcoin

| Market | Configuration | Trades | Winners | Profit | Max drawdown | Losing years |
|---|---|---|---|---|---|---|
| Bitcoin M1 2024 → 2026 | No filter | 1,010 | 23 % | +8,469 $ | 1,295 $ | 0 / 3 |
| Bitcoin M1 2024 → 2026 | Hybrid filter only | 416 | 25 % | +5,420 $ | 871 $ | 0 / 3 |
| Bitcoin M1 2024 → 2026 | Hybrid filter + macro lock | 346 | 27 % | +2,659 $ | 835 $ | 0 / 3 |
| Bitcoin M15 2012 → 2026 | No filter (filter inactive on M15) | 207 | 33 % | +17,865 $ | 420 $ | 1 / 15 |

On Bitcoin M1, the filter and the lock lower the drawdown but cut the profit by 35 % and 69 %; on that market POL1-B lost money with the lock (−297 $). Bitcoin M1 data only covers three years: the lock is not validated there.

### Investor mode: buys only (`InpDirectionPOL = Buy only`)

| Market | Direction | Trades | Winners | Profit | Max drawdown | Losing years |
|---|---|---|---|---|---|---|
| Gold M1 2010 → 2026 (lock) | **Buys only** | 750 | 28 % | **+11,499 $** | **914 $** | **2 / 17** |
| Gold M1 2010 → 2026 (lock) | Sells only | 612 | 23 % | +7,884 $ | 1,322 $ | 5 / 17 |
| Gold M1 2010 → 2026 (lock) | Both | 1,362 | 26 % | +19,383 $ | 1,389 $ | 1 / 17 |
| Bitcoin M1 2024 → 2026 (no filter) | **Buys only** | 507 | 24 % | **+6,511 $** | 1,283 $ | 0 / 3 |
| Bitcoin M1 2024 → 2026 (no filter) | Sells only | 503 | 23 % | +1,958 $ | 1,335 $ | 1 / 3 |
| Bitcoin M15 2012 → 2026 | **Buys only** | 105 | 40 % | **+16,821 $** | **259 $** | 3 / 15 |
| Bitcoin M15 2012 → 2026 | Sells only | 102 | 26 % | +1,044 $ | 590 $ | 8 / 15 |

- On gold, buys alone make 59 % of the profit with the smallest drawdown (0.34 R per trade vs 0.31 for both directions). On Bitcoin, buys make 77 % (M1) to 94 % (M15) of the profit.
- Sells are what protect the falling years: gold 2013 (gold −28 %) sells +3,163 $, buys +21 $; gold 2014 sells +2,385 $, buys +799 $. With both directions gold has a single losing year.
- Gold (+244 % from 2010 to 2026) and Bitcoin rose strongly over the period, which helped the buys. In a long falling market the lock would block most buys (bearish long trend).

### Settings derived from the tests

| Market | Macro filter (`InpFilterMode`) | Signals | Risk per position (10,000 $ account) |
|---|---|---|---|
| Gold M1 | AUTO (lock active) | POL1-A + POL1-B + POL2 | 25 $ (50 $ max at stake) |
| Bitcoin M1 | OFF (lock not validated on this market) | POL1 + POL2 | 25 $ |
| Bitcoin M15 | AUTO (inactive on M15) | POL1 + POL2 | 25 $ |
| Investor (gold, Bitcoin, stocks) | AUTO on M1, otherwise as above | POL1 + POL2, **Buy only** | 25 $ to 50 $ (one direction: lower drawdown) |

### Limitations

- Bar-by-bar simulation on M1 closes; spreads, slippage and swaps beyond the fixed cost are not modelled.
- MA periods were chosen on these same markets: results are in-sample.
- Past performance does not guarantee future results.

---

## 🇫🇷 Français

Ce rapport porte sur le système affiché par l'indicateur : **POL1-A**, **POL1-B** et **POL2**, filtrés par le **verrou de tendance longue** (MM5120 / MM81920 + premier croisement MM1280 / MM5120). Le système ALI (alignement) est affiché en observation seulement ; ses résultats sont dans le [backtest MA Alignment](Backtest_Paolo_MA_Alignment.md).

### Règles testées (identiques à l'indicateur)

- **Polarité** : acheteuse quand la MM20 est au-dessus des MM320, MM1280 et MM5120 ; vendeuse quand elle est sous les trois. Sortie de toutes les positions au changement de polarité.
- **Verrou de tendance longue** (M1) : tendance longue = MM5120 contre MM81920. À chaque croisement MM5120 / MM81920, tous les signaux sont verrouillés ; ils se déverrouillent au premier croisement MM1280 / MM5120 dans le sens de la tendance longue survenu ensuite, et le restent jusqu'au croisement MM5120 / MM81920 suivant. Seuls les signaux dans le sens de la tendance longue sont pris.
- **Règle du cloud hybride** : quand la MM5120 est entre la MM20480 et la MM81920, la clôture, la MM1280 et la pente de la MM5120 sur 1 280 bougies doivent toutes aller dans le sens du trade.
- **POL1** (un par polarité) : pullback MM5 / MM20 au-delà du nuage des 3 moyennes, entrée à la cassure de l'extrême figé ; stop à l'extrême de la polarité précédente. **POL1-A** : MM1280 du bon côté de la MM5120. **POL1-B** : MM1280 du mauvais côté de la MM5120 mais du bon côté de la MM81920. Pas de POL1 si la MM1280 est du mauvais côté de la MM81920.
- **POL2** (un par polarité) : alignement strict MM80 > MM320 > MM1280 > MM5120, puis pullback profond (la MM80 seule repasse sous la MM1280), puis réalignement strict, puis pullback MM5 / MM20 et cassure ; stop au milieu MM1280 / MM5120 (minimum 0,15 %).
- Risque de 50 $ par position, frais inclus (or : 0,35 $ par once). POL1 et POL2 peuvent être ouverts en même temps.

### Or M1, 2010 → 2026 (50 $ par position)

| Configuration | Système | Trades | Gagnants | Gain | Baisse max | Années perdantes | Série de pertes max | R / trade |
|---|---|---|---|---|---|---|---|---|
| Sans filtre | POL1 + POL2 | 3 658 | 24 % | +13 356 $ | 2 892 $ | 6 / 17 | 38 | 0,08 |
| Filtre hybride seul | POL1 + POL2 | 1 684 | 25 % | +19 692 $ | 1 613 $ | 2 / 17 | 36 | 0,25 |
| **Filtre hybride + verrou (indicateur)** | **POL1 + POL2** | **1 362** | **26 %** | **+19 383 $** | **1 389 $** | **1 / 17** | 38 | **0,31** |
| Filtre hybride + verrou | POL1 | 1 038 | 24 % | +11 075 $ | 930 $ | 6 / 17 | 30 | 0,23 |
| Filtre hybride + verrou | POL2 | 324 | 33 % | +8 308 $ | 1 085 $ | 2 / 17 | 12 | 0,56 |

- Le verrou garde le même gain que le filtre hybride seul, avec une baisse max plus faible, une meilleure pire année et une seule année perdante (2018).
- À **25 $ par position** (50 $ maximum engagés) : +9 691 $, baisse max 695 $, 1 année perdante sur 17.
- Temps en position : une position 62 % du temps, deux positions (POL1 + POL2) 38 %.

**Année par année (POL1 + POL2, 50 $ par position)**

| Année | Hybride seul | Hybride + verrou | Année | Hybride seul | Hybride + verrou |
|---|---|---|---|---|---|
| 2010 | +28 $ | +283 $ | 2019 | −57 $ | +29 $ |
| 2011 | +2 068 $ | +2 020 $ | 2020 | +1 399 $ | +1 622 $ |
| 2012 | +834 $ | +869 $ | 2021 | +918 $ | +871 $ |
| 2013 | +3 040 $ | +3 184 $ | 2022 | +812 $ | +316 $ |
| 2014 | +2 855 $ | +3 184 $ | 2023 | +987 $ | +1 087 $ |
| 2015 | +190 $ | +395 $ | 2024 | +1 025 $ | +1 264 $ |
| 2016 | +1 955 $ | +1 170 $ | 2025 | +2 480 $ | +1 908 $ |
| 2017 | +575 $ | +275 $ | 2026 | +1 344 $ | +1 407 $ |
| 2018 | −760 $ | −501 $ | | | |

### POL1-A contre POL1-B (or M1, avec verrou)

| Type de POL1 | Trades | Gain | R / trade |
|---|---|---|---|
| POL1-A (MM1280 > MM5120 > MM81920 à l'achat) | 601 | +8 168 $ | 0,29 |
| POL1-B (MM5120 > MM1280 > MM81920 à l'achat) | 437 | +2 907 $ | 0,15 |

POL1-A est la reprise de la tendance longue après un faux retournement ; POL1-B est le retour après un pullback profond, une fois la tendance longue confirmée. Les deux sont rentables ; POL1-A gagne environ deux fois plus par trade. Seuls 6 POL1 en 16 ans ont eu lieu avec la MM1280 au-delà de la MM81920 (aucun poids statistique), d'où la règle « pas de POL1 si la MM1280 est du mauvais côté de la MM81920 ».

### Option de sortie POL1-B (v1.10)

| Version | Total | Drawdown max | Années perdantes | R / trade |
|---|---|---|---|---|
| POL1-B, sortie au changement de polarité | +64 R | 14,7 R | 8/18 | 0,14 |
| POL1-B, sortie au croisement 1280/5120 (`InpPOL1BExit = MA3MA4_CROSS`) | +122 R | 13,2 R | 3/18 | 0,34 |
| POL1 (A + B sur le même emplacement, sortie polarité) | +241 R | 19,3 R | 5/18 | — |
| **POL1-A + POL1-B sortie 1280/5120, emplacements séparés** | **+299 R** | **19,0 R** | **2/18** | — |
| Même chose avec une seule position au total | +229 R | — | — | — |

La sortie au croisement 1280/5120 double le résultat du POL1-B et le rend régulier ; pour l'utiliser dans l'EA, régler `InpPOL1BExit` sur le croisement et `InpMaxOpenTrades` ≥ 2.

### Pourquoi le verrou (or M1, POL1 + POL2 avec filtre hybride)

**Résultats selon l'âge de la tendance longue à l'entrée**

| Âge de la tendance longue | Trades | Résultat | R / trade |
|---|---|---|---|
| 0 à 5 jours | 262 | +24 R | 0,09 |
| 5 à 15 jours | 295 | +89 R | 0,30 |
| 15 à 30 jours | 277 | +43 R | 0,16 |
| 30 à 60 jours | 362 | +146 R | 0,40 |
| Plus de 60 jours | 451 | +127 R | 0,28 |

| Tendance longue | Trades | Résultat | R / trade |
|---|---|---|---|
| Échoue en moins de 15 jours | 157 | −52 R | −0,33 |
| Dure 15 jours ou plus | 1 541 | +473 R | +0,31 |

Les pertes viennent des faux changements de tendance longue (la MM5120 croise la MM81920 puis recroise en quelques jours). Les trades écartés par le verrou (387 trades pris avant le premier croisement MM1280 / MM5120 de la tendance longue) faisaient **0 R** au total, avec 12 années perdantes sur 17 ; les POL1 d'anticipation au tout début d'une tendance longue perdaient de l'argent (−12 R).

**Trades contre la tendance longue (sans filtre)**

| | Dans le sens de la tendance longue (MM5120 vs MM81920) | Contre la tendance longue |
|---|---|---|
| POL1 | +191 R · 0,13 R / trade · 5 / 17 années perdantes | −37 R · −0,02 R / trade · 11 / 17 |
| POL2 | +175 R · 0,45 R / trade · 5 / 17 | −37 R · −0,10 R / trade · 9 / 17 |

Aucune des deux entrées ne fonctionne contre la tendance longue.

### Vérifications des règles (or M1, avec verrou)

| Vérification | Résultat | Décision |
|---|---|---|
| Pullback profond POL2 : MM80 seule sous la MM1280, contre MM80 sous la MM1280 **et** MM320 encore au-dessus | 324 trades +182 R (0,56) contre 320 trades +199 R (0,62) ; l'écart vient d'un seul trade à +20 R (autres trades différents : +0,9 R contre −2,3 R) | MM80 seule (plus simple, équivalent) |
| Deuxième POL1 par polarité | 10 trades en 16 ans, −3 R | Un seul POL1 par polarité |
| Verrou codé dans le moteur contre filtre appliqué après coup | Même gain ; baisse max réelle 28 R (contre 24 R avec le filtre après coup) | Chiffres du moteur retenus |

### Bitcoin

| Marché | Configuration | Trades | Gagnants | Gain | Baisse max | Années perdantes |
|---|---|---|---|---|---|---|
| Bitcoin M1 2024 → 2026 | Sans filtre | 1 010 | 23 % | +8 469 $ | 1 295 $ | 0 / 3 |
| Bitcoin M1 2024 → 2026 | Filtre hybride seul | 416 | 25 % | +5 420 $ | 871 $ | 0 / 3 |
| Bitcoin M1 2024 → 2026 | Filtre hybride + verrou | 346 | 27 % | +2 659 $ | 835 $ | 0 / 3 |
| Bitcoin M15 2012 → 2026 | Sans filtre (filtre inactif en M15) | 207 | 33 % | +17 865 $ | 420 $ | 1 / 15 |

Sur le Bitcoin M1, le filtre et le verrou réduisent la baisse max mais coupent le gain de 35 % et 69 % ; sur ce marché, POL1-B perdait avec le verrou (−297 $). Les données Bitcoin M1 ne couvrent que trois ans : le verrou n'y est pas validé.

### Mode investisseur : achats seulement (`InpDirectionPOL = Achat uniquement`)

| Marché | Sens | Trades | Gagnants | Gain | Baisse max | Années perdantes |
|---|---|---|---|---|---|---|
| Or M1 2010 → 2026 (verrou) | **Achats seulement** | 750 | 28 % | **+11 499 $** | **914 $** | **2 / 17** |
| Or M1 2010 → 2026 (verrou) | Ventes seulement | 612 | 23 % | +7 884 $ | 1 322 $ | 5 / 17 |
| Or M1 2010 → 2026 (verrou) | Les deux | 1 362 | 26 % | +19 383 $ | 1 389 $ | 1 / 17 |
| Bitcoin M1 2024 → 2026 (sans filtre) | **Achats seulement** | 507 | 24 % | **+6 511 $** | 1 283 $ | 0 / 3 |
| Bitcoin M1 2024 → 2026 (sans filtre) | Ventes seulement | 503 | 23 % | +1 958 $ | 1 335 $ | 1 / 3 |
| Bitcoin M15 2012 → 2026 | **Achats seulement** | 105 | 40 % | **+16 821 $** | **259 $** | 3 / 15 |
| Bitcoin M15 2012 → 2026 | Ventes seulement | 102 | 26 % | +1 044 $ | 590 $ | 8 / 15 |

- Sur l'or, les achats seuls font 59 % du gain avec la plus petite baisse max (0,34 R par trade contre 0,31 dans les deux sens). Sur le Bitcoin, les achats font 77 % (M1) à 94 % (M15) du gain.
- Ce sont les ventes qui protègent les années de baisse : or 2013 (or −28 %) ventes +3 163 $, achats +21 $ ; or 2014 ventes +2 385 $, achats +799 $. Dans les deux sens, l'or n'a qu'une seule année perdante.
- L'or (+244 % de 2010 à 2026) et le Bitcoin ont fortement monté sur la période, ce qui a aidé les achats. Sur un marché en baisse durable, le verrou bloquerait la plupart des achats (tendance longue vendeuse).

### Réglages issus des tests

| Marché | Filtre macro (`InpFilterMode`) | Signaux | Risque par position (compte 10 000 $) |
|---|---|---|---|
| Or M1 | AUTO (verrou actif) | POL1-A + POL1-B + POL2 | 25 $ (50 $ max engagés) |
| Bitcoin M1 | OFF (verrou non validé sur ce marché) | POL1 + POL2 | 25 $ |
| Bitcoin M15 | AUTO (inactif en M15) | POL1 + POL2 | 25 $ |
| Investisseur (or, Bitcoin, actions) | AUTO en M1, sinon comme ci-dessus | POL1 + POL2, **Achat uniquement** | 25 $ à 50 $ (un seul sens : baisse max plus faible) |

### Limites

- Simulation bougie par bougie sur les clôtures M1 ; spreads, glissements et swaps au-delà du coût fixe non modélisés.
- Les périodes des moyennes ont été choisies sur ces mêmes marchés : les résultats sont « dans l'échantillon ».
- Les performances passées ne préjugent pas des performances futures.
