# 📺 Paolo LiveStream Profit HUD

[🇫🇷 Français](#-français) | [🇬🇧 English](#-english)

---

## 🇫🇷 Français

### À quoi sert l'indicateur ?

**Paolo LiveStream Profit HUD** est un widget graphique discret et élégant conçu pour les sessions de trading en direct (YouTube, Twitch, Discord, TikTok). Il affiche en temps réel les informations clés du compte sans encombrer le graphique :

- **Titre du cadre clair** : `XAUUSD • M1 — LIVE P&L` en doré, garantissant que le spectateur identifie immédiatement l'actif et l'unité de temps.
- **P&L Flottant de la paire en grand** : somme en temps réel de `POSITION_PROFIT + POSITION_SWAP` pour les positions ouvertes sur le symbole actuel. Si aucune position n'est ouverte sur la paire, `0.00` s'affiche en gris.
- **P&L Flottant du compte** : ligne dédiée plus compacte affichée sous le gros chiffre (`Compte | Account : +19.75 $`) actualisée chaque seconde (vert si positif, rouge si négatif, gris si nul).
- **Profit Réalisé du Jour (Paire & Compte)** : cumul net depuis 00:00 heure serveur affichant les gains encaissés sur la paire et sur le compte : `Jour | Today : paire +0.00 $ · compte +0.00 $`.
- **Score de Session (Paire & Compte)** : nombre de positions gagnantes/perdantes de la journée pour la paire et le compte : `Score : paire 0W-0L · compte 0W-0L (0 %)`.
- **Filtre Magic Number optionnel** : possibilité de filtrer les calculs « paire » sur un EA précis (ex: 20261224 pour Momentum Explosion).
- **Solde Total (Optionnel)** : masqué par défaut pour préserver la confidentialité du capital lors des diffusions en direct.

### Paramètres d'Entrée

| Groupe | Paramètre | Type | Valeur par défaut | Description |
| :--- | :--- | :---: | :---: | :--- |
| **0. Langue du Live Stream** | `InpLanguage` | `ENUM_HUD_LANG` | `LANG_BILINGUAL` | Langue du widget : `LANG_BILINGUAL` (FR / EN), `LANG_EN` (anglais) ou `LANG_FR` (français). |
| **1. Position & Style** | `InpCorner` | `ENUM_BASE_CORNER` | `CORNER_LEFT_UPPER` | Coin d'ancrage du widget sur le graphique (haut-gauche par défaut). |
| | `InpXDistance` | `int` | `20` | Marge horizontale par rapport au coin (en pixels). |
| | `InpYDistance` | `int` | `25` | Marge verticale par rapport au coin (en pixels). |
| | `InpMainFontSize` | `int` | `18` | Taille de la police du P&L flottant en direct (16 à 22 recommandé). |
| | `InpCardBgColor` | `color` | `C'14,14,18'` | Couleur de fond du widget (thème sombre discret). |
| | `InpCardBorderColor` | `color` | `C'40,40,50'` | Couleur de la bordure du widget. |
| **2. Options Live Stream** | `InpScope` | `ENUM_HUD_SCOPE` | `SCOPE_BOTH` | Portée d'affichage : `SCOPE_BOTH` (paire + compte), `SCOPE_SYMBOL` (paire seule) ou `SCOPE_ACCOUNT` (compte seul). |
| | `InpMagicFilter` | `long` | `0` | Filtre Magic Number (0 = toutes positions/deals, > 0 = EA ciblé sur la paire). |
| | `InpShowSymbol` | `bool` | `true` | Afficher la paire & timeframe dans l'en-tête en doré (`SYM • TF — LIVE P&L`). |
| | `InpShowDailyProfit` | `bool` | `true` | Afficher le profit net déjà clôturé aujourd'hui (paire et/ou compte). |
| | `InpShowSessionStats` | `bool` | `true` | Afficher le score (Wins/Losses) et le winrate. |
| | `InpShowBalance` | `bool` | `false` | Afficher le solde total du compte (masqué par défaut pour le stream). |

### Notes Techniques

- **Rafraîchissement** : L'affichage est actualisé chaque seconde via un timer système (`EventSetTimer(1)`). L'appel `OnCalculate` est allégé au maximum pour éviter toute surcharge processeur lors des flux de ticks rapides.
- **Distinction Paire / Compte** : Le gros chiffre reflète les positions actives de l'actif courant (`POSITION_SYMBOL == _Symbol`). La ligne `Compte | Account` reflète l'intégralité du compte (`ACCOUNT_PROFIT`). Ainsi, une position sur BTCUSD affiche son P&L sur le graphique BTCUSD et affiche `0.00` sur le graphique XAUUSD, tout en partageant la même télémétrie compte.
- **Début de journée** : Le "jour" (profit journalier, score de positions) démarre à minuit (`00:00:00`) heure du serveur de votre broker (non pas l'heure locale de votre ordinateur).
- **Score par position** : Les sorties partielles sur une même position sont consolidées par identifiant de position (`DEAL_POSITION_ID`) afin qu'une position clôturée en plusieurs fois ne compte qu'une seule fois dans le score.
- **Filtre Magic Number** : Lorsque `InpMagicFilter > 0`, seules les positions et deals portant ce Magic Number sont pris en compte dans les calculs de la paire (le calcul compte conserve sa vue d'ensemble).

---

## 🇬🇧 English

### Purpose of the Indicator

**Paolo LiveStream Profit HUD** is a sleek, professional on-chart widget designed for live trading sessions (YouTube, Twitch, Discord, TikTok). It displays essential account metrics in real time without cluttering your analysis:

- **Clear Frame Header**: `XAUUSD • M1 — LIVE P&L` in gold, ensuring viewers instantly identify the asset and timeframe.
- **Large Symbol Floating P&L**: real-time sum of `POSITION_PROFIT + POSITION_SWAP` for open positions on the current symbol. If no position is open on the pair, displays `0.00` in silver/gray.
- **Account Floating P&L**: smaller dedicated line below the main number (`Compte | Account : +19.75 $`) updated every second (green for profit, red for loss, gray for zero).
- **Closed Daily Profit (Symbol & Account)**: net realized P&L since 00:00 broker server time: `Jour | Today : paire +0.00 $ · compte +0.00 $`.
- **Session Score (Symbol & Account)**: count of closed winning vs losing positions for both symbol and account: `Score : paire 0W-0L · compte 0W-0L (0 %)`.
- **Optional Magic Number Filter**: filter symbol metrics to track a specific EA (e.g. 20261224 for Momentum Explosion).
- **Account Balance (Optional)**: hidden by default to protect capital privacy during public livestreams.

### Input Parameters

| Group | Parameter | Type | Default Value | Description |
| :--- | :--- | :---: | :---: | :--- |
| **0. Live Stream Language** | `InpLanguage` | `ENUM_HUD_LANG` | `LANG_BILINGUAL` | Widget language: `LANG_BILINGUAL` (FR / EN), `LANG_EN` (English) or `LANG_FR` (French). |
| **1. Position & Style** | `InpCorner` | `ENUM_BASE_CORNER` | `CORNER_LEFT_UPPER` | Widget anchor corner on the chart (default: upper left). |
| | `InpXDistance` | `int` | `20` | Horizontal margin from corner (pixels). |
| | `InpYDistance` | `int` | `25` | Vertical margin from corner (pixels). |
| | `InpMainFontSize` | `int` | `18` | Font size for live floating P&L (recommended: 16 to 22). |
| | `InpCardBgColor` | `color` | `C'14,14,18'` | Background color (clean dark theme). |
| | `InpCardBorderColor` | `color` | `C'40,40,50'` | Border outline color. |
| **2. Stream Options** | `InpScope` | `ENUM_HUD_SCOPE` | `SCOPE_BOTH` | Display scope: `SCOPE_BOTH` (pair + account), `SCOPE_SYMBOL` (pair only) or `SCOPE_ACCOUNT` (account only). |
| | `InpMagicFilter` | `long` | `0` | Magic Number filter (0 = all positions/deals, > 0 = target EA on symbol). |
| | `InpShowSymbol` | `bool` | `true` | Show symbol & timeframe header in gold (`SYM • TF — LIVE P&L`). |
| | `InpShowDailyProfit` | `bool` | `true` | Show net profit realized today (pair and/or account). |
| | `InpShowSessionStats` | `bool` | `true` | Show session score (Wins/Losses) and winrate. |
| | `InpShowBalance` | `bool` | `false` | Show total account balance (hidden by default for streaming). |

### Technical Notes

- **Refresh Rate**: Updates every second using a native system timer (`EventSetTimer(1)`). `OnCalculate` is kept minimal to eliminate CPU overhead during heavy tick activity.
- **Symbol vs. Account Separation**: The large number monitors active positions of the current symbol (`POSITION_SYMBOL == _Symbol`). The `Compte | Account` line monitors the whole account (`ACCOUNT_PROFIT`). For instance, a BTCUSD position shows floating P&L on the BTCUSD chart while XAUUSD displays `0.00`, sharing the same account-level telemetry.
- **Day Boundary**: The day (daily profit and closed position score) resets at midnight (`00:00:00`) broker server time (not local PC time).
- **Position-Level Score**: Partial exits are consolidated by position ticket (`DEAL_POSITION_ID`), guaranteeing that a single position closed in multiple executions counts as exactly one win or loss.
- **Magic Number Filter**: When `InpMagicFilter > 0`, only open positions and deals with this Magic Number are included in the pair metrics.
