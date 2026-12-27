# Changelog

## Paolo Momentum Explosion EA 1.21 : journal des signaux ignorés
- **EA Paolo Momentum Explosion (v1.21)** :
  - Chaque signal ignoré par le moteur est écrit dans le journal avec son motif (avant : aucun message).
  - Les signaux armés mais non posés à cause de `InpDirection` ou `InpAllowCounter` sont aussi journalisés (une ligne par cycle).
  - Ces messages partent en alerte / push si `InpAlerts` ou `InpPush` sont activés.
  - Aucun changement des entrées, des stops ni de la gestion.

## Paolo Momentum Explosion 1.26 : alerte de polarité
- **Indicateur Paolo Momentum Explosion (v1.26)** :
  - Nouvelle alerte quand la polarité change (MM20 au-dessus ou en dessous des MM 320/1280/5120), à la clôture de la bougie : pop-up et/ou push selon `InpAlerts` et `InpPush`.
  - Information seulement : aucun signal, aucune flèche, aucun ordre.
  - **Nouvel input final** `InpAlertPolarity` (défaut `true`), placé en fin de liste pour ne pas décaler l'appel de l'EA.
  - Pas d'alerte sur l'historique ni au chargement du graphique.

## Paolo Momentum Explosion EA 1.20 : paramètres réorganisés
- **EA Paolo Momentum Explosion (v1.20)** :
  - Le groupe 6 devient « Panneau & Affichage » (panneau, position, taille, fond, indicateur du testeur).
  - Nouveau groupe 7 « Alertes & Export », placé en dernier : alertes sonores, notifications push, export CSV.
  - Libellés corrigés : les options désactivées par défaut affichent « [ ] ».
  - Aucun nom de paramètre ne change : les réglages existants sont conservés.

## Paolo Momentum Explosion EA 1.19 : panneau en texte seul
- **EA Paolo Momentum Explosion (v1.19)** :
  - Panneau en texte seul par défaut, sans fond, pour ne pas masquer le graphique ; **nouvel input final** `InpPanelBackground` (défaut `false`) pour remettre le fond sombre.
  - Titre du panneau sur deux lignes (le mode et le moteur passent en ligne 2) : les étiquettes MT5 sont limitées à 63 caractères, la ligne était coupée.
  - Garde-fou : toute ligne de plus de 63 caractères est tronquée proprement.

## Paolo Momentum Explosion EA 1.18 : panneau déplaçable
- **EA Paolo Momentum Explosion (v1.18)** :
  - Le panneau télémétrique n'utilise plus `Comment()` (toujours en haut à gauche, caché par le LiveStream ProfitHUD) : il est dessiné en objets graphiques (`ME_PNL_*`) sur un fond sombre.
  - Position par défaut : haut droite, juste sous le nom de l'EA.
  - **Nouveaux inputs finaux (groupe 6)** : `InpPanelCorner`, `InpPanelX`, `InpPanelY`, `InpPanelFontSize`.
  - Les objets sont supprimés au retrait de l'EA.

## Paolo Momentum Explosion 1.25 : étiquette de sortie plus grande (taille, police et dégagement)
- **Indicateur Paolo Momentum Explosion (v1.25)** :
  - **Nouvel input final (groupe 6)** : `InpExitFontSize` (défaut `11`) permettant de régler séparément la taille de l'étiquette de sortie (`Sécurité` / `Trail` / `Stop`).
  - **Police typographique renforcée** : passage à la police `"Arial Black"` pour le libellé de sortie `nameLbl`.
  - **Dégagement vertical accru** : décalage rehaussé à `price + 0.8 * avgH` (au lieu de `0.5 * avgH`) pour éviter tout chevauchement avec la croix de sortie.
  - Préservation stricte de la taille `InpLabelFontSize` sur les autres étiquettes de signaux, stops et HUD.

## Paolo Momentum Explosion 1.24 : étiquette R en cours plus visible (couleur, taille et police)
- **Indicateur Paolo Momentum Explosion (v1.24)** :
  - **Nouveaux inputs finaux (groupe 6)** :
    - `InpLiveRColor` (défaut `clrYellow`) : couleur dédiée pour l'étiquette de R en cours sur le graphique (si `clrNONE`, revient à la couleur du type de signal).
    - `InpLiveRFontSize` (défaut `11`) : taille agrandie pour une lecture immédiate.
  - **Police typographique renforcée** : passage à la police `"Arial Black"` avec mise à jour continue des propriétés `OBJPROP_FONT`, `OBJPROP_FONTSIZE` et `OBJPROP_COLOR` même sur les étiquettes existantes, assurant une parfaite lisibilité sur tous fonds et nuages d'indicateurs (rouge, bleu, noir).

## Paolo Momentum Explosion 1.23 : étiquette R en cours protégée contre la coupure par l'échelle de prix
- **Indicateur Paolo Momentum Explosion (v1.23)** :
  - **Repositionnement temporel à la barre en cours** : suppression du décalage futur de 3 barres (`labelTime = g_lastBarTime`), éliminant tout risque de débordement vers l'axe de prix droit en cas de faible décalage de graphique.
  - **Ancrage à droite (`ANCHOR_RIGHT_LOWER` / `ANCHOR_RIGHT_UPPER`)** : l'étiquette se développe vers la gauche au-dessus des dernières bougies et reste intégralement lisible dans toutes les configurations de zoom et de décalage de fenêtre.

