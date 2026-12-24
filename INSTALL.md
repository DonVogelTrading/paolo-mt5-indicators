# Installation & Compilation / Guide d'Installation

👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

### 1. File Placement

To use and compile `Paolo_Polarity_Alignment.mq5`:

1. Copy `MQL5/Include/Paolo/PolarityAlignmentEngine.mqh` into your MetaTrader 5 directory under:
   ```text
   <MT5 Data Folder>\MQL5\Include\Paolo\PolarityAlignmentEngine.mqh
   ```
2. Copy `MQL5/Indicators/Paolo_Polarity_Alignment.mq5` into:
   ```text
   <MT5 Data Folder>\MQL5\Indicators\Paolo_Polarity_Alignment.mq5
   ```

*(In MetaTrader 5, find your data folder via **File > Open Data Folder**).*

### 2. Compilation

- Open MetaEditor (F4 in MetaTrader 5).
- Open `MQL5\Indicators\Paolo_Polarity_Alignment.mq5`.
- Press **F7** to compile.
- Only the `.mq5` file needs to be compiled. The `.mqh` file is an include file and should not be compiled as a standalone program.

### 3. Troubleshooting: "cannot open file"

If MetaEditor displays:
```text
cannot open file '...\Include\Paolo\PolarityAlignmentEngine.mqh'
```
This means the engine file is missing or incorrectly located. Make sure the folder `MQL5\Include\Paolo` exists and contains `PolarityAlignmentEngine.mqh`.

### 4. Recommended Setup: Directory Junctions (`mklink /J`)

If you work with Git / GitHub Desktop, rather than manually copying files on every update, create Windows directory junctions from an elevated command prompt (`cmd.exe` as Administrator):

```cmd
mklink /J "<MT5 Data Folder>\MQL5\Include\Paolo" "C:\path\to\your\repo\MQL5\Include\Paolo"
mklink /J "<MT5 Data Folder>\MQL5\Indicators\Paolo" "C:\path\to\your\repo\MQL5\Indicators"
mklink /J "<MT5 Data Folder>\MQL5\Experts\Paolo" "C:\path\to\your\repo\MQL5\Experts"
```

---

## 🇫🇷 Français

### 1. Emplacement des fichiers

Pour utiliser et compiler `Paolo_Polarity_Alignment.mq5` :

1. Copiez `MQL5/Include/Paolo/PolarityAlignmentEngine.mqh` dans le dossier de données de MetaTrader 5 sous :
   ```text
   <Dossier des données MT5>\MQL5\Include\Paolo\PolarityAlignmentEngine.mqh
   ```
2. Copiez `MQL5/Indicators/Paolo_Polarity_Alignment.mq5` dans :
   ```text
   <Dossier des données MT5>\MQL5\Indicators\Paolo_Polarity_Alignment.mq5
   ```

*(Dans MetaTrader 5, accédez à votre dossier de données via **Fichier > Ouvrir le dossier des données**).*

### 2. Compilation

- Ouvrez MetaEditor (F4 dans MetaTrader 5).
- Ouvrez `MQL5\Indicators\Paolo_Polarity_Alignment.mq5`.
- Appuyez sur **F7** pour compiler.
- Compilez uniquement le fichier `.mq5`. Le fichier `.mqh` est une bibliothèque incluse et ne doit pas être compilé de manière autonome.

### 3. Résolution d'erreur : « cannot open file »

Si MetaEditor affiche :
```text
cannot open file '...\Include\Paolo\PolarityAlignmentEngine.mqh'
```
Cela indique que le fichier moteur est absent ou mal placé. Vérifiez que le sous-dossier `MQL5\Include\Paolo` existe bien et contient `PolarityAlignmentEngine.mqh`.

### 4. Méthode recommandée : Liens symboliques de dossiers (`mklink /J`)

Si vous utilisez Git / GitHub Desktop, pour éviter de copier manuellement les fichiers à chaque modification, vous pouvez créer des liens de jonction Windows depuis une invite de commandes en mode administrateur (`cmd.exe`) :

```cmd
mklink /J "<Dossier Données MT5>\MQL5\Include\Paolo" "C:\chemin\vers\votre\depot\MQL5\Include\Paolo"
mklink /J "<Dossier Données MT5>\MQL5\Indicators\Paolo" "C:\chemin\vers\votre\depot\MQL5\Indicators"
mklink /J "<Dossier Données MT5>\MQL5\Experts\Paolo" "C:\chemin\vers\votre\depot\MQL5\Experts"
```
