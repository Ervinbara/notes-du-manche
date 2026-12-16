# Notes du manche

Une application pour apprendre le manche de la guitare : notes, accords, gammes, shred, morceaux, programme quotidien avec niveaux, accordeur et micro qui écoute ce que tu joues.

Tout tient dans un seul fichier (`index.html`). Pas de compte, pas d'inscription, rien à payer : ta progression est enregistrée **dans ton navigateur, sur ton ordinateur**, et n'est envoyée nulle part.

---

## Tu utilises une IA ? Elle s'occupe de tout

Donne ce lien à ton assistant (Claude, ChatGPT, Copilot, Cursor, Gemini…) et écris simplement :

> **Installe-moi cette application : https://github.com/Ervinbara/notes-du-manche**

Un assistant qui peut agir sur ton ordinateur (Claude Code, Codex, Cursor, Copilot en mode agent…) télécharge, installe et ouvre l'app tout seul. Un assistant de simple discussion te donne la seule commande à coller. Ses instructions sont dans [`AGENTS.md`](AGENTS.md).

Tu peux ensuite lui demander « ajoute cette partition à l'app », « sauvegarde ma progression » ou « désinstalle l'app ».

## Installer soi-même

**Ce qu'il te faut :** un ordinateur (Windows 10 ou 11, Mac ou Linux), une connexion Internet pour l'installation, et de préférence **Google Chrome** ou **Microsoft Edge** (Edge est déjà présent sur Windows). Sur Mac et Linux, **Python 3** (souvent déjà présent ; sinon l'app s'ouvre quand même, sans le dossier `imports`).

### Le plus simple : une seule commande

Copie la ligne, colle-la, appuie sur Entrée. Elle télécharge l'app, crée les raccourcis et l'ouvre.

**Windows** — ouvre le menu Démarrer, tape `PowerShell`, ouvre-le, puis colle :

```powershell
irm https://raw.githubusercontent.com/Ervinbara/notes-du-manche/main/install.ps1 | iex
```

L'app est installée dans *Documents › NotesDuManche* et un raccourci **Notes du manche** apparaît sur ton Bureau et dans le menu Démarrer.

**Mac ou Linux** — ouvre l'app **Terminal**, puis colle :

```sh
curl -fsSL https://raw.githubusercontent.com/Ervinbara/notes-du-manche/main/install.sh | sh
```

L'app est installée dans ton dossier personnel, sous `NotesDuManche` (sur Linux, elle apparaît aussi dans le menu des applications).

### Sans commande : télécharger le dossier

1. Télécharge le projet : bouton vert **Code › Download ZIP** en haut de cette page, puis décompresse le dossier où tu veux (par exemple dans *Documents*).
   Si tu connais git : `git clone` fait la même chose.
2. Ouvre le dossier et double-clique sur le fichier qui correspond à ton ordinateur :

| Ordinateur | Fichier à double-cliquer | Ce qui se passe |
|---|---|---|
| **Windows** | `Installer (Windows).cmd` | Crée un raccourci **Notes du manche** sur le Bureau et dans le menu Démarrer, puis ouvre l'app. Ensuite, utilise simplement le raccourci. |
| **Mac** | `Lancer (Mac).command` | Ouvre l'app. La première fois, fais **clic droit › Ouvrir** (macOS bloque les fichiers téléchargés au premier lancement). |
| **Linux** | `lancer-linux.sh` | Ouvre l'app (`./lancer-linux.sh` dans un terminal si le double-clic ne marche pas). |

Rien d'autre à installer sur Windows. Sur Mac et Linux, le lanceur utilise Python 3, souvent déjà présent ; sans lui, l'app s'ouvre quand même depuis le fichier.

> **Windows affiche « Windows a protégé votre ordinateur » ?** C'est normal pour un fichier téléchargé : clique sur **Informations complémentaires › Exécuter quand même**.

L'app s'ouvre dans sa propre fenêtre (avec Chrome ou Edge). Le petit serveur local qui la fait tourner s'arrête tout seul quelques minutes après que tu as fermé l'app.

### En faire une vraie application

Une fois l'app ouverte, Chrome et Edge proposent de l'**installer** : icône d'installation dans la barre d'adresse, ou menu **⋮ › Installer Notes du manche**. Elle a alors son icône comme n'importe quel programme et **s'ouvre même sans connexion et sans lanceur**.

### Sans rien télécharger

Le propriétaire du dépôt peut la mettre en ligne gratuitement avec **GitHub Pages** (Settings › Pages › Branch : `main`, dossier `/ (root)`). Elle s'ouvre alors à une adresse du type `https://pseudo.github.io/notes-du-manche/`, sur ordinateur comme sur téléphone, et peut aussi s'installer comme une application.

---

## Rappels de séance

Dans **Programme**, en bas de la page, coche **Me rappeler ma séance chaque jour** et choisis l'heure : 10h00 par défaut, et 18h00 pour la séance du soir si ton programme a deux séances par jour.

- **App ouverte avec son lanceur ou l'installation en une commande :** le rappel est programmé dans l'ordinateur et arrive **même quand l'app est fermée** (notification Windows, fenêtre sur Mac, notification ou fenêtre sur Linux). Le bouton **Commencer** ouvre l'app.
- **Version en ligne ou fichier ouvert directement :** le rappel ne s'affiche que si l'app est ouverte à ce moment-là.
- Pour arrêter les rappels, décoche la case. La désinstallation Windows les retire aussi.

