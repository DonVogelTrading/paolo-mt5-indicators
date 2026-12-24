# Study — Paolo BBW Compression

> Simulated historical results, for information only — see [methodology & limitations](README.md#-english). / Résultats historiques simulés, à titre d'information — voir la [méthode et les limites](README.md#-français).

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

BBW Compression gives no buy or sell signal, so there is no trade backtest. Two questions were tested instead: **does a compression announce an expansion of volatility?** and **are the trades of the other indicators better after a compression?**

### Definitions

- **BBW** = (upper band − lower band) / middle band × 100, Bollinger 5120 / 2.0 on close (indicator default).
- **Floor** = lowest BBW over the lookback window (default 500 bars).
- **Compression** = BBW ≤ floor + 8 %.
- **Expansion** = BBW higher after N bars than at the time of the compression.

### 1. Compression → expansion (one point every 60 bars)

| Market | Lookback | Time in compression | BBW higher after 1,280 bars | BBW higher after 5,120 bars | BBW × 1.5 after 5,120 bars |
|---|---|---|---|---|---|
| Gold M1 2009-2026 | **500 (default)** | 73 % | 37 % (other times 80 %) | 50 % (44 %) | 28 % (22 %) |
| Gold M1 | 5,120 | 26 % | 49 % (48 %) | 72 % (40 %) | 46 % (20 %) |
| Gold M1 | 20,480 | 8 % | 63 % (47 %) | **87 %** (46 %) | **70 %** (23 %) |
| Bitcoin M15 2012-2026 | **500 (default)** | 72 % | 33 % (82 %) | 50 % (39 %) | 31 % (27 %) |
| Bitcoin M15 | 5,120 | 28 % | 46 % (47 %) | 67 % (40 %) | 49 % (23 %) |
| Bitcoin M15 | 20,480 | 7 % | 57 % (46 %) | **90 %** (44 %) | **73 %** (26 %) |

- **With the default 500-bar lookback, the indicator is in compression 73 % of the time**: with a 5120-bar band, BBW moves slowly and is almost always close to its 500-bar low. After such a "compression", the band keeps shrinking over the next 1,280 bars more often than not. The default setting does not identify real squeezes.
- **With a lookback of 5,120 to 20,480 bars**, a compression is rare (7-28 % of the time) and is followed by an expansion of the band within 5,120 bars in 67 to 90 % of cases (40-46 % at other times).
- The band expands, but **the direction is unknown**: the absolute price move over the next 5,120 bars is only slightly larger after a compression (gold 1.23 % vs 1.15 %, Bitcoin M15 23.6 % vs 18.9 % with a 20,480 lookback).

### 2. Trades of the other systems after a compression (lookback 20,480, bar before entry)

| Market | System | Trades after compression | Average R | Other trades | Average R |
|---|---|---|---|---|---|
| Gold M1 | POL1 | 363 | **+0.33 R** | 1,400 | +0.07 R |
| Gold M1 | ALI | 358 | **+0.39 R** | 2,572 | +0.06 R |
| Gold M1 | Cloud Traversal (no partial) | 531 | **+0.16 R** | 2,255 | −0.01 R |
| Gold M1 | POL2 | 11 | −0.55 R | 467 | +0.37 R |
| Bitcoin M15 | POL1 | 30 | +1.71 R | 106 | +1.37 R |
| Bitcoin M15 | ALI | 31 | **+8.59 R** | 184 | +1.63 R |
| Bitcoin M15 | Cloud Traversal (no partial) | 33 | +4.55 R | 136 | +2.33 R |
| Bitcoin M1 | POL1 | 70 | **+0.89 R** | 344 | +0.07 R |
| Bitcoin M1 | ALI | 38 | +0.65 R | 424 | +0.21 R |

- **POL1, ALI and Cloud Traversal trades taken after a real compression were on average much better** on the three data sets: a trend starting from a compressed market goes further.
- POL2 almost never triggers after a compression (it occurs after a deep pullback, inside an established trend).
- **Not a filter**: keeping only the trades after a compression would remove most of the total profit (gold M1 ALI: 140 R instead of 306 R). Use the compression as a quality indicator for a signal, not as a condition.
- With the default 500-bar lookback, almost every trade is "in compression" (e.g. 1,667 of the 1,763 POL1 gold M1 trades): no useful separation.

### Practical takeaway

To detect real squeezes, set `InpLookbackPeriod` to at least the Bollinger period (5,120), ideally about 20,480 bars on M1 / M15. With 500 bars, the red floor line is almost always touched.

---

## 🇫🇷 Français

BBW Compression ne donne aucun signal d'achat ou de vente : il n'y a donc pas de backtest de trades. Deux questions ont été testées à la place : **une compression annonce-t-elle une expansion de la volatilité ?** et **les trades des autres indicateurs sont-ils meilleurs après une compression ?**

### Définitions

- **BBW** = (bande haute − bande basse) / bande centrale × 100, Bollinger 5120 / 2,0 sur la clôture (réglage par défaut).
- **Plancher** = plus bas BBW sur la fenêtre (500 bougies par défaut).
- **Compression** = BBW ≤ plancher + 8 %.
- **Expansion** = BBW plus élevé N bougies plus tard qu'au moment de la compression.

### 1. Compression → expansion (un point toutes les 60 bougies)

| Marché | Fenêtre | Temps en compression | BBW plus haut 1 280 bougies après | BBW plus haut 5 120 bougies après | BBW × 1,5 après 5 120 bougies |
|---|---|---|---|---|---|
| Or M1 2009-2026 | **500 (défaut)** | 73 % | 37 % (autres moments 80 %) | 50 % (44 %) | 28 % (22 %) |
| Or M1 | 5 120 | 26 % | 49 % (48 %) | 72 % (40 %) | 46 % (20 %) |
| Or M1 | 20 480 | 8 % | 63 % (47 %) | **87 %** (46 %) | **70 %** (23 %) |
| Bitcoin M15 2012-2026 | **500 (défaut)** | 72 % | 33 % (82 %) | 50 % (39 %) | 31 % (27 %) |
| Bitcoin M15 | 5 120 | 28 % | 46 % (47 %) | 67 % (40 %) | 49 % (23 %) |
| Bitcoin M15 | 20 480 | 7 % | 57 % (46 %) | **90 %** (44 %) | **73 %** (26 %) |

- **Avec la fenêtre par défaut de 500 bougies, l'indicateur est en compression 73 % du temps** : avec des bandes sur 5120 bougies, le BBW bouge lentement et reste presque toujours proche de son plus bas sur 500 bougies. Après une telle « compression », les bandes continuent le plus souvent à se resserrer pendant les 1 280 bougies suivantes. Le réglage par défaut ne repère pas de vraies compressions.
- **Avec une fenêtre de 5 120 à 20 480 bougies**, la compression est rare (7 à 28 % du temps) et elle est suivie d'une expansion des bandes dans les 5 120 bougies dans 67 à 90 % des cas (40 à 46 % le reste du temps).
- Les bandes s'élargissent, mais **le sens est inconnu** : le mouvement de prix absolu sur les 5 120 bougies suivantes n'est qu'un peu plus grand après une compression (or 1,23 % contre 1,15 %, Bitcoin M15 23,6 % contre 18,9 % avec une fenêtre de 20 480).

### 2. Trades des autres systèmes après une compression (fenêtre 20 480, bougie avant l'entrée)

| Marché | Système | Trades après compression | R moyen | Autres trades | R moyen |
|---|---|---|---|---|---|
| Or M1 | POL1 | 363 | **+0,33 R** | 1 400 | +0,07 R |
| Or M1 | ALI | 358 | **+0,39 R** | 2 572 | +0,06 R |
| Or M1 | Cloud Traversal (sans partiel) | 531 | **+0,16 R** | 2 255 | −0,01 R |
| Or M1 | POL2 | 11 | −0,55 R | 467 | +0,37 R |
| Bitcoin M15 | POL1 | 30 | +1,71 R | 106 | +1,37 R |
| Bitcoin M15 | ALI | 31 | **+8,59 R** | 184 | +1,63 R |
| Bitcoin M15 | Cloud Traversal (sans partiel) | 33 | +4,55 R | 136 | +2,33 R |
| Bitcoin M1 | POL1 | 70 | **+0,89 R** | 344 | +0,07 R |
| Bitcoin M1 | ALI | 38 | +0,65 R | 424 | +0,21 R |

- **Les trades POL1, ALI et Cloud Traversal pris après une vraie compression ont été en moyenne bien meilleurs** sur les trois jeux de données : une tendance qui part d'un marché compressé va plus loin.
- POL2 ne se déclenche presque jamais après une compression (elle arrive après un pullback profond, dans une tendance déjà installée).
- **Pas un filtre** : ne garder que les trades après compression supprimerait la plus grande partie du gain total (ALI or M1 : 140 R au lieu de 306 R). La compression sert d'indication de qualité d'un signal, pas de condition.
- Avec la fenêtre par défaut de 500 bougies, presque tous les trades sont « en compression » (par exemple 1 667 des 1 763 trades POL1 sur l'or M1) : aucune séparation utile.

### En pratique

Pour repérer de vraies compressions, régler `InpLookbackPeriod` au moins sur la période des bandes (5 120), idéalement vers 20 480 bougies en M1 / M15. Avec 500 bougies, la ligne rouge du plancher est presque toujours touchée.
