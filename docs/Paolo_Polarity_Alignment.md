# ⚡ Paolo Polarity + Alignment System (MT5)

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

> **📦 Architecture note**: The calculation engine of this system is modularized in `MQL5/Include/Paolo/PolarityAlignmentEngine.mqh`. The indicator requires this include file to compile.

`Paolo_Polarity_Alignment` displays a complete trend-following system built on moving averages:

1. **Macro trend lock**: decides whether trading is allowed, and in which direction (MA5120 vs MA81920, unlocked by the first MA1280 / MA5120 crossover).
2. **3-MA polarity**: the short-term trend (MA20 vs MA320 / MA1280 / MA5120) that triggers and closes the trades.
3. **Three signal types**: `POL1-A`, `POL1-B` and `POL2`, with entry level, stop and exit drawn on the chart.
4. **Alignment ribbon** (MA80 / MA320 / MA1280 / MA5120), for observation.

> **⚠️ Display-only indicator**: it calculates and draws virtual setups, levels and results. **It never places any order** (no `OrderSend`, no automated trading).

### 🖥️ Reading the subwindow

| Band | Levels | Colors |
|---|---|---|
| **Polarity ribbon** | 1.1 → 1.5 | Green = bullish polarity · Red = bearish polarity · Gray = undefined |
| **Alignment ribbon** | 0.5 → 0.9 | Green = strict bullish alignment · Red = strict bearish alignment · Orange = no strict alignment |
| **Macro lock ribbon** | 0.0 → 0.4 | Gray = locked (no trade) or filter off · Green = unlocked, buys only · Red = unlocked, sells only |
| **Unlock marker** | 0.45 | Gold arrow on the bar where the lock opens (plus a dotted vertical line and "Unlock buy / sell" on the chart) |

Two status lines (top right of the subwindow): line 1 = polarity state, waiting breakout level or open trade with its result in R; line 2 = macro lock state.

### 🔒 1. Macro trend lock

* **Long trend**: bullish when MA5120 > MA81920, bearish when MA5120 < MA81920.
* **Lock**: at each MA5120 / MA81920 crossover, a new long trend starts and **all signals are locked**.
* **Unlock**: at the first crossover of MA1280 over MA5120 in the long-trend direction that happens **after** that crossover (above for a buy, below for a sell).
* **Persistence**: once unlocked, signals stay allowed until the next MA5120 / MA81920 crossover, even if the MA1280 later goes back across the MA5120.
* **Direction**: only signals in the long-trend direction are displayed.
* **Mode** (`InpFilterMode`): `AUTO` = active on M1 only · `ON` = always active · `OFF` = no lock, both directions allowed (ribbon gray, line 2 "MACRO: filter off").
* **History**: the MA81920 needs at least **82,000 bars** (*Tools > Options > Charts > Max bars in chart*). Otherwise line 2 shows "MACRO: not enough history" and no POL signal is displayed.

### ☁️ 2. Hybrid cloud rule (MA20480 / MA81920)

When the MA5120 is between the MA20480 and the MA81920, a signal is only valid if the close, the MA1280 and the slope of the MA5120 over 1,280 bars (`InpHybridSlope`) all agree with the trade direction.

### 🌟 3. 3-MA polarity

* `top = max(MA320, MA1280, MA5120)`, `bot = min(MA320, MA1280, MA5120)`.
* Bullish polarity: MA20 > top. Bearish polarity: MA20 < bot. Between the two, the previous polarity is kept.
* **Exit**: every open POL position closes at the polarity change (marked with its result in R).

### 🎯 4. POL1-A and POL1-B (first entry of a polarity)