L'ordinateur doit être allumé à l'heure du rappel.

---

## Mises à jour : rien à faire

- **Avec un lanceur ou une installation par commande :** à chaque ouverture, l'app vérifie s'il existe une nouvelle version sur GitHub et la télécharge toute seule (quelques secondes). Ta progression et ton dossier `imports/` ne sont jamais touchés. Sans connexion, l'app s'ouvre simplement avec la version déjà là.
- **Avec GitHub Pages ou la version installée depuis le navigateur :** la nouvelle version arrive au prochain chargement.
- **Si tu as fait `git clone` :** la mise à jour automatique est désactivée pour ne pas toucher à ta copie ; fais `git pull`.

### Pour l'auteur : publier une mise à jour

Modifie `index.html` (ou un autre fichier), puis envoie la modification sur la branche `main` :

```sh
git add -A
git commit -m "Ce qui change"
git push
```

C'est tout : chaque utilisateur la reçoit à sa prochaine ouverture de l'app.

---

## Tes sauvegardes

- Chaque personne a **sa propre progression**, enregistrée dans son navigateur. Rien n'est partagé, rien n'est envoyé.
- **Changer d'ordinateur ou de navigateur :** dans **Progrès › Sauvegarder ta progression**, clique sur **Télécharger ma progression**, puis sur l'autre appareil **Importer un fichier**. Le fichier contient aussi tes morceaux importés. Les deux progressions sont fusionnées : pour chaque case, la plus avancée est gardée.
- ⚠️ La progression est liée à **la façon d'ouvrir l'app** : lanceur, version installée, GitHub Pages ou double-clic sur `index.html` ne partagent pas la même mémoire. Choisis-en une et garde-la, ou passe de l'une à l'autre avec le bouton de sauvegarde.
- **Sauvegarde automatique :** quand l'app est ouverte avec son lanceur, une copie de ta progression (avec tes réglages et tes morceaux importés) est enregistrée toute seule dans le sous-dossier `sauvegardes/` du dossier de l'app, avec une copie par jour pour les 14 derniers jours. Si le navigateur perd ta progression (données de navigation effacées, autre navigateur), l'app te propose de la restaurer en un clic. Ce dossier ne part jamais sur GitHub.
- En ligne (GitHub Pages) ou en ouvrant directement `index.html`, il n'y a pas de copie automatique : utilise le bouton **Télécharger ma progression** de temps en temps.

## Tes propres morceaux

Dépose tes partitions dans le dossier **`imports/`** : MusicXML (`.musicxml`, `.xml`, `.mxl`) ou tablatures texte (`.tab`, `.txt`). Au prochain lancement, elles apparaissent dans **Répertoire › Mes imports**, avec le rythme, les accords et les techniques, prêtes à être jouées en entier ou partie par partie.

- Un fichier **Guitar Pro** ? Ouvre-le dans Guitar Pro, MuseScore ou TuxGuitar (gratuits) et exporte-le en MusicXML.
- Sans lanceur (GitHub Pages, version installée), utilise le bouton **Importer une tablature** dans **Répertoire**.
- Le dossier `imports/` est exclu du dépôt (`.gitignore`) : **les morceaux protégés que tu travailles restent chez toi** et ne partent jamais sur GitHub. Ne publie que des morceaux libres de droits ou dont tu es l'auteur.

## Le micro

L'accordeur et les exercices qui écoutent ton jeu ont besoin du micro : le navigateur demande l'autorisation la première fois. Le son est analysé sur place et n'est ni enregistré ni envoyé.
Avec une guitare électrique, le plus fiable est de passer par une interface audio USB plutôt que de faire écouter l'ampli au micro de l'ordinateur. Choisis-la dans le menu **Entrée audio** : sous le volume du micro dans **Joue-la**, ou dans les options de l'accordeur (**Outils**). L'app retient ton choix.

---

## Désinstaller

- **Windows :** double-clique sur `outils/Desinstaller (Windows).cmd` (retire les raccourcis), puis supprime le dossier.
- **Version installée depuis le navigateur :** dans l'app, menu **⋮ › Désinstaller**.
- Mac et Linux : supprime simplement le dossier.

## Contenu du dossier

| Élément | Rôle |
|---|---|
| `index.html` | L'application entière |
| `manifest.webmanifest`, `sw.js`, `icones/` | Permettent de l'installer et de l'ouvrir hors connexion |
| `install.ps1`, `install.sh` | Installation en une commande (Windows ; Mac et Linux) |
| `AGENTS.md` (+ `CLAUDE.md`, `GEMINI.md`) | Instructions pour qu'un assistant IA installe et dépanne l'app à ta place |
| `Installer (Windows).cmd`, `Lancer (Windows).cmd` | Windows : avec ou sans raccourcis |
| `Lancer (Mac).command`, `lancer-linux.sh` | Mac et Linux |
| `outils/` | Les petits serveurs locaux (PowerShell pour Windows, Python pour Mac et Linux), la mise à jour automatique (`depot.txt` indique le dépôt GitHub à suivre) et la désinstallation |
| `imports/` | Tes partitions personnelles, jamais publiées |

Pour modifier l'app, il suffit d'éditer `index.html` : pas de compilation, pas de dépendances. Relance le lanceur (ou recharge la page) pour voir le changement.
