# Study — Paolo RVOL Curve

> Simulated historical results, for information only — see [methodology & limitations](README.md#-english). / Résultats historiques simulés, à titre d'information — voir la [méthode et les limites](README.md#-français).

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

RVOL Curve gives no buy or sell signal. The question tested: **are the trades of the other indicators better when relative volume is high?**

### Definitions and data

- **RVOL** = volume of the bar / average volume of the 21 previous bars, smoothed over 2 bars (indicator defaults); levels 1.5 (high) and 2.0 (extreme).
- **Bitcoin only** (Bitstamp exchange volume). The gold data used for the other backtests contains no volume, so gold could not be tested.
- For stop-order entries (POL1, POL2, ALI), the RVOL of the **last closed bar before entry** is used, because the volume of the entry bar is not known when the order triggers. For Cloud Traversal (entry at the close), the entry bar is used.

### Results — average R per RVOL group

| Market | System | RVOL < 1 | RVOL 1 - 1.5 | RVOL ≥ 1.5 |
|---|---|---|---|---|
| Bitcoin M15 | POL1 | +1.33 R (94) | +3.11 R (17) | +1.14 R (34) |
| Bitcoin M15 | POL2 | +6.02 R (32) | +0.81 R (9) | +0.79 R (21) |
| Bitcoin M15 | ALI | +2.48 R (146) | +5.29 R (32) | +2.36 R (41) |
| Bitcoin M15 | Cloud Traversal (no partial) | +5.10 R (67) | +1.24 R (28) | +1.13 R (79) |
| Bitcoin M1 | POL1 | +0.23 R (271) | −0.15 R (37) | +0.28 R (106) |
| Bitcoin M1 | POL2 | +0.58 R (76) | +0.15 R (17) | +1.08 R (34) |
| Bitcoin M1 | ALI | +0.33 R (317) | +0.05 R (43) | +0.08 R (102) |
| Bitcoin M1 | Cloud Traversal (no partial) | +0.15 R (384) | +0.16 R (87) | +0.20 R (331) |

(number of trades in brackets)

### Reading the results

- **No consistent effect**: high-RVOL entries are not better than the others. On Bitcoin M15 the best average often comes from the low-RVOL group (a few very large trends started quietly).
- An "RVOL ≥ 1.5 only" filter would have removed most of the profitable trades of every system tested.
- The RVOL Curve remains useful to read the strength of a move in real time, but these tests do not support it as an entry filter for the trend systems of this repository.
- Limits: small groups on M15 (9 to 146 trades), single market, exchange volume (MT5 tick volume may behave differently).

---

## 🇫🇷 Français

RVOL Curve ne donne aucun signal d'achat ou de vente. La question testée : **les trades des autres indicateurs sont-ils meilleurs quand le volume relatif est élevé ?**

### Définitions et données

- **RVOL** = volume de la bougie / volume moyen des 21 bougies précédentes, lissé sur 2 bougies (réglages par défaut) ; seuils 1,5 (fort) et 2,0 (extrême).
- **Bitcoin uniquement** (volume réel de la plateforme Bitstamp). Les données d'or utilisées pour les autres backtests ne contiennent pas de volume : l'or n'a pas pu être testé.
- Pour les entrées par ordre stop (POL1, POL2, ALI), on prend le RVOL de la **dernière bougie clôturée avant l'entrée**, car le volume de la bougie d'entrée n'est pas connu au moment où l'ordre se déclenche. Pour Cloud Traversal (entrée à la clôture), on prend la bougie d'entrée.

### Résultats — R moyen par groupe de RVOL

| Marché | Système | RVOL < 1 | RVOL 1 - 1,5 | RVOL ≥ 1,5 |
|---|---|---|---|---|
| Bitcoin M15 | POL1 | +1,33 R (94) | +3,11 R (17) | +1,14 R (34) |
| Bitcoin M15 | POL2 | +6,02 R (32) | +0,81 R (9) | +0,79 R (21) |
| Bitcoin M15 | ALI | +2,48 R (146) | +5,29 R (32) | +2,36 R (41) |
| Bitcoin M15 | Cloud Traversal (sans partiel) | +5,10 R (67) | +1,24 R (28) | +1,13 R (79) |
| Bitcoin M1 | POL1 | +0,23 R (271) | −0,15 R (37) | +0,28 R (106) |
| Bitcoin M1 | POL2 | +0,58 R (76) | +0,15 R (17) | +1,08 R (34) |
| Bitcoin M1 | ALI | +0,33 R (317) | +0,05 R (43) | +0,08 R (102) |
| Bitcoin M1 | Cloud Traversal (sans partiel) | +0,15 R (384) | +0,16 R (87) | +0,20 R (331) |

(nombre de trades entre parenthèses)

### Lecture

- **Aucun effet régulier** : les entrées avec un RVOL élevé ne sont pas meilleures que les autres. Sur le Bitcoin M15, la meilleure moyenne vient souvent du groupe à RVOL faible (quelques très grosses tendances ont démarré dans le calme).
- Un filtre « RVOL ≥ 1,5 seulement » aurait supprimé la plupart des trades gagnants de chaque système testé.
- La RVOL Curve reste utile pour lire la force d'un mouvement en temps réel, mais ces tests ne la justifient pas comme filtre d'entrée pour les systèmes de tendance de ce dépôt.
- Limites : petits groupes en M15 (9 à 146 trades), un seul marché, volume de plateforme (le volume en ticks de MT5 peut se comporter différemment).