One POL1 per polarity, in the long-trend direction, lock open:
* **Trigger**: MA5 and MA20 beyond the 3-MA cloud; while MA5 is beyond MA20 the extreme is recorded; when MA5 crosses back over MA20 that level is frozen (dotted line); entry on its breakout.
* **Stop**: extreme of the previous polarity (minimum 0.15 % of price).
* **Separate Slot**: POL1-A and POL1-B have dedicated trade tracking slots. A POL1-B does not block a subsequent POL1-A if conditions are met.
* **POL1-A**: MA1280 on the right side of MA5120 (buy: MA1280 > MA5120 > MA81920). Resumption of the long trend after a failed reversal.
* **POL1-B**: MA1280 on the wrong side of MA5120 but on the right side of MA81920 (buy: MA5120 > MA1280 > MA81920). Return after a deep pullback, once the long trend has been confirmed.
* **POL1-B Exit Option** (`InpPOL1BExit`):
  - `Polarity` (default): closed on polarity reversal (historical behavior, identical results).
  - `MA1280/MA5120 Cross`: the trade is not closed on polarity reversal. It waits until MA1280 crosses to the right side of MA5120 (`MA3 > MA4` for Buy, `MA3 < MA4` for Sell), and then exits at the close of the bar when MA1280 recrosses against the position. If MA1280 never passes MA5120, the trade is held until stop loss.
* **No POL1** when the MA1280 is on the wrong side of the MA81920 (status line: "POL1 forbidden (1280 / 81920)").

### 💎 5. POL2 (confirmation entry)

One POL2 per polarity, lock open, in the long-trend direction:
* **Strict alignment**: MA80 > MA320 > MA1280 > MA5120 (buy).
* **Deep pullback**: the MA80 alone goes back below the MA1280 (no condition on the MA320).
* **Realignment**: the strict alignment comes back.
* **Trigger**: same MA5 / MA20 pullback and breakout as POL1.
* **Stop**: midpoint (MA1280 + MA5120) / 2 at entry (minimum 0.15 %).

### 📏 6. Alignment system (ALI, observation)

The alignment ribbon is shown by default (`InpShowAliRibbon = true`). ALI virtual trades (strict alignment, 5 / 20 pullback, midpoint stop, exit when the ribbon turns orange) are off by default (`InpShowAliSignals = false`) and also follow the macro lock.

### 🔔 7. Perfect alignment alerts (80 → 81920)

Monitors the full hierarchy of moving averages: MA80 / MA320 / MA1280 / MA5120 / MA20480 / MA81920.
* **Alert 1 (Episode start)**: triggered when all 6 moving averages are strictly aligned (buy: `80 > 320 > 1280 > 5120 > 20480 > 81920`; sell: inverse).
* **Tracking & Pullback (Alert 2)**: keeps track of the extreme reached during the impulse; when MA20 crosses back over MA80, an alert broadcasts the breakout level.
* **Breakout (Alert 3)**: triggered when the price breaks the extreme level, giving the MA320 level as reference stop and MA80 crossing MA1280 as exit.
* **Episode end**: the episode ends silently when MA80 crosses MA1280 against the direction of the alignment.
* Controlled by `InpAlertPerfect` and `InpAlertPerfectPB` (dispatched via `SendPaoloAlert`).

### 🔔 Alert Settings (Section 5)

All alert options are grouped in Section 5 with dedicated switches per signal type and delivery channel:

| Parameter | Type | Default | Role |
|---|:---:|:---:|---|
| `InpAlertMacro` | `bool` | `false` | Long-term macro trend unlock alert (first MA1280 / MA5120 crossover after lock) |
| `InpAlertPolarity` | `bool` | `false` | Short-term polarity reversal alert |
| `InpAlertPOL1` | `bool` | `false` | POL1-A & POL1-B entries and exits (SL or polarity change) |
| `InpAlertPOL2` | `bool` | `false` | POL2 confirmation entries and exits |
| `InpAlertALI` | `bool` | `false` | Alignment (ALI) system entries and exits (if `InpShowAliSignals = true`) |
| `InpAlertPerfect` | `bool` | `true` | Episode start alert for perfect 80→81920 alignment |
| `InpAlertPerfectPB` | `bool` | `true` | MA20/MA80 pullback notification & breakout alerts |
| `InpAlertPopup` | `bool` | `true` | Delivery channel: on-screen PC pop-up and sound alert |
| `InpEnablePush` | `bool` | `false` | Delivery channel: mobile smartphone push notification |