## Paolo Momentum Explosion 1.22 : dégagement de l'étiquette R en cours hors de la ligne de prix
- **Indicateur Paolo Momentum Explosion (v1.22)** :
  - **Repositionnement vertical des étiquettes `InpShowLiveR`** : décalage calculé à `(0.6 + p) × g_lastAvgH` évitant que la ligne de prix Bid ne traverse le texte en son milieu.
  - **Ancrage directionnel** :
    - Positions acheteuses (`dir == 1`) : texte positionné au-dessus du cours avec ancre `ANCHOR_LEFT_LOWER`.
    - Positions vendeuses (`dir == -1`) : texte positionné en dessous du cours avec ancre `ANCHOR_LEFT_UPPER`.
  - **Mise à jour dynamique de l'ancre** : réassignation continue de `OBJPROP_ANCHOR` à chaque tick lors de la mise à jour des objets existants.

## Paolo Custom RSI 1.10 : badge adaptatif aux fenêtres étroites
- **Indicateur Paolo Custom RSI (v1.10)** :
  - **Nouvel input `InpBadgeLayout` (`ENUM_RSI_BADGE_LAYOUT`)** placé en fin de liste (groupe 10) :
    - `BADGE_AUTO` (défaut) : bascule automatique sur 2 lignes lorsque la largeur nécessaire dépasse la largeur disponible du graphique (`CHART_WIDTH_IN_PIXELS`).
    - `BADGE_ONE_LINE` : maintien strict sur une seule ligne.
    - `BADGE_TWO_LINES` : disposition systématique sur deux lignes (Ligne 1 : RSI et volume ; Ligne 2 : RVOL et statut).
  - **Élagage intelligent anti-coupure** : en mode 2 lignes sous espace fortement restreint, suppression progressive de la variation entre crochets `[...]` puis du rappel de la barre précédente `(Préc: ...)`.
  - **Plafonnement dynamique** : la largeur du badge est strictement bornée à la largeur disponible (`avail`), évitant tout débordement hors graphique.
  - **Réactivité au redimensionnement** : intégration de `OnChartEvent` réévaluant immédiatement le badge lors de `CHARTEVENT_CHART_CHANGE`.
- **Documentation (`docs/Paolo_Custom_RSI.md`)** :
  - Description complète en français et en anglais du paramètre `InpBadgeLayout` et du mécanisme adaptatif.

## Paolo Momentum Explosion 1.21 : fiabilisation du libellé ADD pour les ajouts en pyramide
- **Indicateur Paolo Momentum Explosion (v1.21)** :
  - **Correction de la détection des ajouts (`isAdd`)** : dans `UpdateHUD` et sur les étiquettes graphiques de R en direct (`InpShowLiveR`), le suffixe `ADD` s'appuie désormais directement sur la propriété moteur `positions[p].isAdd` au lieu de la condition d'index `p > 0`. Si une position initiale est clôturée avant une position additionnelle, cette dernière conserve ainsi fidèlement sa mention `ADD`.

## Paolo Momentum Explosion 1.20 : affichage du R en cours et du R verrouillé des positions ouvertes
- **Indicateur Paolo Momentum Explosion (v1.20)** :
  - **Télémétrie du R en direct dans le panneau HUD** :
    - Calcul en temps réel pour chaque position active : R flottant `(prix − entrée) × sens / risque` et R verrouillé par le stop `(stop − entrée) × sens / risque`.
    - Format complet : `Positions : 1 | TREND +12.4R (stop +3.1R) | Contre-tendance : ON/OFF` (avec mention `ADD` pour les ajouts en pyramide).
    - Format compact : `Pos 1 : +12.4R (stop +3.1R) | Contre ON/OFF` ou `Pos 2 : +12.4R / +5.0R | Contre ON/OFF`.
    - Code couleur dynamique de la ligne : vert si le cumul des R en cours est positif, rouge s'il est négatif, blanc si nul.
  - **Étiquette graphique sur le cours (`InpShowLiveR = true`)** :
    - Nouvel input final (groupe 6) affichant un texte `TREND +12.4R | stop +3.1R` décalé de 3 barres à droite du cours actuel avec étagement vertical anti-chevauchement.
    - Rafraîchissement tick par tick et suppression automatique dès clôture de la position.
- **Documentation (`docs/Paolo_Momentum_Explosion.md`)** :
  - Description détaillée en français et anglais des calculs de R flottant et verrouillé, avec précision méthodologique sur leur nature théorique sans frais de courtage.

## Paolo Momentum Explosion 1.19 : identification fiable de la sous-fenêtre pour l'échelle
- **Indicateur Paolo Momentum Explosion (v1.19)** :
  - **Correction du ciblage de sous-fenêtre dans `AdjustScale()`** : suppression du fallback forcé à `sub = 1` lorsque `ChartWindowFind()` retourne `< 1` (par exemple au tout premier appel avant création effective du volet). La fonction quitte désormais proprement (`return`) sans altérer la hauteur d'une autre sous-fenêtre (comme Paolo Custom RSI).
  - **Mémorisation et suivi dynamique (`g_subWin`)** : mémorisation de l'indice de sous-fenêtre valide dans une variable globale, avec rafraîchissement automatique lors de l'événement `CHARTEVENT_CHART_CHANGE` pour suivre l'ajout ou la suppression d'indicateurs tiers.
  - **Suppression de l'appel prématuré dans `OnInit`** : le calibrage de l'échelle intervient dès le premier `OnCalculate` / `UpdateHUD` une fois la sous-fenêtre pleinement initialisée.

