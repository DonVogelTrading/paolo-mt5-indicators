# ⚡ Paolo Cloud Traversal (MT5)

---

### 🌐 Navigation :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

`Paolo_Cloud_Traversal` tracks the traversal of a pilot moving average (default: MA 20) across a macro structural cloud (default: MA 1280 & MA 5120). It displays a binary trend ribbon (Green / Red) and executes a **single-trade sequence per trend** with distant far-cloud Stop Loss and scaled multi-target Profit Taking.

*(Note: Official Version 1.00 in repository, evolved from author's internal production version 2.00).*

### 🌟 System Rules
1. **Binary Cloud Ribbon**:
   - **Bullish (Green)**: MA 20 is strictly above both macro MAs.
   - **Bearish (Red)**: MA 20 is strictly below both macro MAs.
   - **Memory State**: Preserves prior trend color when inside the cloud.
2. **Setup Sequence (1 Trade per Trend Cycle)**:
   - **Step 0**: MA 5 crosses MA 20 above the cloud (Buy) or below (Sell).
   - **Step 1**: Tracks peak/trough pivot until a valid pullback under/over MA 5 occurs.
   - **Step 2**: Bar close breaks beyond peak/trough pivot -> Entry signal.
3. **Execution & Risk Management**:
   - **Stop Loss**: Positioned beyond the far boundary of the cloud with a point buffer.
   - **TP1**: 50% scale-out at 1:1 risk-reward.
   - **TP2**: 35% scale-out at 1:3 risk-reward.
   - **Final Exit (TP3)**: When pilot MA 20 re-crosses across the opposite side of the entire cloud.

---

## 🇫🇷 Français

`Paolo_Cloud_Traversal` suit la traversée d'une moyenne mobile pilote (20 par défaut) à travers un nuage macro-structurel (1280 & 5120 par défaut). Il affiche un ruban de tendance binaire (Vert / Rouge) et déploie un **protocole d'un trade unique par tendance** avec Stop Loss sur la borne éloignée et prises de bénéfices échelonnées.

*(Note : Version officielle 1.00 dans le dépôt, issue de la version 2.00 de production de Paolo).*

### 🌟 Protocole et Gestion du Risque
1. **Ruban Binaire à Mémoire** : Vert au-dessus du nuage, Rouge en dessous, maintien de la couleur à l'intérieur.
2. **Séquence en 3 Étapes** : Croisement MM5 / MM20 $\rightarrow$ Suivi du pivot + Pullback $\rightarrow$ Cassure en clôture.
3. **Paliers de Prise de Profit** :
   - **TP1** : 50 % de position sécurisée à 1:1.
   - **TP2** : 35 % de position additionnelle à 1:3.
   - **Sortie Finale** : Dès que la MM20 traverse intégralement le nuage opposé (fin de cycle).

---

📈 Backtest : [résultats historiques / historical results](backtests/Backtest_Paolo_Cloud_Traversal.md)

---

## 👤 Author & Copyright
* **Author**: **DonVogel Trading**
* **YouTube**: [Don Vogel XRP Trading](https://www.youtube.com/channel/UCC_GEmgAdVLaDxKqHVY0m9A)
* **GitHub**: [@DonVogelTrading](https://github.com/DonVogelTrading)
* **Official Repository**: [paolo-mt5-indicators](https://github.com/DonVogelTrading/paolo-mt5-indicators)
* **Support**: open an [Issue](https://github.com/DonVogelTrading/paolo-mt5-indicators/issues) (no support by private message)
* **Legal Copyright**: © 2026 DonVogel Trading — MIT License