> **📱 Mobile push notifications**: To receive alerts on your smartphone, enable `InpEnablePush = true` and configure your **MetaQuotes ID** in MetaTrader 5: **Tools → Options → Notifications** (*Outils → Options → Notifications*).

### ⚙️ Main inputs

| Input | Default | Role |
|---|---|---|
| `InpFast`, `InpSignal` | 5, 20 | Entry MA and polarity / signal MA |
| `InpMA1` … `InpMA4` | 80, 320, 1280, 5120 | Alignment and polarity MAs |
| `InpFilterMA`, `InpCloudMA` | 81920, 20480 | Long trend and hybrid cloud |
| `InpFilterMode` | AUTO | Macro lock: AUTO (M1 only), ON, OFF |
| `InpEnablePOL1A`, `InpEnablePOL1B`, `InpEnablePOL2` | true | Signal types displayed |
| `InpPOL1BExit` | Polarity | POL1-B exit mode: `Polarity` (default) or `MA1280/MA5120 Cross` |
| `InpDirectionPOL` | Both | Buy only / sell only option |
| `InpMinSLPercent` | 0.15 | Minimum stop distance (% of price) |
| `InpShowUnlockMark` | true | Unlock marker |
| `InpShowAliRibbon` / `InpShowAliSignals` | true / false | Alignment ribbon / ALI trades |

### 💼 Investor mode (buys only)

For an investor who only buys (stocks, Bitcoin, long-term gold accounts):
1. Set `InpDirectionPOL = Buy only` (and `InpDirectionALI = Buy only` if ALI signals are shown).
2. Only bullish POL1-A, POL1-B and POL2 signals are displayed. When the bottom ribbon is **red** (bearish long trend), there is simply nothing to do: stay out and wait.
3. Same management: stop shown, exit at the polarity change.
4. Backtest (gold M1 2010-2026, with lock): buys only +11,499 $, max drawdown 914 $, 2 losing years out of 17, versus +19,383 $ / 1,389 $ / 1 losing year in both directions. Details: [investor mode backtest](backtests/Backtest_Paolo_Polarity_Alignment.md).
5. Trade-off: the drawdown is lower, but the falling years (e.g. gold 2013) bring almost nothing, because those are the years when the sells make money.

### 📌 How to use it

1. Gold M1, at least 82,000 bars loaded, `InpFilterMode = AUTO`.
2. Bottom ribbon **gray**: no trade. **Green**: buys only. **Red**: sells only.
3. Take the POL1-A, POL1-B and POL2 signals displayed; place the stop shown; let the trade run until the stop or the polarity change (no take profit, no manual cut).
4. Risk per position: see the [backtest](backtests/Backtest_Paolo_Polarity_Alignment.md) (POL1 and POL2 can be open at the same time).

---

## 🇫🇷 Français

> **📦 Note d'architecture** : Le moteur de calcul de ce système est modarisé dans `MQL5/Include/Paolo/PolarityAlignmentEngine.mqh`. L'indicateur nécessite ce fichier include pour compiler.

`Paolo_Polarity_Alignment` affiche un système complet de suivi de tendance basé sur les moyennes mobiles :

1. **Verrou de tendance longue** : décide si l'on peut trader, et dans quel sens (MM5120 contre MM81920, déverrouillé par le premier croisement MM1280 / MM5120).
2. **Polarité 3 moyennes** : la tendance courte (MM20 contre MM320 / MM1280 / MM5120) qui déclenche et clôture les trades.
3. **Trois types de signaux** : `POL1-A`, `POL1-B` et `POL2`, avec niveau d'entrée, stop et sortie tracés sur le graphique.
4. **Ruban d'alignement** (MM80 / MM320 / MM1280 / MM5120), en observation.

> **⚠️ Indicateur d'affichage uniquement** : il calcule et trace des configurations, niveaux et résultats virtuels. **Il ne passe aucun ordre** (aucun `OrderSend`, pas de trading automatique).

### 🖥️ Lire la sous-fenêtre