## Paolo Momentum Explosion 1.18 : échelle verticale automatique selon la hauteur de la sous-fenêtre
- **Indicateur Paolo Momentum Explosion (v1.18)** :
  - **Échelle dynamique adaptative (`AdjustScale`)** : suppression de la borne fixe `#property indicator_maximum 6.5`. La valeur maximale de l'échelle est désormais calculée en temps réel selon la hauteur en pixels de la sous-fenêtre (`CHART_HEIGHT_IN_PIXELS`), garantissant que les lignes du panneau HUD disposent toujours de l'espace nécessaire au-dessus des bandes (2.0 ou 3.1) sans chevauchement, y compris dans les fenêtres basses.
  - **Seuil d'application de 1 %** : mise à jour de `IndicatorSetDouble(INDICATOR_MAXIMUM)` uniquement si la variation dépasse 1 % pour éviter les rafraîchissements graphiques superflus.
  - **Gestion du redimensionnement** : appel de `AdjustScale()` dans `OnInit`, à chaque `UpdateHUD` et lors de l'événement `CHARTEVENT_CHART_CHANGE`.
  - **Précision de la détection de largeur** : ciblage explicite de la sous-fenêtre 0 (`ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0)`) pour l'activation du format HUD compact en mode auto.

## Paolo Momentum Explosion 1.17 : correction polarité barres initiales, recalibrage lot marché et HUD compact
- **Indicateur Paolo Momentum Explosion (v1.17)** :
  - **Initialisation de la bande de polarité** : ajout explicite de `BufPolLow[i] = EMPTY_VALUE`, `BufPolHigh[i] = EMPTY_VALUE` et `BufPolColor[i] = 2` dans le bloc d'historique préliminaire `i < InpMA81920`, évitant les tracés aléatoires sur les premières barres non calculées.
  - **Panneau HUD adaptatif pour fenêtres étroites** : nouvel input final `InpHUDFormat` (`HUD_AUTO`, `HUD_FULL`, `HUD_COMPACT`). En mode `HUD_AUTO`, bascule automatiquement en format court compact si la largeur de fenêtre est inférieure à 900 pixels.
  - **Réactivité au redimensionnement** : intégration de `OnChartEvent` réévaluant immédiatement le format HUD lors de `CHARTEVENT_CHART_CHANGE`.
- **Expert Advisor Paolo Momentum Explosion EA (v1.17)** :
  - **Recalibrage du lot d'entrée au marché** : dans `HandleArmedSignal`, si le prix dépasse déjà le niveau de cassure lors de l'ordre, le lot est recalculé sur la distance réelle `curMarket` → `slPrice` au lieu de `targetPrice` → `slPrice`. Le risque effectif reste ainsi rigoureusement maîtrisé même en présence d'un glissement de cours.

## Paolo LiveStream Profit HUD 2.01 : correction de l'ordre de tracé des objets (textes cachés par le fond)
- **Indicateur Paolo LiveStream Profit HUD (v2.01)** :
  - **Correction du z-order** : création de l'objet rectangulaire de fond `objBG` en premier au début de `UpdateDashboard` avant tout appel à `SetLabel`.
  - **Purge préventive** : suppression des labels textuels si `objBG` vient d'être instancié afin qu'ils soient systématiquement recréés après le fond et restent toujours visibles au premier plan.
  - **Nettoyage renforcé à l'initialisation** : garantie que tous les objets graphiques du préfixe sont supprimés dans `OnInit` avant le premier rendu.

## Paolo LiveStream Profit HUD 2.00 : distinction profit paire et compte, filtrage magic number
- **Indicateur Paolo LiveStream Profit HUD (v2.00)** :
  - **P&L latent de la paire en gros chiffre** : calculé en temps réel par la somme de `POSITION_PROFIT + POSITION_SWAP` pour les positions ouvertes sur le symbole du graphique. Si aucune position n'est ouverte sur la paire, affiche `0.00` en gris.
  - **Ligne P&L latent du compte** : sous-ligne compacte sous le gros chiffre (`Compte | Account : +19.75 $`) affichant `ACCOUNT_PROFIT` (vert si positif, rouge si négatif, gris si neutre).
  - **Double lecture journalière (Paire & Compte)** :
    - `Jour | Today : paire +0.00 $ · compte +0.00 $` pour le profit net encaissé depuis 00:00 heure serveur.
    - `Score : paire 0W-0L · compte 0W-0L (0 %)` consolidé par position fermée (`DEAL_POSITION_ID`).
  - **Nouvel input `InpScope` (`ENUM_HUD_SCOPE`)** :
    - `SCOPE_BOTH` (défaut) : affichage simultané paire + compte.
    - `SCOPE_SYMBOL` : affichage exclusif de la paire.
    - `SCOPE_ACCOUNT` : affichage exclusif du compte global.
  - **Nouvel input optionnel `InpMagicFilter`** : filtre les calculs de la paire sur un magic number spécifique (ex: EA Momentum Explosion).
  - **Titre unifié** : en-tête `SYMBOLE • TF — LIVE P&L` en doré clarifiant la portée du gros chiffre.
  - **Mise à l'échelle dynamique** : adaptation automatique de la hauteur et de la largeur du cadre rectangulaire selon les lignes actives et la langue sélectionnée.
- **Documentation (`docs/Paolo_LiveStream_ProfitHUD.md`)** :
  - Mise à jour complète FR et EN des paramètres `InpScope`, `InpMagicFilter` et du détail des calculs séparés paire/compte.

