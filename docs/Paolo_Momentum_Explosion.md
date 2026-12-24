# ⚡ Paolo Momentum Explosion

[🇬🇧 English](#english) | [🇫🇷 Français](#français)

---

<a name="français"></a>
## 🇫🇷 Français

### Vue d'ensemble
**Paolo Momentum Explosion** est un système de suivi de tendance haute fréquence conçu pour capter les accélérations et reprises d'impulsion directionnelles. Il s'appuie sur une hiérarchie stricte de 8 moyennes mobiles, un alignement de signal à 5 moyennes, un suivi de pullback rapide et une confirmation par cassure.

Il dispose d'un double ruban d'affichage en sous-fenêtre, de signaux graphiques distincts pour les entrées de tendance (**TREND**) et de contre-tendance (**COUNTER**), ainsi que du suivi graphique complet des stop loss suiveurs et des résultats en R.

---

### Architecture & Règles de Stratégie

#### 1. Tendance de Fond (Ruban Inférieur : 0.0 à 0.9)
- **Avec MM 20480 (`InpUse20480 = true`)** :
  - **Haussier (+1, vert)** : `MM5120 > MM20480 > MM81920`
  - **Baissier (−1, rouge)** : `MM5120 < MM20480 < MM81920`
  - **Neutre (0, gris)** : tout autre agencement
- **Sans MM 20480** :
  - Haussier si `MM5120 > MM81920`, Baissier si `MM5120 < MM81920`.

#### 2. Alignement de Structure 3-MM (Ruban Supérieur : 1.1 à 2.0)
- **Haussier (+1, vert)** : `MM320 > MM1280 > MM5120`
- **Baissier (−1, rouge)** : `MM320 < MM1280 < MM5120`
- **Neutre (0, orange)** : absence d'alignement strict
- Chaque transition vers un alignement strict démarre un nouveau cycle (`cycleId`).

#### 2 bis. Ruban de Polarité (2,2 à 3,1) & Télémétrie du Verrou Macro (Affichage Seul)
- **Bande supérieure (niveau 2,2 à 3,1) : ruban de polarité (affichage pur).** Vert = polarité acheteuse (MM20 > max(320, 1280, 5120)), rouge = polarité vendeuse (MM20 < min(320, 1280, 5120)), gris = indéterminée. **Cette bande est purement visuelle et n'influence aucun signal, aucun stop ni l'EA.**
- **État du verrou macro dans le panneau HUD :** affiche l'état d'armement macro MM5120/MM81920 (`VERROUILLÉ` en rouge / `DÉVERROUILLÉ` en vert après croisement 1280/5120) et la polarité en cours avec l'heure de début. **Cette information est purement informative et n'altère en rien l'exécution des ordres.**

#### 3. Signal de Momentum (5 MM ou 4 MM + Pullback + Cassure)
- **Choix du mode d'entrée (`InpEntryMode`)** :
  - `ME_ENTRY_5MA` (défaut) : alignement 5 MM (`20 > 80 > 320 > 1280 > 5120`), pullback `MMFast` (5) contre `MM20`.
  - `ME_ENTRY_4MA` : alignement 4 MM (`80 > 320 > 1280 > 5120`), pullback `MM20` contre `MM80`.
- **Mécanique de Pullback & Cassure** :
  - En mode 5 MM (achat) : tant que `MM5 > MM20`, le plus haut (`ext`) est suivi. Lorsque `MM5` passe sous `MM20`, le niveau est figé (`level = ext`). L'achat intervient dès que le prix dépasse `level` tant que l'alignement 5-MM est intact.
  - En mode 4 MM (achat) : tant que `MM20 > MM80`, on suit le plus haut. Lorsque `MM20` passe sous `MM80`, on fige le niveau. L'achat intervient à la cassure de ce niveau lorsque `MM20` est revenue au-dessus de `MM80`.
  - Vente symétrique.
- **Classification du signal** :
  - **TREND** : direction du signal identique à la tendance de fond.
  - **COUNTER** : direction opposée à la tendance de fond ou fond neutre.
- **Filtre de pente MM 5120 (`InpUseSlope5120`)** : un signal d'achat requiert `MM5120[i] > MM5120[i - 1440]`, une vente requiert `MM5120[i] < MM5120[i - 1440]`.

#### 4. Modes de Gestion (`InpMode`)
Trois modes configurables déterminent le stop, le trailing, la sécurité et la politique de positions :

| Mode | Stop initial | Trailing (pullbacks) | Sécurité (croisement) | Positions |
|---|---|---|---|---|
| `ME_MODE_1280` (défaut) | MM1280 | 80 / 320 | 320 / 1280 | 1 seule |
| `ME_MODE_5120` | MM5120 | 320 / 1280 | 1280 / 5120 | 1 seule |
| `ME_MODE_PYRAMID` (pyramidage) | MM1280 | 320 / 1280 | 1280 / 5120 | plusieurs, même sens |

Pour activer le pyramidage : `InpMode` = `ME_MODE_PYRAMID` (2 positions max par défaut, ajouts à 0,5 du risque).

- Stop initial sur la barre précédente, élargi à `InpMinSLPercent` = 0,15 % si trop proche.
- Si `InpAutoPairs = false`, les paires manuelles `InpTrailFast/Slow` et `InpSecFast/Slow` sont utilisées.

#### 5. Règle des Positions & Pyramidage
- **Modes `ME_MODE_1280` et `ME_MODE_5120`** : Une seule position à la fois. Nouveaux signaux ignorés (« slot occupé ») tant qu'une position est en cours.
- **Mode `ME_MODE_PYRAMID`** :
  - Sans position : le premier signal valide est pris.
  - Avec position(s) ouverte(s) : une entrée additionnelle n'est autorisée que si (a) elle est dans le **même sens**, (b) l'alignement 320/1280/5120 s'est **reformé** depuis la dernière entrée (nouveau `cycleId`, max 1 entrée par cycle), et (c) le total reste ≤ `InpMaxPyramid` (défaut 2).
  - Chaque ajout a son propre stop sur la 1280 et un **risque réduit** : risque de l'ajout = risque du premier trade × `InpPyramidRiskFactor` (défaut 0,5 ; bornes 0,1 à 1). Le commentaire de l'ordre se termine par « ADD » pour les ajouts. Le panneau affiche le risque prévu pour le prochain ajout.

#### 5 bis. Télémétrie du R en cours & R verrouillé (Positions Ouvertes)
Pour chaque position active, l'indicateur évalue et affiche en temps réel :
- **R en cours** : `(Prix actuel − Prix d'entrée) × sens / Risque initial`.
- **R verrouillé par le stop** : `(Prix du stop − Prix d'entrée) × sens / Risque initial` (négatif tant que le stop est en deçà du prix d'entrée, ex. −1.0R au départ ; positif dès que le trailing stop dépasse le seuil de rentabilité).
- **Affichage dans le panneau HUD (ligne 4)** :
  - *Format complet* : `Positions : 1 | TREND +12.4R (stop +3.1R) | Contre-tendance : OFF`.
  - *Format court* : `Pos 1 : +12.4R (stop +3.1R) | Contre OFF` (ou `Pos 2 : +12.4R / +5.0R | Contre OFF`).
  - *Couleur dynamique* : vert si le cumul des R en cours est positif, rouge si négatif, blanc si neutre.
- **Étiquette graphique à côté du prix (`InpShowLiveR = true`)** :
  - Texte projeté 3 barres en avant du prix actuel (`TREND +12.4R | stop +3.1R`), mis à jour tick par tick, et effacé dès clôture de position.
- *Remarque méthodologique* : ces valeurs sont théoriques et calculées sur les cours de l'indicateur (prix d'entrée exact du signal, sans intégrer le spread de courtage ni les commissions réelles) ; elles peuvent différer légèrement des métriques exactes relevées par l'EA en compte réel.

---

### Backtest de référence

> **Conditions du test** : Or (XAUUSD) en M1, période 2009 à 2026, frais 0,35 $ par once, 1 R = risque initial, signal 5 MM + pullback 5/20 + cassure, résultats passés qui ne garantissent pas les résultats futurs.

**Réglages par défaut (fond 20480, pente 5120, tendance seule) :**

| Mode | Trades/an | Réussite | Total | Drawdown max | Années perdantes | Total / DD | Durée des gagnants |
|---|---|---|---|---|---|---|---|
| **ME_MODE_1280 (défaut)** | 56 | 32 % | +401 R | 23,5 R | 4/18 | 17,1 | 1,4 j |
| ME_MODE_5120 | 26 | 35 % | +227 R | 23,0 R | 7/18 | 9,9 | 6,5 j |
| ME_MODE_PYRAMID, max 1 position (pour comparaison) | 32 | 27 % | +433 R | 37,5 R | 5/18 | 11,6 | 6,3 j |
| ME_MODE_PYRAMID, max 2 | 44 | 26 % | +450 R | 38,4 R | 6/18 | 11,7 | 6,3 j |
| ME_MODE_PYRAMID, max 3 | 48 | 26 % | +429 R | 40,6 R | 6/18 | 10,6 | 6,2 j |
| **ME_MODE_PYRAMID, max 2, ajouts à 0,5 R (défaut du mode)** | 44 | 26 % | +442 R | 34,3 R | 5/18 | 12,9 | 6,3 j |
| ME_MODE_PYRAMID, max 2, ajouts à 0,25 R | 44 | 26 % | +437 R | 35,9 R | 5/18 | 12,2 | 6,3 j |
| ME_MODE_PYRAMID, max 3, ajouts à 0,5 R | 48 | 26 % | +431 R | 38,4 R | 5/18 | 11,2 | 6,2 j |

Les ajouts rapportent en moyenne 0,08 R par trade (2e position) et environ 0 R (3e position), contre 0,74 R pour le premier trade : d'où le risque réduit et la limite de 2 positions par défaut.

**Mode d'entrée 4 MM (pullback 20/80) :**
*(Mêmes conditions : or M1 2009-2026, fond 20480, pente 5120, tendance seule, frais 0,35 $/once)*

| Mode | Trades/an | Réussite | Total | Drawdown max | Années perdantes | Total / DD | Durée des gagnants |
|---|---|---|---|---|---|---|---|
| ME_MODE_1280 | 46 | 32 % | +241 R | 25,6 R | 5/18 | 9,4 | 1,3 j |
| ME_MODE_5120 | 23 | 34 % | +175 R | 20,1 R | 6/18 | 8,7 | 6,7 j |
| ME_MODE_PYRAMID, max 2, ajouts à 0,5 R | 38 | 25 % | +319 R | 32,5 R | 7/18 | 9,8 | 6,5 j |

**Effet des filtres (ME_MODE_1280, tendance seule) :**

| Filtres | Trades/an | Total | Drawdown | Total / DD |
|---|---|---|---|---|
| Fond 20480 + pente 5120 | 56 | +401 R | 23,5 R | 17,1 |
| Fond 20480, sans pente | 62 | +408 R | 31,0 R | 13,2 |
| Fond 81920 seul | 95 | +410 R | 47,8 R | 8,6 |
| Contre-tendance seule (fond 81920) | 75 | +57 R | 74,3 R | 0,8 |

**Conclusions d'analyse** :
1. **Contre-tendance inefficace** : La contre-tendance dégage une espérance quasi nulle (0,02 à 0,05 R par trade) avec un drawdown très élevé, d'où `InpAllowCounter` = false par défaut.
2. **Impact protecteur de la MM 20480 et de la pente 5120** : La 20480 et la pente de la 5120 divisent le drawdown par deux sans réduire le gain.
3. **Meilleur profil** : Le mode 1280 a le meilleur rapport gain/drawdown.
4. **Comparaison 5 MM vs 4 MM** : Avec les mêmes stops et filtres, l'entrée 5 MM (pullback 5/20) donne de meilleurs résultats que l'entrée 4 MM (+401 R contre +241 R en mode 1280, pour un drawdown proche) ; l'entrée 4 MM reste disponible pour des signaux moins fréquents et plus lents.
5. **Pyramidage** : Le pyramidage ajoute peu de gain ; avec des ajouts à 0,5 R il améliore légèrement le rapport gain/drawdown du mode swing (12,9 contre 11,6 avec une seule position), il reste donc une option, pas le défaut.

---

<a name="english"></a>
## 🇬🇧 English

### Overview
**Paolo Momentum Explosion** is an institutional-grade quantitative momentum trend-following system designed to capture impulse breakouts and explosive trends. It leverages an 8-MA multi-tier hierarchy, a 5-MA signal alignment, fast pullback tracking, and dynamic breakout confirmation.

It features a dual subwindow ribbon, dedicated visual markers for **TREND** and **COUNTER** signals, and complete trade telemetry with trailing SL segments and realized R outcomes.

---

### Strategy Logic & Rules

#### 1. Background Trend Ribbon (0.0 to 0.9)
- **With MA 20480 (`InpUse20480 = true`)**:
  - **Bullish (+1, green)**: `MA5120 > MA20480 > MA81920`
  - **Bearish (−1, red)**: `MA5120 < MA20480 < MA81920`
  - **Neutral (0, gray)**: any other sequence
- **Without MA 20480**:
  - Bullish if `MA5120 > MA81920`, Bearish if `MA5120 < MA81920`.

#### 2. Structure Alignment 3-MA Ribbon (1.1 to 2.0)
- **Bullish (+1, green)**: `MA320 > MA1280 > MA5120`
- **Bearish (−1, red)**: `MA320 < MA1280 < MA5120`
- **Neutral (0, orange)**: no strict alignment
- Each new strict alignment starts a fresh cycle counter (`cycleId`).

#### 2 bis. Polarity Ribbon (2.2 to 3.1) & Macro Lock Telemetry (Display Only)
- **3rd Top Ribbon (2.2 to 3.1)**: Displays 3-MA polarity (MA20 vs MA320/MA1280/MA5120 Cloud). Green = Bullish polarity, Red = Bearish polarity, Gray = Neutral/Undetermined. **This ribbon is strictly visual and does not filter signals, change stops, or affect EA execution.**
- **Macro Lock Line in HUD**: Displays current polarity tenure (`since HH:MM`) and macro trend lock status (`LOCKED` in red / `UNLOCKED` in green). **Purely informative telemetry matching Paolo Polarity + Alignment rules.**

#### 3. Signal Mechanics (5 MAs or 4 MAs + Pullback + Breakout)
- **Entry Mode Options (`InpEntryMode`)**:
  - `ME_ENTRY_5MA` (default): 5-MA alignment (`20 > 80 > 320 > 1280 > 5120`), fast pullback `MAFast` (5) vs `MA20`.
  - `ME_ENTRY_4MA`: 4-MA alignment (`80 > 320 > 1280 > 5120`), pullback `MA20` vs `MA80`.
- **Pullback & Breakout Tracking**:
  - In 5-MA mode (buy): while `MA5 > MA20`, extreme high (`ext`) is tracked. When `MA5` dips below `MA20`, `level = ext` is frozen. Triggers when price breaks above `level` while 5-MA alignment holds.
  - In 4-MA mode (buy): while `MA20 > MA80`, extreme high is tracked. When `MA20` dips below `MA80`, level is frozen. Triggers when price breaks above `level` after `MA20` returns above `MA80`.
  - Symmetrical for sell setups.
- **Signal Classification**:
  - **TREND**: signal direction equals background trend direction.
  - **COUNTER**: opposite to background trend or neutral background.
- **Slope Filter (`InpUseSlope5120`)**: Long requires `MA5120[i] > MA5120[i - 1440]`, Short requires `MA5120[i] < MA5120[i - 1440]`.

#### 4. Management Modes (`InpMode`)
Three selectable modes configure initial stop anchor, pullback trailing, safety exit, and position handling:

| Mode | Initial Stop | Trailing (pullbacks) | Safety Exit (cross) | Positions |
|---|---|---|---|---|
| `ME_MODE_1280` (default) | MA1280 | 80 / 320 | 320 / 1280 | 1 position |
| `ME_MODE_5120` | MA5120 | 320 / 1280 | 1280 / 5120 | 1 position |
| `ME_MODE_PYRAMID` (pyramiding) | MA1280 | 320 / 1280 | 1280 / 5120 | multiple, same dir |

To activate pyramiding: `InpMode` = `ME_MODE_PYRAMID` (2 positions max by default, additions at 0.5 risk).

#### 5. Position Rules & Pyramiding
- **`ME_MODE_1280` & `ME_MODE_5120`**: Single position at a time. Subsequent triggers are ignored as "slot busy".
- **`ME_MODE_PYRAMID`**:
  - First trigger opens the base position.
  - Pyramiding entries require: (a) same direction, (b) structure 320/1280/5120 has reformed (new `cycleId`), and (c) total open positions ≤ `InpMaxPyramid` (default 2).

#### 5 bis. Live Floating R & Locked Stop R (Open Positions)
For each active position, the indicator calculates and renders in real time:
- **Live Floating R**: `(Current Close − Entry Price) × dir / Initial Risk`.
- **Locked Stop R**: `(Stop Price − Entry Price) × dir / Initial Risk` (negative when still under risk, e.g. −1.0R at entry; positive once trailing stop passes break-even).
- **HUD Panel Line 4**:
  - *Full format*: `Positions : 1 | TREND +12.4R (stop +3.1R) | Contre-tendance : OFF`.
  - *Compact format*: `Pos 1 : +12.4R (stop +3.1R) | Contre OFF` (or `Pos 2 : +12.4R / +5.0R | Contre OFF`).
  - *Dynamic coloring*: Green if net open R > 0, red if < 0, white if zero.
- **On-Chart Live Label (`InpShowLiveR = true`)**:
  - Real-time text anchored 3 bars ahead of price (`TREND +12.4R | stop +3.1R`), updated tick-by-tick and removed upon exit.
- *Methodological note*: these values are theoretical indicator calculations (exact signal entry price without broker spread or commissions) and may slightly differ from the EA's live broker telemetry.