| Bande | Niveaux | Couleurs |
|---|---|---|
| **Ruban polarité** | 1,1 → 1,5 | Vert = polarité acheteuse · Rouge = polarité vendeuse · Gris = indéfinie |
| **Ruban alignement** | 0,5 → 0,9 | Vert = alignement strict acheteur · Rouge = alignement strict vendeur · Orange = pas d'alignement strict |
| **Ruban verrou macro** | 0,0 → 0,4 | Gris = verrouillé (pas de trade) ou filtre désactivé · Vert = déverrouillé, achats seulement · Rouge = déverrouillé, ventes seulement |
| **Marqueur de déverrouillage** | 0,45 | Flèche dorée sur la bougie où le verrou s'ouvre (plus une ligne verticale pointillée et « Déverrouillage achat / vente » sur le graphique) |

Deux lignes d'état (en haut à droite de la sous-fenêtre) : ligne 1 = état de la polarité, niveau de cassure attendu ou trade ouvert avec son résultat en R ; ligne 2 = état du verrou macro.

### 🔒 1. Verrou de tendance longue

* **Tendance longue** : acheteuse quand MM5120 > MM81920, vendeuse quand MM5120 < MM81920.
* **Verrouillage** : à chaque croisement MM5120 / MM81920, une nouvelle tendance longue commence et **tous les signaux sont verrouillés**.
* **Déverrouillage** : au premier croisement de la MM1280 sur la MM5120 dans le sens de la tendance longue survenu **après** ce croisement (au-dessus pour l'achat, en dessous pour la vente).
* **Persistance** : une fois déverrouillés, les signaux restent permis jusqu'au croisement MM5120 / MM81920 suivant, même si la MM1280 repasse ensuite de l'autre côté de la MM5120.
* **Sens** : seuls les signaux dans le sens de la tendance longue sont affichés.
* **Mode** (`InpFilterMode`) : `AUTO` = actif en M1 seulement · `ON` = toujours actif · `OFF` = pas de verrou, les deux sens permis (ruban gris, ligne 2 « MACRO: filtre désactivé »).
* **Historique** : la MM81920 demande au moins **82 000 bougies** (*Outils > Options > Graphiques > Barres max*). Sinon, la ligne 2 affiche « MACRO: historique insuffisant » et aucun signal POL n'est affiché.

### ☁️ 2. Règle du cloud hybride (MM20480 / MM81920)

Quand la MM5120 est entre la MM20480 et la MM81920, un signal n'est valide que si la clôture, la MM1280 et la pente de la MM5120 sur 1 280 bougies (`InpHybridSlope`) vont toutes dans le sens du trade.

### 🌟 3. Polarité 3 moyennes

* `haut = max(MM320, MM1280, MM5120)`, `bas = min(MM320, MM1280, MM5120)`.
* Polarité acheteuse : MM20 > haut. Polarité vendeuse : MM20 < bas. Entre les deux, la polarité précédente est conservée.
* **Sortie** : toute position POL ouverte se clôture au changement de polarité (marquée avec son résultat en R).

### 🎯 4. POL1-A et POL1-B (première entrée d'une polarité)

Un POL1 par polarité, dans le sens de la tendance longue, verrou ouvert :
* **Déclencheur** : MM5 et MM20 au-delà du nuage des 3 moyennes ; tant que la MM5 est au-delà de la MM20, l'extrême est noté ; quand la MM5 repasse la MM20, ce niveau est figé (ligne pointillée) ; entrée à sa cassure.
* **Stop** : extrême de la polarité précédente (minimum 0,15 % du prix).
* **Emplacement dédié** : POL1-A et POL1-B disposent de leur propre créneau de suivi. Un POL1-B n'empêche plus un POL1-A ultérieur.
* **POL1-A** : MM1280 du bon côté de la MM5120 (achat : MM1280 > MM5120 > MM81920). Reprise de la tendance longue après un faux retournement.
* **POL1-B** : MM1280 du mauvais côté de la MM5120 mais du bon côté de la MM81920 (achat : MM5120 > MM1280 > MM81920). Retour après un pullback profond, une fois la tendance longue confirmée.
* **Option de sortie POL1-B** (`InpPOL1BExit`) :
  - `Polarité` (par défaut) : sortie au changement de polarité (comportement historique, résultats identiques).
  - `Croisement MM1280/MM5120` : le trade n'est pas coupé au changement de polarité. Il attend que la MM1280 passe du bon côté de la MM5120 (`MM3 > MM4` à l'achat, `MM3 < MM4` à la vente), puis sort à la clôture dès que la MM1280 recroise en sens inverse. Si la MM1280 ne franchit jamais la MM5120, le trade court jusqu'au stop initial.
