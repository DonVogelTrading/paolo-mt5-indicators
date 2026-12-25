# Backtest — Paolo MA Alignment

> Simulated historical results, for information only — see [methodology & limitations](README.md#-english). / Résultats historiques simulés, à titre d'information — voir la [méthode et les limites](README.md#-français).

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

Momentum system on four SMAs (80 / 320 / 1280 / 5120). Best Bitcoin M15 result among the systems of this repository.

### Rules tested (identical to the indicator)

- **Arming**: at each **new** strict alignment MA80 > MA320 > MA1280 > MA5120 (reverse for a sell), if no trade is open; cancelled if the alignment breaks before entry.
- **Entry**: MA5 / MA20 pullback during the strict alignment, stop order at the breakout.
- **Stop**: midpoint of MA1280 / MA5120 at entry time, fixed.
- **Exit**: orange ribbon = MA80 **and** MA320 below MA1280, or MA1280 below MA5120 (reverse for a sell).
- **One position at a time.** Risk 50 $ per trade (100 $ on gold M15).

### Results

| Market | Period | Trades | Winners | Total profit | Max drawdown | Losing years | Max losing streak | Best trade |
|---|---|---|---|---|---|---|---|---|
| Bitcoin M15 | 2012 → 2026 | 221 | 35 % | **+30,788 $** | **331 $** | 2 / 15 | 8 | 224.1 R |
| Bitcoin M1 | 2024 → 2026 | 806 | 31 % | +6,813 $ | 1,233 $ | 1 / 3 | 12 | 31.3 R |
| Gold M1 | 2009 → 2026 | 2,940 | 32 % | +14,018 $ | 3,492 $ | 4 / 18 | 17 | 36.6 R |
| Gold M15 (100 $ risk) | 2022 → 2026 | 37 | 35 % | +1,848 $ | 646 $ | 3 / 5 | 7 | 28.3 R |

#### With the MA81920 filter on M1 (buy only if close > MA81920, sell only if <; available in the combined indicator)

| Market | Trades | Winners | Total profit | Max drawdown | Losing years |
|---|---|---|---|---|---|
| Bitcoin M1 | 462 | 33 % | +5,360 $ | **600 $** | 0 / 3 |
| Gold M1 | 1,842 | 32 % | +13,310 $ | **1,753 $** | 4 / 18 |

### Choice of the MA set (factor 4)

| MA set | Gold M1 2009-2026 | Bitcoin M15 | Bitcoin M1 |
|---|---|---|---|
| 20 / 80 / 320 / 1280 | −12,154 $ (drawdown 17,944 $) | +21,329 $ (721 $) | +2,498 $ (3,877 $) |
| 40 / 160 / 640 / 2560 | −971 $ (11,148 $) | +22,091 $ (726 $) | +9,260 $ (1,324 $) |
| **80 / 320 / 1280 / 5120 (default)** | **+14,018 $ (3,492 $)** | **+30,788 $ (331 $)** | +6,813 $ (1,233 $) |
| 160 / 640 / 2560 / 10240 (10 / 40 entry) | +10,065 $ (1,641 $) | +14,143 $ (219 $) | +5,401 $ (878 $) |
| 320 / 1280 / 5120 / 20480 | +6,550 $ (1,272 $) | +7,854 $ (198 $) | +1,614 $ (583 $) |

Small MA sets are too sensitive to gold's noise; large sets give few trades on M1 / M15.

### 4-MA alignment research (gold M1, results in R)

> **Research notice: these settings are not all available in the current EA.**

| Setting | Trades/yr | Win Rate | Total | Max Drawdown | Losing Years | Total / DD |
|---|---|---|---|---|---|---|
| Classic 3-MA (pullback 80/320, midpoint SL 1280/5120, trailing 80/320) | 25 | 40 % | +180 R | 14.9 R | 4/18 | 12.0 |
| 4-MA, pullback 20/80, midpoint SL, trailing 320/1280, safety exit 1280/5120 | 24 | 32 % | +249 R | 18.5 R | 5/18 | 13.4 |
| 4-MA, same, safety exit 320/1280 | 39 | 38 % | +218 R | 14.9 R | 3/18 | 14.7 |
| 4-MA + filters (slope 20480 < 1.28 % over 4 days, distance 1280/5120 > 0.24 %) | 16 | 40 % | +175 R | 9.3 R | 1/18 | 18.9 |
| Entry at explosion point + filters | 21 | 34 % | +223 R | 12.4 R | 3/18 | 18.0 |

**Portfolio**: **POL1 (A + B 1280/5120) + filtered 4-MA = +474 R, drawdown 22.2 R, 0 losing years out of 18 (worst year 0 R), total/DD 21.4.**

**Findings**:
- Trailing one level above entry (320/1280) lets winners run substantially longer (6 to 7 days vs 2 to 3 days).
- Filters assist slower exits (1280/5120) but penalize faster exits (320/1280).
- Time stops do not improve system robustness.

### Other findings

- **Entry time (gold M1, Paris time)**: taking only signals from 7 am to midnight, profit becomes +12,083 $ (86 % of the total) with a 2,846 $ drawdown and 2 losing years instead of 4; night signals (midnight - 8 am) are the weakest.
- **Profit concentration**: a small share of trades makes most of the profit (best trade: 224 R on Bitcoin M15, 36.6 R on gold M1), with 31 to 35 % winning trades. Do not cut a winning trade before the planned exit.
- **Anticipating the alignment** (entering as soon as MA80 is above the others while MA320 is still below MA1280) improves Bitcoin M15 but strongly degrades gold M1 and Bitcoin M1.
- **Counter-trend vs MA81920** (buy only when MA5120 < MA81920, or sell only when MA5120 > MA81920): losing or clearly worse in every case tested.

---

## 🇫🇷 Français

### Règles testées (identiques à l'indicateur)

- **Armement** : à chaque **nouvel** alignement strict MM80 > MM320 > MM1280 > MM5120 (inverse à la vente), s'il n'y a pas de trade en cours ; annulé si l'alignement se défait avant l'entrée.
- **Entrée** : pullback MM5 / MM20 pendant l'alignement strict, ordre stop à la cassure.
- **Stop** : milieu MM1280 / MM5120 au moment de l'entrée, fixe.
- **Sortie** : ruban orange = MM80 **et** MM320 sous la MM1280, ou MM1280 sous la MM5120 (inverse à la vente).
- **Une position à la fois.** Risque 50 $ par trade (100 $ sur l'or M15).

### Résultats

| Marché | Période | Trades | Gagnants | Gain total | Baisse max | Années perdantes | Série de pertes max | Meilleur trade |
|---|---|---|---|---|---|---|---|---|
| Bitcoin M15 | 2012 → 2026 | 221 | 35 % | **+30 788 $** | **331 $** | 2 / 15 | 8 | 224,1 R |
| Bitcoin M1 | 2024 → 2026 | 806 | 31 % | +6 813 $ | 1 233 $ | 1 / 3 | 12 | 31,3 R |
| Or M1 | 2009 → 2026 | 2 940 | 32 % | +14 018 $ | 3 492 $ | 4 / 18 | 17 | 36,6 R |
| Or M15 (risque 100 $) | 2022 → 2026 | 37 | 35 % | +1 848 $ | 646 $ | 3 / 5 | 7 | 28,3 R |

#### Avec filtre MM81920 en M1 (achat seulement si clôture > MM81920, vente si < ; disponible dans l'indicateur combiné)

| Marché | Trades | Gagnants | Gain total | Baisse max | Années perdantes |
|---|---|---|---|---|---|
| Bitcoin M1 | 462 | 33 % | +5 360 $ | **600 $** | 0 / 3 |
| Or M1 | 1 842 | 32 % | +13 310 $ | **1 753 $** | 4 / 18 |

### Choix de la base de moyennes (facteur 4)

| Base | Or M1 2009-2026 | Bitcoin M15 | Bitcoin M1 |
|---|---|---|---|
| 20 / 80 / 320 / 1280 | −12 154 $ (baisse 17 944 $) | +21 329 $ (721 $) | +2 498 $ (3 877 $) |
| 40 / 160 / 640 / 2560 | −971 $ (11 148 $) | +22 091 $ (726 $) | +9 260 $ (1 324 $) |
| **80 / 320 / 1280 / 5120 (défaut)** | **+14 018 $ (3 492 $)** | **+30 788 $ (331 $)** | +6 813 $ (1 233 $) |
| 160 / 640 / 2560 / 10240 (entrée 10 / 40) | +10 065 $ (1 641 $) | +14 143 $ (219 $) | +5 401 $ (878 $) |
| 320 / 1280 / 5120 / 20480 | +6 550 $ (1 272 $) | +7 854 $ (198 $) | +1 614 $ (583 $) |

Les petites bases sont trop sensibles au bruit de l'or ; les grandes bases donnent peu de trades en M1 / M15.

### Recherche alignement 4 MM (or M1, résultats en R)

> **Recherche : ces réglages ne sont pas tous disponibles dans l'EA actuel.**

| Réglage | Trades/an | Réussite | Total | Drawdown max | Années perdantes | Total / DD |
|---|---|---|---|---|---|---|
| 3 MM classique (pullback 80/320, stop milieu 1280/5120, trailing 80/320) | 25 | 40 % | +180 R | 14,9 R | 4/18 | 12,0 |
| 4 MM, pullback 20/80, stop milieu, trailing 320/1280, sécurité 1280/5120 | 24 | 32 % | +249 R | 18,5 R | 5/18 | 13,4 |
| 4 MM, idem, sécurité 320/1280 | 39 | 38 % | +218 R | 14,9 R | 3/18 | 14,7 |
| 4 MM + filtres (pente 20480 < 1,28 % sur 4 jours, écart 1280/5120 > 0,24 %) | 16 | 40 % | +175 R | 9,3 R | 1/18 | 18,9 |
| Entrée au point d'explosion + filtres | 21 | 34 % | +223 R | 12,4 R | 3/18 | 18,0 |

Portefeuille : **POL1 (A + B 1280/5120) + 4 MM filtré = +474 R, drawdown 22,2 R, 0 année perdante sur 18 (pire année 0 R), total/DD 21,4.**

Conclusions : le trailing un cran au-dessus de l'entrée (320/1280) laisse courir les gagnants (6 à 7 jours contre 2 à 3) ; les filtres aident en sortie lente (1280/5120) mais pénalisent en sortie rapide (320/1280) ; un stop temps n'améliore pas le système.

### Autres constats

- **Heure d'entrée (or M1, heure de Paris)** : en ne prenant que les signaux de 7 h à minuit, le gain passe à +12 083 $ (86 % du total) avec une baisse de 2 846 $ et 2 années perdantes au lieu de 4 ; les signaux de nuit (0 h - 8 h) sont les plus faibles.
- **Concentration des gains** : une petite partie des trades fait l'essentiel du gain (meilleur trade : 224 R sur Bitcoin M15, 36,6 R sur l'or M1), pour 31 à 35 % de trades gagnants. Ne pas couper un trade gagnant avant la sortie prévue.
- **Anticiper l'alignement** (entrer dès que la MM80 passe au-dessus des autres, MM320 encore sous MM1280) améliore Bitcoin M15 mais dégrade fortement l'or M1 et Bitcoin M1.
- **Contre-tendance MM81920** (achat seulement quand MM5120 < MM81920, ou vente seulement quand MM5120 > MM81920) : perdant ou nettement moins bon dans tous les cas testés.