## Paolo Momentum Explosion 1.16 : bande de polarité et état du verrou macro (affichage seul)
- **Indicateur Paolo Momentum Explosion (v1.16)** :
  - **Nouveau plot 7 (Bande de polarité)** : ajout d'un 3e ruban en sous-fenêtre (niveaux 2.2 à 3.1) affichant la polarité des 3 moyennes (MM20 contre nuage 320/1280/5120) en vert (acheteuse), rouge (vendeuse) ou gris (neutre). **Affichage purement visuel : aucun filtre de signal, aucun impact sur les stops ou l'EA**.
  - **Télémétrie du verrou macro dans le panneau** : affichage sur la ligne 2 de la polarité avec son horodatage de début (`depuis HH:MM`) ainsi que de l'état du verrou macro MM5120/MM81920 (`VERROUILLÉ` en rouge, `DÉVERROUILLÉ` en vert après croisement 1280/5120).
  - **Ajustement de l'échelle verticale** : `#property indicator_maximum 6.5` garantissant un dégagement complet au-dessus des 3 rubans (fond 0–0.9, structure 1.1–2.0, polarité 2.2–3.1) pour le panneau HUD à 6 lignes (`InpHUDLines = 6`).
  - **Nouveaux inputs finaux (groupe 6)** : `InpShowPolarityBand` et `InpShowMacroLock` placés en fin de déclaration, préservant strictement l'ordre d'appel `iCustom` de l'EA.
- **Documentation (`docs/Paolo_Momentum_Explosion.md`)** :
  - Description détaillée de la 3e bande de polarité et de la ligne d'état du verrou macro avec précision explicite de leur caractère informatif sans impact sur les signaux.

## Paolo Momentum Explosion EA 1.15 : contrôle du glissement maximum par pourcentage du risque
- **Expert Advisor Paolo Momentum Explosion EA (v1.15)** :
  - **Nouvel input `InpMaxSlipRiskPct`** (défaut 25.0 %) : plafonne le glissement des entrées au marché (cassure franchie ou rattrapage sur barre fermée) en pourcentage de la distance initiale au stop loss (par exemple 20 $ pour un stop à 80 $).
  - **Double validation du glissement** : une entrée directe au marché exige désormais le respect simultané des deux filtres actifs (`InpMaxSlipRiskPct` et `InpMaxSlipPoints`). Si les deux valent 0, le glissement reste illimité.
  - **Journalisation bridée** : message d'abandon explicite émis au maximum une fois par bougie : `[ME EA] Signal abandonné : glissement de X (Y % du risque) au-delà de la limite`.

## Paolo Momentum Explosion 1.14 : panneau HUD sans chevauchement et sélection du nombre de lignes
- **Indicateur Paolo Momentum Explosion (v1.14)** :
  - **Élévation de l'échelle verticale** : `#property indicator_maximum 5.0` réservant 60 % de la hauteur supérieure de la sous-fenêtre pour le panneau de télémétrie, éliminant tout chevauchement avec la bande de structure (1.1-2.0).
  - **Décalage vertical du panneau** : première ligne calée à `OBJPROP_YDISTANCE = 18` pour se positionner proprement sous le nom court de l'indicateur.
  - **Nombre de lignes personnalisable** : nouvel input `InpHUDLines` (défaut 5, bornes 1 à 5) permettant d'adapter l'affichage aux sous-fenêtres compactes.
- **Expert Advisor Paolo Momentum Explosion EA (v1.14)** :
  - Mise à jour de l'appel `iCustom` intégrant le paramètre `InpHUDLines` (5).

## Paolo Momentum Explosion 1.13 : panneau HUD multi-lignes, maximum étendu et visibilité sur tous fonds
- **Indicateur Paolo Momentum Explosion (v1.13)** :
  - **Correction du panneau HUD coupé** : remplacement du label unique avec retours chariot non supportés par 5 `OBJ_LABEL` distincts disposés en haut à gauche de la sous-fenêtre avec police monospace `Consolas`, taille `InpLabelFontSize`, couleur `clrWhite` et espacement vertical adaptatif.
  - **Espace libre dédié au panneau** : extension de `#property indicator_maximum` de 2.2 à 3.0, maintenant les rubans de fond (0.0-0.9) et de structure (1.1-2.0) dégagés sous le panneau de télémétrie.
  - **Lisibilité sur nuages et fonds colorés** :
    - Nouvelle couleur par défaut de contre-tendance acheteuse `InpColorCounterBuy` = `clrMagenta` (au lieu de `clrAqua`).
    - Nouvel input `InpObjectsOnTop` (défaut true) désactivant automatiquement l'option terminal `CHART_FOREGROUND` pour garantir que les segments et étiquettes restent visibles par-dessus les nuages remplis (`DRAW_FILLING`), avec restauration dans `OnDeinit`.
    - Attribution explicite de `OBJPROP_BACK = false` sur l'ensemble des objets du graphique principal.
- **Expert Advisor Paolo Momentum Explosion EA (v1.13)** :
  - Mise à jour de la directive et des paramètres transmis à `iCustom` incluant `InpObjectsOnTop` (true) et la nouvelle couleur `clrMagenta`.