* **Pas de POL1** quand la MM1280 est du mauvais côté de la MM81920 (ligne d'état : « POL1 interdit (1280 / 81920) »).

### 💎 5. POL2 (entrée de confirmation)

Un POL2 par polarité, verrou ouvert, dans le sens de la tendance longue :
* **Alignement strict** : MM80 > MM320 > MM1280 > MM5120 (achat).
* **Pullback profond** : la MM80 seule repasse sous la MM1280 (sans condition sur la MM320).
* **Réalignement** : l'alignement strict revient.
* **Déclencheur** : même pullback MM5 / MM20 et cassure que POL1.
* **Stop** : milieu (MM1280 + MM5120) / 2 à l'entrée (minimum 0,15 %).

### 📏 6. Système d'alignement (ALI, observation)

Le ruban d'alignement est affiché par défaut (`InpShowAliRibbon = true`). Les trades virtuels ALI (alignement strict, pullback 5 / 20, stop au milieu, sortie quand le ruban passe à l'orange) sont désactivés par défaut (`InpShowAliSignals = false`) et suivent aussi le verrou macro.

### 🔔 7. Alertes alignement parfait (80 → 81920)

Surveille la hiérarchie complète des moyennes mobiles : MM80 / MM320 / MM1280 / MM5120 / MM20480 / MM81920.
* **Alerte 1 (Début d'épisode)** : déclenchée lorsque les 6 moyennes sont en alignement strict parfait (achat : `80 > 320 > 1280 > 5120 > 20480 > 81920` ; vente : inverse).
* **Suivi & Pullback (Alerte 2)** : suit l'extrême atteint par l'impulsion ; dès que la MM20 croise la MM80, une alerte est émise avec le niveau de cassure attendu.
* **Breakout (Alerte 3)** : déclenchée à la cassure de l'extrême, avec le niveau de la MM320 comme stop de référence et la sortie sur croisement 80/1280.
* **Fin d'épisode** : clôture silencieuse dès que la MM80 croise la MM1280 contre l'alignement.
* Paramétrable via `InpAlertPerfect` et `InpAlertPerfectPB` (diffusées via `SendPaoloAlert`).

### 🔔 Réglages des Alertes (Section 5)

Tous les paramètres d'alerte sont désormais centralisés dans le groupe 5 avec un interrupteur distinct par type d'événement et par canal de diffusion :

| Paramètre | Type | Défaut | Rôle |
|---|:---:|:---:|---|
| `InpAlertMacro` | `bool` | `false` | Alerte déverrouillage tendance longue (premier croisement MM1280/MM5120 après verrou) |
| `InpAlertPolarity` | `bool` | `false` | Alerte changement de polarité courte |
| `InpAlertPOL1` | `bool` | `false` | Signaux d'entrée et sorties POL1-A & POL1-B (SL ou changement de polarité) |
| `InpAlertPOL2` | `bool` | `false` | Signaux d'entrée et sorties POL2 |
| `InpAlertALI` | `bool` | `false` | Signaux d'entrée et sorties du système d'alignement (si `InpShowAliSignals = true`) |
| `InpAlertPerfect` | `bool` | `true` | Alerte début d'épisode d'alignement parfait 80→81920 |
| `InpAlertPerfectPB` | `bool` | `true` | Alerte pullback MM20/MM80 & signal de breakout |
| `InpAlertPopup` | `bool` | `true` | Canal de diffusion : pop-up écran & sonnerie sur le PC |
| `InpEnablePush` | `bool` | `false` | Canal de diffusion : notification push sur smartphone |

> **📱 Pour le téléphone** : Activer `InpEnablePush` et renseigner votre **MetaQuotes ID** dans le terminal MT5 via le menu **Outils → Options → Notifications**.

### ⚙️ Paramètres principaux

| Paramètre | Défaut | Rôle |
|---|---|---|
| `InpFast`, `InpSignal` | 5, 20 | MM d'entrée et MM de polarité / signal |
| `InpMA1` … `InpMA4` | 80, 320, 1280, 5120 | MM d'alignement et de polarité |
| `InpFilterMA`, `InpCloudMA` | 81920, 20480 | Tendance longue et cloud hybride |
| `InpFilterMode` | AUTO | Verrou macro : AUTO (M1 seulement), ON, OFF |
| `InpEnablePOL1A`, `InpEnablePOL1B`, `InpEnablePOL2` | true | Types de signaux affichés |
| `InpPOL1BExit` | Polarité | Mode de sortie POL1-B : `Polarité` (défaut) ou `Croisement MM1280/MM5120` |
| `InpDirectionPOL` | Les 2 sens | Option achat seulement / vente seulement |
| `InpMinSLPercent` | 0,15 | Distance minimale du stop (% du prix) |
| `InpShowUnlockMark` | true | Marqueur de déverrouillage |
| `InpShowAliRibbon` / `InpShowAliSignals` | true / false | Ruban d'alignement / trades ALI |

### 💼 Mode investisseur (achats seulement)

Pour un investisseur qui ne fait que des achats (actions, Bitcoin, comptes or long terme) :
1. Régler `InpDirectionPOL = Achat uniquement` (et `InpDirectionALI = Achat uniquement` si les signaux ALI sont affichés).
2. Seuls les signaux POL1-A, POL1-B et POL2 acheteurs s'affichent. Quand le ruban du bas est **rouge** (tendance longue vendeuse), il n'y a simplement rien à faire : rester dehors et attendre.
3. Même gestion : stop indiqué, sortie au changement de polarité.
4. Backtest (or M1 2010-2026, avec verrou) : achats seulement +11 499 $, baisse max 914 $, 2 années perdantes sur 17, contre +19 383 $ / 1 389 $ / 1 année perdante dans les deux sens. Détails : [backtest mode investisseur](backtests/Backtest_Paolo_Polarity_Alignment.md).
5. Contrepartie : la baisse max est plus faible, mais les années de baisse (par exemple l'or en 2013) ne rapportent presque rien, car ce sont les années où les ventes gagnent.

### 📌 Utilisation

1. Or M1, au moins 82 000 bougies chargées, `InpFilterMode = AUTO`.
2. Ruban du bas **gris** : pas de trade. **Vert** : achats seulement. **Rouge** : ventes seulement.
3. Prendre les signaux POL1-A, POL1-B et POL2 affichés ; placer le stop indiqué ; laisser courir jusqu'au stop ou au changement de polarité (pas de take profit, pas de coupure manuelle).
4. Risque par position : voir le [backtest](backtests/Backtest_Paolo_Polarity_Alignment.md) (POL1 et POL2 peuvent être ouverts en même temps).

---

## 👤 Author & Copyright

* **Author**: **DonVogel Trading**
* **YouTube**: [Don Vogel XRP Trading](https://www.youtube.com/channel/UCC_GEmgAdVLaDxKqHVY0m9A)
* **GitHub**: [@DonVogelTrading](https://github.com/DonVogelTrading)
* **Official Repository**: [paolo-mt5-indicators](https://github.com/DonVogelTrading/paolo-mt5-indicators)
* **Support**: open an [Issue](https://github.com/DonVogelTrading/paolo-mt5-indicators/issues) (no support by private message)
* **Legal Copyright**: © 2026 DonVogel Trading — MIT License

---
📈 Backtest : [résultats historiques / historical results](backtests/Backtest_Paolo_Polarity_Alignment.md)
