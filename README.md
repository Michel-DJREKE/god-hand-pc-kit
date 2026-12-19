# 👊 God Hand PC Kit

**Installez et jouez à God Hand (PS2) sur PC en un clic.**
Le kit installe l'émulateur **PCSX2** depuis sa source officielle, le configure, ajoute deux modes de jeu (**Normal** et **Triche**), et configure automatiquement votre manette.

> ⚠️ **Ce kit ne contient ni le jeu ni le BIOS PS2**, et n'indique pas où les télécharger.
> Ce sont des œuvres protégées (Capcom et Sony). Vous devez utiliser **votre propre BIOS**, extrait de votre console, et **votre propre copie du jeu**, extraite de votre disque. Voir la section [Obtenir son BIOS et son jeu](#-obtenir-son-bios-et-son-jeu-légalement).

---

## ✨ Ce que fait le kit

| | |
|---|---|
| 🎮 **PCSX2 automatique** | Télécharge la dernière version stable depuis [github.com/PCSX2](https://github.com/PCSX2/pcsx2) et l'installe en version portable, sans droits administrateur |
| ⚙️ **Configuration prête** | Graphismes automatiques adaptés à votre carte, clavier et manette déjà réglés |
| 🟢 **Mode Normal** | Le jeu original, avec ses vrais défis |
| 😎 **Mode Triche** | Vie infinie, orbes de roulette infinis, or infini (+ tension infinie en option) |
| 🕹️ **Manette auto** | Détecte Xbox, DualShock 3/4, DualSense, Switch Pro, 8BitDo, manettes USB, et permet de déplacer des boutons |
| 🧹 **Désinstallation propre** | Avec copie de vos sauvegardes |

---

## 🗺️ Feuille de route de l'installation

```
 1. Télécharger le kit        →  bouton vert « Code » > « Download ZIP »
 2. Extraire le ZIP           →  clic droit > « Extraire tout »
 3. Lancer Installer.bat      →  double-clic (tout s'installe tout seul)
 4. Choisir votre BIOS        →  une fenêtre vous le demande
 5. Choisir votre jeu (.iso)  →  une fenêtre vous le demande
 6. Brancher la manette       →  le kit la détecte et la configure
 7. Jouer !                   →  raccourci « God Hand - Normal » ou « Triche » sur le Bureau
```

### Étape par étape

1. **Téléchargez le kit** : en haut de cette page, bouton vert **Code** → **Download ZIP**.
2. **Extrayez le ZIP** : clic droit sur le fichier → **Extraire tout…** (ne lancez pas depuis l'intérieur du ZIP).
3. **Double-cliquez sur `Installer.bat`**.
   - Si Windows affiche « Windows a protégé votre ordinateur », cliquez sur **Informations complémentaires** → **Exécuter quand même**. C'est normal pour un script non signé. Vous pouvez lire tout le code dans le dossier `scripts`.
   - Le kit vérifie votre PC, télécharge PCSX2 (environ 25 Mo) et l'installe.
4. **Choisissez votre BIOS PS2** quand la fenêtre s'ouvre (fichier `.bin` d'environ 4 Mo, par exemple `SCPH-39001.bin`).
5. **Choisissez votre jeu God Hand** (`.iso`, `.chd`, `.cso`…). Le kit vérifie la version.
6. **Configurez la manette** : répondez **O** à la fin de l'installation, ou plus tard avec le raccourci **« God Hand - Configurer la manette »**.
7. **Jouez !** Trois raccourcis apparaissent sur le Bureau :
   - **God Hand - Normal (vrai défi)**
   - **God Hand - Triche (infini)**
   - **God Hand - Configurer la manette**

> 💡 Pas encore de BIOS ou de jeu ? Installez quand même : ils seront demandés automatiquement au premier lancement.
> Pour en changer plus tard : **menu Démarrer → God Hand PC Kit → Changer de BIOS ou de jeu**.

---

## 📋 Ce qu'il vous faut

| Élément | Détail |
|---|---|
| **Windows 10 ou 11, 64 bits** | PCSX2 n'existe plus en 32 bits |
| **Processeur** | 2 cœurs / 4 threads minimum (ex. Intel Core i5 7e génération : le jeu tourne à pleine vitesse) |
| **Carte graphique** | Compatible DirectX 11 (une puce Intel HD 620 suffit) |
| **Mémoire** | 4 Go minimum, 8 Go conseillés |
| **Espace disque** | 1 Go pour le kit + la taille de votre jeu (environ 3 à 4 Go) |
| **Internet** | Seulement pendant l'installation |
| **BIOS PS2** | ⚠️ Un BIOS de **PlayStation 2**, pas de PSP ni de PS1. À extraire de votre console |
| **God Hand** | Votre copie du jeu. Pour les **triches**, il faut la version **USA (NTSC-U) – SLUS-21503**. Les autres versions marchent en mode Normal |
| **Manette** *(facultatif)* | Le clavier fonctionne aussi |

---

## 💿 Obtenir son BIOS et son jeu (légalement)

**Le BIOS** se trouve dans votre console PS2. Le guide officiel de PCSX2 explique comment l'extraire avec l'outil gratuit *BIOS Dumper* : 👉 [pcsx2.net/docs/setup/bios](https://pcsx2.net/docs/setup/bios/)

**Le jeu** : insérez votre disque God Hand dans le lecteur DVD du PC, puis créez une image `.iso` avec un logiciel gratuit comme [ImgBurn](https://www.imgburn.com/) (« Create image file from disc »). Guide officiel : 👉 [pcsx2.net/docs/setup/dumping](https://pcsx2.net/docs/setup/dumping/)

---

## 🎮 Commandes

### Clavier (toujours actif, même avec une manette)

| PS2 | Clavier | | PS2 | Clavier |
|---|---|---|---|---|
| ✖ Croix | **K** | | L1 / R1 | **Q** / **E** |
| ● Rond | **L** | | L2 / R2 | **1** / **3** |
| ■ Carré | **J** | | Stick gauche | **W A S D** |
| ▲ Triangle | **I** | | Stick droit | **T F G H** |
| Start | **Entrée** | | Croix directionnelle | **Flèches** |
| Select | **Retour arrière** | | Menu pause | **Échap** |

**Raccourcis utiles :** `F1` sauvegarde rapide · `F3` chargement rapide · `F2` changer d'emplacement · `Alt+Entrée` plein écran · `Tab` accélérer.

### Manette
Disposition standard : chaque bouton à sa place PS2 (sur Xbox, A = ✖, B = ●, X = ■, Y = ▲).
**Un bouton cassé ?** Lancez **« God Hand - Configurer la manette »** → choix **2 (Personnaliser)** et placez la fonction sur un autre bouton, par exemple ▲ sur la croix directionnelle.

| Manette | Remarque |
|---|---|
| Xbox 360 / One / Series | Branchez et jouez |
| DualShock 4 / DualSense | Branchez et jouez (USB ou Bluetooth) |
| **DualShock 3 (PS3)** | Installez d'abord le pilote gratuit [DsHidMini](https://github.com/nefarius/DsHidMini/releases), puis utilisez un **câble de données** (pas seulement de charge) |
| Switch Pro, 8BitDo, USB génériques | Détectées. Utilisez « Personnaliser » si une touche est mal placée |

---

## 😎 Le mode Triche

| Code | Par défaut |
|---|---|
| ❤️ Vie infinie | ✅ activé |
| 🔮 Orbes de roulette infinis | ✅ activé |
| 💰 Or infini (999 999) | ✅ activé |
| ⚡ Jauge de tension infinie | ⏸️ désactivé |

- Les codes ne fonctionnent qu'avec **God Hand USA (SLUS-21503)**.
- Pour cocher ou décocher un code : dans PCSX2, clic droit sur God Hand → **Propriétés** → **Triches**.
- ⚡ **Tension infinie** : le bras divin ne s'éteint plus jamais, et vous ne pouvez plus ramasser d'objets. Activez-la seulement pour un combat, puis décochez-la.
- Le mode **Normal** désactive toutes les triches. Les deux modes partagent les mêmes sauvegardes.

---

## 🛠️ Dépannage

| Problème | Solution |
|---|---|
| « Windows a protégé votre ordinateur » | **Informations complémentaires** → **Exécuter quand même** |
| « PCSX2 est déjà ouvert » | Fermez PCSX2, puis relancez le raccourci |
| Le jeu rame | Dans PCSX2 : **Paramètres → Graphismes**, essayez Direct3D 11, avec une résolution « Native » |
| La manette ne répond pas | Câble de données, bouton central appuyé, puis relancez **Configurer la manette** |
| Les triches ne marchent pas | Vérifiez que votre jeu est la version **SLUS-21503**, et lancez le raccourci **Triche** |
| « BIOS non valide » | Il faut un BIOS **PS2** (environ 4 Mo), pas de PSP ni de PS1, et pas un fichier `.zip` |
| Mettre PCSX2 à jour | Relancez `Installer.bat` : vos réglages et sauvegardes sont conservés |

**Désinstaller :** menu Démarrer → *God Hand PC Kit* → *Désinstaller*. Le kit propose de copier vos sauvegardes dans *Documents*.

---

## 📁 Contenu du dépôt

```
Installer.bat                 ← à lancer
scripts/
  installer.ps1               installation complète
  lancer-godhand.ps1          lance le jeu en mode Normal ou Triche
  configurer-manette.ps1      détection et configuration de la manette
  choisir-bios-jeu.ps1        choisir ou changer le BIOS et le jeu
  desinstaller.ps1            désinstallation
  commun.ps1                  fonctions partagées
config/
  PCSX2.ini                   réglages PCSX2 de départ
  cheats/                     codes de triche (format PCSX2 .pnach)
  gamesettings/               triches activées par défaut
```

Installation par défaut : `%LOCALAPPDATA%\Programs\GodHandKit`. Pas de droits administrateur nécessaires, et rien n'est écrit ailleurs que dans ce dossier, le Bureau et le menu Démarrer.

---

## 🙏 Crédits et licence

- **[PCSX2](https://github.com/PCSX2/pcsx2)** : émulateur PS2 open source (GPL-3.0), téléchargé depuis sa source officielle, non redistribué ici.
- **[7-Zip](https://www.7-zip.org/)** : `7zr.exe` téléchargé depuis le site officiel pour extraire PCSX2.
- **Codes de triche** : codes bruts publiés par [PSX Data Center](https://psxdatacenter.com/psx2/games2/SLUS-21503.html), convertis au format PCSX2.
- *God Hand* est une marque de Capcom. *PlayStation* est une marque de Sony Interactive Entertainment. Ce projet n'est ni affilié à ces sociétés ni approuvé par elles.

Les scripts de ce kit sont sous licence **MIT** (voir [LICENSE](LICENSE)). Les contributions sont bienvenues : ouvrez une *issue* ou une *pull request*.