## Paolo Momentum Explosion 1.12 : chargement rapide des segments de stop
- **Indicateur Paolo Momentum Explosion (v1.12)** :
  - **Optimisation majeure des performances au chargement** : suppression du prolongement systématique à chaque barre des segments de stop dans la boucle d'historique, éliminant des dizaines de milliers d'appels synchrones à `ObjectFind` sur les graphiques M1 à long historique.
  - **Gestion événementielle des segments** : chaque segment de SL n'est désormais écrit que 2 fois (création puis clôture lors du trailing ou à la sortie).
  - Prolongement en temps réel uniquement sur la barre en cours pour les positions ouvertes.

## Paolo Momentum Explosion 1.11 : étiquettes de signaux sur le graphique et indicateur visible dans le testeur
- **Indicateur Paolo Momentum Explosion (v1.11)** :
  - **Étiquettes de signaux sur le graphique principal** : nouveaux inputs `InpShowLabels` (défaut true) et `InpLabelFontSize` (défaut 8) traçant des étiquettes `TREND` / `COUNTER` (avec mention `ADD` en pyramidage et `BUY` / `SELL`) sous ou au-dessus de la bougie avec tooltip complet (type, prix, SL, mode d'entrée et de gestion).
  - **Ancrage optimisé des flèches** : utilisation de `ANCHOR_TOP` à l'achat et `ANCHOR_BOTTOM` à la vente positionnées au prix d'entrée pour dégager la lecture des bougies.
  - **Étiquettes explicatives des signaux ignorés** : texte court (`slot`, `cycle`, `max`, `contre`, `pente`, `stop`, `sens`) et tooltip détaillé.
  - **Affichage des résultats de sortie** : étiquette chiffrée en R (`Stop -1.0R`, `Trail +2.4R`, `Sécurité +3.1R`) à côté de la croix de sortie.
  - **Tracé continu du Stop Loss en escalier** : prolongement dynamique de chaque niveau de SL (`SL_<posId>_<slMoves>`) d'une barre à l'autre en style plein pour le stop initial et pointillé pour le trailing, avec étiquettes de niveau (`TREND SL ...`, `TRAIL 1 ...`) et arrêt exact à l'heure de sortie.
- **Expert Advisor Paolo Momentum Explosion EA (v1.11)** :
  - **Affichage automatique dans le testeur visuel** : nouvel input `InpShowIndicator` (défaut true) et directive `#property tester_indicator "Paolo_Momentum_Explosion.ex5"`.
  - Attachement automatique de la sous-fenêtre avec l'ensemble des inputs synchronisés via `iCustom` et `ChartIndicatorAdd`.
- **Documentation & Référencement** :
  - Mention explicite dans la table des paramètres pour activer le mode pyramidage (`InpMode = ME_MODE_PYRAMID`).
  - Ajustement des descriptions dans le `README.md`.

## Paolo Momentum Explosion 1.10 : option d'entrée 4 MM (pullback 20/80) et mise à jour phare
- **Moteur MomentumExplosionEngine (v1.10)** :
  - **Nouvel énumérateur et paramètre `entryMode`** (`ENUM_ME_ENTRY`) :
    - `ME_ENTRY_5MA` (défaut) : alignement 5 MM (`20 > 80 > 320 > 1280 > 5120`), suivi de l'extrême et gel du niveau de cassure sur pullback `MMFast` (5) contre `MM20`.
    - `ME_ENTRY_4MA` : alignement 4 MM (`80 > 320 > 1280 > 5120`), suivi de l'extrême et gel du niveau de cassure sur pullback `MM20` contre `MM80`.
  - Intégration complète de l'entrée 4 MM avec l'ensemble des règles existantes (tendance de fond, pente 5120, modes 1280 / 5120 / pyramide, stop initial, trailing et sécurité).
- **Indicateur Paolo Momentum Explosion (v1.10)** :
  - Input `InpEntryMode` pour basculer facilement entre le signal 5 MM et le signal 4 MM.
  - Affichage dynamique du mode d'entrée actif dans le panneau HUD en sous-fenêtre.
- **Expert Advisor Paolo Momentum Explosion EA (v1.10)** :
  - Input `InpEntryMode` répliquant exactement le paramétrage de l'indicateur.
  - Affichage du mode d'entrée dans le panneau télémétrique Comment.
- **Documentation & Référencement** :
  - Ajout des résultats de backtest 4 MM (or M1 2009-2026) dans `docs/Paolo_Momentum_Explosion.md`.
  - Promotion de Paolo Momentum Explosion au rang d'indicateur phare dans le `README.md`.

## Paolo Momentum Explosion 1.02 : corrections de calcul initial et gestion des clôtures sécurité
- **Indicateur Paolo Momentum Explosion (v1.02)** :
  - **Correction du blocage au premier calcul** : `CopyBuffer` de MM 1280 et MM 5120 borné strictement à l'historique disponible avec `start1280 = MathMax(0, start - 1)` et `start5120 = MathMax(0, start - InpSlopeBars - 1)`, éliminant le `return 0` systématique qui empêchait tout affichage.
  - **Indexation vectorisée directe** : lecture chronologique par `ma1280[j - start1280]` et `ma5120[j - start5120]` sans risque de dépassement d'indice.
- **Expert Advisor Paolo Momentum Explosion EA (v1.02)** :
  - **Gestion fiable de la sortie sécurité** : `CloseEAPositionByTicket` retourne désormais un statut booléen. Les positions restent dans `g_trackedPositions` lors de l'ordre de fermeture afin que `CheckOpenPositionsClosures` effectue la journalisation, le calcul de R et l'export CSV complets.
  - **Système de relance sur échec de clôture** : enregistrement des tickets échoués dans `g_pendingCloseTickets` avec tentatives de fermeture à chaque tick et limitation du message d'erreur à une fois par barre.

## Paolo Momentum Explosion 1.01 : corrections après relecture (moteur, EA et indicateur)
- **Moteur MomentumExplosionEngine (v1.01)** :
  - **Correction du stop du mauvais côté** : contrôle préalable strict `dist <= 0` déclenchant `ME_IGN_INVALID_SL` avant tout élargissement à `InpMinSLPercent`.
  - **Filtrage directionnel** : ajout de `allowedDir` dans `ME_Params` et rejet automatique avec la raison `ME_IGN_DIRECTION = 7`.
- **Expert Advisor Paolo Momentum Explosion EA (v1.01)** :
  - **Liaison des positions broker et moteur (`LinkTrackedToEngine`)** : appariement 1-pour-1 entre tickets broker et positions virtuelles du moteur.
  - **Trailing stop multi-positions** : application du déplacement du stop loss ciblée par `enginePosId == ev.slMovedPosId[m]`.
  - **Sécurité croisement MM** : fermeture de l'ensemble des positions ouvertes du sens opposé lors d'une sortie raison 2.
  - **Cohérence moteur/broker** : suppression des positions virtuelles non exécutées à la clôture de barre et restauration de `cycleTradedId` si le nombre de positions retombe à zéro.
  - **Prévention des doublons en mode pyramide** : blocage dans `HandleMissedEntry` si une position du même cycle a déjà été exécutée par ordre stop durant la bougie.
  - **Gestion des barres manquées** : rattrapage chronologique dans `OnTick` de toutes les bougies fermées en cas de trou de cotation.
  - **Calcul exact du R de sortie** : mémorisation de `initialSL` à la détection de position pour un ratio R fidèle.
- **Indicateur Paolo Momentum Explosion (v1.01)** :
  - **Correction de lecture des moyennes mobiles en temps réel** : `CopyBuffer` ancré à l'offset 0 sur tableaux non-série pour alignement strict.
  - **Optimisation des performances** : pré-chargement vectorisé des historiques de MM 1280 et MM 5120 au lieu d'appels `CopyBuffer` unitaires par barre.
  - **Optimisation de la mémoire** : suppression du tableau géant `g_stateHistory` au profit d'une structure persistante fermée `g_stateClosed` et d'un état courant réévalué.

## Paolo Momentum Explosion 1.00 (Moteur, Indicateur & EA)
- **Nouveau moteur commun** `MQL5/Include/Paolo/MomentumExplosionEngine.mqh` (version `1.00`) :
  - Tendance de fond basée sur la MM 81920 (option MM 20480 activée par défaut).
  - Alignement de structure 3 MM (320 / 1280 / 5120) avec compteur incrémental de cycles (`cycleId`).
  - Alignement de signal 5 MM (20 > 80 > 320 > 1280 > 5120), suivi de l'extrême pendant l'impulsion MM5/MM20, gel du niveau de cassure lors du pullback et déclenchement dès dépassement.
  - Filtre de pente 24h sur MM 5120 (`InpUseSlope5120`, 1440 barres en M1).
  - Classification automatique des signaux en `TREND` ou `COUNTER`.
  - Modes de gestion `InpMode` : `ME_MODE_1280` (défaut, stop 1280, 1 trade), `ME_MODE_5120` (stop 5120, 1 trade) et `ME_MODE_PYRAMID` (stop 1280, pyramiding même sens sur reformation de cycle, plafond `InpMaxPyramid`).
  - Facteur de risque réduit pour les ajouts en pyramidage `InpPyramidRiskFactor` (défaut 0.5, bornes 0.1 à 1.0) avec suffixe « ADD » dans le commentaire d'ordre.
  - Paires automatiques de trailing sur pullbacks et sorties de sécurité sur croisement de MM configurées selon le mode.
  - Gestion multi-positions jusqu'à 10 slots.
- **Nouvel Indicateur** `Paolo_Momentum_Explosion.mq5` (version `1.00`) :
  - Affichage en sous-fenêtre avec double ruban (`DRAW_COLOR_HISTOGRAM2`) : tendance de fond (0.0 à 0.9) et alignement de structure (1.1 à 2.0).
  - Flèches distinctes en sous-fenêtre et sur le graphique principal : Achat/Vente Tendance (vert/rouge taille 3) et Contre-Tendance (bleu clair/orange taille 1), points gris pour les signaux ignorés.
  - Segments graphiques de trailing stop et croix de sortie avec résultat en R (`InpShowTrades`).
  - Panneau HUD d'état et cumul des résultats en R dans la sous-fenêtre.
- **Nouvel Expert Advisor** `Paolo_Momentum_Explosion_EA.mq5` (version `1.00`) :
  - Ordres en attente Stop aux cassures et rattrapage immédiat au marché avec contrôle du glissement.
  - Sizing de risque asymétrique Tendance (`InpRiskTrend`) et Contre-Tendance (`InpRiskCounter`) en montant fixe ou % de solde.
  - Garde-fou d'adéquation de lot (annulation si le lot minimum dépasse le risque cible de plus de 20 %).
  - Vérification pré-ordre invalidant tout signal dont le prix actuel se trouve déjà au-delà du stop prévu.
  - Déplacement de stop loss strictement réducteur de risque lors du trailing.
  - Sécurités de spread, de perte journalière maximale, HUD et export CSV (`MomentumExplosion_signals.csv`).
- **Documentation complète** `docs/Paolo_Momentum_Explosion.md` et `docs/Paolo_Momentum_Explosion_EA.md` (FR + EN) intégrant le tableau des backtests de référence (or M1 2009-2026).

## Paolo Custom RSI EA 1.01 : correction événements moteur, glissement illimité par défaut et garde-fou stop
- **Moteur RSICycleEngine** : résolution du doublon de champ `time` dans `RSI_CycleEvents` renommé en `entrySignalTime` (entrée) et `exitTime` (sortie).
- **Paolo Custom RSI EA 1.01** :
  - `InpMaxSlipPoints` fixé à `0` par défaut (0 = illimité) pour éviter de bloquer indûment des entrées en swing trading sur barres H4 / Daily.
  - Vérification pré-ordre : annulation de l'entrée avec journalisation et alerte si le prix actuel se trouve déjà au-delà du stop loss calculé.

## Paolo Custom RSI EA : mode achat par défaut et garde-fou d'unité de temps H4+
- Direction par défaut fixée à l'achat uniquement (`InpDirection = DIR_BUY_ONLY`), vente toujours sélectionnable en option.
- Garde-fou d'unité de temps minimale (`InpMinTimeframe = PERIOD_H4`) avec interrupteur de déblocage pour tests (`InpAllowLowerTF = false`).
- Avertissement visuel dans le HUD et journalisation en cas d'exécution sur unité de temps inférieure tout en maintenant la gestion des positions existantes.
- Documentation mise à jour pour expliciter la conception sur H4 / Daily / Weekly et déconseiller le bruit des petites UT.

## Paolo Custom RSI EA 1.00 : EA automatisé sur signaux de cycle complet RSI
- **Nouveau moteur commun** `MQL5/Include/Paolo/RSICycleEngine.mqh` (version `1.00`) répliquant exactement la logique de signaux de cycle de `Paolo_Custom_RSI.mq5`.
- **Nouvel Expert Advisor** `Paolo_Custom_RSI_EA.mq5` (version `1.00`) :
  - Exécution au marché des entrées confirmées après cycle complet depuis la zone opposée.
  - Positionnement automatique du stop loss sur l'extrême du cycle d'origine (plus bas d'oversold à l'achat / plus haut d'overbought à la vente) avec élargissement minimal à `InpMinSLPercent`.
  - Modes de sorties configurables : au signal inverse (`EXIT_OPPOSITE`) avec réouverture immédiate, ou au franchissement de la médiane 50 (`EXIT_RSI_MID`).
  - Filtres optionnels de tendance (`TrendMA`) et de fond (`MM5120 / MM81920`).
  - Gestion du risque fixe ou proportionnel, filtrage du spread, perte journalière maximale, HUD et export CSV (`RSI_EA_signals.csv`).
- Documentation dédiée `docs/Paolo_Custom_RSI_EA.md` (FR + EN) et référencement dans le `README.md`.

## Paolo MA Alignment 1.11 / EA 1.01 : corrections (positions propres à l'EA, resynchronisation moteur, segments de SL, export CSV)
- **Moteur MAAlignmentEngine** :
  - Invalidation de l'alignement (`up = false`, `down = false`) tant que les moyennes de fond (`maBg1`, `maBg2`) ne sont pas encore calculées/valides.
  - Horodatage `slTime` dans `MAA_State` mis à jour à l'entrée et à chaque déplacement du stop trailing.
- **Indicateur Paolo MA Alignment 1.11** :
  - Correction des segments graphiques du stop loss trailing s'appuyant sur `slTime`.
  - Correction de l'export CSV (`ExportSignal`) sur l'ensemble des barres clôturées avec réinitialisation et déduplication propre.
- **EA Paolo MA Alignment EA 1.01** :
  - Comptage spécifique des positions de l'EA (`CountEAPositions`) isolant le magic number et le symbole.
  - Resynchronisation robuste de l'état moteur avec la position réelle ouverte (SL, risque, trailing).
  - Annulation systématique des ordres en attente avant l'émission d'un ordre au marché (rattrapage ou marché immédiat).
  - Sécurisation des modifications de stop loss pour ne déplacer le SL que dans le sens réducteur de risque.
  - Mention explicite dans le HUD en cas de position virtuelle active sans trade réel et alerte si l'historique de barres est insuffisant.

## Paolo MA Alignment EA 1.00 : EA automatisé alignement strict + trailing stop
- Nouvel Expert Advisor `Paolo_MA_Alignment_EA.mq5` (version `1.00`) utilisant le moteur partagé `MAAlignmentEngine.mqh`.
- Exécution automatisée des ordres en attente Stop (`BUY_STOP` / `SELL_STOP`) aux cassures armées.
- Trailing stop automatique déplaçant le SL de la position réelle sur les creux de pullbacks successifs.
- Sortie de sécurité au marché lors du croisement inverse `MM1280/MM5120` (exit reason 2).
- Gestion du risque fixe ou proportionnel (`% du solde`), sécurité spread, perte journalière maximale et HUD complet en commentaire.
- Documentation dédiée `docs/Paolo_MA_Alignment_EA.md` (FR + EN) et référencement dans le `README.md`.

## Paolo MA Alignment 1.10 : mode Alignement strict + trailing, moteur MAAlignmentEngine
- **Nouveau moteur commun** `MQL5/Include/Paolo/MAAlignmentEngine.mqh` (version `1.00`) réutilisable par l'indicateur et les futurs EA.
- **Mode « Alignement strict + trailing »** (`InpTradeMode = MAA_MODE_TRAIL`) :
  - Détection de l'alignement strict (`MM320 > MM1280 > MM5120` et option de fond `MM5120 > MM20480 > MM81920`).
  - Entrée sur cassure du niveau figé après le premier pullback de la `MM80` sous la `MM320`.
  - Stop initial sur la `MM5120` précédente avec règle d'élargissement au stop minimum (`InpMinSLPercent`).
  - Trailing stop automatique déplaçant le SL sur les creux des pullbacks `MM80/MM320` successifs.
  - Sortie de sécurité optionnelle au croisement inverse `MM1280/MM5120`.
- **Mode Classique préservé** (`InpTradeMode = MAA_MODE_CLASSIC`) avec cassure 5/20 et sortie au ruban.
- **Affichage & Télémétrie** : tracé des segments successifs du stop avec marqueurs de déplacement, alertes complètes sur bougie fermée et export CSV (`MAA_signals.csv`).

## Paolo Polarity + Alignment 1.10 : POL1-B avec emplacement séparé et sortie optionnelle au croisement 1280/5120
- **Emplacement de trade dédié pour POL1-B** (`tradeB1` et `tradeB1Crossed` dans `FullState`) : un POL1-B n'empêche plus l'exécution d'un POL1-A ultérieur.
- **Option de sortie configurable** (`InpPOL1BExit`) :
  - `POL1B_EXIT_POLARITY` (par défaut) : comportement historique avec sortie au changement de polarité (résultats 100% identiques).
  - `POL1B_EXIT_MA3MA4_CROSS` : le POL1-B n'est pas coupé par la polarité. Il attend que la MM1280 croise la MM5120 dans le sens de la position, puis clôture à la réinversion (reason 5).
- Prise en charge dans l'indicateur (`Paolo_Polarity_Alignment.mq5` 1.10) : affichage simultané POL1-A / POL1-B / POL2 avec R flottant distinct, ligne de stop dédiée `P1B_SL_`, alertes et export debug CSV.
- Prise en charge dans l'EA (`Paolo_Polarity_Alignment_EA.mq5` 1.10) : filtrage de clôture polarité et exécution de sortie croisement 1280/5120 sur positions `"PPA POL1B"`.

## Paolo Polarity + Alignment : regroupement des alertes par type et canaux
- Regroupement des réglages d'alertes dans une section unique avec interrupteurs individuels : `InpAlertMacro`, `InpAlertPolarity`, `InpAlertPOL1`, `InpAlertPOL2`, `InpAlertALI`, `InpAlertPerfect`, `InpAlertPerfectPB`.
- Sélection indépendante des canaux d'alerte : pop-up sonore PC (`InpAlertPopup`) et notification push mobile (`InpEnablePush`).
- Introduction de `SendPaoloAlert` pour centraliser l'envoi vers les canaux actifs.
- Rendu bilingue (FR/EN) des notifications d'entrées et sorties POL1, POL2 et ALI.
- Mise à jour de la documentation dans `docs/Paolo_Polarity_Alignment.md`.

## Paolo LiveStream Profit HUD 1.30 : ajout au dépôt, score par position, rafraîchissement par timer
- Ajout de l'indicateur `Paolo_LiveStream_ProfitHUD.mq5` au dépôt.
- Optimisation des performances : rafraîchissement pris en charge uniquement par le timer (1 seconde), `OnCalculate` allégé.
- Calcul du score (Wins/Losses) consolidé par position (`DEAL_POSITION_ID`) et non par deal de sortie unitaire.
- Ajout de la documentation complète bilingue (`docs/Paolo_LiveStream_ProfitHUD.md`) et référencement dans le `README.md`.

## 1.10 — 2026-12-18
- Ajout des alertes d'alignement parfait 80→81920 dans `Paolo_Polarity_Alignment.mq5` (`InpAlertPerfect` et `InpAlertPerfectPB`, indépendantes de `InpAlerts`).
- Suivi d'épisode d'alignement parfait complet avec détection de pullback 20/80 et alerte de breakout (avec rappel du stop MM320 et sortie 80 croise 1280).
- Affichage du statut d'alignement parfait dans la ligne d'état 1 de la sous-fenêtre (`ALIGNEMENT PARFAIT ACHAT/VENTE`).
- Documentation mise à jour dans `docs/Paolo_Polarity_Alignment.md`.

## 1.00 — 2026-12-18
- Extraction du moteur commun de calcul `PolarityAlignmentEngine.mqh` (version `1.00`) dans `MQL5/Include/Paolo/`.
- Refactorisation de l'indicateur `Paolo_Polarity_Alignment.mq5` pour s'appuyer sur le moteur partagé (aucun changement de comportement, signaux, niveaux, stops et affichage 100% identiques).
- Ajout de l'option `InpDebugExport` permettant d'exporter les signaux d'entrée/sortie vers `MQL5/Files/PPA_signals.csv`.
- Nouvel EA `Paolo_Polarity_Alignment_EA.mq5` (version `1.00`) utilisant le moteur partagé, avec placement d'ordres stop, dimensionnement par risque fixe ou %, option de clôture au changement de polarité, sécurités (spread, max positions, perte journalière) et alertes.
- Documentation d'installation (`INSTALL.md`), guide complet de l'EA (`docs/Paolo_Polarity_Alignment_EA.md`) et mise à jour de `README.md`.
